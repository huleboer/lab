# vulnbox.sh - a deliberately vulnerable Ubuntu target. FOR AN ISOLATED LAB ONLY.
#   Web apps in containers (Ubuntu's docker.io): OWASP Juice Shop, DVWA (+ MariaDB),
#   WebGoat/WebWolf. On the host: anonymous FTP, a weak SSH password, a sudo rule, a
#   world-writable root cron job, flags in local.txt / proof.txt.
#   JUICE_IMAGE DVWA_IMAGE MARIADB_IMAGE WEBGOAT_IMAGE  pinned images
export DEBIAN_FRONTEND=noninteractive
retry 3 apt-get -qq update
retry 3 apt-get -qq install -y docker.io docker-compose-v2 vsftpd

# ---- Web apps -----------------------------------------------------------------
install -d /opt/vulnweb
cat > /opt/vulnweb/compose.yaml <<X
# mklab: the pentest lab's web targets ('docker compose -f /opt/vulnweb/compose.yaml ps')
services:
  juice-shop:
    image: $JUICE_IMAGE
    ports: ["3000:3000"]
    restart: unless-stopped
  dvwa:
    image: $DVWA_IMAGE
    environment:
      DB_SERVER: db
    ports: ["8080:80"]
    depends_on: [db]
    restart: unless-stopped
  db:
    image: $MARIADB_IMAGE
    environment:
      MYSQL_ROOT_PASSWORD: dvwa
      MYSQL_DATABASE: dvwa
      MYSQL_USER: dvwa
      MYSQL_PASSWORD: p@ssw0rd
    volumes: [dvwa-db:/var/lib/mysql]
    restart: unless-stopped
  webgoat:
    image: $WEBGOAT_IMAGE
    environment:
      TZ: UTC
      WEBGOAT_HOST: 0.0.0.0
      WEBWOLF_HOST: 0.0.0.0
    ports: ["8081:8080", "9090:9090"]
    restart: unless-stopped
volumes:
  dvwa-db:
X
log "web targets (docker compose)"
retry 3 docker compose -f /opt/vulnweb/compose.yaml pull -q
docker compose -f /opt/vulnweb/compose.yaml up -d --quiet-pull 2>&1 | grep -v -e Running -e Started || true

# ---- Host weaknesses ------------------------------------------------------------
if ! id backup2 &>/dev/null; then
    log "weak host: users, sudo, cron, FTP"
    useradd -m -s /bin/bash backup2
    echo 'backup2:letmein' | chpasswd
    useradd -m -s /bin/bash -G docker webadmin      # docker group = root
    echo "webadmin:$(openssl rand -hex 12)" | chpasswd
fi
echo 'backup2 ALL=(root) NOPASSWD: /usr/bin/find' > /etc/sudoers.d/backup2
chmod 440 /etc/sudoers.d/backup2
# A root cron job that anyone can edit
if [[ ! -f /opt/cleanup.sh ]]; then
    printf '#!/bin/bash\nfind /tmp -type f -mtime +1 -delete\n' > /opt/cleanup.sh
    chmod 777 /opt/cleanup.sh
    echo '* * * * * root /opt/cleanup.sh' > /etc/cron.d/cleanup
fi
# Anonymous FTP with a hint
if ! grep -q '^anonymous_enable=YES' /etc/vsftpd.conf; then
    sed -i 's/^anonymous_enable=.*/anonymous_enable=YES/' /etc/vsftpd.conf
    grep -q '^anon_root=' /etc/vsftpd.conf || echo 'anon_root=/srv/ftp' >> /etc/vsftpd.conf
    mkdir -p /srv/ftp/pub
    printf 'Reminder for backup2: the password is still the default, change it!\n' > /srv/ftp/pub/README.txt
    systemctl restart vsftpd
fi
# SSH: passwords allowed (Ubuntu's cloud-init drop-in may say no)
for f in /etc/ssh/sshd_config.d/*.conf; do
    [[ -f $f ]] && sed -i 's/^PasswordAuthentication no/PasswordAuthentication yes/' "$f"
done
systemctl reload ssh
# Flags
[[ -f /home/backup2/local.txt ]] || { openssl rand -hex 16 > /home/backup2/local.txt; chown backup2: /home/backup2/local.txt; }
[[ -f /root/proof.txt ]] || { openssl rand -hex 16 > /root/proof.txt; chmod 600 /root/proof.txt; }

for u in 3000/ 8080/login.php 8081/WebGoat/login; do
    wait_for 300 "the app on :$u" curl -fsS -o /dev/null "http://localhost:$u"
done
log "targets up: Juice Shop :3000, DVWA :8080, WebGoat :8081/WebGoat, WebWolf :9090"
