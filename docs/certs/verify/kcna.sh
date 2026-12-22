#!/bin/bash
# kcna.sh - confirm the Kubernetes lab is ready to explore for KCNA (docs/certs/kcna.md).
# KCNA is a knowledge exam, so this checks the cluster is observable, not exercise state.
#   mklab ssh ckad root@cp1 'bash -s' < docs/certs/verify/kcna.sh
export KUBECONFIG=${KUBECONFIG:-/etc/kubernetes/admin.conf}
pass=0 fail=0
ck() { local l=$1; shift
    if "$@" >/dev/null 2>&1; then printf 'PASS  %s\n' "$l"; pass=$((pass+1))
    else printf 'FAIL  %s\n' "$l"; fail=$((fail+1)); fi; }

ck "cluster reachable"        kubectl get --raw=/readyz
ck "a node is Ready"          bash -c 'kubectl get nodes --no-headers 2>/dev/null | grep -qw Ready'
ck "core system pods running" bash -c 'kubectl -n kube-system get pods --no-headers 2>/dev/null | grep -q Running'
ck "CoreDNS present"          bash -c 'kubectl -n kube-system get deploy coredns >/dev/null 2>&1'
ck "api-resources listable"   bash -c 'kubectl api-resources >/dev/null 2>&1'
ck "RBAC query works"         bash -c 'kubectl auth can-i --list >/dev/null 2>&1'
ck "helm available"           command -v helm

echo "----"; printf '%d passed, %d failed\n' "$pass" "$fail"; [[ $fail -eq 0 ]]
