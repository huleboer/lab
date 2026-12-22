#!/bin/bash
# elastic-siem.sh - check the SIEM plumbing (docs/certs/elastic-siem.md) on es1.
# Read-only (GET only).
#   mklab ssh elastic root@es1 'bash -s' < docs/certs/verify/elastic-siem.sh
P=$(cat /root/elastic-password 2>/dev/null); CA=/etc/elasticsearch/certs/http_ca.crt
Gj() { curl -s -u "elastic:$P" --cacert "$CA" "https://es1:9200/$1"; }
pass=0 fail=0
ok() { local l=$1; shift
    if "$@"; then printf 'PASS  %s\n' "$l"; pass=$((pass+1)); else printf 'FAIL  %s\n' "$l"; fail=$((fail+1)); fi; }
has() { Gj "$1" | grep -q "$2"; }

ok "detection rules installed"   has ".kibana_security_solution*/_count" '"count":[1-9]'
ok "endpoint (Defend) data"      bash -c 'curl -s -u elastic:$P --cacert $CA "https://es1:9200/_data_stream" | grep -qE "logs-endpoint|metrics-endpoint"'
ok "alerts index present"        has "_cat/indices/.internal.alerts-security*?format=json" "alerts-security"
ok "fleet agent (host1) enrolled" has ".fleet-agents/_count" '"count":[1-9]'
ok "cluster healthy"             has "_cluster/health" '"status":"\(green\|yellow\)"'

echo "----"; printf '%d passed, %d failed\n' "$pass" "$fail"
echo "(SIEM analysis is a Kibana Security exam; this checks the plumbing only.)"
[[ $fail -eq 0 ]]
