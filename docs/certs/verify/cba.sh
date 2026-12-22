#!/bin/bash
# cba.sh - check the CBA lab + exercises (docs/certs/cba.md) on dev1. Read-only.
#   mklab ssh cba root@dev1 'bash -s' < docs/certs/verify/cba.sh
pass=0 fail=0
ck() { local l=$1; shift
    if "$@" >/dev/null 2>&1; then printf 'PASS  %s\n' "$l"; pass=$((pass+1))
    else printf 'FAIL  %s\n' "$l"; fail=$((fail+1)); fi; }
cat_api() { curl -sf "http://localhost:7007/api/catalog/$1"; }

ck "backend (:7007) up"       bash -c 'curl -sf http://localhost:7007/api/catalog/entities >/dev/null || curl -sf http://localhost:7007/healthcheck >/dev/null'
ck "frontend (:3000) up"      bash -c 'curl -sf http://localhost:3000/ >/dev/null'
ck "catalog has entities"     bash -c 'cat_api entities | grep -q "\"kind\""'
ck "a Component entity"       bash -c 'cat_api "entities?filter=kind=component" | grep -qi "\"kind\":\"Component\""'
ck "backstage sources present" bash -c 'ls /home/*/backstage/package.json >/dev/null 2>&1'

echo "----"; printf '%d passed, %d failed\n' "$pass" "$fail"
echo "(If :3000/:7007 are down, start the 'backstage' service or run 'yarn start' in ~/backstage.)"
[[ $fail -eq 0 ]]
