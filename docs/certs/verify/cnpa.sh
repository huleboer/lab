#!/bin/bash
# cnpa.sh - confirm the platform lab's components are running (docs/certs/cnpa.md).
# Knowledge-based exam, so this checks the platform is up, not exercise state. Read-only.
#   mklab ssh platform root@cp1 'bash -s' < docs/certs/verify/cnpa.sh
export KUBECONFIG=${KUBECONFIG:-/etc/kubernetes/admin.conf}
pass=0 fail=0
ck() { local l=$1; shift
    if "$@" >/dev/null 2>&1; then printf 'PASS  %s\n' "$l"; pass=$((pass+1))
    else printf 'FAIL  %s\n' "$l"; fail=$((fail+1)); fi; }
nsrun() { kubectl -n "$1" get pods --no-headers 2>/dev/null | grep -qE 'Running|Completed'; }

ck "argocd running"       nsrun argocd
ck "argocd Applications"  bash -c 'kubectl -n argocd get applications >/dev/null 2>&1'
ck "flux running"         bash -c 'nsrun flux-system'
ck "kyverno running"      bash -c 'nsrun kyverno'
ck "kyverno ClusterPolicy" bash -c 'kubectl get clusterpolicy >/dev/null 2>&1 && kubectl get clusterpolicy --no-headers | grep -q .'
ck "crossplane running"   bash -c 'nsrun crossplane-system'
ck "gitea running"        bash -c 'nsrun gitea'
ck "prometheus stack"     bash -c 'kubectl -n monitoring get pods --no-headers 2>/dev/null | grep -qE "prometheus|grafana"'
ck "gateway-api CRDs"     bash -c 'kubectl get crd gateways.gateway.networking.k8s.io >/dev/null 2>&1'

echo "----"; printf '%d passed, %d failed\n' "$pass" "$fail"; [[ $fail -eq 0 ]]
