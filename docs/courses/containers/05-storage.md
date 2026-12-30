# 5. Storage

> **Estimate:** Read: ~15 min | Exercises: ~2 h | Total: ~2 h

## What this means

What is written in a container goes away with it. To keep something, put it somewhere else:

| | Write | Where it is | Use it for |
|---|---|---|---|
| **volume** | `-v data:/var/lib/x` | the engine's own folder | data the program owns: databases |
| **bind mount** | `-v /srv/web:/web:ro` | a folder you choose | settings, source code while you work, files you share |
| **tmpfs** | `--tmpfs /tmp` | memory | what must not be written to disk |

A name = volume. Something with `/` = a folder. `--mount type=bind,src=/srv/web,dst=/web,ro` says the same in more words, and fails if the folder is missing. With `-v`, Docker *makes an empty one, owned by root*: the
reason why a typing error gives an empty web page and no error message. (Podman refuses instead.)

A new, empty *volume* gets a copy of what the image has in that place. A *bind mount* covers it.

### Why can't it write? Users and numbers

The kernel looks at the **number**, not the name. A program that runs as 10001 in the container needs a folder that 10001 may write to, outside:

- a volume: gets its owner from the image, if the folder exists there with the right owner (`RUN install -d -o 10001 /data`);
- a bind mount: `sudo chown 10001 folder`. Not `chmod 777`.

**Rootless Podman shifts the numbers.** Root (0) in the container is *you* outside; 1 and up become high numbers (`/etc/subuid`). So files from a container can belong to user 110000 in your own folder. Tools:

- `podman unshare chown 10001 folder`: change owner *seen from the inside*;
- `-v folder:/data:U`: let Podman do it;
- `--userns=keep-id`: be yourself inside as well.

**On Red Hat and Fedora** SELinux comes on top: "Permission denied" though the numbers are right. Add `:Z` (only this container) or `:z` (shared): `-v ./web:/web:Z`. Never on `/home` or `/etc`: it relabels everything there.
Ubuntu uses AppArmor, and the letters do nothing.

### Backup

Not by copying a live database's files. Use its own tool (`docker exec db pg_dump …`), or stop it first. For ordinary files, lend the volume to a container that packs it:

```
docker run --rm -v data:/d:ro -v "$PWD":/out docker.io/library/alpine:3.25 tar -czf /out/data.tgz -C /d .
```

## Exercises

1. Run Redis with a volume. Save a value, remove the container, make it again. Is the value there? Then without a volume. And: some images ask for a volume themselves (`VOLUME`), and get an *anonymous* one. Start `registry:3` without `-v`, and find it.
2. Serve a folder of your own with nginx, read-only. Change a file on the host, and see it at once. Try to write from inside.
3. **The typing error.** Use a path that doesn't exist, with `-v`, and then with `--mount`. And with Podman?
4. Run `visits:1.1` with `DATA_DIR=/data` and a bind mount. It fails. Why? Repair it without `777` and without root.
5. The same with Podman. Who owns the file, seen from outside and from inside?
6. Back up the volume from 1, delete it, and restore.
7. Which volumes does nobody use? Remove them, but not the ones with names.

## How to solve

1. ```bash
   R=docker.io/library/redis:8-alpine
   docker run -d --name red -v rdata:/data $R; sleep 1
   docker exec red redis-cli set who me; docker exec red redis-cli save; docker rm -f red
   docker run -d --name red -v rdata:/data $R; sleep 1
   docker exec red redis-cli get who; docker rm -f red
   docker run -d --name red $R; sleep 1; docker exec red redis-cli get who; docker rm -f red
   docker run -d --name reg docker.io/library/registry:3
   docker inspect -f '{{range .Mounts}}{{.Type}} {{.Name}} -> {{.Destination}}{{end}}' reg; docker rm -f reg
   ```

   The anonymous one has a long hexadecimal name. It is still there after `rm -f` (use `rm -fv` to take it too).
2. ```bash
   mkdir -p ~/web && echo one > ~/web/index.html
   docker run -d --name web -p 8080:80 -v ~/web:/usr/share/nginx/html:ro docker.io/library/nginx:1.30-alpine; sleep 1
   curl -s localhost:8080; echo two > ~/web/index.html; curl -s localhost:8080
   docker exec web touch /usr/share/nginx/html/x || echo "read-only"
   docker rm -f web
   ```
3. ```bash
   A=docker.io/library/alpine:3.25
   docker run --rm -v /tmp/typo:/x $A ls -la /x; ls -ld /tmp/typo
   docker run --rm --mount type=bind,src=/tmp/typo2,dst=/x $A ls /x || echo "refused"
   podman run --rm -v /tmp/typo3:/x $A ls /x || echo "refused"
   ```
4. The folder belongs to you (1000), and the program is 10001.

   ```bash
   mkdir -p ~/vdata
   docker run -d --name visits -p 8000:8000 -e DATA_DIR=/data -v ~/vdata:/data visits:1.1; sleep 1
   curl -s localhost:8000
   sudo chown 10001 ~/vdata
   curl -s localhost:8000; ls -ln ~/vdata; docker rm -f visits
   ```
5. ```bash
   mkdir -p ~/pdata
   podman run -d --name visits -p 8001:8000 -e DATA_DIR=/data -v ~/pdata:/data:U visits:1.1; sleep 1
   curl -s 127.0.0.1:8001
   ls -ln ~/pdata; podman unshare ls -ln ~/pdata; podman rm -f visits
   ```

   Outside a high number (your range in `/etc/subuid` plus 10000), inside 10001.
6. ```bash
   A=docker.io/library/alpine:3.25
   docker run --rm -v rdata:/d:ro -v ~/web:/out $A tar -czf /out/rdata.tgz -C /d .
   docker volume rm rdata
   docker run --rm -v rdata:/d -v ~/web:/in:ro $A tar -xzf /in/rdata.tgz -C /d
   docker run -d --name red -v rdata:/data docker.io/library/redis:8-alpine; sleep 1
   docker exec red redis-cli get who; docker rm -f red
   ```
7. ```bash
   docker volume ls -f dangling=true
   docker volume prune -f
   ```

   `prune` takes only anonymous ones. With `-a` the ones with names go too: *the most dangerous letter in this course.*
