# 15. Three trial exams

> **Estimate:** Read: ~5 min | Exercises: ~6 h | Total: ~6 h: Terminal 75 min, Desktop 90 min, Server 90 min, and time to go through them

## What this means

Made for this course from Canonical's published topics. They are **not** questions from the real exam. Use a clean machine for each (`virsh snapshot-revert`), a clock, and only `man` and [help.ubuntu.com](https://help.ubuntu.com/). Everything must still work after a reboot. Count one point for each task that is *entirely* right; the pass mark Canonical has given for Linux Terminal is 70%, so 7 of 10 is just enough, and 8 is good.

## Exercises

1. **Using Linux Terminal**, 75 minutes, ten tasks:

   1. Write the five addresses with the most calls in `~/ubuntu/access.log` to `~/top5.txt`, count first, highest at the top.
   2. Copy all files under `/etc` that end in `.conf` and are larger than 10 kB to `~/conf/`, with rights and times kept.
   3. In `~/ubuntu/app.new.conf`: change `timeout` to 30, only on that line.
   4. The users `lars` and `nina`, group `ops`. `/srv/ops`: only the group, new files belong to the group.
   5. `lars` must change password every 60 days, warned 10 days before. All new passwords: at least 14 characters, with at least one capital and one digit.
   6. `ops` may run `journalctl` as root without a password, and nothing else.
   7. On `vdb`: two partitions, each half of the disk. The first with ext4, mounted on `/mnt/archive` after each boot; the second left without a filesystem.
   8. `/var/log/ops.log` rotated weekly, eight kept, packed.
   9. Every Sunday at 04:05, as root: `/usr/bin/du -sh /home`, with the answer in `/var/log/home-size.log`.
   10. `lars` logs in as `nina` on this machine with a key, without a password.

2. **Using Ubuntu Desktop**, 90 minutes, ten tasks:

   1. The second network card: 10.80.2.50/24, no gateway, from NetworkManager.
   2. Write to `~/arp.txt`: the MAC address of the gateway, and in one sentence how the machine found it.
   3. Which package owns `/usr/bin/nmcli`, which component is it from, and which licence does it have? To `~/pkg.txt`.
   4. `hello` as a snap from the store, held for a month; the deb isn't to be installed.
   5. Unattended upgrades take security *and* ordinary updates, and never reboot.
   6. A volume group `vgx` on `vdc`, a volume of 1 GiB on `/media/work` after each boot, and a snapshot of it.
   7. GRUB shows its menu for 10 seconds.
   8. A CA of your own, trusted by the machine.
   9. `/srv/shared`: `ops` reads and writes, `nina` only reads, also for new files.
   10. In `~/licence.txt`: you give a customer a changed GPL program. What do you owe them? And what if it were MIT?

3. **Using Ubuntu Server**, 90 minutes, ten tasks:

   1. The service `status-page` serves `/srv/status` on 8085, as a system user of its own, and starts again when it dies.
   2. A timer that copies `/srv/status` to another machine or folder every night at 01:30, and catches up if the machine was off.
   3. Restore a file from it.
   4. `/srv/pub` over NFS, read-only, only for one network.
   5. nginx on port 80 in front of 8085 (`proxy_pass`).
   6. A container that sets itself up with cloud-init: the user `ops1`, the package `tree`, the time zone Europe/Oslo.
   7. SSH without passwords and without root's password. (Keep root by key if you will use the checker.)
   8. The firewall: in only SSH, 80, and NFS from one network.
   9. To `~/units.txt`: all services that are installed but disabled. To `~/failed.txt`: those that have failed.
   10. `sudo ~/ubuntu/break.sh 1` and `2`: repair both, and write down the cause in one sentence each.

4. **The six faults** in `~/ubuntu/break.sh`, one a day, in any order: `sudo ./break.sh 4`. Give yourself 10 minutes for each.

## How to solve

1. Module 2 for tasks 1–3, module 4 for 4–6 and 10, module 3 for 7–9.
   - 1: `awk '{print $1}' access.log | sort | uniq -c | sort -rn | head -5 > ~/top5.txt`
   - 2: `mkdir ~/conf && sudo find /etc -type f -name '*.conf' -size +10k -exec cp -p {} ~/conf/ \;`. Two with the same name write over each other: `cp --parents -p` keeps the folders.
   - 3: `sed -i 's/^timeout = .*/timeout = 30/' app.new.conf`
   - 5: `sudo chage -M 60 -W 10 lars`; `sudo apt install libpam-pwquality`, and in `/etc/security/pwquality.conf`: `minlen = 14`, `ucredit = -1`, `dcredit = -1`
   - 6: `%ops ALL=(root) NOPASSWD: /usr/bin/journalctl`. And a warning: `journalctl` opens `less`, and `!bash` in it is a root shell. `NOEXEC:` before the command, or `/usr/bin/journalctl --no-pager *`, makes it narrower.
   - 7: `sudo parted -s /dev/vdb mklabel gpt mkpart archive ext4 0% 50% mkpart rest 50% 100%`, `mkfs.ext4` on `vdb1`, the UUID in `/etc/fstab`, `sudo findmnt --verify && sudo mount -a`
   - 9: `/etc/cron.d/home-size`: `5 4 * * 0 root /usr/bin/du -sh /home >> /var/log/home-size.log 2>&1`
2. Module 5 for 1 and 2, 8 for 3–5, 7 for 6 and 7, 9 for 8 and 9, 6 for 10.
   - 2: `ip neigh show $(ip route | awk '/default/{print $3}')`. It asked everybody with ARP, and the gateway answered.
   - 4: `sudo snap install hello && sudo snap refresh --hold=720h hello`
   - 5: the `-updates` line, and `Automatic-Reboot "false"`. Check with `sudo unattended-upgrade --dry-run --debug | grep -i allowed`.
   - 10: the source with your changes, under the GPL, to those who get the program (or a written offer). MIT: only the licence text and the name.
3. Module 10 for 1–5, 11 for 6, 12 for 7 and 8, 13 for 9.
   - 2: `Persistent=true` is what catches up.
   - 5: `location / { proxy_pass http://127.0.0.1:8085; }`, then `nginx -t`.
   - 9: `systemctl list-unit-files --type=service --state=disabled --no-legend | awk '{print $1}' > ~/units.txt`
   - 10, fault 1: `journalctl -u shop-demo` says *Permission denied* or *CHDIR*: the user `shop` can't enter `/srv/shop-demo`, which is root's with 750. `sudo chgrp shop /srv/shop-demo`.
   - 10, fault 2: `sudo chage -l mari` says that the *account* expired in 2020. `sudo chage -E -1 mari`.
4. The report, the cause and the repair:
   - 3: apt has no candidates → a pin with priority −1 → delete `/etc/apt/preferences.d/99-shop` (module 8).
   - 4: a DNS server that doesn't exist, for all names → delete the file in `/etc/systemd/resolved.conf.d` (module 5).
   - 5: a transient unit eats all CPU → `sudo systemctl stop shop-report` (module 13).
   - 6: the ACL mask is `r-x` → `getfacl /srv/team` shows `#effective`; `sudo setfacl -m m::rwx /srv/team` (module 9).
