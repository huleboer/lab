# Ubuntu SysAdmin: a course for Canonical's exams

For **[Canonical Academy](https://canonical.com/academy)**: *Using Linux Terminal*, *Using Ubuntu Desktop* and *Using Ubuntu Server*. Every topic Canonical has published for these three (read on 2026-12-30), explained briefly, with exercises, solutions and trial exams.

**The SysAdmin qualification needs a fourth exam**, *Using DevOps Principles*. [Module 14](14-devops.md) is a map to it; most of it is in the other courses here. Prices and rules are in [module 1](01-the-exams.md).

What was run and what wasn't is said in [Tested](#tested).

**Easier to read as a web site:** the same text with a menu and search is at <https://huleboer.github.io/lab/courses/ubuntu/>.

## Modules

| # | Module | Exam, weight | Read | Exercises | Total |
|---|---|---|---|---|---|
| 1 | [The exams](01-the-exams.md) | all | 15 min | 1 h | 1½ h |
| 2 | [Files, searching and pipes](02-files-and-text.md) | Terminal 34% | 20 min | 2 h | 2½ h |
| 3 | [Logs, disks and cron](03-logs-disks-cron.md) | Terminal 33% | 25 min | 3½ h | 4 h |
| 4 | [Users, rights, sudo and SSH keys](04-users-and-access.md) | Terminal 33% | 25 min | 3½ h | 4 h |
| 5 | [Networking](05-networking.md) | Desktop 25% | 20 min | 2 h | 2½ h |
| 6 | [Ubuntu and open source](06-open-source.md) | Desktop 10% | 20 min | 45 min | 1 h |
| 7 | [Installing, upgrading and repairing](07-install-and-repair.md) | Desktop 10% | 20 min | 3 h | 3½ h |
| 8 | [Packages: deb, snap and updates](08-applications.md) | Desktop 28% | 20 min | 2 h | 2½ h |
| 9 | [PKI, Active Directory, ACLs](09-desktop-security.md) | Desktop 22% | 25 min | 4 h | 4½ h |
| 10 | [Services, backup, files and the web](10-services.md) | Server 23% | 20 min | 4 h | 4½ h |
| 11 | [Deploying servers](11-deploying.md) | Server 27% | 20 min | 4 h | 4½ h |
| 12 | [SSH, users and firewall](12-access.md) | Server 24% | 15 min | 2 h | 2½ h |
| 13 | [Processes and units](13-processes.md) | Server 26% | 15 min | 2 h | 2½ h |
| 14 | [The fourth exam: DevOps](14-devops.md) | DevOps | 10 min | 6 h | 6 h |
| 15 | [Three trial exams](15-trial-exams.md) | all | 5 min | 6 h | 6 h |
| | **Total, 15 modules** | | **~4.5 h** | **~46 h** | **~50 h** |

**A plan:** 1–4 and the first trial exam, book *Terminal*. Then 5–9 and *Desktop*. Then 10–13 and *Server*.

## The lab

**One Ubuntu machine with a desktop on a screen you reach over VNC**, three spare disks and a second network card. The "other machines" are LXD containers inside it ([docs/labs.md](../../labs.md)):

```
mklab up ubuntu                  # about half an hour the first time
virt-viewer ub-desk1             # the screen; or any VNC program, see module 1
mklab ssh ubuntu desk1           # a terminal
mklab ssh ubuntu root@desk1 'bash -s' < docs/courses/ubuntu/verify.sh
```

`course next ubuntu` shows the next exercise, `course exam ubuntu 2027-02-15` counts down to a date, and `course anki ubuntu` makes cards: [Keeping track, and remembering](../../progress.md).


## Tested

On 2026-12-30, in the `ubuntu` lab of this repo (Ubuntu 26.04.1, GNOME 50, LXD 6.10), with 4 GB of memory:

- **The screen**: the login window came up over VNC, on the hypervisor's 127.0.0.1 only. Logging in on it, and everything that is done with the mouse, was not tried.
- **The solutions, typed as commands:** module 2 (3 to 5), 3 (3 to 7), 4 (1 to 5, 7, 8, 10), 5 (3, 7), 7 (1, 3 to 6, 8), 8 (2 to 5, 8 to 10), 9 (1, 2, 5 to 9, with a real Samba domain controller and login as a domain user), 10 (1 to 7), 11 (1, 8), 12 (1, 2, 4 in part, 5) and
  13 (3, 5, 6, 8). In module 15, all six faults of `break.sh` were made, found and repaired. `verify.sh` then passed.
- **Added later the same day** (module 3 and 4, exercise 11): the partitions of 50% and the password rules were run in a clean Ubuntu 26.04 server.
- **Not run:** rescue mode and `init=/bin/bash` at the console, the full autoinstall in a VM (11.4), PXE, Apache with MySQL (10.8), `ip6tables`, Ubuntu Pro and Ansible (14), and Wi-Fi, which the VM doesn't have.
- **The exams themselves:** nobody has taken them for this course. The weights and topics are from Canonical's exam guide, on the date given; the trial exams are made up from those.
