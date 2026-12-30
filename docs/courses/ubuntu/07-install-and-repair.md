# 7. Installing, upgrading and repairing (Desktop, 10%)

> **Estimate:** Read: ~20 min | Exercises: ~3 h | Total: ~3.5 h

## What this means

### From the button to the login

`UEFI (or BIOS) → GRUB → kernel + initramfs → systemd → the login screen`

| It stops at | You see | Look at |
|---|---|---|
| UEFI | "no bootable device" | boot order, is the disk there |
| **GRUB** | `grub>` or `grub rescue>` | GRUB can't find its files |
| **initramfs** | a prompt with `(initramfs)` | the kernel can't find `/`: wrong UUID, missing driver, broken filesystem |
| systemd | *emergency mode* | usually `/etc/fstab` |
| the desktop | a black screen, or a login that comes back | graphics driver; full disk; rights on your home |

**The initramfs** is a small filesystem in memory with the drivers needed to find the real one. Make it again with `update-initramfs -u -k all`.

**GRUB**: settings in `/etc/default/grub`, and **then `sudo update-grub`**, which writes `/boot/grub/grub.cfg`. Never edit that one. To get the menu: hold Shift (BIOS) or press Esc (UEFI) at the start. In the menu, `e` changes the line for this once.

### Repair from a USB stick (chroot)

When it doesn't start at all: boot *Try Ubuntu*, open a terminal:

```bash
sudo mount /dev/mapper/ubuntu--vg-ubuntu--lv /mnt       # your root; lsblk -f to find it
sudo mount /dev/vda2 /mnt/boot                          # if /boot is its own
sudo mount /dev/vda1 /mnt/boot/efi                      # with UEFI
for d in dev proc sys run; do sudo mount --rbind /$d /mnt/$d; done
sudo chroot /mnt
update-initramfs -u -k all && grub-install /dev/vda && update-grub    # BIOS: the disk; UEFI: grub-install alone
```

### To the next LTS

Backup → `sudo apt update && sudo apt full-upgrade` → reboot → `sudo do-release-upgrade`. `/etc/update-manager/release-upgrades` has `Prompt=lts`, `normal` or `never`. One step at a time: 22.04 → 24.04 → 26.04. PPAs are switched off on the way. Over SSH it opens one more port, 1022, as a way in.

### Bootable USB

*Startup Disk Creator*, balenaEtcher, Rufus (Windows), or `dd`. **Check the ISO first**: `sha256sum -c --ignore-missing SHA256SUMS`, and the signature with `gpg --verify SHA256SUMS.gpg SHA256SUMS`.

### Drivers

`ubuntu-drivers devices` lists them, `sudo ubuntu-drivers install` takes the recommended one, or *Software & Updates → Additional Drivers*. Wi-Fi: `lspci -nnk | grep -iA3 net` shows the card and its driver. With Secure Boot you must enrol a key for modules that are built on your machine (MOK), in a blue screen at the next boot: choose *Enroll MOK* and type the password you made.

### LVM

`pvcreate` (disk) → `vgcreate` (pool) → `lvcreate` (volume) → `mkfs`. The point: volumes can grow while in use (`lvextend -r`), over several disks, and you can take **snapshots**. A snapshot holds only what has *changed* since; if it gets full, it is ruined. It is a way back, not a backup.

## Exercises

1. **GRUB.** Make the menu show for five seconds. See it on the screen.
2. **One time only.** Start with `systemd.unit=rescue.target` from the GRUB menu. What is running? What isn't?
3. **The initramfs.** Which kernels are installed, and which has the newest initramfs? Is `virtio_blk` in it? Make it again.
4. **LVM.** On `vdc`: a volume group `vgdata`, a volume `docs` of 2 GiB, ext4, mounted on `/docs`. Put a file there.
5. **Snapshot.** Take one, delete the file, look for it in the snapshot, and then go back to the snapshot.
6. **Grow** `docs` by 1 GiB while it is mounted. Then let `vdd` into the group too.
7. **A USB stick.** Without a real one: make a file of 8 GB, pretend it is a stick, and write an ISO to it. How do you find the right device on a real machine, and why is that the most dangerous part?
8. **Upgrade an LTS.** In LXD, from 24.04 to 26.04.
9. **Break the boot.** Take a snapshot of the whole VM first. Put a line in `fstab` with a UUID that doesn't exist, *without* `nofail`, and reboot. Repair it from the screen.
10. **On paper:** you see `(initramfs)` and *ALERT! UUID=… does not exist*. Three possible causes, please.

