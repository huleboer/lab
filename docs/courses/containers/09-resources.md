# 9. CPU, memory and other limits

> **Estimate:** Read: ~20 min | Exercises: ~2 h | Total: ~2.5 h

## What this means

**With no limits, a container may take the whole machine.** The kernel's cgroups do the limiting. What the two do is very different:

| | Reaches the limit | You see |
|---|---|---|
| **CPU** | is *slowed down* | slow answers, but nothing breaks |
| **Memory** | is **killed** | exit code 137, `OOMKilled: true` |

| Flag | Means |
|---|---|
| `--cpus 1.5` | at most one and a half processors' worth of time |
| `--cpu-shares 512` | weight when there is a *fight* for the CPU (standard 1024); no limit otherwise |
| `--cpuset-cpus 0,1` | only these processors |
| `-m 512m` | at most this much memory |
| `--memory-swap 512m` | memory **plus** swap. The same number as `-m` = no swap. Not given = *twice* `-m` |
| `--memory-reservation 256m` | gets pushed down towards this when the host is short of memory |
| `--pids-limit 200` | number of processes: stops a fork bomb |
| `--device-write-bps /dev/vda:10mb` | disk speed |
| `--ulimit nofile=65536` | open files |

### More, without a new container

```
docker update --memory 1g --memory-swap 1g --cpus 2 web
```

Works at once, on a running container, with no restart. **Give both memory numbers:** if `--memory` becomes higher than the old `--memory-swap`, it is refused. Podman has the same (`podman update`).
And change it *where it is described* too (compose, Quadlet, script); otherwise the old value is back the next time it is made.

### How much does it use?

```
docker stats --no-stream
docker inspect -f 'mem={{.HostConfig.Memory}} cpu={{.HostConfig.NanoCpus}} oom={{.State.OOMKilled}}' web
```

From the inside, in the kernel's own words (`docker exec web cat …`):

| `/sys/fs/cgroup/…` | |
|---|---|
| `memory.max`, `memory.current`, `memory.peak` | limit, now, highest |
| `memory.events` | `oom_kill`: how many times somebody was killed |
| `cpu.max` | `50000 100000` = 50 of every 100 ms = half a processor |
| `cpu.stat` | **`nr_throttled`**: how often it was held back. *The answer to "why is it slow?"* |
| `cpu.pressure`, `memory.pressure`, `io.pressure` | how much time is spent waiting |

### Traps

- **`free` and `nproc` in a container show the host.** Programs that look there take too much. New Java, Go and .NET understand cgroups; for others you say it yourself (`-Xmx`, `GOMEMLIMIT`, number of workers).
- **Disk cache counts as memory**, but is given back. 95 % used is not in itself a problem; `oom_kill` is.
- Killed though the log shows nothing? It *was* killed: there was no time to write. Look in `docker inspect`, `docker events` and `sudo dmesg | grep -i oom`.
- Without limits, the *host* runs out, and the kernel picks a victim. It may be the database.
- **Rootless Podman** can limit only what systemd has handed over to you: check with `podman info -f '{{.Host.CgroupControllers}}'`.

### What to choose?

Run it with real load and no limit, read `memory.peak`, and add a quarter to a half. For CPU: rather too high than too low, since a low limit gives slow answers that nobody can explain. Start with memory limits on *everything*: they protect the neighbours.

## Exercises

Build the image: `docker build -t hog -f Containerfile .` in `~/containers/hog`.

1. Let `hog mem 300` run with `-m 100m`. How far does it get? Read exit code, `OOMKilled`, and the kernel's log. Then without `--memory-swap`, and explain the difference.
2. Run `hog cpu 2`, and read "work done in a second". Then with `--cpus 0.5`. Find `nr_throttled`.
3. **Increase it live.** Raise the CPU from 0.5 to 2 without stopping it, and watch the number change. Do the same with memory: `hog mem 150` in 200 MB, up to 400 MB. Is `StartedAt` the same?
4. Two hogs on *the same* processor (`--cpuset-cpus 0`), one with `--cpu-shares 1024` and one with `256`. Who gets what?
5. Stop a fork bomb: `hog pids 100` with `--pids-limit 20`.
6. What do `nproc` and `free -m` say in a container with `--cpus 1 -m 100m`? And `memory.max`?
7. How much memory does `visits` need? Measure, choose a limit, and justify it.
8. Do 1 and 3 with rootless Podman.
9. Cases 5 and 7 in `~/containers/broken`.

