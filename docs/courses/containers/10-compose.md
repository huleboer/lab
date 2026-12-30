# 10. Several containers: Compose

> **Estimate:** Read: ~20 min | Exercises: ~2.5 h | Total: ~3 h

## What this means

An app is seldom one container. Compose describes them all in one file, `compose.yaml`, that you keep in git. One command makes reality look like the file.

```yaml
services:
  app:
    build: ../visits
    image: visits:1.1
    environment:
      REDIS_HOST: db
      REDIS_PASSWORD_FILE: /run/secrets/redis
      GREETING: ${GREETING:-Hello}
    secrets: [redis]
    networks: [front, back]
    depends_on:
      db: { condition: service_healthy }
    restart: unless-stopped
    mem_limit: 128m
    cpus: 0.5
  db:
    image: docker.io/library/redis:8-alpine
    command: sh -c 'exec redis-server --requirepass "$$(cat /run/secrets/redis)"'
    secrets: [redis]
    networks: [back]
    volumes: [data:/data]
    healthcheck:
      test: ["CMD-SHELL", "redis-cli -a \"$$(cat /run/secrets/redis)\" ping | grep -q PONG"]
      interval: 3s
    restart: unless-stopped
    mem_limit: 128m
  proxy:
    image: docker.io/library/nginx:1.30-alpine
    ports: ["8080:80"]
    volumes: ["./proxy.conf:/etc/nginx/conf.d/default.conf:ro"]
    networks: [front]
    depends_on: [app]
    restart: unless-stopped
    mem_limit: 64m
networks: { front: {}, back: {} }
volumes: { data: {} }
secrets:
  redis: { file: ./redis.secret }
```

- Compose makes a **network** by itself, and the **service's name is its address**: `db`, `app`. Here there are two, so that the proxy can't reach the database.
- Only the proxy has `ports`.
- **`depends_on` alone means "start after", not "wait until it is ready"**. With `condition: service_healthy` it waits for the health check. And the app should cope with the database going away anyway.
- `${NAME:-default}` is filled in from the shell or the file `.env`. `$$` is a real dollar sign for the container.
- **Secrets** come as files in `/run/secrets`. Environment variables can be read by anybody with `docker inspect`. With Compose they are ordinary files on the host, so mind the permissions, and `.gitignore`.
- Everything gets the project's name in front (the folder's): `stack-app-1`, `stack_data`.

| | |
|---|---|
| `docker compose up -d` | make it like the file. Only what has changed is made again |
| `docker compose up -d --build` | build first |
| `docker compose ps`, `logs -f app`, `exec app sh` | as usual, with the *service's* name |
| `docker compose config` | the file as Compose understands it: **try this first** when something is odd |
| `docker compose pull && docker compose up -d` | update |
| `docker compose up -d --scale app=3` | several of the same (without a fixed host port) |
| `docker compose down` | remove containers and networks. **`-v` takes the volumes, and the data, too** |
| `docker compose watch` | while developing: copies in what you change |

Several files go together: `-f compose.yaml -f prod.yaml`; `compose.override.yaml` is read by itself. `profiles: [debug]` keeps a service out until you ask for it with `--profile debug`.

**Podman** has `podman compose`, which hands over to `docker-compose` or `podman-compose`, whichever it finds. The Python program `podman-compose` covers the usual things, not everything. In production Podman people use Quadlet (module 11).

## Exercises

In `~/containers/stack`.

1. Write `compose.yaml` for proxy + visits + Redis, as described above. Visit it ten times on port 8080.
2. Is the count still there after `down` and `up`? And after `down -v`?
3. Change `GREETING` through `.env`. Which containers are made again?
4. Take away the health check's condition, and let the database start slowly. What happens?
5. Run three of the app. How do you see that the traffic is shared? (Look at the hostname. If only one answers: `docker compose restart proxy`. Why?)
6. **Network check.** Show that `proxy` can't reach `db`, that `app` can, and that box2 reaches only port 8080.
7. Stop `db`. What do `/`, `/health` and `/ready` say? Start it again. Did the app have to be restarted?
8. Run the same file with `podman compose`, on another port.
9. **Update.** Build `visits:1.2` with another greeting, and put it out. Then go back to 1.1. How long was it away?

## How to solve

