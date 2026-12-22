#!/bin/bash
# ex362.sh - check the EX362 (IdM) exercises (docs/certs/ex362.md) on ipa1. Read-only.
# IdM-object checks need a Kerberos ticket: run 'kinit admin' first (see the doc).
#   mklab ssh idm root@ipa1 'kinit admin <<<"$IPA_PASSWORD"; bash -s' < docs/certs/verify/ex362.sh
pass=0 fail=0 skip=0
ck() { local l=$1; shift
    if "$@" >/dev/null 2>&1; then printf 'PASS  %s\n' "$l"; pass=$((pass+1))
    else printf 'FAIL  %s\n' "$l"; fail=$((fail+1)); fi; }
ipa_ck() {  # only if we hold a TGT
    local l=$1; shift
    if ! klist -s 2>/dev/null; then printf 'SKIP  %s (no kinit)\n' "$l"; skip=$((skip+1)); return; fi
    ck "$l" "$@"; }

# no-auth checks
ck "server: ipactl running"      bash -c 'ipactl status 2>/dev/null | grep -q RUNNING'
ck "server: Directory Service"   bash -c 'ipactl status 2>/dev/null | grep -qi "Directory Service: RUNNING"'
ck "ca: pki-tomcatd running"     bash -c 'ipactl status 2>/dev/null | grep -qi "pki-tomcatd.*RUNNING"'
ck "dns: named running"          bash -c 'ipactl status 2>/dev/null | grep -qiE "DNS|named.*RUNNING"'
ck "time: chronyd active"        systemctl is-active chronyd
ck "fw: freeipa services open"   bash -c 'firewall-cmd --list-services 2>/dev/null | grep -q freeipa'
# IdM objects (need kinit admin)
ipa_ck "replica: ipa2 is a server" bash -c 'ipa server-find 2>/dev/null | grep -q ipa2'
ipa_ck "user: jdoe"              bash -c 'ipa user-show jdoe'
ipa_ck "group: admins-l2"        bash -c 'ipa group-show admins-l2'
ipa_ck "pwpolicy: admins-l2"     bash -c 'ipa pwpolicy-show admins-l2'
ipa_ck "hbac: allow-l2-ssh"      bash -c 'ipa hbacrule-show allow-l2-ssh'
ipa_ck "sudo: l2-all"            bash -c 'ipa sudorule-show l2-all'
ipa_ck "vault: mysecret"         bash -c 'ipa vault-show mysecret'
# backup (root-visible)
ck "backup: an ipa-backup exists" bash -c 'ls /var/lib/ipa/backup/ 2>/dev/null | grep -q .'

echo "----"; printf '%d passed, %d failed, %d skipped\n' "$pass" "$fail" "$skip"; [[ $fail -eq 0 ]]
