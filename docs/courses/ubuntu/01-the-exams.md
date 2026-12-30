# 1. The exams: what you are signing up for

> **Estimate:** Read: ~15 min | Exercises: ~1 h | Total: ~1.5 h

Read on Canonical's own pages on 2026-12-30: [the Academy](https://canonical.com/academy), [the exam guide](https://canonical.com/academy/exam-guide), [what each exam covers](https://canonical.com/academy/exam-content) and [self-study](https://canonical.com/academy/self-study). Prices: see below.

## What this means

**The SysAdmin qualification takes four exams, not three.** You can sit them one at a time, in any order, and each gives a badge that counts for two years.

| Exam | Time | Modules here | On 2026-12-30 |
|---|---|---|---|
| **Using Linux Terminal** | 75 min | 2, 3, 4 | for sale |
| **Using Ubuntu Desktop** | 90 min | 5, 6, 7, 8, 9 | for sale |
| **Using Ubuntu Server** | 90 min | 10, 11, 12, 13 | for sale |
| **Using DevOps Principles** | 90–120 min, estimated | 14, briefly | [beta](https://academy.canonical.com/sign-up/tester) on Canonical's page; [Linuxiac](https://linuxiac.com/canonical-academy-full-sysadmin-certification-track-is-now-available/) wrote on 2026-11-18 that it is for sale. Look in the shop |

### What the questions weigh

| Terminal | | Desktop | | Server | |
|---|---|---|---|---|---|
| Files and filesystems | 34% | Managing applications | 28% | Deploying | 27% |
| System resources | 33% | Networking | 25% | Processes | 26% |
| Securing access to files | 33% | Securing the desktop | 22% | Securing access | 24% |
| | | Installing | 10% | Servers and services | 23% |
| | | The open source community | 10% | | |

(As given by Canonical; the desktop's add up to 95.) So **don't spend a week on GRUB for the desktop exam**: packages and networking are more than half.

### Price

The [shop](https://academy.canonical.com/shop) needs a login, so these come from Linuxiac (2026-11-18): **$100** for Linux Terminal, **$125** for each of the others, or **$427.50** for all four together. Check before you pay.

### How it goes

- In your own browser, on a **real Ubuntu machine** in the cloud: multiple choice, scenarios, and tasks you do with your hands.
- **The manual pages and Ubuntu's official documentation are allowed.** So it isn't about remembering options, but about finding them fast.
- Watched through the webcam. One screen, a browser built on Chromium, and at least three hours' notice when you book.
- **Ctrl-W closes the tab**, not the word you were deleting. Get used to Ctrl-Backspace or Alt-Backspace now.
- One retake for each calendar year.
- The exams run on **24.04** until the 2026 edition for 26.04 is ready. Little of what is asked differs, and the text here says where it does.

### The lab

One Ubuntu machine with a desktop, and small machines inside it (LXD) when you need several:

```
mklab up ubuntu                  # about half an hour: it installs a whole desktop
virt-viewer ub-desk1             # the screen
mklab ssh ubuntu desk1           # a terminal
```

From another machine, with any VNC program (Remmina, TigerVNC): first `virsh vncdisplay ub-desk1` on the host, which says for instance `127.0.0.1:2`, that is port 5902. Then `ssh -L 5901:127.0.0.1:5902 HOST`, and VNC to `localhost:5901`. The screen isn't open to the network, because this kind of VNC has no password.

To practise on 24.04, as on the exam: put its server ISO in `~/var/lib/iso/` and set `UBUNTU_ISO=ubuntu-24.04` in `~/etc/mkvm.local.conf`.

## Exercises

1. **Start the lab**, and log in on the screen. Open a terminal (Ctrl-Alt-T) and find the version of Ubuntu, the kernel and GNOME.
2. **Find help fast.** Without the web: which option makes `ls` sort by size? Which manual page describes the *file* `/etc/fstab`? Which command manages password expiry?
3. **Your starting point.** Take the first trial exam in [module 15](15-trial-exams.md) now, before you read on. Write down which areas you couldn't do.
4. **A date** for the first exam, and `course exam ubuntu DATE`.
5. **Go back.** Learn how to get a clean machine when you have broken this one.

## How to solve

1. `cat /etc/os-release`, `uname -r`, `gnome-shell --version`. Or *Settings → System → About*.
2. `man ls`, then `/size` and `n` for the next: `-S`. `man 5 fstab`: section 5 is files, 8 is commands for root. `man -k password` (the same as `apropos`) shows `chage`. If it finds nothing, run `sudo mandb`.
3. The areas you failed decide the order. If all goes well, book the exam now.
4. Take Terminal first. The other two build on it.
5. On the host: `virsh snapshot-create-as ub-desk1 clean`, and `virsh snapshot-revert ub-desk1 clean`. Or `mklab down ubuntu` and `mklab up ubuntu`.
