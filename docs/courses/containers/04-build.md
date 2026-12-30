# 4. Build your own

> **Estimate:** Read: ~20 min | Exercises: ~3.5 h | Total: ~4 h

## What this means

A `Containerfile` (the same as a `Dockerfile`; Docker needs `-f Containerfile` if you choose the first name) is a recipe. One for a Python app, with everything a good one has:

```dockerfile
FROM docker.io/library/python:3.15-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY app.py .
ENV PYTHONUNBUFFERED=1 PORT=8000
RUN useradd --uid 10001 --no-create-home app
USER 10001
EXPOSE 8000
HEALTHCHECK --interval=10s --timeout=3s CMD ["python3", "-c", "import urllib.request as u; u.urlopen('http://localhost:8000/health', timeout=2)"]
CMD ["python3", "app.py"]
```

```
docker build -t visits:1.0 -f Containerfile .
```

The dot is the **context**: the folder that is sent to the builder. `COPY` can only take from there. Leave out what isn't needed in `.dockerignore` (`.git`, `.venv`, `.env`, `*.log`): faster, and no secrets by accident.

### The words

| | |
|---|---|
| `FROM` | what you build on. Choose small and maintained |
| `RUN` | runs a command *while building*. One layer each. Clean up **in the same** `RUN` |
| `COPY` | files from the context. `COPY --chown=10001 …`. (`ADD` also fetches addresses and unpacks archives: use `COPY` unless you want that) |
| `WORKDIR` | the folder from here on. Made if missing |
| `ENV` / `ARG` | variables in the container / only while building. **Neither is for secrets**: both show in `docker history` |
| `USER` | who the program runs as. A number is safest: Kubernetes can then check that it isn't root |
| `EXPOSE` | *documentation*. Opens nothing; `-p` does that |
| `VOLUME` | makes an anonymous volume if nobody gave one. Usually more trouble than help |
| `HEALTHCHECK` | how to see that it works. (Podman: only with `--format docker`; Kubernetes ignores it and has its own) |
| `ENTRYPOINT` / `CMD` | what is started |

**ENTRYPOINT and CMD**: `CMD` alone is the command, and what you write after the image name replaces it. With both, ENTRYPOINT is the program and CMD its standard arguments. Use the form with brackets, `["python3", "app.py"]`.
Without them a shell is put around your program, the shell becomes process 1, and SIGTERM doesn't reach you.

### Make it fast: the order

Each line is cached as long as *it and everything above* is unchanged. So: what seldom changes at the top, your code at the bottom. That is why `requirements.txt` is copied before `app.py`: otherwise all packages are installed again for each letter you change.

### Make it small: several stages

Build in one image, and copy only the result to another:

```dockerfile
FROM docker.io/library/golang:1.27-alpine AS build
WORKDIR /src
COPY go.mod main.go ./
RUN CGO_ENABLED=0 go build -ldflags="-s -w" -o /tiny .

FROM scratch
COPY --from=build /tiny /tiny
USER 10001
ENTRYPOINT ["/tiny"]
```

`scratch` is *nothing*: no shell, no packages, nothing to break into, and nothing to debug with either. In between are "distroless" images. The same for Node (build with dev packages, copy `dist`), Java (JDK → JRE), and web pages (build, then nginx).

### Secrets while building

A token for a private package store must not be `ARG` or `COPY`. Lend it to *one* line:

```dockerfile
RUN --mount=type=secret,id=token sh -c 'curl -H "Authorization: Bearer $(cat /run/secrets/token)" …'
```
```
docker build --secret id=token,src=token.txt .
```

### A checklist for your own apps

1. Settings from the environment, not from a file in the image. The same image in test and production.
2. Log to the screen (stdout), not to a file.
3. Listen on `0.0.0.0`, not `127.0.0.1` (module 7).
4. Handle SIGTERM. Or run with `--init`.
5. One program per container.
6. A fixed version of the base, and of your packages.
7. Not root.
8. State goes in a volume or a database.

## Exercises

In `~/containers`.

1. Write a `Containerfile` for `visits`, build `visits:1.0`, and run it on port 8000. Then with `-e GREETING=Hei`.
2. Change one word in `app.py` and build again. Which steps are `CACHED`? Now put `COPY . .` *before* `pip install`, and do it again.
3. How long does `docker stop` take for visits? Repair it in `app.py`, and build `visits:1.1`.
4. Build `tiny` in two stages. Compare the size with an image of only the first stage. Try `docker exec … sh`.
5. Run `hadolint` on your files. Repair what makes sense.
6. `docker run --rm visits:1.1 id`: which user? Can it write to `/app`?
7. Use a build secret, and show that it isn't in `docker history` or in the image.
8. Build `visits` with Podman (`podman build`) and with Buildah. Does the health check work?
9. Build for ARM as well as x86. What do you have to do, and where does the result go?
10. **Your own.** Take a script or app you have made, and package it by the checklist.

## How to solve

