# LFCS — Linux Foundation Certified System Administrator

**Lab:** `lfcs` (`mklab up lfcs`) — two Ubuntu servers `srv1`/`srv2`, each with three
spare 5 GiB disks (`vdb`, `vdc`, `vdd`) and a second NIC on an isolated network. On
Ubuntu some tasks differ from RHEL (netplan vs NetworkManager, `ufw`/`nftables` vs
`firewalld`, apt vs dnf, AppArmor vs SELinux); the exam is distribution-independent, so
practise the idea on what you have and note the RHEL equivalent (the `cks`/`idm` RHEL
labs are there if you want to drill the RHEL tooling).

**Official exam objectives:** <https://training.linuxfoundation.org/certification/linux-foundation-certified-sysadmin-lfcs/>
(domains and weights below are from that page, retrieved 2026-12-12). Performance-based,
2 hours, at a Linux command line; valid 2 years.

**How to use this file:** work an exercise on `srv1` (or `srv2`), then run the matching
check from [Verification](#verification), or run them all with the companion script:

```
mklab ssh lfcs root@srv1 'bash -s' < docs/certs/verify/lfcs.sh      # from the repo
```

Domains: Operations Deployment 25% · Networking 25% · Storage 20% · Essential Commands
20% · Users and Groups 10%.

---

## 1. Operations Deployment (25%)

Official competencies: configure kernel parameters (persistent/non-persistent);
diagnose/manage/troubleshoot processes and services; schedule jobs; install and
maintain packages/repositories; recover from hardware/OS/filesystem failures; manage
VMs (libvirt); configure container engines and containers; create and enforce MAC
(SELinux — on Ubuntu the equivalent is AppArmor).

**What this means.** A sysadmin tunes the running kernel through `sysctl` (live) and
`/etc/sysctl.d/*.conf` (persistent); controls units with `systemctl` and reads their
state/logs with `systemctl status` and `journalctl`; schedules work with `cron`,
`systemd` timers or `at`; manages software with the distro's package manager; and can
bring a system back when a service won't start or a boot fails (rescue target, fixing
`/etc/fstab`). Containers on the exam are rootless OCI containers (podman on RHEL;
Ubuntu ships `podman` too).

### Exercises

1. **Persistent kernel parameter.** Set `net.ipv4.ip_forward=1` so it survives a
   reboot, and apply it now without rebooting.
2. **A scheduled job.** Create a `systemd` timer `lfcs-backup.timer` that runs
   `/usr/local/bin/lfcs-backup.sh` daily (the script just needs to exist and be
   executable; have it `touch /var/tmp/lfcs-backup.stamp`). Enable and start the timer.
3. **A one-shot service.** Write a unit `motd-date.service` that on boot writes the
   date into `/etc/motd.d/date` (oneshot, `RemainAfterExit=yes`), enabled.
4. **A rootless container.** As a non-root user, run an `nginx` container named `web`
   that stays up and publishes container port 80 on host port 8080.
5. **Package + repo.** Install `tree` from the distro repo; confirm which package owns
   `/usr/bin/tree`.

### How to solve

```bash
# 1
echo 'net.ipv4.ip_forward = 1' | sudo tee /etc/sysctl.d/90-lfcs.conf
sudo sysctl --system            # or: sudo sysctl -w net.ipv4.ip_forward=1 for just now

# 2
sudo tee /usr/local/bin/lfcs-backup.sh >/dev/null <<'EOF'
#!/bin/bash
touch /var/tmp/lfcs-backup.stamp
EOF
sudo chmod +x /usr/local/bin/lfcs-backup.sh
sudo tee /etc/systemd/system/lfcs-backup.service >/dev/null <<'EOF'
[Unit]
Description=LFCS backup
[Service]
Type=oneshot
ExecStart=/usr/local/bin/lfcs-backup.sh
EOF
sudo tee /etc/systemd/system/lfcs-backup.timer >/dev/null <<'EOF'
[Unit]
Description=Run the LFCS backup daily
[Timer]
OnCalendar=daily
Persistent=true
[Install]
WantedBy=timers.target
EOF
sudo systemctl daemon-reload && sudo systemctl enable --now lfcs-backup.timer

# 3
sudo mkdir -p /etc/motd.d
sudo tee /etc/systemd/system/motd-date.service >/dev/null <<'EOF'
[Unit]
Description=Write the boot date to the MOTD
[Service]
Type=oneshot
RemainAfterExit=yes
ExecStart=/bin/sh -c 'date > /etc/motd.d/date'
[Install]
WantedBy=multi-user.target
EOF
sudo systemctl daemon-reload && sudo systemctl enable --now motd-date.service

# 4  (as the lab user, not root)
sudo apt-get install -y podman
podman run -d --name web -p 8080:80 docker.io/library/nginx:stable

# 5
sudo apt-get install -y tree
dpkg -S "$(command -v tree)"        # RHEL: rpm -qf $(command -v tree)
```

