# 10. Services: systemd, backup, files and the web (Server, 23%)

> **Estimate:** Read: ~20 min | Exercises: ~4 h | Total: ~4.5 h

## What this means

### systemd

| | |
|---|---|
| `systemctl start`, `stop`, `restart`, `reload` | now |
| `systemctl enable`, `disable`, `--now` | at the next boot; both |
| `systemctl mask` | can't be started by anybody |
| `systemctl status X`, `journalctl -u X` | how is it, and why |
| `systemctl cat X`, `systemctl edit X` | the file; your changes in `/etc/systemd/system/X.d/override.conf` |
| `systemctl daemon-reload` | after you have changed a file by hand |

The files: `/usr/lib/systemd/system` is the packages', `/etc/systemd/system` is yours and wins.

```
[Unit]
Description=My app
After=network-online.target
Wants=network-online.target
[Service]
User=myapp
ExecStart=/usr/local/bin/myapp
Restart=on-failure
[Install]
WantedBy=multi-user.target
```

**A timer** is a file `X.timer` that starts `X.service`. Better than cron because it logs, can catch up after the machine was off (`Persistent=true`), and can be tested with `systemctl start X.service`. `systemd-analyze calendar 'Mon..Fri 07:30'` says when.

### Backup

*3-2-1*: three copies, on two kinds of storage, one somewhere else. And **a backup you haven't restored is a hope**. `rsync -a --delete SOURCE/ user@host:/backup/` (the slash at the end of the source matters: *the content* of it). `--delete` copies your mistakes too, so keep several generations: `--link-dest`, or restic and Borg, which also encrypt.

### Sharing files

| | NFS | Samba (SMB) |
|---|---|---|
| For | Linux and Unix | Windows, Mac, everybody |
| Trusts | the *machine*, and the user number it claims | user and password |
| Set up in | `/etc/exports`, `exportfs -ra` | `/etc/samba/smb.conf`, `testparm`, `smbpasswd -a` |
| Port | 2049 | 445 |

NFS `root_squash` (default) turns the client's root into `nobody`.

## Exercises

First two machines more:

```bash
lxc launch ubuntu:26.04 srv1; lxc launch ubuntu:26.04 srv2; lxc list
```

1. **A service** `hello-web` that serves `/srv/hello` on port 8090 with `python3 -m http.server`, as a user of its own, that comes back when it dies. Kill it and see.
2. **Change without touching the file**: `Restart=always` and at most 100 MB of memory, with `systemctl edit`.
3. **Backup to another machine** every night at 02:15, with a timer: `/etc` and `/srv` from `desk1` to `srv1`, with a key that has no passphrase and a user of its own over there. Seven generations.
4. **Restore** one file, and then a whole folder, with the right owner.
5. **NFS**: `desk1` shares `/srv/projects` with the LXD network, and only that. Mount it from another machine, at boot too.
6. **Samba**: the same folder as `projects`, for the group `team`, not open to guests. Test with `smbclient`, then in the desktop's file manager.
7. **Nginx and PostgreSQL** on `srv2`: a page that shows something from the database.
8. **The same with Apache and MySQL** (or MariaDB). What are the files called?
9. **What starts at boot,** and what makes it slow?

## How to solve

1. ```bash
   sudo useradd --system --shell /usr/sbin/nologin hello
   sudo install -d /srv/hello && echo '<h1>Hello</h1>' | sudo tee /srv/hello/index.html
   sudo tee /etc/systemd/system/hello-web.service >/dev/null <<'X'
   [Unit]
   Description=Hello web
   After=network-online.target
   Wants=network-online.target
   [Service]
   User=hello
   WorkingDirectory=/srv/hello
   ExecStart=/usr/bin/python3 -m http.server 8090
   Restart=on-failure
   RestartSec=2
   [Install]
   WantedBy=multi-user.target
   X
   sudo systemctl daemon-reload && sudo systemctl enable --now hello-web
   sudo systemctl kill -s KILL hello-web; sleep 3; systemctl status hello-web
   ```
