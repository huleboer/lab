#!/bin/bash
# splunk-admin.sh - check the SPLK-1003 exercises (docs/certs/splunk-admin.md) on splunk1.
# Read-only: GET against the REST API on :8089.
#   mklab ssh splunk root@splunk1 'bash -s' < docs/certs/verify/splunk-admin.sh
PW=$(cat /root/splunk-admin-password 2>/dev/null)
R() { curl -s -k -u "admin:$PW" "https://localhost:8089/$1"; }
pass=0 fail=0
ok() { local l=$1; shift
    if "$@"; then printf 'PASS  %s\n' "$l"; pass=$((pass+1)); else printf 'FAIL  %s\n' "$l"; fail=$((fail+1)); fi; }
has() { R "$1" | grep -q "$2"; }

ok "REST API reachable"        has "services/server/info" "version"
ok "index linux exists"        has "services/data/indexes/linux" "name>linux<"
ok "index web created"         has "services/data/indexes/web" "name>web<"
ok "forwarder data in linux"   bash -c 'curl -s -k -u admin:$PW "https://localhost:8089/services/data/indexes/linux" | grep -oP "totalEventCount\">\\K[0-9]+" | head -1 | grep -qvx 0'
ok "a monitor input"           has "services/data/inputs/monitor" "disabled"
ok "HEC token labhec"          has "services/data/inputs/http/labhec" "labhec"
ok "role analyst"              has "services/authorization/roles/analyst" "analyst"
ok "deployment serverclass"    has "services/deployment/server/serverclasses" "name>"

echo "----"; printf '%d passed, %d failed\n' "$pass" "$fail"; [[ $fail -eq 0 ]]
