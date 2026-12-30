# 3. Logs, disks and cron (Terminal, 33%)

> **Estimate:** Read: ~25 min | Exercises: ~3 h | Total: ~3.5 h

## What this means

### Logs

Two systems side by side: the **journal** (systemd, binary, read with `journalctl`) and **files in `/var/log`** (text, written by rsyslog and by the programs themselves).

| | |
|---|---|
| `journalctl -u ssh --since '1 hour ago'` | one service, lately |
| `journalctl -b -1 -p err` | the boot before this one, errors and worse |
| `journalctl -f`, `-k`, `-n 50`, `-o json-pretty` | follow; the kernel; the last 50; everything known about each line |
| `/var/log/syslog`, `auth.log`, `kern.log` | the general one; logins and `sudo`; the kernel |
| `/var/log/dpkg.log`, `apt/history.log` | what was installed, when, by whom |
| `last`, `lastb` | logins, failed logins |

**Rotation**: `logrotate` runs daily from a timer. The main file is `/etc/logrotate.conf`, one file for each program in `/etc/logrotate.d/`. `sudo logrotate -d FILE` says what it *would* do, `-f` does it now. The journal looks after itself: `SystemMaxUse=` in `/etc/systemd/journald.conf`, and `journalctl --vacuum-size=200M`.

### Disks

`disk → partition → (LVM) → filesystem → mount point`. Look with `lsblk -f`, `sudo parted -l`, `blkid`, `findmnt`.

- `fdisk /dev/vdb` asks as you go, and writes nothing before `w`. `parted -s` does it **at once**.
- `mkfs.ext4 -L data /dev/vdb1`, `mount`, and a line in `/etc/fstab` with **UUID**, since `vdb` can be called something else tomorrow.
- **`sudo findmnt --verify` and `sudo mount -a` before you reboot.** A mistake in `fstab` stops the boot. `nofail` lets it go on without that disk.
- **`fsck` only on something that isn't mounted**, or you make it worse. `fsck -n` only looks.
- Larger: first the partition (`growpart /dev/vdb 1`), then the filesystem (`resize2fs`; XFS: `xfs_growfs`). XFS can't be made smaller.

### Cron

```
┌ minute  ┌ hour  ┌ day of the month  ┌ month  ┌ day of the week (0 and 7 are Sunday)
0         3       *                   *        *      command
```

| Where | Whose | User in the line? |
|---|---|---|
| `crontab -e` | yours (`sudo crontab -u mari -e`: mari's) | **no** |
| `/etc/crontab`, `/etc/cron.d/*` | the system's | **yes** |
| `/etc/cron.{hourly,daily,weekly,monthly}/` | scripts, run as root. **No dot in the name**, or they are skipped | – |

Two traps: `%` means *new line* in a crontab and must be written `\%`; and cron has almost no `PATH`, so write whole paths. If both day of month and day of week are given, it runs when **either** fits.

## Exercises

1. **Read the journal.** Find: when this machine was last started, all errors since then, and what `sudo` has been used for today.
2. **Write to it.** `logger -t test 'hello from me'`. Find it in the journal *and* in the file.
3. **Rotation.** `/var/log/shop.log` is to be rotated when it passes 1 MB, keep four, packed, and it doesn't matter if it is missing. Test it.
4. **A new disk.** On `vdb`: GPT, one partition of 2 GiB, ext4 with the label `data`, mounted on `/data` with its UUID, so that it comes back after a reboot.
5. **Make it larger**: the partition fills the disk, and the filesystem follows, without losing the file you put there.
6. **Repair.** Unmount it, and check the filesystem. Which superblock would you use if the first one were ruined?
7. **Swap.** 1 GiB as a file, in use, and in `fstab`.
8. **Crontabs.** `~/ubuntu/crontabs.txt` has eight entries. Which are right, which are wrong, and when does F run?
9. **Your own**: every weekday at 07:30, write the free space on `/` to `~/disk.txt`, with the date.
10. **Trouble.** "It was slow around ten yesterday." Which three commands do you start with?

## How to solve

1. `uptime -s` or `journalctl --list-boots`; `journalctl -b -p err`; `journalctl _COMM=sudo --since today`, or `grep sudo /var/log/auth.log`.
2. `journalctl -t test` and `grep test /var/log/syslog`.
3. `/etc/logrotate.d/shop`:

   ```
   /var/log/shop.log {
       su root adm
       size 1M
       rotate 4
       compress
       missingok
       notifempty
   }
   ```

   ```bash
   sudo truncate -s 2M /var/log/shop.log
   sudo logrotate -d /etc/logrotate.d/shop      # what it would do
   sudo logrotate -v /etc/logrotate.d/shop && ls -l /var/log/shop*
   ```
   Without the line `su`, logrotate refuses: `/var/log` may be written to by the group `syslog`. (`/etc/logrotate.conf` has the same line, so it only bites when you run your file alone, as here.)
   A program that keeps the file open goes on writing to the old one. Then you need `copytruncate`, or a `postrotate` that asks it to open the log again.
4. ```bash
   sudo parted -s /dev/vdb mklabel gpt mkpart data ext4 1MiB 2GiB
   sudo mkfs.ext4 -L data /dev/vdb1
   sudo mkdir -p /data
   echo "UUID=$(sudo blkid -s UUID -o value /dev/vdb1) /data ext4 defaults,nofail 0 2" | sudo tee -a /etc/fstab
   sudo systemctl daemon-reload
   sudo findmnt --verify && sudo mount -a && df -h /data
   ```
5. `echo hello | sudo tee /data/file`, then `sudo growpart /dev/vdb 1 && sudo resize2fs /dev/vdb1`. It works while mounted. The same with `parted`: `sudo parted /dev/vdb resizepart 1 100%`.
6. `sudo umount /data && sudo fsck.ext4 -f /dev/vdb1`. The copies: `sudo dumpe2fs /dev/vdb1 | grep -i superblock`, usually 32768, and then `e2fsck -b 32768 /dev/vdb1`. (On 26.04 it ends with *unable to set superblock flags*, but it has repaired the first one: run it once more without `-b`.) `sudo mount -a` afterwards.
7. `sudo fallocate -l 1G /swap2 && sudo chmod 600 /swap2 && sudo mkswap /swap2 && sudo swapon /swap2`, the line `/swap2 none swap sw 0 0`, and `swapon --show`.
8. **A** right. **B** wrong: no user in your own crontab, so it tries to run the program `root`. **C** right: every ten minutes from 08:00 to 16:50, Monday to Friday. **D** wrong: files in `/etc/cron.d` need a user. **E** wrong: minutes go to 59. **F** is allowed, but runs *every Friday and every 13th*. **G** never runs, because of the dot in the name. **H** wrong: `%` must be `\%`.
9. `30 7 * * 1-5 echo "$(date '+\%F \%R') $(df -h --output=avail / | tail -1)" >> $HOME/disk.txt`. Test the line in the shell first (without the backslashes), then with `* * * * *`.
10. `journalctl --since 'yesterday 09:45' --until 'yesterday 10:30' -p warning`; `grep` in the program's own log for the same time; and what else began then: `systemctl list-timers --all` and `/var/log/apt/history.log`.
