#!/bin/bash
# lfcs.sh - check the LFCS exercises (docs/certs/lfcs.md) on srv1. Read-only: it changes
# nothing, just prints PASS/FAIL per exercise. Run it on the VM:
#   mklab ssh lfcs root@srv1 'bash -s' < docs/certs/verify/lfcs.sh
pass=0 fail=0
ck() {  # ck "label" command...
    local label=$1; shift
    if "$@" >/dev/null 2>&1; then printf 'PASS  %s\n' "$label"; pass=$((pass+1))
    else printf 'FAIL  %s\n' "$label"; fail=$((fail+1)); fi
}

# 1 Operations Deployment
ck "1.1 ip_forward persistent"   grep -qsr 'net.ipv4.ip_forward *= *1' /etc/sysctl.d /etc/sysctl.conf
ck "1.1 ip_forward live"         bash -c '[[ $(sysctl -n net.ipv4.ip_forward) == 1 ]]'
ck "1.2 backup timer enabled"    systemctl is-enabled lfcs-backup.timer
ck "1.2 backup script +x"        test -x /usr/local/bin/lfcs-backup.sh
ck "1.3 motd-date enabled"       systemctl is-enabled motd-date.service
ck "1.3 motd date written"       test -s /etc/motd.d/date
ck "1.4 container web on :8080"  bash -c 'curl -fsS -o /dev/null http://localhost:8080/'
ck "1.5 tree installed"          command -v tree

# 2 Networking
ck "2.1 second NIC 10.90.1.x"    bash -c 'ip -4 -o addr | grep -qE "10\.90\.1\.1[12]/"'
ck "2.3 sshd no password auth"   bash -c "sshd -T 2>/dev/null | grep -qx 'passwordauthentication no'"
ck "2.5 time synchronised"       bash -c '[[ $(timedatectl show -p NTPSynchronized --value) == yes ]]'

# 3 Storage
ck "3.1 LV data/files"           bash -c 'lvs --noheadings -o vg_name,lv_name 2>/dev/null | grep -qw files'
ck "3.1 /srv/files mounted"      mountpoint -q /srv/files
ck "3.1 in fstab"                grep -qs '/srv/files' /etc/fstab
ck "3.3 vdd is swap"             bash -c 'swapon --show=NAME --noheadings | grep -q "/dev/vdd"'

# 4 Essential Commands
ck "4.1 git repo /root/ops"      git -C /root/ops rev-parse --git-dir
ck "4.4 self-signed cert"        openssl x509 -noout -subject -in /etc/ssl/lfcs/srv1.crt

# 5 Users and Groups
ck "5.1 user alice in ops"       bash -c 'id -nG alice 2>/dev/null | grep -qw ops'
ck "5.3 ops nproc limit"         grep -qsr '@ops.*nproc' /etc/security/limits.d /etc/security/limits.conf
ck "5.4 acl for alice"           bash -c 'getfacl -p /srv/files 2>/dev/null | grep -q "^user:alice:rw"'

echo "----"
printf '%d passed, %d failed\n' "$pass" "$fail"
[[ $fail -eq 0 ]]
