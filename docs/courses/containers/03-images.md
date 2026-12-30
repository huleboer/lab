# 3. Images

> **Estimate:** Read: ~15 min | Exercises: ~1 h | Total: ~1.5 h

## What this means

```
registry.example.com:5000/team/visits:1.4.2@sha256:9f2c…
└ registry (default docker.io)  └ name  └ tag  └ digest: the content itself
```

- A **tag** is a label somebody can move. `:latest` is just a tag with that name, not "the newest". `nginx:1.30-alpine` today and in a month are usually different images.
- A **digest** is a checksum of the content. The same digest is always the same image. Use it when it must be exactly this one.
- An image is a stack of **layers**, each a set of file changes. Layers are shared: ten images on the same base cost the base once. They can't be changed, so *a file you delete in a later layer is still in the image*.
- When a container runs, it gets a thin writable layer on top (*copy on write*). It goes with the container.

**Which tag?** `1.30.9` = exactly that version. `1.30` = the newest patch, a sensible choice. `latest` = a surprise. `-alpine` = small, with another C library (musl), which now and then gives trouble with
Python and Node packages. `-slim` = Debian with the essentials: a good default.

| You want to | Command |
|---|---|
| fetch, list, remove | `docker pull`, `docker images`, `docker rmi` |
| see the layers and the commands behind them | `docker history IMAGE` |
| see user, ports, command | `docker inspect IMAGE` |
| look at one *without* fetching it | `skopeo inspect docker://IMAGE`, `skopeo list-tags docker://docker.io/library/nginx` |
| give it one more name | `docker tag OLD NEW` |
| put it in a file, and back | `docker save IMAGE -o x.tar`, `docker load -i x.tar` |
| see what takes up space | `docker system df` |
| tidy up | `docker image prune` (without a name), `docker image prune -a` (all that no container uses) |

**Three ways to pack away, often mixed up** (and asked about in exams):

| | Takes | Keeps layers and settings? |
|---|---|---|
| `save` / `load` | an **image** | yes |
| `export` / `import` | a **container's** files | no: one flat layer; command, user and ports are gone |
| `commit` | a container as a new image | yes, but nobody knows what you did in it. For rescue, not for building |

**Architectures.** The same tag usually has an image each for `amd64` and `arm64`, and you get the right one. "exec format error" means you got the wrong one: typically built on a Mac (ARM) and run on a PC server.

## Exercises

1. Without pulling: which tags does `docker.io/library/redis` have that begin with `8.` and end in `-alpine`? Which architectures does `redis:8-alpine` exist for?
2. Pull `python:3.15-slim` and `python:3.15-alpine`. Compare size and number of layers.
3. Find the digest of `alpine:3.25`, and run it by digest.
4. **The secret that is still there.** Build an image where one line makes a file with a password, and the next deletes it. Get the password back out of the image.
5. Move `alpine:3.25` to box2 without a registry.
6. Change something in a running container and make an image of it with `commit`. Then do `export`/`import` of the same container. Compare the command (`Cmd`) of the two images.
7. How much could you free with a clean-up? Do it, but only for what has no name.

## How to solve

1. ```bash
   skopeo list-tags docker://docker.io/library/redis | jq -r '.Tags[]' | grep -E '^8\..*-alpine$' | sort -V | tail -5
   docker buildx imagetools inspect docker.io/library/redis:8-alpine | grep Platform
   ```
2. ```bash
   for v in slim alpine; do docker pull -q docker.io/library/python:3.15-$v; done
   docker images docker.io/library/python
   for v in slim alpine; do docker inspect -f '{{len .RootFS.Layers}} layers' docker.io/library/python:3.15-$v; done
   ```
3. ```bash
   docker pull -q docker.io/library/alpine:3.25
   d=$(docker inspect -f '{{index .RepoDigests 0}}' docker.io/library/alpine:3.25); echo "$d"
   docker run --rm "$d" cat /etc/alpine-release
   ```
4. The file is in the layer that made it. Anybody who can pull the image can do this. Module 4 shows how to use a secret while building without it staying behind.

   ```bash
   mkdir -p ~/containers/leak && cd ~/containers/leak
   printf 'FROM docker.io/library/alpine:3.25\nRUN echo hunter2 > /password\nRUN rm /password\n' > Containerfile
   docker build -q -t leak -f Containerfile .
   docker save leak -o leak.tar && mkdir -p x && tar -xf leak.tar -C x
   for f in x/blobs/sha256/*; do tar -xOf "$f" password 2>/dev/null; done
   ```
5. ```bash
   docker save docker.io/library/alpine:3.25 | gzip | ssh box2 'gunzip | docker load'
   ```

   It needs an SSH key from box1 to box2 (`ssh-keygen`, and the public key in `~/.ssh/authorized_keys` on box2). Without one, go by way of a file and your own machine.
6. ```bash
   docker run -d --name box docker.io/library/nginx:1.30-alpine; docker exec box touch /changed
   docker commit box kept; docker export box | docker import - flat
   docker inspect -f '{{.Config.Cmd}}' kept; docker inspect -f '{{.Config.Cmd}}' flat
   docker rm -f box
   ```

   `flat` has none: `docker run flat` fails with "no command specified".
7. ```bash
   docker system df
   docker image prune -f
   ```
