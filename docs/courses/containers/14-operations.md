# 14. Running it for real

> **Estimate:** Read: ~20 min | Exercises: ~2.5 h | Total: ~3 h

## What this means

### Logs

Docker keeps everything a container prints, **for ever, unless you say otherwise**. `/etc/docker/daemon.json`:

```json
{
  "log-driver": "local",
  "log-opts": { "max-size": "20m", "max-file": "3" },
  "live-restore": true,
  "default-address-pools": [ { "base": "10.200.0.0/16", "size": 24 } ]
}
```

Holds for *new* containers. `"log-driver": "journald"` sends it to the journal instead (Podman's default on most systems). `live-restore` lets containers run on while Docker itself is updated; it can't be combined with swarm. **Trap:** when you turn it *off* and restart Docker, the containers that run are stopped and *not* started again, not even with `unless-stopped`. Start them by hand, once. **Try the file first:** `dockerd --validate`. An error there, and Docker doesn't start.

### Cleaning up

`docker system df` first. Then, from harmless to dangerous:

| | Takes |
|---|---|
| `docker container prune` | stopped containers |
| `docker image prune` / `-a` | images without a name / not in use |
| `docker builder prune --keep-storage 5GB` | the build cache: often the biggest |
| `docker system prune` | all of that except `-a` |
| `docker volume prune -a`, `docker system prune --volumes` | **data** |

A weekly timer with `docker image prune -af --filter until=168h` is usually enough.

### Updates

An image doesn't change by itself. *Something* must build or fetch it again: a weekly CI job for your own; Renovate or Dependabot that suggest new versions in git; `podman auto-update` for the simple ones. Fetching `latest` every night without being able to go back is not a plan.

### Watching

Container alive? `docker ps`, health checks. Resources? `docker stats`, cAdvisor and Prometheus (the lab `pca`). Is the *service* answering? Check from outside.

### More than one machine

| | Fits |
|---|---|
| one host with Compose or Quadlet | a great deal. Really |
| **Docker Swarm** | a few hosts, small team: Compose files, several hosts, updates without a stop |
| **Kubernetes** | many teams, many services, and somebody whose job it is |

**Swarm in ten lines.** It is built in. A *service* is a wish ("three of these"), and swarm sees to it that it is true. *Managers* decide, and must have a majority: use 3 or 5, never 2. All hosts must reach each other on 2377/tcp, 7946/tcp+udp and 4789/udp.

```
docker swarm init --advertise-addr 10.97.0.11             # on box1; prints the command for box2
docker service create --name web --replicas 3 -p 8080:80 docker.io/library/nginx:1.30-alpine
docker service ls; docker service ps web                  # where did they go?
docker service scale web=5
docker service update --image docker.io/library/nginx:1.31-alpine --update-delay 5s web
docker service rollback web
docker stack deploy -c compose.yaml shop                  # a whole Compose file
```

- **The routing mesh**: port 8080 answers on *every* host, also those without a copy.
- An **overlay network** (`--driver overlay`) connects containers on different hosts, by name.
- **Secrets** are stored encrypted, and come as files.
- `docker node update --availability drain box2` empties a host before maintenance.
- A stack can't `build`: the images must be in a registry that all hosts reach.

### On to Kubernetes

What you know carries over: image → the same; `-p` → Service; Compose service → Deployment; pod → Pod; `-m`/`--cpus` → `resources.limits`; volume → PersistentVolumeClaim; health check → liveness and readiness; registry login → `imagePullSecrets`. `podman kube generate` gives you a first draft. The labs `ckad` and `cka` are waiting.

## Exercises

1. Set the `daemon.json` above on box1. Prove that a new container gets it, and that an old one doesn't.
2. How much space does each kind of thing take? Clean up without losing data.
3. With `live-restore` on: restart Docker. Did `web` go down?
4. **A swarm** of box1 and box2 (take `live-restore` away first). Run `web` with 4 copies. Does port 8080 answer on both?
5. Update to `nginx:1.31-alpine`, one at a time, while a loop fetches the page. How many errors? Roll back.
6. Drain box2. Where do the copies go? Kill a container by hand. What happens?
7. Overlay: two services on different hosts that find each other by name.
8. Take the swarm down again.
9. A systemd timer that cleans up images older than a week.

## How to solve

1. ```bash
   docker run -d --name old docker.io/library/nginx:1.30-alpine
   sudo tee /etc/docker/daemon.json >/dev/null <<'X'
   {
     "log-driver": "local",
     "log-opts": { "max-size": "20m", "max-file": "3" },
     "live-restore": true,
     "default-address-pools": [ { "base": "10.200.0.0/16", "size": 24 } ]
   }
   X
   sudo dockerd --validate && sudo systemctl restart docker
   docker run -d --name web -p 8080:80 docker.io/library/nginx:1.30-alpine
   for c in old web; do docker inspect -f '{{.Name}} {{.HostConfig.LogConfig.Type}}' $c; done; docker rm -f old
   ```

   Your registry from module 8 is an *old* one too. Make it again (the data is in the volume), and it gets the limit.
2. ```bash
   docker system df
   docker container prune -f; docker image prune -f; docker builder prune -f | tail -1
   ```
3. ```bash
   before=$(docker inspect -f '{{.State.StartedAt}}' web); sudo systemctl restart docker; sleep 1
   [ "$before" = "$(docker inspect -f '{{.State.StartedAt}}' web)" ] && echo "never went down"; docker rm -f web
   ```
4. The registry from module 8 stops here because of the trap above: `docker start registry`.

   ```bash
   sudo sed -i '/live-restore/d' /etc/docker/daemon.json; sudo systemctl restart docker; docker start registry
   docker swarm init --advertise-addr 10.97.0.11 | grep -A1 'docker swarm join'
   ```

   Run the line it prints on box2. Then on box1:

   ```
   docker service create --name web --replicas 4 -p 8080:80 docker.io/library/nginx:1.30-alpine
   docker service ps web --format '{{.Name}} {{.Node}} {{.CurrentState}}'
   curl -sI box1:8080 | head -1; curl -sI box2:8080 | head -1
   ```
5. ```
   (for i in $(seq 100); do curl -s -m 1 -o /dev/null -w '%{http_code}\n' box1:8080; sleep .3; done | sort | uniq -c) &
   docker service update -q --image docker.io/library/nginx:1.31-alpine --update-delay 3s --update-order start-first web; wait
   docker service rollback -q web
   ```

   With `start-first`, none: we got 60 answers of 60.
6. ```
   n2=$(docker node ls --format '{{.Hostname}}' | grep box2)          # the node has its full name
   docker node update --availability drain $n2; sleep 5; docker service ps web -f desired-state=running
   docker rm -f $(docker ps -q --filter name=web | head -1); sleep 6; docker service ls
   docker node update --availability active $n2
   ```

   A new one is made at once. But nothing moves *back* to box2 by itself: `docker service update --force web`.
7. ```
   docker network create -d overlay --attachable net1
   docker service create -q --name back --network net1 --constraint node.hostname==$n2 docker.io/library/nginx:1.30-alpine
   docker run --rm --network net1 docker.io/library/alpine:3.25 wget -qO- http://back | grep title
   ```

   Doesn't it work? 4789/udp is blocked, or `$n2` is empty.
8. ```
   docker service rm web back; docker network rm net1       # box1
   docker swarm leave                                       # box2
   docker swarm leave --force                               # box1
   ```
9. `/etc/systemd/system/docker-clean.service` with `ExecStart=/usr/bin/docker image prune -af --filter until=168h`, a `docker-clean.timer` with `OnCalendar=Sun 04:00` and `Persistent=true`, and `systemctl enable --now docker-clean.timer`.
