#!/bin/bash
# rhcsa.sh - check the RHCSA exercises (docs/certs/rhcsa.md) on srv1. Read-only.
#   mklab ssh rhel root@srv1 'bash -s' < docs/certs/verify/rhcsa.sh
pass=0 fail=0
ck() { local l=$1; shift
    if "$@" >/dev/null 2>&1; then printf 'PASS  %s\n' "$l"; pass=$((pass+1))
    else printf 'FAIL  %s\n' "$l"; fail=$((fail+1)); fi; }

ck "tools: bashusers.txt"       bash -c 'grep -qE ":/bin/bash$" /root/bashusers.txt'
ck "tools: etc.tgz is gzip"     bash -c 'file /root/etc.tgz | grep -q gzip'
ck "tools: hard link"           bash -c '[[ $(stat -c %h /root/links/orig) -ge 2 ]]'
ck "tools: symlink soft"        test -L /root/links/soft
ck "script: count.sh +x"        test -x /usr/local/bin/count.sh
ck "run: default multi-user"    bash -c '[[ $(systemctl get-default) == multi-user.target ]]'
ck "run: journal persistent"    bash -c 'test -d /var/log/journal && ls /var/log/journal/* >/dev/null 2>&1'
ck "run: tuned profile"         bash -c 'tuned-adm active | grep -q throughput-performance'
ck "storage: vg01 exists"       bash -c 'vgs --noheadings -o vg_name | grep -qw vg01'
ck "storage: lv01 exists"       bash -c 'lvs --noheadings -o lv_name | grep -qw lv01'
ck "storage: /mnt/data mounted" mountpoint -q /mnt/data
ck "storage: swaplv is swap"    bash -c 'swapon --show=NAME --noheadings | grep -q swaplv'
ck "fs: nfs export (srv1)"      bash -c 'exportfs -s 2>/dev/null | grep -q /srv/share'
ck "deploy: root cron 14:00"    bash -c 'crontab -l 2>/dev/null | grep -qE "^0 14 .* logger RHCSA"'
ck "deploy: chronyd active"     systemctl is-active chronyd
ck "net: priv 10.78.1.11"       bash -c 'ip -4 -o addr | grep -q "10.78.1.11/"'
ck "net: hostname"              bash -c 'hostnamectl --static | grep -q "^srv1"'
ck "users: bob in devs"         bash -c 'id -nG bob 2>/dev/null | grep -qw devs'
ck "users: devs sudoers"        bash -c 'grep -qs "%devs" /etc/sudoers.d/devs'
ck "sec: http in firewalld"     bash -c 'firewall-cmd --list-services 2>/dev/null | grep -qw http'
ck "sec: SELinux enforcing"     bash -c '[[ $(getenforce) == Enforcing ]]'
ck "sec: port 8888 http_port_t" bash -c 'semanage port -l 2>/dev/null | grep http_port_t | grep -q 8888'
ck "sec: httpd netconnect bool" bash -c 'getsebool httpd_can_network_connect 2>/dev/null | grep -q " on$"'
ck "sec: /web context"          bash -c 'ls -Zd /web 2>/dev/null | grep -q httpd_sys_content_t'

echo "----"; printf '%d passed, %d failed\n' "$pass" "$fail"; [[ $fail -eq 0 ]]
