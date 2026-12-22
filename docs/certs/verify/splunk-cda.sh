#!/bin/bash
# splunk-cda.sh - check the SPLK-5001 exercises (docs/certs/splunk-cda.md) on splunk1.
# Read-only: GET against the REST API on :8089.
#   mklab ssh splunk root@splunk1 'bash -s' < docs/certs/verify/splunk-cda.sh
PW=$(cat /root/splunk-admin-password 2>/dev/null)
R() { curl -s -k -u "admin:$PW" "https://localhost:8089/$1"; }
pass=0 fail=0
ok() { local l=$1; shift
    if "$@"; then printf 'PASS  %s\n' "$l"; pass=$((pass+1)); else printf 'FAIL  %s\n' "$l"; fail=$((fail+1)); fi; }
has() { R "$1" | grep -q "$2"; }

ok "REST API reachable"        has "services/server/info" "version"
ok "linux index has events"    bash -c 'curl -s -k -u admin:$PW "https://localhost:8089/services/data/indexes/linux" | grep -oP "totalEventCount\">\\K[0-9]+" | head -1 | grep -qvx 0'
ok "BOTS v3 index present"     bash -c 'curl -s -k -u admin:$PW "https://localhost:8089/services/data/indexes?count=0" | grep -qiE "botsv3|bots"'
ok "CIM app installed"         bash -c 'curl -s -k -u admin:$PW "https://localhost:8089/services/apps/local?count=0" | grep -qiE "Splunk_SA_CIM|common_information_model"'
ok "saved search cda_bruteforce" has "servicesNS/-/-/saved/searches/cda_bruteforce" "cda_bruteforce"

echo "----"; printf '%d passed, %d failed\n' "$pass" "$fail"
echo "(BOTS v3 needs SPLUNK_BOTS=1 at build time; CIM may ship with the Security Essentials app.)"
[[ $fail -eq 0 ]]
