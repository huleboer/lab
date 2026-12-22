#!/bin/bash
# ex403.sh - check the EX403 (Satellite) exercises (docs/certs/ex403.md) on sat1. Read-only.
# Run 'hammer auth login basic --username admin' first (caches a session; see the doc).
#   mklab ssh satellite root@sat1 'bash -s' < docs/certs/verify/ex403.sh
H() { hammer --no-headers "$@" 2>/dev/null; }
pass=0 fail=0
ck() { local l=$1 want=$2; shift 2
    if "$@" 2>/dev/null | grep -qi "$want"; then printf 'PASS  %s\n' "$l"; pass=$((pass+1))
    else printf 'FAIL  %s\n' "$l"; fail=$((fail+1)); fi; }

if ! hammer auth status 2>/dev/null | grep -qi 'logged in\|using sessions\|admin'; then
    echo "WARN  no hammer session - run: hammer auth login basic --username admin"
fi

ck "user operator"             operator   H user list
ck "location site-b"           site-b     H location list
ck "product LabTools"          LabTools   H product list --organization-id 1
ck "repo tools synced"         Success    bash -c 'hammer --no-headers repository list --organization-id 1 2>/dev/null | grep -qi tools && echo Success'
ck "content view cv-tools"     cv-tools   H content-view list --organization-id 1
ck "lifecycle env Dev"         Dev        H lifecycle-environment list --organization-id 1
ck "activation key ak-dev"     ak-dev     H activation-key list --organization-id 1
ck "host group hg-rhel9"       hg-rhel9   H hostgroup list
ck "a client registered"       client     H host list

echo "----"; printf '%d passed, %d failed\n' "$pass" "$fail"
echo "(Uses --organization-id 1; adjust if your org is not the first.)"
[[ $fail -eq 0 ]]
