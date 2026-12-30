# Ubuntu System Administrator — Canonical Academy (Ubuntu Server)

> **There is a whole course now:** [Ubuntu SysAdmin](../courses/ubuntu/README.md), for *Using Linux Terminal*,
> *Using Ubuntu Desktop* and *Using Ubuntu Server*, with a lab that has a desktop, solutions and trial exams. This page
> is the short, older guide to the server part on the `lfcs` lab.

**Lab:** `lfcs` (`mklab up lfcs`) — the lab is plain **Ubuntu Server** (`srv1`/`srv2`,
spare disks, a second NIC), which is exactly the environment the Canonical Academy
exams drop you into, so it doubles as the Ubuntu SysAdmin lab. (For the desktop
exam, use the `ubuntu` lab.)

**Official certification:** Canonical Academy — <https://canonical.com/academy>. The
**Qualified System Administrator** track is four browser-based exams on a live Ubuntu
system (a mix of multiple-choice, scenario and hands-on tasks): **Linux Terminal**,
**Ubuntu Desktop**, **Ubuntu Server**, and **DevOps Principles** (retrieved 2026-12-12;
exams are aligned to Ubuntu 24.04 LTS, 26.04 editions expected later — check the Academy
content page for the current per-exam topic list). Man pages and the official Ubuntu
docs are available during the exam.

This file focuses on the **Ubuntu Server** and **Linux Terminal** exams — the parts that
differ from the generic [LFCS](lfcs.md) material because they are Ubuntu-specific (apt,
snap, netplan, ufw, cloud-init). For the shared Linux fundamentals, work [lfcs.md](lfcs.md)
too; it uses the same lab.

**How to use this file:** do an exercise on `srv1`, then run:

```
mklab ssh lfcs root@srv1 'bash -s' < docs/certs/verify/ubuntu-sysadmin.sh
```

---

## Packages: apt and snap

**Explanation.** Ubuntu uses `apt` over dpkg for debs, and `snap` for self-contained
packages. Know `apt update`/`install`/`remove`/`purge`, holding a package
(`apt-mark hold`), listing what owns a file (`dpkg -S`), adding a PPA
(`add-apt-repository`), and `snap install`/`list`/`refresh`.

**Exercises.** 1) Install `tree` and `htop`. 2) Hold `htop` at its current version.
3) Install the `hello` snap and confirm it runs.

```bash
sudo apt update && sudo apt install -y tree htop
sudo apt-mark hold htop
sudo snap install hello && hello
```

## Networking: netplan

**Explanation.** Ubuntu configures the network with **netplan** YAML in
`/etc/netplan/*.yaml`, rendered to systemd-networkd on servers. Set static addresses,
routes and DNS there, then `netplan apply`. YAML files must be `chmod 600`.

**Exercise.** Give the second NIC the static address `10.90.1.11/24` and verify it comes
up (`srv2` gets `.12`).

```bash
ip -br link                      # find the second NIC name, e.g. enp2s0
sudo tee /etc/netplan/70-priv.yaml >/dev/null <<'EOF'
network:
  version: 2
  ethernets:
    enp2s0:
      addresses: [10.90.1.11/24]
EOF
sudo chmod 600 /etc/netplan/70-priv.yaml
sudo netplan apply
```

## Firewall: ufw

**Explanation.** Ubuntu's friendly firewall front-end is **ufw** (over nftables). Know
`ufw enable`, `ufw allow`/`deny` by port or service name, `ufw status verbose`, and
default policies.

**Exercise.** Enable ufw, allow OpenSSH and 80/tcp, deny 23/tcp.

```bash
sudo ufw allow OpenSSH
sudo ufw allow 80/tcp
sudo ufw deny 23/tcp
sudo ufw --force enable
sudo ufw status verbose
```

## Services, journald, scheduling

**Explanation.** Same systemd as elsewhere: `systemctl`, `journalctl`, timers. Ubuntu
servers also use **cloud-init** on first boot (`/etc/cloud/`), worth knowing for the
exam's provisioning questions.

**Exercise.** Create and enable a oneshot service `hello-ubuntu.service` that writes the
date to `/var/tmp/hello.stamp` on boot.

```bash
sudo tee /etc/systemd/system/hello-ubuntu.service >/dev/null <<'EOF'
[Unit]
Description=Ubuntu hello
[Service]
Type=oneshot
RemainAfterExit=yes
ExecStart=/bin/sh -c 'date > /var/tmp/hello.stamp'
[Install]
WantedBy=multi-user.target
EOF
sudo systemctl daemon-reload && sudo systemctl enable --now hello-ubuntu.service
```

## Storage, users, SSH

These match the [LFCS](lfcs.md) material on the same lab — LVM on the spare disks, swap,
`/etc/fstab`, users and groups, SSH keys and `sshd` hardening. Work those exercises here
too; the Ubuntu specifics are `apt` for the tools (`lvm2`, `nfs-kernel-server`) and
netplan/ufw above.

**Exercise.** Create user `ubuntu-admin` in the `sudo` group (Ubuntu's admin group) with
a home directory and bash shell.

```bash
sudo useradd -m -s /bin/bash -G sudo ubuntu-admin
```

---

## Verification

`docs/certs/verify/ubuntu-sysadmin.sh` prints PASS/FAIL per exercise (read-only):

```
mklab ssh lfcs root@srv1 'bash -s' < docs/certs/verify/ubuntu-sysadmin.sh
```
