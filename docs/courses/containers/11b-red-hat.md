# 11b. Podman on Red Hat: SELinux, UBI and the last bit to EX188

> **Estimate:** Read: ~25 min | Exercises: ~3.5 h | Total: ~4 h

> Tested on 2026-12-28 on AlmaLinux 10.3 (built from the same sources as RHEL) with SELinux in *Enforcing* and Podman 6.1.4. The exam uses Podman 5: `podman --version` before you start, and trust `man` over this page.

## What this means

Everything in the course works on Red Hat too, with three differences: SELinux asks one question more, the images come from Red Hat, and a firewall is on. On EX188 those three cost people points they otherwise have.

### You need a machine

The lab is Ubuntu, which has no SELinux. Choose one:

- the lab `rhel` (`mklab up rhel`), with an ISO from Red Hat (free with a developer account), then `sudo dnf install podman skopeo buildah`;
- or AlmaLinux's ready-made disk, half a gigabyte, for nothing. `user-data.yaml` is a [cloud-init](https://cloudinit.readthedocs.io/) file with your SSH key:

```
curl -fLO https://repo.almalinux.org/almalinux/10/cloud/x86_64/images/AlmaLinux-10-GenericCloud-latest.x86_64.qcow2      # check it against CHECKSUM in the same folder
virt-install --name alma --memory 2048 --vcpus 2 --cpu host-passthrough --import --disk AlmaLinux-10-GenericCloud-latest.x86_64.qcow2 \
    --cloud-init user-data=user-data.yaml --network network=default --osinfo detect=on,require=off --graphics none --noautoconsole
```

`getenforce` must say `Enforcing`. If it doesn't, you are practising something easier than the exam.

### SELinux in one picture

Every process and every file has a label. Containers run as `container_t`, and may only touch files labelled `container_file_t`. Your home folder is `user_home_t`:

```
$ ls -Zd web
unconfined_u:object_r:user_home_t:s0 web
$ podman run -d --name a -p 8080:8080 -v ./web:/var/www/html registry.access.redhat.com/ubi10/httpd-24
$ curl -s -o /dev/null -w '%{http_code}\n' localhost:8080
403
$ podman exec a cat /var/www/html/index.html
cat: /var/www/html/index.html: Permission denied
```

The owner and the mode are right, and it says no all the same. `sudo ausearch -m avc -ts recent` has the proof: `denied { read } ... scontext=...container_t... tcontext=...user_home_t`.

| | What it does |
|---|---|
| `-v ./web:/data:Z` | labels the files for **this container only** (with a pair of numbers, `s0:c9,c423`) |
| `-v ./web:/data:z` | labels them for **all** containers |
| a named volume | gets the right label by itself. Nothing to do |
| `--security-opt label=disable` | no SELinux for this container. For looking, not for keeping |
| `setenforce 0` | off for the whole machine. **Never on the exam**, and not at work |

**The trap: `:Z` steals.** Start a second container with `:Z` on the same folder, and the *first* one gets 403 from then on, with no message. Two containers that share a folder both need the small `:z`.

### Red Hat's images

| | Size here | Has | For |
|---|---|---|---|
| `ubi10/ubi` | 220 MB | `dnf` | building, and what you know |
| `ubi10/ubi-minimal` | 88 MB | `microdnf` | most of your own apps |
| `ubi10/ubi-micro` | 24 MB | no package manager | the last stage of a multi-stage build |
| `ubi10/httpd-24`, `python-3xx` and so on | larger | a ready runtime, as user 1001 on 8080 | less to write |

`registry.access.redhat.com` needs no login; `registry.redhat.io` does. Look before you use one: `podman inspect IMAGE --format '{{.Config.User}} {{.Config.ExposedPorts}} {{.Config.WorkingDir}}'`.

**Write the whole name.** `podman pull ubi10/ubi-minimal` in a script failed: `short-name resolution enforced but cannot prompt without a TTY`. In Podman 6 the default files are gone from `/etc/containers`; what you put in `/etc/containers/registries.conf` or `~/.config/containers/registries.conf` still counts.
`podman image trust show` says which registries must have a signature: here Red Hat's own two.

### Ports and the firewall

