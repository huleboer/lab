#!/bin/bash
# jfrog-security.sh - check the Artifactory security-side exercises
# (docs/certs/jfrog-security.md) on art1. Read-only. Needs 'jf' configured for the
# access-control checks. Xray/Curation/Advanced Security are on a JFrog cloud trial.
#   mklab ssh artifactory root@art1 'bash -s' < docs/certs/verify/jfrog-security.sh
pass=0 fail=0 skip=0
ck() { local l=$1; shift
    if "$@" >/dev/null 2>&1; then printf 'PASS  %s\n' "$l"; pass=$((pass+1))
    else printf 'FAIL  %s\n' "$l"; fail=$((fail+1)); fi; }
have_jf() { command -v jf >/dev/null 2>&1 && jf c show >/dev/null 2>&1; }
jf_ck() { local l=$1; shift
    if ! have_jf; then printf 'SKIP  %s (jf not configured)\n' "$l"; skip=$((skip+1)); return; fi
    ck "$l" "$@"; }
rc() { jf rt curl -s "$@" 2>/dev/null; }

ck "artifactory ping (no auth)" bash -c 'curl -sf http://localhost:8082/artifactory/api/system/ping | grep -qi OK'
jf_ck "a permission target"     bash -c 'rc /api/v2/security/permissions | grep -q "\"name\""'
jf_ck "a group exists"          bash -c 'rc /api/security/groups | grep -q "\"name\""'
jf_ck "access token API works"  bash -c 'jf rt curl -s /access/api/v1/system/ping 2>/dev/null | grep -qi "OK\|pong" || rc /api/system/version | grep -q version'

echo "----"; printf '%d passed, %d failed, %d skipped\n' "$pass" "$fail" "$skip"
echo "(Xray, Curation and Advanced Security are verified on a JFrog cloud trial, not here.)"
[[ $fail -eq 0 ]]