2. `sudo systemctl edit hello-web` opens an empty file; write `[Service]`, `Restart=always`, `MemoryMax=100M`. `systemctl restart`, and `systemctl show hello-web -p MemoryMax,Restart`.
3. Over there: `lxc exec srv1 -- useradd -m -s /bin/bash backup1`. Here: `sudo ssh-keygen -t ed25519 -N '' -f /root/.ssh/backup`, and the public key in `backup1`'s `authorized_keys` on `srv1`. Connect once as root to accept the host key. `/usr/local/sbin/backup.sh`, mode 755:

   ```bash
   #!/bin/bash
   set -euo pipefail
   host=backup1@SRV1-ADDRESS; day=$(date +%u)            # 1-7: seven generations
   rsync -aR --mkpath --delete -e 'ssh -i /root/.ssh/backup' /etc /srv "$host:backup/$day/"
   ```

   `/etc/systemd/system/backup.service` with `Type=oneshot` and `ExecStart=/usr/local/sbin/backup.sh`, and `backup.timer`:

   ```
   [Timer]
   OnCalendar=02:15
   Persistent=true
   [Install]
   WantedBy=timers.target
   ```

   `sudo systemctl start backup.service` tests it, `sudo systemctl enable --now backup.timer` switches it on, `systemctl list-timers` shows it. A normal user on the other side can't keep the owners of the files. Either let rsync store them on the side with `--fake-super` over there (`--rsync-path='rsync --fake-super'`), or use restic.
4. `sudo rsync -a -e 'ssh -i /root/.ssh/backup' backup1@SRV1:backup/3/etc/hosts /tmp/`. For a whole folder, to a place beside first, then compare: `sudo diff -r /srv /tmp/srv`. With `--fake-super` you need the same `--rsync-path` on the way back.
5. `sudo apt install nfs-kernel-server`; in `/etc/exports`: `/srv/projects 10.x.y.0/24(rw,sync,no_subtree_check)` with the LXD network from `ip -4 a show lxdbr0`; `sudo exportfs -ra && sudo exportfs -v`. The client: `sudo apt install nfs-common`, `showmount -e DESK1`, and in `fstab`: `DESK1:/srv/projects /mnt/projects nfs defaults,_netdev,nofail 0 0`. An ordinary LXD container may not mount NFS: do it on `desk1` itself, against its own address, or use a VM (`lxc launch --vm`).
6. `sudo apt install samba smbclient`, and at the end of `/etc/samba/smb.conf`:

   ```
   [projects]
      path = /srv/projects
      valid users = @team
      read only = no
      force group = team
      create mask = 0660
      directory mask = 2770
   ```

   `testparm -s && sudo smbpasswd -a mari && sudo systemctl restart smbd`, then `smbclient //localhost/projects -U mari -c 'ls'`. In *Files*: *Other Locations*, `smb://localhost/projects`. mari can only read, because of the ACL from module 9: Samba can't give more than the filesystem does.
7. In `lxc shell srv2`:

   ```bash
   apt-get update && apt-get install -y nginx postgresql php-fpm php-pgsql
   sudo -u postgres psql -c "CREATE ROLE shop LOGIN" -c "CREATE DATABASE shop OWNER shop"
   sudo -u postgres psql -c '\password shop'
   sudo -u postgres psql shop -c "SET ROLE shop; CREATE TABLE item(name text); INSERT INTO item VALUES ('socks'), ('hat')"
   ls /run/php/                                  # what the socket is called
   ```

   In `/etc/nginx/sites-available/shop` a `server` block with `root /var/www/shop;`, `index index.php;` and `location ~ \.php$ { include snippets/fastcgi-php.conf; fastcgi_pass unix:/run/php/php-fpm.sock; }`. Make a link to it in `sites-enabled`, take `default` away, then `nginx -t && systemctl reload nginx`. The page connects with `pg_connect`, and reads the password from a file outside `/var/www` that only `www-data` can read.
8. `apache2`, `libapache2-mod-php`, `mysql-server`, `php-mysql`. The site in `/etc/apache2/sites-available/shop.conf`, `a2ensite shop`, `a2dissite 000-default`, `apache2ctl configtest`, `systemctl reload apache2`. In MySQL: `CREATE USER 'shop'@'localhost' IDENTIFIED BY '…'; GRANT ALL ON shop.* TO 'shop'@'localhost';`. A database on the same machine shouldn't listen on the network: `ss -tlnp` should show 127.0.0.1.
9. `systemctl list-unit-files --state=enabled`, `systemd-analyze blame`, `systemd-analyze critical-chain`. The last one is what counts: a slow service that nobody waits for does no harm.
