# 12. Access: SSH, users and firewall (Server, 24%)

> **Estimate:** Read: ~15 min | Exercises: ~2 h | Total: ~2.5 h

## What this means

### SSH on the server

- Your own settings go in `/etc/ssh/sshd_config.d/*.conf`. **The first value it meets wins**, and the files are read in order of name before the main file. Cloud images may have `50-cloud-init.conf` with `PasswordAuthentication yes`: name yours `10-…`.
- **`sudo sshd -t` before you restart, and keep the window you have open** until you have logged in with a new one.
- `sudo sshd -T | grep -i password` says what really holds.
- **Ubuntu since 22.10 starts SSH from a socket** (`ssh.socket`). A new `Port` counts after `sudo systemctl daemon-reload && sudo systemctl restart ssh.socket`.

```
PermitRootLogin no
PasswordAuthentication no
KbdInteractiveAuthentication no
AllowGroups ssh-users
```

### Ordinary users and system users

| | Ordinary | System |
|---|---|---|
| UID | from 1000 | 1–999 |
| For | people | services |
| Home, shell | yes | usually no, `/usr/sbin/nologin` |
| Password | yes, or a key | none |
| Made with | `adduser NAME` | `adduser --system --group NAME`, or `DynamicUser=yes` in systemd |

One for each service, so that a hole in the web server doesn't open the database. A service as root is a mistake until the opposite is proven.

### Firewall

`ufw` is a simple front for the kernel's netfilter. `iptables` on Ubuntu speaks to the same (`nft`) underneath. **Choose one.**

```bash
sudo ufw allow OpenSSH            # BEFORE enable, or you are out
sudo ufw default deny incoming
sudo ufw allow from 10.80.1.0/24 to any port 5432 proto tcp
sudo ufw limit ssh                # stops more than six tries in 30 seconds
sudo ufw enable; sudo ufw status numbered; sudo ufw delete 3
```

| iptables | |
|---|---|
| Chains | `INPUT` (to me), `OUTPUT` (from me), `FORWARD` (through me) |
| Order | from the top, the first that fits decides; at the bottom the *policy* |
| Gone after a reboot | unless `iptables-persistent` saves it |

Docker writes its own rules *in front of* ufw: a published port is open whatever ufw says.

## Exercises

1. **SSH properly**: no root, no passwords, only the group `ssh-users`. Without locking yourself out.
2. **What holds?** Prove it with `sshd -T`, and by trying.
3. **One more port**, 2222, for a while.
4. **Users.** List all ordinary users, and all system users that have a real shell. Make a system user `shop`.
5. **ufw**: closed in, SSH limited, HTTP and HTTPS open, 8090 only from `10.80.1.0/24`. Log what is stopped. Then delete the rule for 8090.
6. **The same with iptables**, in a container, and make it last.
7. **Look from outside.** From another machine: which ports answer? What is the difference between *refused* and *timed out*?
8. **On paper:** ufw is on, and nobody gets in over SSH any more. You have the screen. What do you type?

## How to solve

1. ```bash
   sudo groupadd ssh-users && sudo usermod -aG ssh-users "$USER"
   printf '%s\n' 'PermitRootLogin no' 'PasswordAuthentication no' 'KbdInteractiveAuthentication no' 'AllowGroups ssh-users' | sudo tee /etc/ssh/sshd_config.d/10-local.conf
   sudo sshd -t && sudo systemctl restart ssh
   ```
   You need a key in place first. In this lab: `mklab ssh ubuntu root@desk1` and `verify.sh` log in as root with a key, and stop working now. Use `PermitRootLogin prohibit-password` and add `root` to the group if you want to keep them.
2. `sudo sshd -T | grep -iE 'permitroot|passwordauth|allowgroups'`, and `ssh -o PubkeyAuthentication=no localhost` says *Permission denied (publickey)*.
3. `Port 22` and `Port 2222` in the file, `daemon-reload`, restart `ssh.socket`, `ss -tln`. And open the firewall.
4. `awk -F: '$3>=1000 && $3<65534' /etc/passwd`, `awk -F: '$3<1000 && $7 !~ /(nologin|false|sync)$/' /etc/passwd` (root should be alone), `sudo adduser --system --group shop`.
5. ```bash
   sudo ufw limit OpenSSH && sudo ufw allow http && sudo ufw allow https
   sudo ufw allow from 10.80.1.0/24 to any port 8090 proto tcp
   sudo ufw logging on && sudo ufw enable && sudo ufw status numbered
   sudo ufw delete allow from 10.80.1.0/24 to any port 8090 proto tcp
   ```
   The log: `sudo journalctl -k -g 'UFW BLOCK'`. ufw also stops the containers' traffic: `sudo ufw allow in on lxdbr0` and `sudo ufw route allow in on lxdbr0` let LXD work again.
6. ```bash
   iptables -A INPUT -i lo -j ACCEPT
   iptables -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
   iptables -A INPUT -p icmp -j ACCEPT
   iptables -A INPUT -p tcp --dport 22 -j ACCEPT
   iptables -A INPUT -p tcp -m multiport --dports 80,443 -j ACCEPT
   iptables -P INPUT DROP                  # last
   apt-get install -y iptables-persistent && netfilter-persistent save
   ```
   IPv6 has its own: `ip6tables`. Without the second line, no answers come back to you.
7. `nmap -Pn DESK1`, or `nc -vz DESK1 8090`. *Refused*: the machine answers, but nobody listens (or the firewall says `REJECT`). *Timed out*: something throws the packets away (`DROP`), or the machine isn't there.
8. `sudo ufw allow OpenSSH`, or `sudo ufw disable` while you find out. If SSH is on another port, the profile `OpenSSH` doesn't help: allow that port.
