# 11. Deploying servers (Server, 27%)

> **Estimate:** Read: ~20 min | Exercises: ~4 h | Total: ~4.5 h

The heaviest part of the server exam.

## What this means

### Four ways to the same machine

| | What it is | When |
|---|---|---|
| **The installer** (Subiquity) | you answer | one machine |
| **autoinstall** | the same installer, with the answers in a YAML file | many alike, on metal or VMs |
| **PXE** | how the machine *gets* the installer: over the network, without USB | a rack |
| **cloud-init** | a finished image that sets itself up at the *first boot* | cloud, LXD, VMs |

**They work together:** PXE starts the installer, autoinstall answers it, and in its `user-data` section is ordinary cloud-init for the first boot.

### autoinstall

```yaml
#cloud-config
autoinstall:
  version: 1
  identity: {hostname: web1, username: admin1, password: "$6$…"}    # a hash: openssl passwd -6
  ssh: {install-server: true, allow-pw: false, authorized-keys: ["ssh-ed25519 AAAA…"]}
  storage: {layout: {name: lvm}}
  packages: [nginx]
  late-commands:
    - curtin in-target -- systemctl enable nginx
```

The installer looks for it in a volume with the label `cidata`, on the kernel's command line (`autoinstall ds=nocloud;s=http://…/`), or as `/autoinstall.yaml` on the medium. Without the word `autoinstall` on the kernel line it asks once before it wipes the disk. *This lab itself is installed that way*: look at `lib/iso/ubuntu-user-data.yaml` in the repo. The finished answers are always on the machine in `/var/log/installer/autoinstall-user-data`: do it once by hand, and copy that file. [Reference](https://canonical-subiquity.readthedocs-hosted.com/en/latest/reference/autoinstall-reference.html).

### PXE

1. The machine asks for an address with DHCP, and says "I want to boot".
2. DHCP answers with the address, **next-server** and **file name**.
3. The machine fetches a boot loader with **TFTP** (UEFI also over HTTP), then kernel and initrd.
4. The kernel line says where the installer (`url=…iso`) and the answers (`ds=nocloud;s=…`) are.

### cloud-init

`user-data` (what you want), `meta-data` (who it is), `network-config`. It runs **once** for each instance. `cloud-init status --long`, logs in `/var/log/cloud-init.log` and `cloud-init-output.log`, `cloud-init schema -c FILE` checks the file, `sudo cloud-init clean --logs` makes it forget, before you turn a machine into a template.

### Is the machine good enough?

| Ask | With |
|---|---|
| CPU, and what it can do | `lscpu`, `nproc`, `grep -o -w aes /proc/cpuinfo` |
| Memory | `free -h`, `sudo dmidecode -t memory` |
| Disk | `lsblk -d -o NAME,SIZE,ROTA,MODEL`, `df -h`, `sudo smartctl -a` |
| Network | `ip -br a`, `ethtool enp1s0` |
| Virtual? UEFI? | `systemd-detect-virt`, `[ -d /sys/firmware/efi ]` |
| Time, name | `timedatectl`, `hostname -f` |

### Single user mode

| | On the kernel line | Gives |
|---|---|---|
| **rescue** | `systemd.unit=rescue.target` (or `single`) | root shell, the filesystems, no network. Wants root's password |
| **emergency** | `systemd.unit=emergency.target` | root shell, `/` read-only |
| **init=/bin/bash** | in place of systemd | a shell without a password. `mount -o remount,rw /`, and `sync` at the end |

So: whoever has the keyboard has the machine. Against that: a password in GRUB, encrypted disks, a locked room.

## Exercises

1. **cloud-init.** A container `web1` with a user of its own with your key, nginx, a page and the time zone *Europe/Oslo*, from one file.
2. **When it goes wrong.** Put a mistake in the file. How do you find it before, and how after?
3. **autoinstall.** Write the file for a server with LVM, a user, a key, nginx, and all updates. Check it.
4. **Use it**: an LXD virtual machine from the server ISO that installs itself. (Needs nested virtualization.)
5. **PXE on paper.** Draw the four steps. Which service answers in each, on which port? What do you look at when the machine says *PXE-E53: No boot filename received*?
6. **The list.** `~/ubuntu/requirements.txt`: does `desk1` satisfy it? Write a script that answers OK or NO for each line.
7. **Forgotten password.** You have only the screen. Get in, and give `mari` a new password.
8. **A template.** Turn a container into an image, and start two from it. What must be different in them?

