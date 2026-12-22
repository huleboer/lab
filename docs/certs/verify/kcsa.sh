#!/bin/bash
# kcsa.sh - confirm the cks lab is ready to explore for KCSA (docs/certs/kcsa.md).
# KCSA is a knowledge exam; this checks the cluster and security tooling, not exercises.
#   mklab ssh cks root@cp1 'bash -s' < docs/certs/verify/kcsa.sh
export KUBECONFIG=${KUBECONFIG:-/etc/kubernetes/admin.conf}
pass=0 fail=0
ck() { local l=$1; shift
    if "$@" >/dev/null 2>&1; then printf 'PASS  %s\n' "$l"; pass=$((pass+1))
    else printf 'FAIL  %s\n' "$l"; fail=$((fail+1)); fi; }

ck "cluster reachable"        kubectl get --raw=/readyz
ck "RBAC query works"         bash -c 'kubectl auth can-i --list >/dev/null 2>&1'
ck "Pod Security Admission"   bash -c 'kubectl label --dry-run=server --overwrite ns default pod-security.kubernetes.io/warn=baseline >/dev/null 2>&1'
ck "kube-bench present"       command -v kube-bench
ck "trivy present"            command -v trivy
ck "kubesec present"          command -v kubesec
ck "etcdctl present"          command -v etcdctl

echo "----"; printf '%d passed, %d failed\n' "$pass" "$fail"
echo "(falco, runsc and AppArmor live on worker w1.)"
[[ $fail -eq 0 ]]
