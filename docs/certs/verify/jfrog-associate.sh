#!/bin/bash
# jfrog-associate.sh - check the JFrog Associate exercises (docs/certs/jfrog-associate.md)
# on art1. Read-only. Repo/user checks need 'jf' configured (jf c add); else they skip.
#   mklab ssh artifactory root@art1 'bash -s' < docs/certs/verify/jfrog-associate.sh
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
jf_ck "local repo present"      bash -c 'rc /api/repositories | grep -q "\"type\":\"LOCAL\""'
jf_ck "virtual repo present"    bash -c 'rc /api/repositories | grep -q "\"type\":\"VIRTUAL\""'
jf_ck "an uploaded artifact"    bash -c 'jf rt search "*-generic-local/*" 2>/dev/null | grep -q "\"path\""'
jf_ck "group developers"        bash -c 'rc /api/security/groups/developers | grep -qi developers'
jf_ck "a permission target"     bash -c 'rc /api/v2/security/permissions | grep -q "\"name\""'

echo "----"; printf '%d passed, %d failed, %d skipped\n' "$pass" "$fail" "$skip"; [[ $fail -eq 0 ]]
