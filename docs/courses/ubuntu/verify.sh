#!/bin/bash
# verify.sh - read-only checker for the Ubuntu SysAdmin course (docs/courses/ubuntu/), for the
# exercises that leave something behind. Not done, or taken away again = FAIL.
#   mklab ssh ubuntu root@desk1 'bash -s' < docs/courses/ubuntu/verify.sh
pass=0 fail=0
ok() { # LABEL SHELL-COMMAND
    if bash -c "$2" >/dev/null 2>&1 </dev/null; then printf 'PASS  %s\n' "$1"; pass=$((pass + 1))
    else printf 'FAIL  %s\n' "$1"; fail=$((fail + 1)); fi
}
head_() { printf '\n%s\n' "$1"; }
[[ $EUID == 0 ]] || { echo "run this as root on desk1"; exit 1; }

head_ "The lab"
ok "the desktop is up"                      "systemctl is-active display-manager"
ok "LXD answers"                            "lxc list"

head_ "3. Logs, disks and cron"
ok "logrotate knows /var/log/shop.log"      "grep -rq /var/log/shop.log /etc/logrotate.d"
ok "/data is mounted, ext4"                 "findmnt -no FSTYPE /data | grep -qx ext4"
ok "  by UUID in fstab"                     "grep -qE '^UUID=[^ ]+[[:space:]]+/data[[:space:]]' /etc/fstab"
ok "  and fills the disk (over 4 GB)"       "test \$(df --output=size -BM /data | tail -1 | tr -dc 0-9) -gt 4000"
ok "fstab has no errors"                    "findmnt --verify"
ok "a swap file in fstab"                   "awk '\$3==\"swap\" && \$1 ~ /^\\// {f=1} END{exit !f}' /etc/fstab"

head_ "4. Users and access"
ok "mari and ola are in team"               "id -nG mari | grep -qw team && id -nG ola | grep -qw team"
ok "/srv/team: setgid, sticky, others out"  "stat -c %a /srv/team | grep -qE '^3770$'"
ok "mari: 90 days, warned 7 before"         "test \$(getent shadow mari | cut -d: -f5,6) = 90:7"
ok "temp1 stops 2027-01-31"                 "test \$(getent shadow temp1 | cut -d: -f8) = \$((\$(date -ud 2027-01-31 +%s) / 86400))"
ok "passwords: 12 characters, 3 kinds"      "grep -Eq '^ *minlen *= *1[2-9]' /etc/security/pwquality.conf && grep -Eq '^ *minclass *= *3' /etc/security/pwquality.conf"
ok "  and one of each kind (exercise 11)"   "for c in u l d o; do grep -Eq \"^ *\${c}credit *= *-[1-9]\" /etc/security/pwquality.conf || exit 1; done; grep -Eq '^ *enforce_for_root' /etc/security/pwquality.conf"
ok "team may restart cron, not stop it"     "sudo -l -U mari | grep -q 'restart cron' && ! sudo -l -U mari | grep -qE 'stop cron|NOPASSWD: ALL'"
ok "sudoers is valid"                       "visudo -c"

head_ "5. Networking"
ok "10.80.2.11 on the second card"          "ip -4 -o a | grep -q '10.80.2.11/24'"
ok "  from NetworkManager"                  "nmcli -g GENERAL.STATE device show \$(ip -4 -o a | awk '/10.80.2.11/{print \$2}') | grep -q 100"
ok "shop.example.internal has an address"   "getent hosts shop.example.internal"

head_ "7. Installing and repairing"
ok "GRUB shows its menu"                    "grep -q 'timeout_style=menu' /boot/grub/grub.cfg"
ok "vgdata/docs on /docs, 3 GB"             "findmnt -no SOURCE /docs | grep -q vgdata-docs && test \$(lvs --noheadings --units m --nosuffix -o lv_size vgdata/docs | cut -d. -f1) -ge 3000"
ok "  no snapshot forgotten"                "! lvs --noheadings -o lv_attr vgdata | grep -qE '^ *[sS]'"

head_ "8. Applications"
ok "Synaptic and Aptitude"                  "dpkg -s synaptic aptitude"
ok "unattended upgrades take updates too"   "apt-config dump | grep -A9 '^Unattended-Upgrade::' | grep -q -- '-updates'"
ok "nothing held, no strange pins"          "test -z \"\$(apt-mark showhold)\" && ! test -e /etc/apt/preferences.d/99-shop"

head_ "9. Securing the desktop"
ok "a CA of your own is trusted"            "ls /usr/local/share/ca-certificates/*.crt | head -1 | xargs -I{} openssl verify {}"
ok "/srv/projects: team writes, ola nothing" "getfacl -p /srv/projects | grep -q '^group:team:rwx\$' && getfacl -p /srv/projects | grep -q '^user:ola:---'"
ok "  for new files too"                    "getfacl -p /srv/projects | grep -q '^default:group:team:rwx'"
ok "joined to a domain"                     "realm list | grep -q 'configured: kerberos-member'"

head_ "10. Services"
ok "hello-web runs, enabled, not as root"   "systemctl is-active hello-web && systemctl is-enabled hello-web && ! systemctl show hello-web -p User --value | grep -qE '^(root)?\$'"
ok "  with a memory limit"                  "systemctl show hello-web -p MemoryMax --value | grep -qv infinity"
ok "backup.timer is on, and catches up"     "systemctl is-active backup.timer && systemctl cat backup.timer | grep -qi 'Persistent=true'"
ok "  and the last run went well"           "test \"\$(systemctl show backup.service -p Result --value)\" = success && systemctl show backup.service -p ExecMainExitTimestamp --value | grep -q ."
ok "NFS shares /srv/projects, not with all" "exportfs -s | grep '^/srv/projects' | grep -qv ' \*('"
ok "Samba shares projects, without guests"  "testparm -s --section-name=projects 2>/dev/null | grep -q 'valid users' && ! testparm -s --section-name=projects 2>/dev/null | grep -qi 'guest ok = yes'"

head_ "12. Access"
ok "SSH without passwords"                  "sshd -T | grep -qx 'passwordauthentication no'"
ok "root not with a password"               "sshd -T | grep -qE '^permitrootlogin (no|without-password|prohibit-password)'"
ok "only some groups"                       "sshd -T | grep -q '^allowgroups'"
ok "ufw is on, closed in"                   "ufw status verbose | grep -q '^Status: active' && ufw status verbose | grep -q 'deny (incoming)'"
ok "  SSH is limited"                       "ufw status | grep -E '22|OpenSSH' | grep -q LIMIT"

head_ "13. Processes"
ok "cron is back: on, and enabled"          "systemctl is-active cron && systemctl is-enabled cron"
ok "no unit has failed"                     "test -z \"\$(systemctl --failed --no-legend)\""

printf '\n%d PASS, %d FAIL\n' "$pass" "$fail"
