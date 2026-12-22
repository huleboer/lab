#!/bin/bash
# ex294.sh - check the RHCE/EX294 exercises (docs/certs/ex294.md) from the control node,
# run as the 'ansible' user. Read-only (it runs ansible ad-hoc checks, changes nothing).
#   mklab ssh ansible ansible@control 'bash -s' < docs/certs/verify/ex294.sh
cd ~ || exit 1
pass=0 fail=0
ck() { local l=$1; shift
    if "$@" >/dev/null 2>&1; then printf 'PASS  %s\n' "$l"; pass=$((pass+1))
    else printf 'FAIL  %s\n' "$l"; fail=$((fail+1)); fi; }

ck "connectivity: ping all"      bash -c 'ansible all -m ping -o 2>/dev/null | grep -q SUCCESS'
ck "inventory: dbservers group"  bash -c 'ansible-inventory --list 2>/dev/null | grep -q dbservers'
ck "web.yml exists"              test -f web.yml
ck "web: httpd installed"        bash -c 'ansible webservers -m command -a "rpm -q httpd" 2>/dev/null | grep -q "^httpd-"'
ck "web: index has hostname"     bash -c 'ansible webservers -m command -a "cat /var/www/html/index.html" 2>/dev/null | grep -qi welcome'
ck "web: httpd running"          bash -c 'ansible webservers -m command -a "systemctl is-active httpd" 2>/dev/null | grep -qx active'
ck "web: http page answers"      bash -c 'ansible webservers -m uri -a "url=http://localhost return_content=yes" 2>/dev/null | grep -qi welcome'
ck "role: motd deployed"         bash -c 'ansible all -m command -a "cat /etc/motd" 2>/dev/null | grep -qi "managed by Ansible"'
ck "role: motd role tree"        test -f roles/motd/tasks/main.yml
ck "vault: secret.yml encrypted" bash -c 'head -c 16 secret.yml | grep -q "ANSIBLE_VAULT"'
ck "git: ops repo + web.yml"     bash -c 'git -C ~/ops log --oneline 2>/dev/null | grep -q . && git -C ~/ops ls-files | grep -qx web.yml'

echo "----"; printf '%d passed, %d failed\n' "$pass" "$fail"; [[ $fail -eq 0 ]]
