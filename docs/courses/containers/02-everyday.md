# 2. Everyday commands

> **Estimate:** Read: ~15 min | Exercises: ~2 h | Total: ~2 h

## What this means

You need about fifteen commands every day. Everything here works with `podman` instead of `docker`.

```
docker run -d --name web -p 8080:80 docker.io/library/nginx:1.30-alpine
       │   │      │        │         └ image:tag
       │   │      │        └ host port : container port
       │   │      └ a name you choose
       │   └ in the background (without: you see its output, and Ctrl+C stops it)
       └ make a new container and start it
```

| You want to | Command |
|---|---|
| try something and leave nothing behind | `docker run --rm -it IMAGE sh` |
| see what runs, or all | `docker ps`, `docker ps -a` |
| read what it says | `docker logs -f --tail 50 web`, `--since 10m`, `-t` for times |
| go inside | `docker exec -it web sh` |
| stop, start, make it start again | `docker stop web`, `docker start web`, `docker restart web` |
| see everything about it | `docker inspect web`; one thing: `docker inspect -f '{{.State.Status}}' web` |
| copy files in and out | `docker cp web:/etc/nginx/nginx.conf .` |
| see what changed in its files | `docker diff web` |
| see what is going on, live | `docker events`, `docker stats`, `docker top web` |
| remove it | `docker rm web`; running too: `docker rm -f web` |

### The life of a container

`created → running → exited`. `run` = `create` + `start`. **`run` always makes a new one.** `start` wakes an old one, with the settings it was made with. Ports, volumes, environment and name are fixed when it is
made; to change them you remove it and make it again. (CPU, memory and restart policy are the exception: `docker update`, module 9.) So: *nothing you want to keep may live only inside a container* (module 5).

**The exit code tells a lot:**

| Code | Meaning |
|---|---|
| 0 | finished, all well. A web server that ends with 0 was started the wrong way |
| 1, 2 … | the program's own error: read the log |
| 125 | docker itself failed: a wrong flag, the port is taken |
| 126 / 127 | the command can't be run / isn't found in the image |
| 137 | killed (128 + 9): out of memory, or it didn't stop in time |
| 143 | stopped nicely (128 + 15) |

**Stopping.** `docker stop` sends SIGTERM, waits 10 seconds, then SIGKILL. A program that doesn't listen always takes 10 seconds, and may lose data. Module 4 fixes that.

**Starting again by itself:** `--restart unless-stopped` (or `on-failure:5`, `always`). In Docker, the service sees to it, also after a reboot. Podman has no service: there systemd does it (module 11).

**Foreground programs.** The program must stay in the foreground. A classic: `service nginx start` in a container, which ends at once, because the script that started nginx is done.

## Exercises

1. Start nginx as `web` on port 8080. Fetch the page with `curl`. Find: its IP address, when it started, and its last three log lines.
2. Change the page in `/usr/share/nginx/html/index.html` from inside. Remove the container and make it again. What happened to your page?
3. Start `docker.io/library/alpine:3.25` with `-d` and no command. Why doesn't it run? Make one that does, called `sleeper`.
4. Get the exit codes 0, 1, 127 and 137, one of each.
5. Time `docker stop sleeper`. Why does it take so long? Try again with `--init`.
6. Make `web` start by itself after a crash. Prove it, by killing the process from the host. Then: what happens after `docker stop web` and a restart of Docker?
7. With `--format`: a list with only name, image and ports. And stop *all* running containers with one line.
8. Do 1 and 2 with Podman, on port 8081. What was different?

## How to solve

1. ```bash
   docker run -d --name web -p 8080:80 docker.io/library/nginx:1.30-alpine; sleep 1
   curl -s localhost:8080 | grep title
   docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}} {{.State.StartedAt}}' web
   docker logs --tail 3 web
   ```
2. Gone: the new container starts from the image again. That is a *feature*: you always know what you have.

   ```bash
   docker exec web sh -c 'echo mine > /usr/share/nginx/html/index.html'; curl -s localhost:8080
   docker rm -f web && docker run -d --name web -p 8080:80 docker.io/library/nginx:1.30-alpine; sleep 1
   curl -s localhost:8080 | grep title
   ```
3. Its command is `sh`, and a shell with nobody to talk to ends at once.

   ```bash
   docker run -d --name quick docker.io/library/alpine:3.25; sleep 1; docker ps -a --filter name=quick --format '{{.Names}} {{.Status}}'; docker rm quick
   docker run -d --name sleeper docker.io/library/alpine:3.25 sleep 1000000
   ```
4. ```bash
   A=docker.io/library/alpine:3.25
   docker run --rm $A true;        echo $?
   docker run --rm $A false;       echo $?
   docker run --rm $A nosuchthing; echo $?
   docker run --rm --init $A sh -c 'kill -9 $$'; echo $?
   ```
5. Ten seconds. `sleep` is process number 1, and the kernel ignores a signal to number 1 unless the program has said that it wants it. `--init` puts a small program first that passes signals on.

   ```bash
   time docker stop sleeper; docker rm sleeper
   docker run -d --init --name sleeper docker.io/library/alpine:3.25 sleep 1000000
   time docker stop sleeper; docker rm sleeper
   ```
6. ```bash
   docker update --restart unless-stopped web
   sudo kill -9 "$(docker inspect -f '{{.State.Pid}}' web)"; sleep 2; docker ps --filter name=web --format '{{.Names}} {{.Status}}'
   docker stop web; sudo systemctl restart docker; sleep 2; docker ps -a --filter name=web --format '{{.Names}} {{.Status}}'
   docker start web
   ```

   With `unless-stopped` it stays stopped. With `always` it would have started again.
7. ```bash
   docker ps --format 'table {{.Names}}\t{{.Image}}\t{{.Ports}}'
   docker stop $(docker ps -q)
   ```
8. Hardly anything. `podman ps` shows only *your* containers, and root's are others: `sudo podman ps`. Ports below 1024 are refused for ordinary users.

   ```bash
   docker start web
   podman run -d --name web -p 8081:80 docker.io/library/nginx:1.30-alpine; sleep 1
   curl -s localhost:8081 | grep title; podman ps
   podman rm -f web; docker rm -f web
   ```