---

## 2. Networking (25%)

Official competencies: configure IPv4/IPv6 and name resolution; set/synchronise time
with time servers; monitor and troubleshoot networking; configure the OpenSSH server
and client; configure packet filtering, port redirection and NAT; static routing;
bridge and bonding devices; reverse proxies and load balancers.

**What this means.** You assign addresses (on Ubuntu with netplan; on RHEL with
`nmcli`), add static routes, keep time with `systemd-timesyncd`/`chrony`, lock down and
tune `sshd`, and build packet filtering / NAT (Ubuntu: `nftables` or `ufw`; RHEL:
`firewalld`). The lab's second NIC (isolated `10.90.1.0/24`, no DHCP) is where you
practise static addressing, routing and making `srv1` a NAT router for `srv2`.

### Exercises

1. **Static address on the second NIC.** Give `srv1` `10.90.1.11/24` and `srv2`
   `10.90.1.12/24` on their second interface (persistent, via netplan). From `srv2`,
   ping `10.90.1.11`.
2. **Name resolution.** Add a host entry so `srv1` resolves `peer` to `10.90.1.12`.
3. **Harden sshd.** Disable password authentication and root login by password
   (`PermitRootLogin prohibit-password`), then reload `sshd` (keep key login working —
   the lab logs in by key).
4. **Static route.** On `srv2`, add a persistent route to `10.99.9.0/24` via
   `10.90.1.11`.
5. **Time sync.** Confirm `systemd-timesyncd` (or chrony) is active and the clock is
   synchronised.

### How to solve

```bash
# 1  on srv1 (use .12 on srv2); find the second NIC name with: ip -br link
sudo tee /etc/netplan/70-priv.yaml >/dev/null <<'EOF'
network:
  version: 2
  ethernets:
    enp2s0:                     # <-- the second NIC
      addresses: [10.90.1.11/24]
EOF
sudo chmod 600 /etc/netplan/70-priv.yaml
sudo netplan apply

# 2
echo '10.90.1.12 peer' | sudo tee -a /etc/hosts

# 3
echo -e 'PasswordAuthentication no\nPermitRootLogin prohibit-password' \
  | sudo tee /etc/ssh/sshd_config.d/90-lfcs.conf
sudo systemctl reload ssh

# 4  on srv2 — add a route stanza to its netplan, then apply
#   routes: [{to: 10.99.9.0/24, via: 10.90.1.11}]
sudo netplan apply
ip route get 10.99.9.1

# 5
timedatectl show -p NTPSynchronized --value     # yes = synced
systemctl is-active systemd-timesyncd || systemctl is-active chrony
```

---

## 3. Storage (20%)

Official competencies: configure and manage LVM; manage the virtual file system;
create/manage/troubleshoot filesystems; use remote filesystems and network block
devices; swap space; filesystem automounters; monitor storage performance.

**What this means.** The three spare disks (`vdb`,`vdc`,`vdd`) are your playground for
partitioning, LVM (PV → VG → LV, growing LVs), filesystems and mounting them
persistently from `/etc/fstab`, swap, and NFS/autofs between `srv1` and `srv2`.

### Exercises

1. **LVM.** On `srv1`, make `vdb` and `vdc` physical volumes, a volume group `data`,
   and a 4 GiB logical volume `files`; put an ext4 filesystem on it and mount it at
   `/srv/files` persistently.
2. **Grow it.** Extend `data/files` by 2 GiB and grow the filesystem online.
3. **Swap.** Add `vdd` as swap, active now and persistent.
4. **NFS.** Export `/srv/files` from `srv1` and mount it on `srv2` at `/mnt/files`.

### How to solve

```bash
# 1  on srv1
sudo pvcreate /dev/vdb /dev/vdc
sudo vgcreate data /dev/vdb /dev/vdc
sudo lvcreate -L 4G -n files data
sudo mkfs.ext4 /dev/data/files
sudo mkdir -p /srv/files
echo '/dev/data/files /srv/files ext4 defaults 0 2' | sudo tee -a /etc/fstab
sudo systemctl daemon-reload && sudo mount -a

# 2
sudo lvextend -L +2G -r /dev/data/files     # -r resizes the fs too

# 3
sudo mkswap /dev/vdd
echo '/dev/vdd none swap sw 0 0' | sudo tee -a /etc/fstab
sudo swapon -a

# 4  on srv1
sudo apt-get install -y nfs-kernel-server
echo '/srv/files 10.90.0.0/24(rw,sync,no_subtree_check)' | sudo tee /etc/exports.d/lfcs.exports
sudo exportfs -ra
#    on srv2
sudo apt-get install -y nfs-common
sudo mkdir -p /mnt/files
echo 'srv1.lfcs.lab.internal:/srv/files /mnt/files nfs defaults,_netdev 0 0' | sudo tee -a /etc/fstab
sudo mount -a
```

