#!/bin/bash
# capa.sh - check the Argo projects + CAPA exercises (docs/certs/capa.md) on the platform
# cluster. Read-only.
#   mklab ssh platform root@cp1 'bash -s' < docs/certs/verify/capa.sh
export KUBECONFIG=${KUBECONFIG:-/etc/kubernetes/admin.conf}
pass=0 fail=0
ck() { local l=$1; shift
    if "$@" >/dev/null 2>&1; then printf 'PASS  %s\n' "$l"; pass=$((pass+1))
    else printf 'FAIL  %s\n' "$l"; fail=$((fail+1)); fi; }
nsrun() { kubectl -n "$1" get pods --no-headers 2>/dev/null | grep -qE 'Running|Completed'; }
has()   { kubectl "$@" --no-headers 2>/dev/null | grep -q .; }

echo "== components =="
ck "argocd running"        nsrun argocd
ck "rollouts controller"   bash -c 'nsrun argo-rollouts || kubectl -n argo-rollouts get deploy >/dev/null 2>&1'
ck "argo workflows"        bash -c 'nsrun argo || nsrun argo-workflows'
ck "argo events eventbus"  bash -c 'kubectl get eventbus -A >/dev/null 2>&1'
echo "== your exercises =="
ck "an Argo Application"   has get applications -A
ck "a Rollout"             has get rollouts -A
ck "a Workflow"            has get workflows -A

echo "----"; printf '%d passed, %d failed\n' "$pass" "$fail"; [[ $fail -eq 0 ]]
