# Cheat sheet

Docker on the left. Podman is the same command with `podman`, unless something else stands there.

| You want to | Docker | Podman, when different |
|---|---|---|
| **Run** | | |
| in the background, with name and port | `docker run -d --name web -p 8080:80 IMG` | |
| try, and leave nothing | `docker run --rm -it IMG sh` | |
| stop politely / hard | `docker stop web` / `docker kill web` | |
| start by itself after a boot | `--restart unless-stopped` | Quadlet and systemd |
| **Look** | | |
| all containers | `docker ps -a` | and `sudo podman ps -a`: another world |
| log | `docker logs -f --tail 50 web` | also `journalctl --user -u web` |
| go in | `docker exec -it web sh` | |
| no shell in there | `docker run --rm -it --network container:web --pid container:web nicolaka/netshoot` | |
| one fact | `docker inspect -f '{{.State.ExitCode}}' web` | |
| address | `docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}} {{end}}' web` | none on the rootless standard network |
| why did it die | `docker inspect -f '{{.State.ExitCode}} {{.State.OOMKilled}} {{.State.Error}}' web` | |
| what happened | `docker events --since 1h --until now` | `podman events --since 1h --stream=false` |
| **Resources** | | |
| use now | `docker stats --no-stream` | |
| more, live | `docker update --memory 1g --memory-swap 1g --cpus 2 web` | |
| held back? | `docker exec web grep nr_ /sys/fs/cgroup/cpu.stat` | |
| **Images** | | |
| build | `docker build -t app:1 -f Containerfile .` | `podman build -t app:1 .` |
| layers | `docker history app:1` | |
| to a file and back | `docker save app:1 -o a.tar`, `docker load -i a.tar` | |
| look without fetching | `skopeo inspect docker://IMG` | |
| copy between registries | `skopeo copy --all docker://A docker://B` | |
| **Registry** | | |
| push | `docker tag app:1 REG/app:1 && docker push REG/app:1` | |
| trust a certificate | `/etc/docker/certs.d/HOST:PORT/ca.crt` | `/etc/containers/certs.d/HOST:PORT/ca.crt` |
| login is stored in | `~/.docker/config.json` | `$XDG_RUNTIME_DIR/containers/auth.json` |
| **Network** | | |
| containers that find each other | `docker network create n`, then `--network n` | |
| connect a running one | `docker network connect n web` | |
| only this machine | `-p 127.0.0.1:8080:80` | |
| the host, from inside | `--add-host host.docker.internal:host-gateway` | `host.containers.internal` |
| which port | `docker port web` | |
| **Storage** | | |
| volume / folder | `-v data:/data` / `-v ./web:/web:ro` | `:U` fixes the owner, `:Z` SELinux |
| owners seen from inside | | `podman unshare ls -ln DIR` |
| **Several** | | |
| up, down, look | `docker compose up -d`, `down`, `ps`, `logs -f` | `podman compose …` |
| check the file | `docker compose config` | |
| **Swarm** | | |
| start, let others in | `docker swarm init`, `docker swarm join-token worker` | |
| a stack | `docker stack deploy -c shop.yaml shop`, `docker stack ps shop` | |
| why doesn't it start? | `docker service ps NAME --no-trunc`, `docker service logs NAME` | |
| secret, config | `docker secret create`, `docker config create` | `podman secret create`; `--secret NAME,type=env,target=VAR` |
| **Tidy** | | |
| what takes the space | `docker system df` | |
| harmless | `docker container prune`, `docker image prune`, `docker builder prune` | |
| **takes data** | `docker volume prune -a`, `docker compose down -v`, `docker system prune --volumes` | |
| **Settings** | `/etc/docker/daemon.json`; try it with `dockerd --validate` | `/etc/containers/*.conf`, `~/.config/containers/` |

Exit codes: 0 finished · 1 the program's error · 125 docker's error · 126 can't be run · 127 not found · 137 killed (memory?) · 143 stopped.