## How to solve

1. `web1.yaml`:

   ```yaml
   #cloud-config
   timezone: Europe/Oslo
   users:
     - name: admin1
       groups: sudo
       shell: /bin/bash
       sudo: ALL=(ALL) NOPASSWD:ALL
       ssh_authorized_keys: ["ssh-ed25519 AAAA…"]
   packages: [nginx]
   write_files:
     - path: /var/www/html/index.html
       content: "<h1>web1, made by cloud-init</h1>\n"
       defer: true
   ```

   ```bash
   lxc launch ubuntu:26.04 web1 --config=user.user-data="$(cat web1.yaml)"
   lxc exec web1 -- cloud-init status --wait
   curl http://$(lxc list web1 -c4 -f csv | cut -d' ' -f1)/
   ```
   `defer: true` writes the file at the end, after the package: otherwise nginx's folder isn't there yet.
2. Before: `cloud-init schema -c web1.yaml --annotate`. After: `cloud-init status --long` says `degraded` or `error`, and `/var/log/cloud-init-output.log` has the output from the packages. A first line that isn't exactly `#cloud-config` makes it ignore everything.
3. As above. `updates: all`, and `package_update` isn't needed. Check it with the script in [Subiquity's repository](https://canonical-subiquity.readthedocs-hosted.com/en/latest/howto/autoinstall-validation.html); `cloud-init schema` checks only the wrapping.
4. ```bash
   mkdir seed && cp autoinstall.yaml seed/user-data && touch seed/meta-data
   sudo apt install cloud-image-utils && cloud-localds seed.iso seed/user-data seed/meta-data
   lxc init auto1 --empty --vm -c limits.memory=3GiB -d root,size=15GiB -c security.secureboot=false
   lxc config device add auto1 cd disk source=$PWD/ubuntu-server.iso boot.priority=10
   lxc config device add auto1 seed disk source=$PWD/seed.iso
   lxc start auto1 --console=vga
   ```
   It asks *Continue with autoinstall?* once, since the word isn't on the kernel line. When it is finished: stop it, and take away the device `cd`.
5. DHCP (67/udp) gives address, server and file name; TFTP (69/udp) the boot loader; HTTP (80) kernel, ISO and answers; and then the installer. *E53*: DHCP answered, but without a file name: the options are missing, or another DHCP server answered first.
6. ```bash
   #!/bin/bash
   t() { if eval "$2" &>/dev/null; then echo "OK  $1"; else echo "NO  $1"; fi; }
   . /etc/os-release
   t "Ubuntu 24.04+, 64-bit"  '[[ $ID == ubuntu && $(uname -m) == x86_64 ]] && dpkg --compare-versions $VERSION_ID ge 24.04'
   t "2 CPUs with AES"        '(( $(nproc) >= 2 )) && grep -qw aes /proc/cpuinfo'
   t "4 GB memory"            '(( $(awk "/MemTotal/{print \$2}" /proc/meminfo) > 3800000 ))'
   t "20 GB free on /"        '(( $(df --output=avail -BG / | tail -1 | tr -dc 0-9) >= 20 ))'
   t "time synchronised"      '[[ $(timedatectl show -p NTPSynchronized --value) == yes ]]'
   t "port 80 free"           '! ss -Htln "sport = :80" | grep -q .'
   t "UEFI"                   '[[ -d /sys/firmware/efi ]]'
   t "the name"               'getent hosts shop.example.internal'
   ```
   "4 GB" is never quite 4 GB to the kernel: some is set aside.
7. Reboot, GRUB menu, `e`. At the end of the line with `linux`: `init=/bin/bash`, and take away `quiet splash`. Ctrl-X. Then `mount -o remount,rw / && passwd mari && sync && reboot -f`. With encrypted disks you must know that password too.
8. `lxc stop web1 && lxc publish web1 --alias web-template && lxc launch web-template web2`. Host name, `machine-id`, SSH host keys, and addresses. For a VM template: `cloud-init clean --logs --machine-id` and `rm /etc/ssh/ssh_host_*` before you turn it off.