## How to solve

1. In `/etc/default/grub`: `GRUB_TIMEOUT_STYLE=menu` and `GRUB_TIMEOUT=5`. `sudo update-grub`, reboot. Ubuntu Server images may have a file in `/etc/default/grub.d/` that wins over yours.
2. `e` on the first entry, at the end of the line that begins with `linux`, then Ctrl-X. *Rescue* has the filesystems and a root shell, no network. If root has no password, Ubuntu gives you the shell anyway or says that the account is locked: see module 11.
3. `ls -l /boot/initrd.img-*`, `lsinitramfs /boot/initrd.img-$(uname -r) | grep virtio_blk` (nothing means that it may be built into the kernel: `grep VIRTIO_BLK= /boot/config-$(uname -r)`), `sudo update-initramfs -u`.
4. ```bash
   sudo pvcreate /dev/vdc && sudo vgcreate vgdata /dev/vdc
   sudo lvcreate -n docs -L 2G vgdata && sudo mkfs.ext4 -q /dev/vgdata/docs
   sudo mkdir -p /docs && echo '/dev/vgdata/docs /docs ext4 defaults,nofail 0 2' | sudo tee -a /etc/fstab
   sudo systemctl daemon-reload && sudo mount /docs && echo important | sudo tee /docs/file
   ```
5. ```bash
   sudo lvcreate -s -n docs-before -L 500M vgdata/docs
   sudo rm /docs/file
   sudo mount -o ro /dev/vgdata/docs-before /mnt && cat /mnt/file && sudo umount /mnt
   sudo umount /docs && sudo lvconvert --merge vgdata/docs-before && sudo mount /docs && cat /docs/file
   ```
   If the volume is in use, the merge waits until the next time it is started. The snapshot is gone afterwards.
6. `sudo lvextend -r -L +1G vgdata/docs` (`-r` grows the filesystem too), then `sudo vgextend vgdata /dev/vdd`, and `sudo vgs`.
7. ```bash
   truncate -s 8G stick.img && sudo losetup -fP --show stick.img        # says /dev/loop…
   sudo dd if=ubuntu.iso of=/dev/loopN bs=4M status=progress conv=fsync
   ```
   For real: `lsblk` before and after you put it in. `dd` doesn't ask, and `of=/dev/sda` instead of `/dev/sdb` is your own disk. Write to the *disk* (`sdb`), not a partition (`sdb1`), and unmount first.
8. ```bash
   lxc launch ubuntu:24.04 old && lxc exec old -- cloud-init status --wait
   lxc exec old -- bash -c 'apt-get update && apt-get -y full-upgrade'
   lxc restart old                      # or: "You have not rebooted after updating a package which requires a reboot"
   lxc exec old -- do-release-upgrade -f DistUpgradeViewNonInteractive
   lxc restart old && lxc exec old -- cat /etc/os-release
   ```
   Without `-f …` it asks as it goes, which is what you will meet in the exam.
9. After a minute and a half (it waits for the disk) comes *emergency mode*. Log in as root if it lets you, or start with `init=/bin/bash` (module 11). `mount -o remount,rw /`, take the line out of `/etc/fstab`, `sync`, and reboot.
10. The disk has been swapped or copied, so the UUID is another; the initramfs lacks the driver for the disk, or was made on another machine; the disk is dead or not connected. `blkid` at the prompt tells the first from the others.
