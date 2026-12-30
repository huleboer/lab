# 13. Troubleshooting

> **Estimate:** Read: ~15 min | Exercises: ~4 h | Total: ~4 h

## What this means

The same five questions, every time:

```
docker ps -a                          1  is it running? how long? exit code?
docker logs --tail 50 web             2  what does it say itself?
docker inspect web | less             3  what was it started with? (State, Mounts, Networks, Env)
docker stats --no-stream; df -h       4  is it short of something?
docker exec -it web sh                5  how does it look from the inside?
```

| You see | Usual cause |
|---|---|
| `Exited (0)` at once | the program finished or went into the background |
| `Exited (1)` | missing setting, or it can't reach the database: the log |
| `Exited (127)`, `exec …: no such file or directory` | wrong path; Windows line endings; a program built for another C library |
| `exec format error` | wrong architecture, or a script without `#!` |
| `permission denied` when starting | the script isn't executable |
| `Exited (137)` | out of memory (`OOMKilled`), or stopped the hard way |
| `Restarting (1) 5 seconds ago` | it crashes every time. `docker logs` still works |
| `unhealthy` | the health check: `docker inspect -f '{{json .State.Health}}' web \| jq` |
| runs, but doesn't answer | module 7 |
| slow | CPU limit (`nr_throttled`), disk, or something it is waiting for |
| `no space left on device` | `docker system df`; logs; also `df -i` |
| "it worked yesterday" | `docker events --since 24h --until now`, and: was `latest` moved? |

### It dies before I can look at it

```
docker run -it --rm --entrypoint sh visits:1.1      # the image, with a shell instead of the program
docker commit web dead && docker run -it --rm --entrypoint sh dead    # the corpse as it was
docker cp web:/app/config .                         # works on stopped ones too
docker diff web                                     # what did it change?
```

### Is it the container or the host?

`journalctl -u docker --since "10 min ago"`, `dmesg | tail`, `df -h`, `free -m`. Does *another* container work? Then the engine is fine.

### Work like this

1. *One* change at a time. 2. Make it again from the file rather than repairing on the inside: a repair with `exec` is gone the next time. 3. When it works: write down what it was, and put the fix in the Containerfile or the compose file.

## Exercises

Twelve broken containers. In `~/containers/broken`:

```
./broken list          ./broken start 1       ./broken check 1      ./broken hint 1       ./broken reset 1
```

Take them one at a time. *Diagnose first, say the cause aloud, then repair.* You may remove a container and make it again (with the same name and port), except where it says that you may not. See how it was started with
`docker inspect`: `.Config` (command, environment, user) and `.HostConfig` (ports, limits, networks, DNS).

1. to 12. `./broken start N`.
13. **Race.** `for n in $(seq 12); do ./broken start $n; done`. All twelve, without hints, on time. Under half an hour is good; under fifteen minutes is exam speed.

## How to solve

`PY=docker.io/library/python:3.15-alpine`, `BB=docker.io/library/busybox:1.38`. For the ones with a longer command, take it from `docker inspect -f '{{json .Config.Cmd}}' bN`.

1. The log: `KeyError: 'APP_DATA'`. A setting is missing. Make it again with `-e APP_DATA=/tmp/d`.
2. The port goes to 80, the program listens on 8000 (`docker logs b2`).

   ```bash
   cd ~/containers/broken; PY=docker.io/library/python:3.15-alpine BB=docker.io/library/busybox:1.38
   ./broken start 1; ./broken start 2; sleep 1
   cmd=$(docker inspect -f '{{index .Config.Cmd 2}}' b1)
   docker rm -f b1; docker run -d --name b1 -p 8101:8000 -e APP_DATA=/tmp/d $PY python3 -c "$cmd"
   docker rm -f b2; docker run -d --name b2 -p 8102:8000 $PY python3 -m http.server 8000
   sleep 1; ./broken check 1; ./broken check 2
   ```
3. It listens on `127.0.0.1` *in the container*. `--bind 0.0.0.0`.

   ```bash
   ./broken start 3; docker exec b3 netstat -tln
   docker rm -f b3; docker run -d --name b3 -p 8103:8000 $PY python3 -m http.server 8000 --bind 0.0.0.0
   sleep 1; ./broken check 3
   ```
4. b4 is on the standard network, b4-db on `b4-back`. No restart needed:

   ```bash
   ./broken start 4; docker network connect b4-back b4; ./broken check 4
   ```
5. `OOMKilled`. It needs 100 MB and has 32.

   ```bash
   ./broken start 5; sleep 2; docker inspect -f '{{.State.ExitCode}} {{.State.OOMKilled}} {{.RestartCount}}' b5
   docker update --memory 256m --memory-swap 256m b5; docker restart b5; sleep 2; ./broken check 5
   ```
6. It runs as 1000, the folder belongs to root. Change the owner of the folder, not the user of the container.

   ```bash
   ./broken start 6; sleep 1; docker logs --tail 1 b6; ls -ldn work/b6
   sudo chown 1000 work/b6; sleep 3; ./broken check 6
   ```
7. `--cpus 0.02`. `docker update` while it runs.

   ```bash
   ./broken start 7; docker inspect -f '{{.HostConfig.NanoCpus}}' b7; docker update --cpus 1 b7; sleep 2; ./broken check 7
   ```
8. The network `b8-net` has a subnet in the middle of your LAN, so box1 looks for box2 on its own bridge.

   ```bash
   ./broken start 8; ip route get "$(getent ahostsv4 box2 | awk '{print $1; exit}')"
   docker rm -f b8; docker network rm b8-net
   docker network create --subnet 10.202.8.0/24 b8-net; docker run -d --name b8 --network b8-net $BB sleep 1000000
   ./broken check 8
   ```
9. The log grows for ever: `json-file` has no limit by default. Make it again with one (module 14 sets it for everybody).

   ```bash
   ./broken start 9; sleep 5; sudo ls -lh "$(docker inspect -f '{{.LogPath}}' b9)"
   docker rm -f b9; docker run -d --name b9 --log-opt max-size=5m --log-opt max-file=2 $BB sh -c 'while :; do echo beat; sleep 1; done'
   ./broken check 9
   ```
10. `--dns` points at a server that doesn't exist.

    ```bash
    ./broken start 10; docker exec b10 grep nameserver /etc/resolv.conf
    docker rm -f b10; docker run -d --name b10 $BB sleep 1000000; ./broken check 10
    ```
11. The app is fine; the *check* uses `curl`, which isn't in the image. Use what is there. And write `127.0.0.1`: `localhost` is tried as IPv6 first, and this program listens only on IPv4.

    ```bash
    ./broken start 11; sleep 8; docker inspect -f '{{json .State.Health}}' b11 | jq -r '.Log[-1].Output'
    docker rm -f b11; docker run -d --name b11 -p 8111:8000 --health-cmd 'wget -qO- http://127.0.0.1:8000/ >/dev/null' --health-interval 3s $PY python3 -m http.server 8000
    sleep 5; ./broken check 11
    ```
12. Windows line endings: the kernel looks for a program called `/bin/sh\r`. `.gitattributes` with `*.sh text eol=lf` prevents it.

    ```bash
    ./broken start 12; docker logs b12; docker cp b12:/start.sh - | tar -xO | cat -A | head -1
    sed -i 's/\r$//' work/b12/start.sh; docker build -q -t b12 -f work/b12/Containerfile work/b12
    docker rm -f b12; docker run -d --name b12 b12; sleep 1; ./broken check 12
    ```
13. ```bash
    ./broken check
    ```

    `./broken reset` when you are done.
