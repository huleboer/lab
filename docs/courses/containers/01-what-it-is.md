# 1. What a container is

> **Estimate:** Read: ~15 min | Exercises: ~45 min | Total: ~1 h

## What this means

A container is **an ordinary process on your machine that has been told less**. It sees its own files, its own network and its own list of processes, and it can be given a limit on
memory and CPU. It is not a small virtual machine: there is no kernel in it, and nothing "boots".

| The kernel's tool | What it gives | See it |
|---|---|---|
| **namespaces** | its own view: processes, network, mounts, hostname, users | `lsns`, `ls -l /proc/PID/ns` |
| **cgroups** | limits and counting: CPU, memory, number of processes | `systemd-cgls`, `/sys/fs/cgroup` |
| **capabilities, seccomp, AppArmor/SELinux** | fewer rights, even for root | module 12 |
| **overlay filesystem** | files from an *image*, plus a thin layer to write in | module 3 |

An **image** is a package: files in layers, and a little text that says which program to start. A **container** is one run of it. As many as you like from the same image.

| | Container | Virtual machine |
|---|---|---|
| Kernel | the host's | its own |
| Starts in | under a second | tens of seconds |
| Size | megabytes | gigabytes |
| Wall between them | good, but it is one shared kernel | stronger |
| Fits | one program | a whole operating system, another kernel, people you don't trust |

### Who is who

It is a standard (OCI: image, runtime and registry), so an image made with one tool runs in all of them.

| | |
|---|---|
| **Docker Engine** | a service (`dockerd`) that runs as root, and a command that talks to it. The one most people know |
| **Podman** | the same commands, but *no service*: each container is a child of your own user. Default in Red Hat. Has pods, and fits with systemd |
| **containerd, CRI-O** | what Docker and Kubernetes use underneath |
| **runc, crun** | the small program that actually asks the kernel |
| **Buildah, BuildKit** | build images |
| **Skopeo** | looks at and copies images between registries |
| **Docker Desktop, Podman Desktop** | for Mac and Windows: a Linux VM with a window around it. Docker Desktop needs a paid plan in larger companies ([terms](https://docs.docker.com/subscription/desktop-license/)); Docker Engine on Linux doesn't |

`docker` and `podman` are nearly the same command. In this course you learn both by doing the same thing twice; where they differ, it says so. The [cheat sheet](cheatsheet.md) has them side by side.

**Names in full.** Docker reads `nginx` as `docker.io/library/nginx`. Podman may ask, or refuse, since a short name can come from anywhere. Write `docker.io/library/nginx:1.30-alpine`, and it works the same everywhere.

## Exercises

On box1 (`mklab ssh containers box1`).

1. **First.** Run `docker run --rm docker.io/library/hello-world`, and the same with `podman`. Read what it prints.
2. **It is only a process.** Start `docker run -d --name one docker.io/library/nginx:1.30-alpine`. Find nginx in `ps aux` *on the host*. Who owns it? Do the same with `podman`. What is the difference?
3. **Told less.** In the container: how many processes does it see, what is its hostname, and which kernel does it run (`uname -r`)? Compare with the host.
4. **Two views, one process.** Find the container's PID on the host with `docker inspect`, and compare the links in `/proc/PID/ns` with `/proc/self/ns`.
5. **Where does it stop?** Kill the process from the host with `kill`. What happens to the container?

## How to solve

1. Docker pulls the image the first time; so does podman, into a store *of its own*. The two don't share images.

   ```bash
   docker run --rm docker.io/library/hello-world | head -3
   podman run --rm docker.io/library/hello-world | head -3
   ```
2. With Docker the master process belongs to `root`; with rootless Podman to *you*. That is the biggest difference between the two.

   ```bash
   docker run -d --name one docker.io/library/nginx:1.30-alpine
   podman run -d --name one docker.io/library/nginx:1.30-alpine
   ps -eo user,pid,ppid,args | grep '[n]ginx: master'
   ```
3. A handful, a hexadecimal hostname (the container's ID), and *the same* kernel.

   ```bash
   docker exec one ps aux
   docker exec one hostname
   docker exec one uname -r; uname -r
   ```
4. ```bash
   pid=$(docker inspect -f '{{.State.Pid}}' one)
   sudo ls -l /proc/$pid/ns | awk '{print $9, $11}'
   ls -l /proc/self/ns | awk '{print $9, $11}'
   ```

   Other numbers for `pid`, `net`, `mnt`, `uts`, `ipc` and `cgroup`; the *same* for `user` with Docker (root in there is root out here), another with rootless Podman.
5. The container stops: it lives exactly as long as its first process.

   ```bash
   sudo kill "$(docker inspect -f '{{.State.Pid}}' one)"; sleep 1
   docker ps -a --filter name=one --format '{{.Names}}: {{.Status}}'
   docker rm -f one; podman rm -f one
   ```
