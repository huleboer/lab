#!/bin/bash
# cks.sh - check the CKS exercises (docs/certs/cks.md) from the control plane. Read-only.
#   mklab ssh cks root@cp1 'bash -s' < docs/certs/verify/cks.sh
export KUBECONFIG=${KUBECONFIG:-/etc/kubernetes/admin.conf}
pass=0 fail=0
ck() { local l=$1; shift
    if "$@" >/dev/null 2>&1; then printf 'PASS  %s\n' "$l"; pass=$((pass+1))
    else printf 'FAIL  %s\n' "$l"; fail=$((fail+1)); fi; }

# tools installed by the lab
ck "tool: kube-bench"             command -v kube-bench
ck "tool: trivy"                  command -v trivy
ck "tool: kubesec"                command -v kubesec
ck "tool: gVisor runsc (w1)"      bash -c 'kubectl get runtimeclass gvisor'
ck "tool: falco active"           bash -c 'systemctl is-active "falco*" 2>/dev/null | grep -q active || systemctl is-active falco-modern-bpf.service 2>/dev/null | grep -q active'
# exercise state
ck "setup: namespace secure"      kubectl get ns secure
ck "setup: default-deny-ingress"  kubectl -n secure get netpol default-deny-ingress
ck "setup: tls secret app-tls"    bash -c '[[ $(kubectl -n secure get secret app-tls -o jsonpath="{.type}") == kubernetes.io/tls ]]'
ck "harden: default SA no token"  bash -c '[[ $(kubectl -n secure get sa default -o jsonpath="{.automountServiceAccountToken}") == false ]]'
ck "harden: role reader"          kubectl -n secure get role reader
ck "harden: anon-auth disabled"   bash -c 'grep -q "anonymous-auth=false" /etc/kubernetes/manifests/kube-apiserver.yaml'
ck "system: seccomp-pod RuntimeDefault" bash -c '[[ $(kubectl -n secure get pod seccomp-pod -o jsonpath="{.spec.securityContext.seccompProfile.type}") == RuntimeDefault ]]'
ck "micro: PSS restricted label"  bash -c '[[ $(kubectl get ns secure -o jsonpath="{.metadata.labels.pod-security\.kubernetes\.io/enforce}") == restricted ]]'
ck "micro: sandboxed pod gvisor"  bash -c '[[ $(kubectl -n secure get pod sandboxed -o jsonpath="{.spec.runtimeClassName}") == gvisor ]]'
ck "supply: sbom generated"       test -s /root/sbom.json

echo "----"; printf '%d passed, %d failed\n' "$pass" "$fail"; [[ $fail -eq 0 ]]
