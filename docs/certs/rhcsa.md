# RHCSA — Red Hat Certified System Administrator (EX200)

**Lab:** `rhel` (`mklab up rhel`) — two RHEL 10 servers `srv1`/`srv2`, each with three
spare 5 GiB disks (`vdb`, `vdc`, `vdd`) and a second NIC on an isolated network. Packages
come from the install DVD (BaseOS + AppStream); set `RHSM_*` in `~/etc/mkvm.local.conf`
for the full Red Hat repos.

**Official exam objectives:** <https://www.redhat.com/en/services/training/ex200-red-hat-certified-system-administrator-rhcsa-exam?section=objectives>
(retrieved 2026-12-12; EX200 is based on RHEL 10). Performance-based, hands-on, no
documentation except what ships with the product. **Every configuration must survive a
reboot** — test with `reboot` and re-check.

**How to use this file:** do an exercise on `srv1`, then run the companion checker:

```
mklab ssh rhel root@srv1 'bash -s' < docs/certs/verify/rhcsa.sh
```

---

## Understand and use essential tools

*Objectives: shell and redirection; grep and regular expressions; SSH; switching users;
tar/gzip/bzip2; create/edit files; copy/move/link; ugo/rwx permissions; man/info/doc.*

**Explanation.** The bread and butter: pipes and redirection (`>`, `>>`, `2>`, `|`),
text searching with `grep -E`, archiving with `tar czf`/`tar cjf`, hard vs symbolic
links (`ln` vs `ln -s`), and the `ugo/rwx` permission model. Read documentation with
`man`, `man -k` (apropos) and `/usr/share/doc`.

**Exercises.** 1) Save the lines of `/etc/passwd` whose shell is `/bin/bash` to
`/root/bashusers.txt`. 2) Make a gzip tarball `/root/etc.tgz` of `/etc`. 3) In
`/root/links`, create a file `orig`, a hard link `hard` and a symlink `soft` to it.

```bash
grep -E ':/bin/bash$' /etc/passwd > /root/bashusers.txt
tar czf /root/etc.tgz /etc
mkdir -p /root/links && cd /root/links && echo data > orig && ln orig hard && ln -s orig soft
```

## Create simple shell scripts

*Objectives: conditionals (`if`, `test`, `[ ]`); loops (`for`); positional parameters
`$1`,`$2`; capture command output.*

**Exercise.** Write `/usr/local/bin/count.sh` that prints "N is even/odd" for its first
argument.

```bash
cat > /usr/local/bin/count.sh <<'EOF'
#!/bin/bash
if (( $1 % 2 == 0 )); then echo "$1 is even"; else echo "$1 is odd"; fi
EOF
chmod +x /usr/local/bin/count.sh
```

## Operate running systems

*Objectives: boot/reboot/shutdown; boot into different targets; interrupt boot to gain
access; find and kill CPU/memory-heavy processes; process scheduling (nice); tuning
profiles; logs and journals; preserve journals; manage network services; scp/rsync.*

**Explanation.** Switch targets with `systemctl set-default`/`isolate`
(`multi-user.target`, `graphical.target`); at the GRUB menu add `rd.break` or
`systemd.unit=rescue.target` to recover. Reset a forgotten root password via `rd.break`
(remount `/sysroot` rw, `chroot`, `passwd`, `touch /.autorelabel`). Tune with
`tuned-adm profile`. Keep journals across reboots with `Storage=persistent`.

**Exercises.** 1) Set the default boot target to `multi-user`. 2) Make the systemd
journal persistent. 3) Set the active tuned profile to `throughput-performance`. 4) Run
`sleep 600` at nice 10 in the background.

```bash
systemctl set-default multi-user.target
mkdir -p /var/log/journal && systemd-tmpfiles --create --prefix /var/log/journal && \
  sed -i 's/^#\?Storage=.*/Storage=persistent/' /etc/systemd/journald.conf && \
  systemctl restart systemd-journald
tuned-adm profile throughput-performance
nice -n 10 sleep 600 &
```

**Reset the root password** (practise from the GRUB menu): at the kernel line append
`rd.break`, then `mount -o remount,rw /sysroot; chroot /sysroot; passwd; touch
/.autorelabel; exit; exit`.

## Configure local storage

*Objectives: GPT partitions; physical volumes; volume groups; logical volumes; mount by
UUID/label at boot; add partitions/LVs/swap non-destructively.*

**Exercises.** 1) On `vdb` make a 2 GiB partition, a PV, a VG `vg01`, a 1 GiB LV `lv01`.
2) Add 2 GiB of swap on an LV `swaplv` in `vg01`, persistent. 3) Mount `lv01` (xfs) at
`/mnt/data` persistently.

```bash
parted -s /dev/vdb mklabel gpt mkpart primary 1MiB 2GiB
pvcreate /dev/vdb1 && vgcreate vg01 /dev/vdb1
lvcreate -L 1G -n lv01 vg01
mkfs.xfs /dev/vg01/lv01 && mkdir -p /mnt/data
echo "/dev/vg01/lv01 /mnt/data xfs defaults 0 0" >> /etc/fstab
lvcreate -L 2G -n swaplv vg01 && mkswap /dev/vg01/swaplv
echo "/dev/vg01/swaplv none swap sw 0 0" >> /etc/fstab
systemctl daemon-reload && mount -a && swapon -a
```

