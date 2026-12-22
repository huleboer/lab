#!/bin/bash
# otca.sh - check the OTCA lab + exercises (docs/certs/otca.md) on otel1. Read-only.
#   mklab ssh otca root@otel1 'bash -s' < docs/certs/verify/otca.sh
pass=0 fail=0
ck() { local l=$1; shift
    if "$@" >/dev/null 2>&1; then printf 'PASS  %s\n' "$l"; pass=$((pass+1))
    else printf 'FAIL  %s\n' "$l"; fail=$((fail+1)); fi; }

ck "demo frontend (:8080) up"  bash -c 'curl -sf http://localhost:8080/ >/dev/null'
ck "jaeger UI reachable"       bash -c 'curl -sf http://localhost:8080/jaeger/ui/ >/dev/null'
ck "grafana reachable"        bash -c 'curl -sf http://localhost:8080/grafana/ >/dev/null'
ck "otelcol-contrib present"   command -v otelcol-contrib
ck "sample config validates"   bash -c 'otelcol-contrib validate --config /etc/otelcol-contrib/config.yaml'
# your own collector config, if you wrote one under a home dir
mycfg=$(ls /home/*/my.yaml 2>/dev/null | head -1)
if [[ -n $mycfg ]]; then
    ck "your my.yaml validates"  bash -c "otelcol-contrib validate --config '$mycfg'"
else
    echo "INFO  no ~/my.yaml found yet - write your own collector pipeline (see the doc)"
fi

echo "----"; printf '%d passed, %d failed\n' "$pass" "$fail"
echo "(If the demo is down, run 'make start' in ~/otel-demo as the lab user.)"
[[ $fail -eq 0 ]]
