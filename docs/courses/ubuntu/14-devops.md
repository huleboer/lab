# 14. The fourth exam: DevOps Principles

> **Estimate:** Read: ~10 min | Exercises: ~6 h | Total: ~6 h, mostly in the other courses

You need this one too for the SysAdmin qualification (module 1). Canonical's page called it a beta on 2026-12-30, and beta exams give no result until the testing is over. This is a map, not a whole course: most of it is already in this repo.

## What this means

| Canonical's topic | Weight | Where to learn it here |
|---|---|---|
| Bash or Python scripts, in git | 32% together | exercise 1; [AI course 16c](../ai/16c-cicd-github.md) for git and pipelines |
| cloud-init, Ansible | | module 11; the lab `ansible` and [its guide](../../certs/ex294.md) |
| Landscape, Ubuntu Pro, Livepatch, ESM | | below |
| Web and database apps in Docker or LXD | 34% together | [the containers course](../containers/README.md), modules 2–6 and 10; module 10 here |
| VMs with virsh, virt-manager or LXD | | exercise 4 |
| How settings affect CPU, memory and network | the rest | module 13; [containers, module 9](../containers/09-resources.md) |
| tcpdump, dig, ss, iproute2 | | module 5; [containers, module 7](../containers/07-network-trouble.md) |
| Too little of something, right now; watching connections and load | | module 13, exercise 5 |

### Canonical's own tools

- **[Ubuntu Pro](https://ubuntu.com/pro)**: a subscription, free for five machines. `sudo pro attach` (it shows a code for the web), `pro status`, `sudo pro enable SERVICE`.
- **ESM** (*Expanded Security Maintenance*): security updates for `universe`, and for ten years.
- **Livepatch**: the most serious holes in the *kernel* are closed without a reboot. It doesn't replace reboots; it lets you choose the day. `canonical-livepatch status`.
- **[Landscape](https://documentation.ubuntu.com/landscape/)**: one web page for many machines: updates, scripts, inventory. Hosted by Canonical or by you.

## Exercises

1. **A script in git.** `health.sh`: writes load, free memory, free disk and failed units, and ends with 1 if something is over a limit. In a repository with two commits and a branch that is merged.
2. **Ansible** against `srv1` and `srv2`: nginx, a page from a template, all updates. The second run changes nothing.
3. **Ubuntu Pro.** Attach `desk1` with your free subscription. What does `pro security-status` say before and after? Detach it when you are done, or it counts as one of the five.
4. **A VM from the command line**, with LXD and with `virsh`. Which commands mean the same?
5. **Watch.** Make a timer that runs `health.sh` every five minutes, and writes to the journal with *warning* when it fails.
6. **Capture.** Record a DNS lookup with `tcpdump`, and find question and answer.

## How to solve

1. Load against `nproc`: `awk -v n="$(nproc)" '{exit !($1 > n)}' /proc/loadavg`. Memory: `MemAvailable` in `/proc/meminfo`, not *free*. `git switch -c limits`, commit, `git switch main`, `git merge limits`.
2. An inventory with `srv1 ansible_connection=community.general.lxd` or ordinary SSH; the modules `apt`, `template` and `service`, and a handler that restarts. `changed=0` the second time is the proof.
3. After: `esm-apps` and `esm-infra` are *enabled*, and packages from `universe` with a known hole get an update. `sudo pro detach`.
4. | LXD | virsh |
   |---|---|
   | `lxc launch ubuntu:26.04 v1 --vm` | `virt-install …` |
   | `lxc list` | `virsh list --all` |
   | `lxc stop v1` | `virsh shutdown v1` |
   | `lxc snapshot create v1` | `virsh snapshot-create v1` |
   | `lxc console v1` | `virsh console v1` |
   | `lxc delete v1` | `virsh undefine v1 --remove-all-storage` |
5. As the backup in module 10, with `OnCalendar=*:0/5`. In the script: `logger -t health -p user.warning "…"`. `journalctl -t health -p warning`.
6. `sudo tcpdump -ni any port 53 -w dns.pcap`, `dig canonical.com`, Ctrl-C, `tcpdump -nr dns.pcap`. The question has `A?`, and the answer has the same number in front. With the resolver on your own machine you see it twice: to `127.0.0.53`, and out.