---

## 4. Essential Commands (20%)

Official competencies: basic Git operations; create/configure/troubleshoot services;
monitor and troubleshoot system performance and services; application/service
constraints; troubleshoot disk-space issues; work with SSL certificates.

**What this means.** The glue: using `git` for config, reading `systemctl`/`journalctl`
to fix a broken unit, finding what is eating CPU/memory/disk (`top`, `ps`, `du`, `df`,
`ncdu`), and creating/inspecting SSL certs with `openssl`.

### Exercises

1. **Git.** Init a repo in `/root/ops`, commit a file `notes.txt`.
2. **Fix a broken unit.** `systemctl start lfcs-broken` fails (set it up with the check
   script, or point `ExecStart` at a missing binary); read the logs and make it start.
3. **Disk space.** Find the largest directory under `/var` and report its size.
4. **Self-signed certificate.** Create a 2048-bit key and a self-signed cert for CN
   `srv1.lfcs.lab.internal` valid 365 days, in `/etc/ssl/lfcs/`.

### How to solve

```bash
# 1
mkdir -p /root/ops && cd /root/ops && git init -q
echo hello > notes.txt && git add notes.txt
git -c user.email=root@srv1 -c user.name=root commit -qm 'notes'

# 2
systemctl status lfcs-broken --no-pager; journalctl -u lfcs-broken -n20 --no-pager
sudo systemctl edit --full lfcs-broken      # fix ExecStart, then:
sudo systemctl daemon-reload && sudo systemctl start lfcs-broken

# 3
du -x -d1 /var 2>/dev/null | sort -rn | head -1

# 4
sudo mkdir -p /etc/ssl/lfcs
sudo openssl req -x509 -newkey rsa:2048 -nodes -days 365 \
  -subj /CN=srv1.lfcs.lab.internal \
  -keyout /etc/ssl/lfcs/srv1.key -out /etc/ssl/lfcs/srv1.crt
```

---

## 5. Users and Groups (10%)

Official competencies: create/manage local users and groups; personal and system-wide
environment profiles; user resource limits; ACLs; LDAP users and groups.

**What this means.** `useradd`/`usermod`/`groupadd`, password and account expiry
(`chage`), shell/profile files, `ulimit` and `/etc/security/limits.d/`, POSIX ACLs
(`setfacl`/`getfacl`), and joining a machine to LDAP (the `idm` lab is a ready FreeIPA/
LDAP server to point a client at).

### Exercises

1. **User + group.** Create group `ops` and user `alice` (member of `ops`, bash shell,
   home created).
2. **Expiry.** Make `alice`'s password expire in 30 days and force a change at next login.
3. **A resource limit.** Limit the `ops` group to 50 processes (`nproc`).
4. **ACL.** Give `alice` read+write on `/srv/files` via an ACL without changing its
   owner or group.

### How to solve

```bash
# 1
sudo groupadd ops
sudo useradd -m -s /bin/bash -G ops alice

# 2
sudo chage -M 30 alice        # max age 30 days
sudo chage -d 0 alice         # must change at next login

# 3
echo '@ops  hard  nproc  50' | sudo tee /etc/security/limits.d/ops.conf

# 4
sudo setfacl -m u:alice:rw /srv/files
getfacl /srv/files
```

---

## Verification

Run `docs/certs/verify/lfcs.sh` on the VM — each line prints `PASS`/`FAIL` for one
exercise. It only reads state, it changes nothing.

```
mklab ssh lfcs root@srv1 'bash -s' < docs/certs/verify/lfcs.sh
```

A spot check by hand:

```bash
sysctl -n net.ipv4.ip_forward                      # 1.1 -> 1
systemctl is-active lfcs-backup.timer              # 1.2 -> active
curl -s -o /dev/null -w '%{http_code}\n' localhost:8080   # 1.4 -> 200
lvs --noheadings -o lv_name,vg_name | grep 'files data'   # 3.1
swapon --show | grep -q /dev/vdd && echo swap-ok          # 3.3
getfacl -p /srv/files | grep -q '^user:alice:rw' && echo acl-ok   # 5.4
```
