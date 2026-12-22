#!/bin/bash
# cgoa.sh - check the GitOps toolchain + CGOA exercises (docs/certs/cgoa.md) on the
# platform cluster. Read-only.
#   mklab ssh platform root@cp1 'bash -s' < docs/certs/verify/cgoa.sh
export KUBECONFIG=${KUBECONFIG:-/etc/kubernetes/admin.conf}
pass=0 fail=0
ck() { local l=$1; shift
    if "$@" >/dev/null 2>&1; then printf 'PASS  %s\n' "$l"; pass=$((pass+1))
    else printf 'FAIL  %s\n' "$l"; fail=$((fail+1)); fi; }
nsrun() { kubectl -n "$1" get pods --no-headers 2>/dev/null | grep -qE 'Running|Completed'; }
has()   { kubectl "$@" --no-headers 2>/dev/null | grep -q .; }

echo "== toolchain =="
ck "argocd running"        nsrun argocd
ck "flux running"          bash -c 'nsrun flux-system'
ck "gitea running"         bash -c 'nsrun gitea'
echo "== a reconciling source =="
ck "Argo Application OR Flux Kustomization" bash -c \
  'kubectl get applications -A --no-headers 2>/dev/null | grep -q . || kubectl get kustomizations -A --no-headers 2>/dev/null | grep -q .'
if kubectl get gitrepositories -A --no-headers 2>/dev/null | grep -q .; then
    echo "INFO  Flux GitRepository present (Flux path practised)"
fi

echo "----"; printf '%d passed, %d failed\n' "$pass" "$fail"; [[ $fail -eq 0 ]]
