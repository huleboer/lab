#!/bin/bash
# elastic-observability.sh - check the Observability plumbing (docs/certs/elastic-observability.md)
# on es1. Read-only (GET only).
#   mklab ssh elastic root@es1 'bash -s' < docs/certs/verify/elastic-observability.sh
P=$(cat /root/elastic-password 2>/dev/null); CA=/etc/elasticsearch/certs/http_ca.crt
G() { curl -s -o /dev/null -w '%{http_code}' -u "elastic:$P" --cacert "$CA" "https://es1:9200/$1"; }
Gj() { curl -s -u "elastic:$P" --cacert "$CA" "https://es1:9200/$1"; }
pass=0 fail=0
ok() { local l=$1; shift
    if "$@"; then printf 'PASS  %s\n' "$l"; pass=$((pass+1)); else printf 'FAIL  %s\n' "$l"; fail=$((fail+1)); fi; }
exists() { [[ $(G "$1") == 200 ]]; }
nonempty() { Gj "$1" | grep -q "$2"; }

ok "fleet agents enrolled"       nonempty ".fleet-agents/_count" '"count":[1-9]'
ok "system logs data stream"     exists "_data_stream/logs-system.syslog-default"
ok "system metrics data stream"  nonempty "_data_stream/metrics-system.cpu-default" "metrics-system"
ok "apm or traces data stream"   nonempty "_data_stream" "apm\|traces-apm"
ok "metricbeat/agent metrics"    nonempty "metrics-*/_count" '"count":[1-9]'
ok "cluster healthy"             nonempty "_cluster/health" '"status":"\(green\|yellow\)"'

echo "----"; printf '%d passed, %d failed\n' "$pass" "$fail"
echo "(Observability is largely a Kibana exam; this checks the data plumbing only.)"
[[ $fail -eq 0 ]]