1. ```bash
   cd ~/containers/stack
   (umask 027; openssl rand -hex 16 > redis.secret); chmod 644 redis.secret; echo redis.secret > .gitignore
   cat > compose.yaml <<'X'
   services:
     app:
       build: ../visits
       image: visits:1.1
       environment:
         REDIS_HOST: db
         REDIS_PASSWORD_FILE: /run/secrets/redis
         GREETING: ${GREETING:-Hello}
       secrets: [redis]
       networks: [front, back]
       depends_on:
         db: { condition: service_healthy }
       restart: unless-stopped
       mem_limit: 128m
       cpus: 0.5
     db:
       image: docker.io/library/redis:8-alpine
       command: sh -c 'exec redis-server --requirepass "$$(cat /run/secrets/redis)"'
       secrets: [redis]
       networks: [back]
       volumes: [data:/data]
       healthcheck:
         test: ["CMD-SHELL", "redis-cli -a \"$$(cat /run/secrets/redis)\" ping | grep -q PONG"]
         interval: 3s
       restart: unless-stopped
       mem_limit: 128m
     proxy:
       image: docker.io/library/nginx:1.30-alpine
       ports: ["${WEB_PORT:-8080}:80"]
       volumes: ["./proxy.conf:/etc/nginx/conf.d/default.conf:ro"]
       networks: [front]
       depends_on: [app]
       restart: unless-stopped
       mem_limit: 64m
   networks: { front: {}, back: {} }
   volumes: { data: {} }
   secrets:
     redis: { file: ./redis.secret }
   X
   docker compose config -q && docker compose up -d --quiet-pull; sleep 2
   for i in $(seq 10); do curl -s localhost:8080; done | tail -2
   ```

   The secret must be readable for user 10001 in the container; that is why it is 644 here. Better: let the file belong to 10001 with 400.
2. ```bash
   docker compose down; docker compose up -d; sleep 3; curl -s localhost:8080
   docker compose down -v; docker compose up -d; sleep 3; curl -s localhost:8080
   ```
3. Only `app`.

   ```bash
   echo GREETING=Hei > .env; docker compose up -d; sleep 2; curl -s localhost:8080
   ```
4. The app starts at once and answers `503 ConnectionError` until Redis is there. `visits` copes with that; many programs crash, and are started again until it works.
5. ```bash
   docker compose up -d --scale app=3; sleep 3; docker compose restart proxy; sleep 1
   for i in $(seq 6); do curl -s localhost:8080; done | awk '{print $3}' | sort | uniq -c
   docker compose up -d --scale app=1
   ```

   nginx looks up the name `app` only when it starts. The same trap appears when the app is made again and gets a new address: `502`. The cure in nginx is a `resolver 127.0.0.11 valid=10s;` and a variable in `proxy_pass`.
6. ```bash
   docker compose restart proxy; sleep 1
   docker compose exec proxy ping -c1 -W1 db || echo "proxy: doesn't know db"
   docker compose exec app python3 -c 'import socket; print("app: db is", socket.gethostbyname("db"))'
   ss -tln | grep -E ':(8080|8000|6379) '
   ```
7. ```bash
   docker compose stop db; for p in / /health /ready; do curl -s -m 5 -w "%{http_code}\n" localhost:8080$p | tail -1; done
   docker compose start db; sleep 4; curl -s localhost:8080
   ```

   `/health` says 200: the program is alive, and a restart wouldn't help. `/ready` says 503: don't send it traffic. That is the difference between *liveness* and *readiness* in Kubernetes.
8. ```bash
   podman build -q --format docker -t visits:1.1 ~/containers/visits
   systemctl --user start podman.socket
   WEB_PORT=8090 podman compose -p pstack up -d --no-build 2>&1 | tail -2; sleep 6
   curl -s localhost:8090; WEB_PORT=8090 podman compose -p pstack down -v 2>&1 | tail -1
   ```
9. ```bash
   docker build -q -t visits:1.2 -f ../visits/Containerfile ../visits
   sed -i 's/visits:1.1/visits:1.2/' compose.yaml; echo GREETING=v1.2 > .env
   docker compose up -d --no-build; docker compose restart proxy; sleep 2; curl -s localhost:8080
   sed -i 's/visits:1.2/visits:1.1/' compose.yaml; echo GREETING=Hei > .env; docker compose up -d --no-build; docker compose restart proxy; sleep 2; curl -s localhost:8080
   docker compose down
   ```

   Some seconds away. To avoid that you need two at a time behind the proxy, swarm (module 14) or Kubernetes.
