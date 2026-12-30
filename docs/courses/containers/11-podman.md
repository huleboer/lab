# 11. Podman properly: rootless, pods, systemd

> **Estimate:** Read: ~15 min | Exercises: ~3 h | Total: ~3 h

## What this means

`alias docker=podman` gets you far. This is about what Podman does *differently*. Red Hat's exam (EX188) is Podman only.

| | Docker | Podman |
|---|---|---|
| Service in the background | `dockerd`, as root | none |
| As an ordinary user | the `docker` group (= root!), or a special rootless set-up | right away |
| Start after a boot | the service does it | **systemd** does it: Quadlet |
| Groups of containers | Compose, swarm | Compose, **pods** |
| Kubernetes YAML | no | `podman kube play` / `generate` |
| Programs that want the Docker API | `/var/run/docker.sock` | `systemctl --user start podman.socket`, then `DOCKER_HOST=unix://$XDG_RUNTIME_DIR/podman/podman.sock` |

### Rootless

Root in the container is *you* on the host. Break out of it, and you are still only you. The numbers come from `/etc/subuid`. It costs: no ports below 1024, another kind of networking (module 6), files with odd owners (module 5), and limits only on what systemd hands you (module 9).

`sudo podman` is a *separate world*, with its own images, containers and volumes. "My container is gone" usually means that you looked in the other one.

**Does it die when you log out?** `sudo loginctl enable-linger $USER`. The lab has done it.

### Pods

A pod is some containers that share a network (`localhost`) and live together, exactly as in Kubernetes. Ports are published *on the pod*.

```
podman pod create --name shop -p 8000:8000
podman run -d --pod shop --name shop-db docker.io/library/redis:8-alpine
podman run -d --pod shop --name shop-app -e REDIS_HOST=localhost visits:1.1
podman kube generate shop > shop.yaml        # Kubernetes YAML from it
podman kube play shop.yaml                   # and the other way
```

### Quadlet: a container as a systemd service

Put a file in `~/.config/containers/systemd/` (for root: `/etc/containers/systemd/`), and systemd makes a service of it. This is *the* way with Podman (the older `podman generate systemd` is no longer developed).

```ini
# ~/.config/containers/systemd/visits.container
[Unit]
Description=visits

[Container]
Image=localhost/visits:1.1
PublishPort=8000:8000
Network=shop.network
Environment=REDIS_HOST=shop-db
Memory=128m
AutoUpdate=local

[Service]
Restart=always

[Install]
WantedBy=default.target
```

```
systemctl --user daemon-reload        # makes visits.service
systemctl --user start visits         # not "enable": [Install] in the file does that
journalctl --user -u visits -f
```

Beside `.container` there are `.volume`, `.network`, `.pod`, `.build` and `.kube`. Make a mistake, and *no service appears*. The error is shown by `/usr/libexec/podman/quadlet -user -dryrun` (look for lines with *error*).

`podman auto-update` fetches a newer image for those with `AutoUpdate=registry`, starts them again, and *goes back* if they don't come up. A timer (`podman-auto-update.timer`) can do it each night.

## Exercises

1. Compare `podman info` and `sudo podman info`: where are the images? How many do the two have?
2. In a rootless container: `id`, then `cat /proc/self/uid_map`. Explain the numbers.
3. Make the pod above with Redis and visits. Why is `REDIS_HOST` `localhost` here? Generate the YAML, remove the pod, and bring it back from the file.
4. Make Quadlet files for a network, a volume, Redis and visits. Kill visits. Does it come back? *Reboot the VM.* Is it there?
5. Give a password with `podman secret`, instead of in the environment.
6. Let `docker compose` or another Docker program talk to Podman.
7. **Update.** Make a new `visits:1.1` under the same name, and run `podman auto-update`.
8. Can Podman replace Docker for you? Write down what would be in the way.

## How to solve

1. ```bash
   podman info -f '{{.Store.GraphRoot}} {{.Store.ImageStore.Number}}'
   sudo podman info -f '{{.Store.GraphRoot}} {{.Store.ImageStore.Number}}'
   ```
2. ```bash
   podman run --rm docker.io/library/alpine:3.25 sh -c 'id; cat /proc/self/uid_map'
   id -u; grep "^$USER:" /etc/subuid
   ```

   Line 1: 0 inside = 1000 (you) outside, one number. Line 2: from 1 inside = from 100000 or higher outside, 65536 numbers.
3. They share a network, so each other's ports are on `localhost`. (And two in one pod can't use the same port.)

   ```bash
   podman pod create --name shop -p 8000:8000
   podman run -d --pod shop --name shop-db docker.io/library/redis:8-alpine
   podman run -d --pod shop --name shop-app -e REDIS_HOST=localhost visits:1.1; sleep 1
   curl -s 127.0.0.1:8000
   podman kube generate shop > ~/shop.yaml; podman pod rm -f shop
   podman kube play ~/shop.yaml; sleep 2; curl -s 127.0.0.1:8000
   podman kube down ~/shop.yaml
   ```
4. ```bash
   mkdir -p ~/.config/containers/systemd && cd ~/.config/containers/systemd
   printf '[Network]\nNetworkName=shop\n' > shop.network
   printf '[Volume]\nVolumeName=shopdata\n' > shopdata.volume
   cat > shop-db.container <<'X'
   [Container]
   ContainerName=shop-db
   Image=docker.io/library/redis:8-alpine
   Network=shop.network
   Volume=shopdata.volume:/data
   [Service]
   Restart=always
   [Install]
   WantedBy=default.target
   X
   cat > visits.container <<'X'
   [Unit]
   Description=visits
   Requires=shop-db.service
   After=shop-db.service
   [Container]
   ContainerName=visits
   Image=localhost/visits:1.1
   PublishPort=8000:8000
   Network=shop.network
   Environment=REDIS_HOST=shop-db
   Memory=128m
   AutoUpdate=local
   [Service]
   Restart=always
   [Install]
   WantedBy=default.target
   X
   systemctl --user daemon-reload && systemctl --user start visits; sleep 2
   curl -s localhost:8000
   podman kill visits; sleep 3; curl -s localhost:8000
   systemctl --user --no-pager status visits | head -3
   ```

   After `sudo reboot`: `curl -s localhost:8000`. If not: linger, or `[Install]` is missing.
5. ```bash
   printf s3cret | podman secret create redis -
   podman run --rm --secret redis docker.io/library/alpine:3.25 cat /run/secrets/redis; echo
   podman secret rm redis
   ```

   In Quadlet: `Secret=redis`.
6. ```bash
   systemctl --user start podman.socket
   DOCKER_HOST=unix://$XDG_RUNTIME_DIR/podman/podman.sock docker ps --format '{{.Names}}'
   ```
7. ```bash
   podman build -q --format docker --build-arg x=$(date +%s) --label again=yes -t visits:1.1 ~/containers/visits
   podman auto-update --dry-run --format '{{.Unit}} {{.Updated}}'
   podman auto-update --format '{{.Unit}} {{.Updated}}'
   ```
8. Usual obstacles: swarm; programs that mount `/var/run/docker.sock`; scripts that need ports below 1024; colleagues with Docker Desktop. Usual gains: no root service, no `docker` group, and systemd that you already know.