1. The file from the top of this page.

   ```bash
   cd ~/containers/visits
   cat > Containerfile <<'X'
   FROM docker.io/library/python:3.15-slim
   WORKDIR /app
   COPY requirements.txt .
   RUN pip install --no-cache-dir -r requirements.txt
   COPY app.py .
   ENV PYTHONUNBUFFERED=1 PORT=8000
   RUN useradd --uid 10001 --no-create-home app
   USER 10001
   EXPOSE 8000
   HEALTHCHECK --interval=10s --timeout=3s CMD ["python3", "-c", "import urllib.request as u; u.urlopen('http://localhost:8000/health', timeout=2)"]
   CMD ["python3", "app.py"]
   X
   printf '.git\n.venv\n__pycache__\n*.log\n.env\n' > .dockerignore
   docker build -q -t visits:1.0 -f Containerfile .
   docker run -d --name visits -p 8000:8000 -e GREETING=Hei visits:1.0; sleep 1
   curl -s localhost:8000
   ```
2. Only `COPY app.py` and what comes after is done again (here, `useradd` too: it could have been moved up). With `COPY . .` first, pip runs every time.
3. Ten seconds: Python is process 1, and has said nothing about SIGTERM. Add this before the last two lines of `app.py`:

   ```bash
   docker rm -f visits
   python3 - <<'X'
   p = "app.py"; s = open(p).read()
   if "SIGTERM" not in s:
       s = s.replace("import socket\n", "import signal\nimport socket\n")
       s = s.replace('print(f"visits: listening', 'signal.signal(signal.SIGTERM, lambda *a: sys.exit(0))\nprint(f"visits: listening')
       open(p, "w").write(s)
   X
   docker build -q -t visits:1.1 -f Containerfile .
   docker run -d --name visits -p 8000:8000 visits:1.1; sleep 1
   time docker stop visits
   docker inspect -f '{{.State.ExitCode}}' visits; docker rm visits
   ```
4. ```bash
   cd ~/containers/tiny
   cat > Containerfile <<'X'
   FROM docker.io/library/golang:1.27-alpine AS build
   WORKDIR /src
   COPY go.mod main.go ./
   RUN CGO_ENABLED=0 go build -ldflags="-s -w" -o /tiny .

   FROM scratch
   COPY --from=build /tiny /tiny
   USER 10001
   ENTRYPOINT ["/tiny"]
   X
   docker build -q -t tiny:1.0 -f Containerfile .
   docker build -q -t tiny:build --target build -f Containerfile .
   docker images tiny
   docker run -d --name tiny -p 8088:8080 tiny:1.0; sleep 1; curl -s localhost:8088
   docker exec tiny sh || echo "no shell in there"
   docker rm -f tiny
   ```
5. ```bash
   hadolint ~/containers/visits/Containerfile; hadolint ~/containers/tiny/Containerfile
   ```

   No output means nothing to complain about.
6. 10001, and no: `/app` belongs to root. That is good. An intruder can't change the program.

   ```bash
   docker run --rm visits:1.1 id
   docker run --rm visits:1.1 touch /app/x || echo "can't write"
   ```
7. ```bash
   mkdir -p ~/containers/secret && cd ~/containers/secret
   echo s3cr3t-token > token.txt
   cat > Containerfile <<'X'
   FROM docker.io/library/alpine:3.25
   RUN --mount=type=secret,id=token wc -c /run/secrets/token > /length
   X
   docker build -q --secret id=token,src=token.txt -t withsecret -f Containerfile .
   docker run --rm withsecret sh -c 'cat /length; ls /run/secrets 2>&1'
   docker history --no-trunc withsecret | grep s3cr3t || echo "not in the history"
   mkdir -p x && docker save withsecret | tar -x -C x
   for f in x/blobs/sha256/*; do zcat -f "$f"; done | grep -qa s3cr3t && echo LEAKED || echo "not in the layers"
   ```
8. ```bash
   cd ~/containers/visits
   podman build -q --format docker -t visits:1.1 .
   buildah build -q --format docker -t visits:buildah .
   podman run -d --name v -p 8001:8000 visits:1.1; sleep 12
   podman ps --filter name=v --format '{{.Names}} {{.Status}}'; podman rm -f v
   ```

   Without `--format docker` Podman makes an OCI image, and that format has no health check: you get a warning, and none.
9. Running foreign programs while building needs an emulator (QEMU), and is slow. Go can make programs for others by itself, so let the *build* stage run on your own architecture:

   ```dockerfile
   FROM --platform=$BUILDPLATFORM docker.io/library/golang:1.27-alpine AS build
   ARG TARGETARCH
   WORKDIR /src
   COPY go.mod main.go ./
   RUN CGO_ENABLED=0 GOARCH=$TARGETARCH go build -ldflags="-s -w" -o /tiny .
   ```
   ```
   docker buildx build --platform linux/amd64,linux/arm64 -t box1:5000/team/tiny:1.0 -f Containerfile.multi --push .
   ```

   Two images under one tag, sent straight to a registry (module 8 makes yours).
10. Stuck? Start with `docker run -it --rm python:3.15-slim bash`, do it by hand, and write down what you did. That is your Containerfile.
