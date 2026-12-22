#!/bin/bash
# ubuntu-sysadmin.sh - check the Ubuntu SysAdmin exercises (docs/certs/ubuntu-sysadmin.md)
# on the lfcs lab's srv1. Read-only.
#   mklab ssh lfcs root@srv1 'bash -s' < docs/certs/verify/ubuntu-sysadmin.sh
pass=0 fail=0
ck() { local l=$1; shift
    if "$@" >/dev/null 2>&1; then printf 'PASS  %s\n' "$l"; pass=$((pass+1))
    else printf 'FAIL  %s\n' "$l"; fail=$((fail+1)); fi; }

ck "apt: tree installed"        dpkg -s tree
ck "apt: htop installed"        dpkg -s htop
ck "apt: htop held"             bash -c 'apt-mark showhold | grep -qx htop'
ck "snap: hello installed"      bash -c 'snap list hello'
ck "netplan: priv 10.90.1.11"   bash -c 'ip -4 -o addr | grep -q "10.90.1.11/"'
ck "netplan: file is 0600"      bash -c '[[ $(stat -c %a /etc/netplan/70-priv.yaml 2>/dev/null) == 600 ]]'
ck "ufw: active"                bash -c 'ufw status | grep -q "Status: active"'
ck "ufw: 80/tcp allowed"        bash -c 'ufw status | grep -E "^80/tcp" | grep -qi allow'
ck "ufw: 23/tcp denied"         bash -c 'ufw status | grep -E "^23/tcp" | grep -qi deny'
ck "svc: hello-ubuntu enabled"  systemctl is-enabled hello-ubuntu.service
ck "svc: stamp written"         test -s /var/tmp/hello.stamp
ck "user: ubuntu-admin in sudo" bash -c 'id -nG ubuntu-admin 2>/dev/null | grep -qw sudo'

echo "----"; printf '%d passed, %d failed\n' "$pass" "$fail"; [[ $fail -eq 0 ]]
