#!/bin/bash
# jfrog-hadr.sh - check the JFrog HA & DR lab (docs/certs/jfrog-hadr.md) from db1 (the LB).
# Read-only. Needs ARTIFACTORY_HA=1. Replication check needs 'jf' configured.
#   mklab ssh artifactory root@db1 'bash -s' < docs/certs/verify/jfrog-hadr.sh
pass=0 fail=0 skip=0
ck() { local l=$1; shift
    if "$@" >/dev/null 2>&1; then printf 'PASS  %s\n' "$l"; pass=$((pass+1))
    else printf 'FAIL  %s\n' "$l"; fail=$((fail+1)); fi; }
pingok() { curl -sf "$1/artifactory/api/system/ping" 2>/dev/null | grep -qi OK; }

ck "load balancer ping (db1)"  pingok http://localhost
ck "node art1 ping"            pingok http://art1.artifactory.lab.internal:8082
ck "node art2 ping"            pingok http://art2.artifactory.lab.internal:8082
ck "DR node dr1 ping"          pingok http://dr1.artifactory.lab.internal:8082
ck "shared NFS filestore"      bash -c 'mount | grep -q /srv/filestore || test -d /srv/filestore'
if command -v jf >/dev/null 2>&1 && jf c show >/dev/null 2>&1; then
    ck "replication configured"  bash -c 'jf rt curl -s /api/replications 2>/dev/null | grep -q "\"url\""'
else
    echo "SKIP  replication configured (jf not configured)"; skip=$((skip+1))
fi

echo "----"; printf '%d passed, %d failed, %d skipped\n' "$pass" "$fail" "$skip"
echo "(If only art1 answers, the lab was built without ARTIFACTORY_HA=1.)"
[[ $fail -eq 0 ]]