- Below 1024, a rootless container is refused: `Listen failed for HOST TCP port */80: Permission denied`. Use 8080, or `sudo sysctl net.ipv4.ip_unprivileged_port_start=80`.
- It answers on the machine but not from outside? `firewalld`: `sudo firewall-cmd --permanent --add-port=8080/tcp && sudo firewall-cmd --reload`. Without `--permanent` it is gone after a reboot.
- **`localhost` can be IPv6.** With a server that listens on IPv4 only (Python's `http.server`), `curl localhost:8080` gave `Connection reset by peer`, and `curl 127.0.0.1:8080` the page.

### Image or state?

The exam wants you to know the difference, so here is one container, saved in three ways:

| | Layers | The start command | A file made with `exec` | What is in a **volume** |
|---|---|---|---|---|
| `podman save` / `load` (the *image*) | kept | kept | no | no |
| `podman commit` (the container → a new image) | one more | kept | yes | **no** |
| `podman export` / `import` (the file system) | one | **gone** | yes | **no** |

And the running programs, with their memory: `sudo podman container checkpoint -e c.tar.gz NAME`, `sudo podman container restore -i c.tar.gz`. Needs `criu` and root. A counter that had come to 5 went on to 6.

### Exam habits

1. Read all the tasks first. Do the ones others depend on (the registry, the image) early.
2. `podman run --help`, `man podman-run`, `man podman-systemd.unit`, `man containers-registries.conf`. Practise *finding* things there: `/` searches. The Quadlet manual has examples you can copy.
3. **Everything must survive a reboot.** So: Quadlet, `WantedBy=default.target`, `sudo loginctl enable-linger $USER`. Reboot well before the time is up.
4. After each task, check it as the examiner would: `curl`, `podman inspect`, `systemctl --user is-active`.

## Exercises

1. **403.** Make the error above, find the line in the audit log, and repair it with `:Z`.
2. **The thief.** Two containers on one folder, both with `:Z`. Which one stops? Repair.
3. **From UBI.** Make an image from `ubi10/ubi-minimal` that runs a program of yours as user 1001 on 8080. Then the same with `ubi-micro` as the last stage. How large are they?
4. **From outside.** Reach a rootless container from another machine. Then after a reboot.
5. **Secret as a variable.** Give a container a password with `podman secret`, first as a file and then as an environment variable.
6. **Image or state.** Make the table above yourself, with a container that also has a volume.
7. **The trial exam** in [module 16](16-certifications.md), on this machine, 2½ hours, no notes. Then look at the solution below.

## How to solve

1. ```
   mkdir web; echo hello > web/index.html
   podman run -d --name a -p 8080:8080 -v ./web:/var/www/html registry.access.redhat.com/ubi10/httpd-24
   sudo ausearch -m avc -ts recent | grep denied      # in a script: add --input-logs, or it reads standard input
   podman rm -f a; podman run -d --name a -p 8080:8080 -v ./web:/var/www/html:Z registry.access.redhat.com/ubi10/httpd-24
   ```
2. The first. `ls -Z web` shows that the pair of numbers has changed. Use `:z` for both, and make them again.
3. `RUN microdnf -y install python3 && microdnf clean all`. In `ubi-micro` nothing can be installed: `COPY --from=build` the finished program. Best with a language that makes one file, like `tiny` from module 4.
4. The firewall port with `--permanent`, a Quadlet, and linger. Forgotten linger looks like this: it works until you log out.
5. ```
   printf s3cret | podman secret create dbpw -
   podman run --rm --secret dbpw registry.access.redhat.com/ubi10/ubi-minimal cat /run/secrets/dbpw
   podman run --rm --secret dbpw,type=env,target=PW registry.access.redhat.com/ubi10/ubi-minimal sh -c 'echo $PW'
   ```

   The file is better: the environment is seen by every program in the container. But some programs only read variables.
6. `podman save -o i.tar IMAGE`, `podman commit C new`, `podman export C -o c.tar && podman import c.tar flat`. The volume needs its own backup (module 5).
7. This passed on our machine, also after a reboot. **1 and 3**, the image and the pages from outside:

   ```dockerfile
   FROM registry.access.redhat.com/ubi10/ubi
   ARG TEXT="no text"
   ENV PORT=8080
   RUN dnf -y install python3 && dnf clean all && install -d -o 1001 -g 0 -m 775 /srv && echo "$TEXT" > /srv/index.html
   WORKDIR /srv
   USER 1001
   EXPOSE 8080
   CMD ["sh", "-c", "exec python3 -m http.server $PORT"]
   ```

   ```
   podman build --build-arg TEXT="hello exam" -t web:1.0 .
   mkdir site; echo "from the host" > site/index.html
   podman run -d --name web -p 8080:8080 -v ./site:/srv:Z web:1.0; curl 127.0.0.1:8080
   ```

   **2**: as in module 8, with `:Z` on the folders for certificates and passwords, and `ca.crt` in `~/.config/containers/certs.d/HOST:5000/`. `podman search --list-tags HOST:5000/team/web` shows both tags. **4**: exercise 6.

   **5 and 6**, four files in `~/.config/containers/systemd/`:

   ```ini
   # app.network
   [Network]
   NetworkName=app
   # dbdata.volume
   [Volume]
   VolumeName=dbdata
   # db.container
   [Container]
   Image=docker.io/library/postgres:18-alpine
   ContainerName=db
   Network=app.network
   Volume=dbdata.volume:/var/lib/postgresql
   Secret=dbpw
   Environment=POSTGRES_PASSWORD_FILE=/run/secrets/dbpw
   HealthCmd=pg_isready -U postgres
   Notify=healthy
   [Service]
   Restart=always
   [Install]
   WantedBy=default.target
   # web.container
   [Unit]
   Requires=db.service
   After=db.service
   [Container]
   Image=localhost/web:1.0
   ContainerName=web
   Network=app.network
   PublishPort=8080:8080
   Volume=%h/site:/srv:Z
   [Service]
   Restart=always
   [Install]
   WantedBy=default.target
   ```

   ```
   /usr/libexec/podman/quadlet -dryrun -user           # finds typing errors
   systemctl --user daemon-reload && systemctl --user start web && sudo loginctl enable-linger $USER
   ```

   `Notify=healthy` makes `web` wait until the database *answers*. After the reboot it took some 20 seconds before both were up: wait before you decide that it failed.
   **7**: `podman logs`, `podman inspect`, `podman events --since 10m --stream=false`, and module 13.