## How to solve

1. ```bash
   cd ~/containers/hog && docker build -q -t hog -f Containerfile .
   docker run --name pig -m 100m --memory-swap 100m hog mem 300 | tail -1
   docker inspect -f '{{.State.ExitCode}} {{.State.OOMKilled}}' pig; docker rm pig
   sudo dmesg | grep -i 'killed process' | tail -1
   docker run --name pig -m 100m hog mem 300 | tail -1; docker rm -f pig
   ```

   80 to 90 MB, then 137. In the second run it gets twice as far: Docker gives as much *swap* as memory. It then becomes slow instead of dying, which can be worse.
2. ```bash
   docker run -d --name pig hog cpu 2; sleep 4; docker logs --tail 2 pig; docker rm -f pig
   docker run -d --name pig --cpus 0.5 hog cpu 2; sleep 4; docker logs --tail 2 pig
   docker exec pig cat /sys/fs/cgroup/cpu.max; docker exec pig grep nr_ /sys/fs/cgroup/cpu.stat
   ```
3. ```bash
   docker inspect -f '{{.State.StartedAt}}' pig
   docker update --cpus 2 pig; sleep 3; docker logs --tail 2 pig
   docker inspect -f '{{.State.StartedAt}}' pig; docker rm -f pig
   docker run -d --name pig -m 200m --memory-swap 200m hog mem 150; sleep 3
   docker update --memory 400m pig || echo "refused: --memory-swap is lower"
   docker update --memory 400m --memory-swap 400m pig
   docker stats --no-stream --format '{{.Name}} {{.MemUsage}}' pig; docker rm -f pig
   ```
4. About four to one. Take one away, and the other gets everything: shares only matter in a fight.

   ```bash
   docker run -d --name pig1 --cpuset-cpus 0 --cpu-shares 1024 hog cpu 1
   docker run -d --name pig2 --cpuset-cpus 0 --cpu-shares 256 hog cpu 1; sleep 5
   docker logs --tail 1 pig1; docker logs --tail 1 pig2; docker rm -f pig1 pig2
   ```
5. ```bash
   docker run --rm --pids-limit 20 hog pids 100 2>&1 | grep Errno
   ```

   "Resource temporarily unavailable", and the machine doesn't notice.
6. ```bash
   docker run --rm --cpus 1 -m 100m docker.io/library/alpine:3.25 sh -c 'nproc; free -m | head -2; cat /sys/fs/cgroup/memory.max /sys/fs/cgroup/cpu.max'
   ```

   All the machine's processors and memory. (With `--cpuset-cpus` `nproc` is right.)
7. ```bash
   docker run -d --name visits -p 8000:8000 visits:1.1; sleep 1
   for i in $(seq 500); do curl -s localhost:8000 >/dev/null; done
   docker exec visits cat /sys/fs/cgroup/memory.peak; docker rm -f visits
   ```

   Some 20 MB. 64 MB leaves room; 4 GB "to be safe" is not a limit.
8. ```bash
   podman build -q -t hog ~/containers/hog
   podman info -f '{{.Host.CgroupControllers}}'
   podman run --name pig -m 100m --memory-swap 100m hog mem 300 | tail -1
   podman inspect -f '{{.State.ExitCode}} {{.State.OOMKilled}}' pig; podman rm pig
   podman run -d --name pig --cpus 0.5 hog cpu 2; sleep 3; podman logs --tail 1 pig
   podman update --cpus 2 pig; sleep 3; podman logs --tail 1 pig; podman rm -f -t 0 pig
   ```
9. 5: `docker update --memory 256m --memory-swap 256m b5`. 7: `docker update --cpus 1 b7`. Neither needed a new container.
