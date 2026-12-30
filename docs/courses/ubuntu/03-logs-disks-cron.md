# 3. Logs, disks and cron (Terminal, 33%)

> **Estimate:** Read: ~25 min | Exercises: ~3.5 h | Total: ~4 h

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

**A partition that is half the disk.** Think in *start* and *end*, not in size: `parted` takes percent of the whole disk for both.

| | Half, and then the rest |
|---|---|
| `parted` | `mkpart first ext4 0% 50%`, then `mkpart second ext4 50% 100%` |
| `fdisk` | knows no percent. `n`, Enter for the number and the first sector, and at *Last sector* `+2560M` on a disk of 5 GiB (half of what `lsblk` says). The next: `n` and only Enter, and it takes the rest |
| LVM (module 7) | `lvcreate -l 50%VG`: half the group. `-l 50%FREE`: half of what is *left* |

Two traps in `parted`: `0%` and `50%` start in the right place on the disk, while a plain `0` is refused; and `ext4` in `mkpart` is only a label. There is no filesystem before `mkfs`.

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
11. **Half and half.** On `vdd`: GPT and two partitions, each 50% of the disk, with ext4 on the first and XFS on the second. First with `parted`. Look at the sizes in bytes. Wipe the disk, and do the same with `fdisk`. Leave it empty: module 7 needs it.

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
11. **Is it empty?** `lsblk -f /dev/vdd` first: the next line deletes everything on it.

    ```bash
    sudo parted -s /dev/vdd mklabel gpt mkpart first ext4 0% 50% mkpart second xfs 50% 100%
    sudo parted /dev/vdd unit % print            # start and end in percent
    lsblk -b /dev/vdd                            # sizes in bytes
    sudo mkfs.ext4 -L first /dev/vdd1 && sudo mkfs.xfs -L second /dev/vdd2
    ```
    Each is 2559 MiB of 5120: the first MiB and the last hold the partition table and its copy. `df` shows less again, since the filesystem needs room for itself.

    Wipe it, the partitions first and then the disk: `sudo wipefs -a /dev/vdd1 /dev/vdd2 && sudo wipefs -a /dev/vdd`.

    `sudo fdisk /dev/vdd`: `g` (new GPT), `n` Enter Enter `+2560M`, `n` Enter Enter Enter, `p` to look, `w` to write. `q` instead of `w` leaves the disk as it was. Here the first is exactly half and the second 2 MiB smaller. Then `wipefs` again.
