# Containers: a practical course

From `docker run` to your own apps in your own registry, on networks you understand, with limits you have chosen, and the ability to find out what is wrong when it doesn't work. **Docker and Podman side by side.**

You need to know your way around a Linux command line. Each module has a short explanation, exercises, and solutions. *Every command in the solutions was run in the lab on 2026-12-26 (11b and 14b on 2026-12-28)* (Docker Engine 29.10, Podman 5.7); what wasn't is said in [Not tested](#not-tested).

**Easier to read as a web site:** the same text with a menu and search is at <https://huleboer.github.io/lab/courses/containers/>.

## Modules

| # | Module | You can afterwards | Read | Exercises | Total |
|---|---|---|---|---|---|
| 1 | [What a container is](01-what-it-is.md) | explain it, and see that it is only a process | 15 min | 45 min | 1 h |
| 2 | [Everyday commands](02-everyday.md) | start, stop, look inside, read exit codes | 15 min | 2 h | 2 h |
| 3 | [Images](03-images.md) | use tags and digests, look into layers, move images | 15 min | 1 h | 1½ h |
| 4 | [Build your own](04-build.md) | package your own app: small, fast, not as root | 20 min | 3½ h | 4 h |
| 5 | [Storage](05-storage.md) | keep data, fix "permission denied", back up | 15 min | 2 h | 2 h |
| 6 | [Networking](06-networking.md) | connect containers, publish safely, know what the firewall does | 25 min | 2½ h | 3 h |
| 7 | [When the network doesn't work](07-network-trouble.md) | find the fault in six steps | 15 min | 1½ h | 2 h |
| 8 | [Registries](08-registry.md) | run one with TLS and login that others trust | 20 min | 2½ h | 3 h |
| 9 | [CPU, memory and other limits](09-resources.md) | set limits, raise them live, prove what is slow | 20 min | 2 h | 2½ h |
| 10 | [Compose](10-compose.md) | describe a whole app in one file | 20 min | 2½ h | 3 h |
| 11 | [Podman properly](11-podman.md) | rootless, pods, Quadlet and systemd | 15 min | 3 h | 3 h |
| 11b | [Podman on Red Hat](11b-red-hat.md) | SELinux, UBI, firewall, and the trial exam solved: the last bit to EX188 | 25 min | 3½ h | 4 h |
| 12 | [Security](12-security.md) | take away rights, scan, sign | 15 min | 2 h | 2½ h |
| 13 | [Troubleshooting](13-troubleshooting.md) | repair twelve broken containers | 15 min | 4 h | 4 h |
| 14 | [Running it for real](14-operations.md) | logs, cleaning, updates, swarm, on to Kubernetes | 20 min | 2½ h | 3 h |
| 14b | [Swarm in depth](14b-swarm-dca.md) | locks, backup, stacks, certificates, first Kubernetes: the last bit to DCA | 45 min | 4 h | 5 h |
| 15 | [All of it, once](15-capstone.md) | put an app in production | 10 min | 4 h | 4 h |
| 16 | [Certifications](16-certifications.md) | choose; EX188 and DCA mapped to the modules | 25 min | – | 25 min |
| | **Total, 18 modules** | | **~6 h** | **~42 h** | **~48 h** |

And the [cheat sheet](cheatsheet.md), to have beside you.

**In a hurry:** 2, 4, 6, 7, 9, 13. **Aiming for EX188:** all but 14 and 14b, with `podman`. **Aiming for DCA:** all but 11b. **Neither:** skip 11b and 14b.

## Read, tick and remember

Two tools are recommended for going through the course, besides `course` in this repo, which keeps track of what you have read, done and passed in the lab:

- **[Obsidian](https://obsidian.md/download)** to read it, tick the exercises and write your own notes.
- **[Anki](https://apps.ankiweb.net/)** to remember it: `course anki containers` makes cards of the exercises and solutions.

```
course next containers
```

How to set it up, with a private backup in git: [Keeping track, and remembering](../../progress.md).

## The lab

Two Ubuntu VMs with everything installed ([docs/labs.md](../../labs.md)):

```
mklab up containers              # about 15 minutes the first time
mklab ssh containers box1        # here you work
mklab ssh containers box2        # somebody else's machine
```

The exercise files are in `~/containers` on box1: `visits` (an app for you to package), `tiny` (a Go program for a very small image), `hog` (uses up memory and CPU), `stack` (for Compose) and `broken` (twelve faults).
The modules build on each other: `visits:1.1` from module 4 is used in 5, 6, 8 and 10–12. Make a mess: `mklab down containers`, `mklab up containers`, and it is new.

## Checking your work

```
mklab ssh containers box1 'bash -s' < docs/courses/containers/verify.sh
```

PASS or FAIL for each thing that leaves a trace. It changes nothing. The broken containers have their own: `./broken check`.

## Not tested

- **RHEL itself**: module 11b was run on AlmaLinux 10 with SELinux, and with Podman 6.1, not the exam's Podman 5.
- **Mirantis' products** (MKE, MSR) in 14b: described from their documentation.
- `macvlan`/`ipvlan`, MTU over VPN, `docker compose watch`, and Docker/Podman Desktop on Mac and Windows: described from the documentation.
- The capstone (15) as a whole: the parts were run, not the sum. The trial exam in 16 was run, except task 7 (the broken containers, translated to Podman).

Things that surprised us while testing are marked in the text: `localhost` that means IPv6 (6, 13), containers that don't come back after `live-restore` is turned off (14), `kill -9` that does nothing to process 1 (2), and Ubuntu's AppArmor that
stops Podman from tidying up its network (the lab repairs it; see [docs/labs.md](../../labs.md)).
