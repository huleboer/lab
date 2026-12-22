#!/bin/bash
# elastic-engineer.sh - check the Elastic Certified Engineer exercises
# (docs/certs/elastic-engineer.md) on es1. Read-only (GET requests only).
#   mklab ssh elastic root@es1 'bash -s' < docs/certs/verify/elastic-engineer.sh
P=$(cat /root/elastic-password 2>/dev/null); CA=/etc/elasticsearch/certs/http_ca.crt
G() { curl -s -o /dev/null -w '%{http_code}' -u "elastic:$P" --cacert "$CA" "https://es1:9200/$1"; }
Gj() { curl -s -u "elastic:$P" --cacert "$CA" "https://es1:9200/$1"; }
pass=0 fail=0
ok() { local l=$1; shift
    if "$@"; then printf 'PASS  %s\n' "$l"; pass=$((pass+1)); else printf 'FAIL  %s\n' "$l"; fail=$((fail+1)); fi; }
is200() { [[ $(G "$1") == 200 ]]; }
has()   { Gj "$1" | grep -q "$2"; }

ok "cluster health reachable"   is200 "_cluster/health"
ok "ilm policy logs-ilm"        is200 "_ilm/policy/logs-ilm"
ok "index template logs-tmpl"   is200 "_index_template/logs-tmpl"
ok "snapshot repo backup"       is200 "_snapshot/backup"
ok "snapshot snap-1 exists"     has "_snapshot/backup/_all" "snap-1"
ok "index books"                is200 "books"
ok "books custom analyzer"      has "books/_settings" "en_simple"
ok "role log_reader"            is200 "_security/role/log_reader"
ok "user loguser"               is200 "_security/user/loguser"
ok "remote cluster es4"         has "_remote/info" "remote"

echo "----"; printf '%d passed, %d failed\n' "$pass" "$fail"; [[ $fail -eq 0 ]]
