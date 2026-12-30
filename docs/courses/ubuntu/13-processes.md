# 13. Processes and units (Server, 26%)

> **Estimate:** Read: ~15 min | Exercises: ~2 h | Total: ~2.5 h

## What this means

### A process

A program that runs: number (PID), parent (PPID), owner, priority, state. `ps aux` (everything), `ps -ef --forest` (with family), `pgrep -af nginx`, `top` or `htop`, `pstree -p`.

| State | Means | Worry? |
|---|---|---|
| `R` | running, or waiting for a CPU | many at a time: too little CPU |
| `S` | sleeping, waiting for something | no |
| `D` | waiting for a disk or the network, **can't be killed** | yes, if it lasts |
| `T` | stopped (Ctrl-Z) | |
| `Z` | dead, but the parent hasn't noticed | the *parent* is at fault |

### Signals

| | | |
|---|---|---|
| 15 `TERM` | please stop | the default for `kill`. Try this first |
| 9 `KILL` | stop now | can't be caught; no tidying up |
| 1 `HUP` | the line was cut; for many services: read the settings again | |
| 2 `INT` | Ctrl-C | |
| 19 `STOP`, 18 `CONT` | pause, go on | |

`kill PID`, `pkill -u mari firefox`, `killall NAME`.

### Jobs in the shell

`command &`, Ctrl-Z, `jobs`, `bg %1`, `fg %1`. When you log out they may die: `nohup command &`, `disown`, better `tmux`, best `systemd-run --user --unit work command`.

**Priority**: `nice -n 10 command`, `renice -n 5 -p PID`. −20 is greediest, 19 kindest. Only root may go down. For real limits: `CPUQuota=`, `MemoryMax=` in the service.

### Load

The three numbers in `uptime` are how many processes wanted to run (or were in `D`) on average over 1, 5 and 15 minutes. Compare with `nproc`: 4 on four CPUs is full, 8 is a queue. High load and an idle CPU: it is the disk. `vmstat 1`, `iostat -xz 1`, and `/proc/pressure/{cpu,io,memory}`.

### Units

| | |
|---|---|
| `systemctl list-units --type=service --state=running` | what runs |
| `systemctl list-units --failed` | what went wrong |
| `systemctl list-unit-files --state=disabled` | what is installed, but doesn't start by itself |
| `systemctl list-units --all --state=inactive` | loaded, but not running |
| `systemctl list-dependencies X`, `--reverse` | what it needs; who needs it |

**Running and enabled are two different things.** All four combinations exist. `static` is started by others, `masked` can't start.

## Exercises

1. **Look.** Which process uses the most memory? Which are root's? Who is the parent of your shell?
2. **Jobs.** Start `sleep 1000` in the front, pause it, let it go on in the background, bring it back, stop it.
3. **Signals.** A shell script that catches `TERM` and says goodbye. Try 15 and 9.
4. **Survive.** Start something that lasts ten minutes, log out, and find it again. Two ways.
5. **Priority.** Two processes that eat CPU on the *same* core, one with nice 15. How do they share it?
6. **A zombie.** Make one. How do you get rid of it?
7. **Units.** List what runs, what is disabled, what is inactive, and what has failed. How many of each?
8. **Four combinations.** Bring `cron` through: running and enabled; stopped and enabled; running and disabled; masked. Then back.
9. **Who has the port, and the file?** Who listens on 22? Who keeps `/var/log/syslog` open? `df` says full and `du` doesn't: why?
10. **Trouble.** `sudo ~/ubuntu/break.sh 5`.

## How to solve

1. `ps aux --sort=-%mem | head -5`, `ps -U root -u root u`, `ps -o pid,ppid,cmd -p $$ $PPID`.
2. `sleep 1000`, Ctrl-Z, `bg`, `jobs`, `fg`, Ctrl-C.
3. ```bash
   printf '%s\n' '#!/bin/bash' 'trap "echo goodbye; exit 0" TERM' 'while :; do sleep 1; done' > bye.sh
   chmod +x bye.sh; ./bye.sh & kill $!; wait
   ./bye.sh & kill -9 $!; wait
   ```
   The first says goodbye, the second *Killed*. A database that is stopped with 9 has to tidy up at the next start.
4. `tmux new -s work`, start it, Ctrl-B d, log out, `tmux attach -t work`. Or `systemd-run --user --unit work sleep 600`, and `systemctl --user status work`; `loginctl enable-linger` lets it live after you have logged out.
5. ```bash
   taskset -c 0 sha256sum /dev/zero & taskset -c 0 nice -n 15 sha256sum /dev/zero &
   top -b -n1 | head -12; kill %1 %2
   ```
   About 97 to 3. With a core each, `nice` does nothing.
6. ```bash
   python3 -c 'import os,time
   if os.fork(): time.sleep(60)' & sleep 1; ps -eo pid,ppid,stat,cmd | awk '$3 ~ /^Z/'
   ```
   `kill -9` on the zombie does nothing: it is dead already. Stop the *parent*. PID 1 takes over the child and clears it away.
7. `systemctl list-units --type=service --state=running`, `systemctl list-unit-files --type=service --state=disabled`, `systemctl list-units --type=service --all --state=inactive`, `systemctl --failed`. The last line of each gives the count.
8. `systemctl stop cron` (stopped, enabled), `systemctl disable cron; systemctl start cron` (running, disabled), `systemctl disable --now cron; systemctl mask cron`, where `start` says *Unit cron.service is masked*. Back: `unmask`, `enable --now`. `systemctl is-active cron; systemctl is-enabled cron` in between.
9. `sudo ss -tlnp 'sport = :22'`, `sudo lsof /var/log/syslog` or `sudo fuser -v /var/log/syslog`. A deleted file that somebody still has open takes space until it is closed: `sudo lsof +L1`. Restart that service.
10. `uptime` shows a load of twice the number of cores, and `top` a row of `bash` at 50% each with nice −5. Who started them? `ps -eo pid,ppid,ni,unit,cmd --sort=-%cpu | head`: all in `shop-report.service`. `sudo systemctl stop shop-report`. Killing them one by one works too, but the unit tells you where they came from.