## Create and configure file systems

*Objectives: VFAT/ext4/XFS; mount NFS; autofs; extend LVs; fix permission problems.*

**Exercises.** 1) Extend `vg01/lv01` by 1 GiB, growing the xfs online (`xfs_growfs`).
2) On `srv1` export `/srv/share` over NFS; mount it on `srv2` at `/mnt/share`
persistently. 3) Configure autofs on `srv2` to mount it under `/net/share` on demand.

```bash
# extend (srv1)
lvextend -L +1G /dev/vg01/lv01 && xfs_growfs /mnt/data
# NFS server (srv1)
dnf -y install nfs-utils && mkdir -p /srv/share && chmod 777 /srv/share
echo '/srv/share 10.78.0.0/24(rw,sync)' > /etc/exports.d/share.exports
exportfs -ra && systemctl enable --now nfs-server
firewall-cmd --permanent --add-service=nfs --add-service=mountd --add-service=rpc-bind && firewall-cmd --reload
# NFS client (srv2)
dnf -y install nfs-utils && mkdir -p /mnt/share
echo 'srv1.rhel.lab.internal:/srv/share /mnt/share nfs _netdev 0 0' >> /etc/fstab && mount -a
```

## Deploy, configure, and maintain systems

*Objectives: at/cron/systemd timers; services on boot; default target; time clients;
install from CDN/repo/local; modify the bootloader.*

**Exercises.** 1) Schedule `logger RHCSA` every day at 14:00 for user `root` via cron.
2) Enable and start `chronyd`, and confirm time sync. 3) Add a kernel boot parameter
(e.g. `quiet`) persistently with `grubby`.

```bash
echo '0 14 * * * logger RHCSA' | crontab -
systemctl enable --now chronyd && chronyc tracking
grubby --update-kernel=ALL --args="quiet" && grubby --info=ALL | grep -m1 args
```

## Manage basic networking

*Objectives: IPv4/IPv6 addresses; hostname resolution; services on boot; restrict access
with firewalld.*

**Exercises.** 1) Give the second NIC a static `10.78.1.11/24` with `nmcli`, persistent.
2) Set the hostname to `srv1.rhel.lab.internal`. 3) Add `10.78.1.12 peer` to `/etc/hosts`.

```bash
nic=$(nmcli -t -f DEVICE device | sed -n 2p)         # the second NIC
nmcli con add type ethernet ifname "$nic" con-name priv ipv4.method manual \
  ipv4.addresses 10.78.1.11/24 && nmcli con up priv
hostnamectl set-hostname srv1.rhel.lab.internal
echo '10.78.1.12 peer' >> /etc/hosts
```

## Manage users and groups

*Objectives: create/delete/modify users; passwords and ageing; groups and membership;
privileged access (sudo).*

**Exercises.** 1) Create group `devs`; user `bob` in it with a password. 2) Force `bob`
to change password at next login and set max age 60 days. 3) Give `devs` passwordless
sudo.

```bash
groupadd devs && useradd -G devs bob && echo 'bob:Redhat123' | chpasswd
chage -d 0 -M 60 bob
echo '%devs ALL=(ALL) NOPASSWD: ALL' > /etc/sudoers.d/devs && chmod 440 /etc/sudoers.d/devs
```

## Manage security

*Objectives: firewalld; default permissions (umask); SSH key auth; SELinux
enforcing/permissive; list/identify contexts; restore contexts; port labels; booleans.*

**Explanation.** SELinux is a frequent exam point: know `getenforce`/`setenforce`,
persistent mode in `/etc/selinux/config`, `ls -Z`/`ps -Z`, `restorecon`, `semanage
fcontext` for new paths, `semanage port` for non-standard ports, and `setsebool -P`.

**Exercises.** 1) Open HTTP in firewalld permanently. 2) Set SELinux to enforcing
persistently. 3) Allow httpd to listen on port 8888 (SELinux port label). 4) Turn on the
`httpd_can_network_connect` boolean persistently. 5) Set the right context on a new web
root `/web` and restore it.

```bash
firewall-cmd --permanent --add-service=http && firewall-cmd --reload
setenforce 1 && sed -i 's/^SELINUX=.*/SELINUX=enforcing/' /etc/selinux/config
dnf -y install policycoreutils-python-utils
semanage port -a -t http_port_t -p tcp 8888
setsebool -P httpd_can_network_connect on
mkdir -p /web && semanage fcontext -a -t httpd_sys_content_t '/web(/.*)?' && restorecon -Rv /web
```

---

## Verification

`docs/certs/verify/rhcsa.sh` prints PASS/FAIL per exercise (read-only):

```
mklab ssh rhel root@srv1 'bash -s' < docs/certs/verify/rhcsa.sh
```
