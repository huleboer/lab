#!/bin/bash
# oscp.sh - confirm the pentest lab is ready to attack (docs/certs/oscp.md), from kali1.
# This is a READINESS check (targets up, tools present), not a solution check - in an
# offensive lab you "verify" by capturing the flags yourself.
#   mklab ssh pentest root@kali1 'bash -s' < docs/certs/verify/oscp.sh
DC=10.75.0.20 WEB=10.75.0.30
pass=0 fail=0
ok() { local l=$1; shift
    if "$@" >/dev/null 2>&1; then printf 'PASS  %s\n' "$l"; pass=$((pass+1)); else printf 'FAIL  %s\n' "$l"; fail=$((fail+1)); fi; }
port() { timeout 5 bash -c "exec 3<>/dev/tcp/$1/$2"; }

echo "== targets =="
ok "dc1 SMB (445) up"          port $DC 445
ok "dc1 LDAP (389) up"         port $DC 389
ok "web1 Juice Shop (3000)"    port $WEB 3000
ok "web1 DVWA (8080)"          port $WEB 8080
ok "web1 WebGoat (8081)"       port $WEB 8081
ok "web1 SSH (22)"             port $WEB 22
echo "== tools on kali1 =="
ok "nmap"                      command -v nmap
ok "netexec (nxc)"            command -v nxc
ok "impacket GetNPUsers"       bash -c 'command -v impacket-GetNPUsers || command -v GetNPUsers.py'
ok "sqlmap"                    command -v sqlmap
ok "rockyou unpacked"          bash -c 'test -s /usr/share/wordlists/rockyou.txt'
ok "seclists present"          bash -c 'test -d /usr/share/seclists'

echo "----"; printf '%d passed, %d failed\n' "$pass" "$fail"
echo "Capture web1:local.txt and web1:proof.txt to prove the box; roast the AS-REP user on dc1."
[[ $fail -eq 0 ]]
