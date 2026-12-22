#!/bin/bash
# pca.sh - check the PCA exercises (docs/certs/pca.md) on mon1. Read-only.
#   mklab ssh pca root@mon1 'bash -s' < docs/certs/verify/pca.sh
pass=0 fail=0
ck() { local l=$1; shift
    if "$@" >/dev/null 2>&1; then printf 'PASS  %s\n' "$l"; pass=$((pass+1))
    else printf 'FAIL  %s\n' "$l"; fail=$((fail+1)); fi; }
api() { curl -s "http://localhost:9090/api/v1/$1"; }

ck "prometheus config valid"  promtool check config /etc/prometheus/prometheus.yml
ck "rule files valid"         bash -c 'promtool check rules /etc/prometheus/rules/*.yml'
ck "alertmanager config valid" bash -c 'amtool check-config /etc/prometheus/alertmanager.yml'
ck "a recording rule loaded"  bash -c 'api rules | grep -q "\"type\":\"recording\""'
ck "an alerting rule loaded"  bash -c 'api rules | grep -q "\"type\":\"alerting\""'
ck "node exporter target up"  bash -c 'api targets | grep -q "\"health\":\"up\""'
ck "pushgateway reachable"    bash -c 'curl -sf http://localhost:9091/metrics >/dev/null'
ck "grafana reachable"        bash -c 'curl -sf http://localhost:3000/api/health >/dev/null'

echo "----"; printf '%d passed, %d failed\n' "$pass" "$fail"; [[ $fail -eq 0 ]]
