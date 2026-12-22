#!/bin/bash
# kca.sh - check Kyverno + KCA exercises (docs/certs/kca.md) on the platform cluster.
# Read-only.
#   mklab ssh platform root@cp1 'bash -s' < docs/certs/verify/kca.sh
export KUBECONFIG=${KUBECONFIG:-/etc/kubernetes/admin.conf}
pass=0 fail=0
ck() { local l=$1; shift
    if "$@" >/dev/null 2>&1; then printf 'PASS  %s\n' "$l"; pass=$((pass+1))
    else printf 'FAIL  %s\n' "$l"; fail=$((fail+1)); fi; }
# a clusterpolicy whose rules contain the given action
withaction() { kubectl get clusterpolicy -o yaml 2>/dev/null | grep -q "$1:"; }

ck "kyverno running"        bash -c 'kubectl -n kyverno get pods --no-headers 2>/dev/null | grep -q Running'
ck "a ClusterPolicy exists" bash -c 'kubectl get clusterpolicy --no-headers 2>/dev/null | grep -q .'
ck "a validate policy"      withaction validate
ck "a mutate policy"        withaction mutate
ck "a generate policy"      withaction generate
ck "policy reports present" bash -c 'kubectl get policyreport -A --no-headers 2>/dev/null | grep -q . || kubectl get clusterpolicyreport --no-headers 2>/dev/null | grep -q .'

echo "----"; printf '%d passed, %d failed\n' "$pass" "$fail"; [[ $fail -eq 0 ]]
