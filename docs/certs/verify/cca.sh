#!/bin/bash
# cca.sh - check Cilium + CCA exercises (docs/certs/cca.md) on the ckne cluster. Read-only.
#   mklab ssh ckne root@cp1 'bash -s' < docs/certs/verify/cca.sh
export KUBECONFIG=${KUBECONFIG:-/etc/kubernetes/admin.conf}
pass=0 fail=0
ck() { local l=$1; shift
    if "$@" >/dev/null 2>&1; then printf 'PASS  %s\n' "$l"; pass=$((pass+1))
    else printf 'FAIL  %s\n' "$l"; fail=$((fail+1)); fi; }

ck "cilium pods running"       bash -c 'kubectl -n kube-system get pods -l k8s-app=cilium --no-headers 2>/dev/null | grep -q Running'
ck "kube-proxy replacement"    bash -c 'kubectl -n kube-system exec ds/cilium -c cilium-agent -- cilium status 2>/dev/null | grep -i "KubeProxyReplacement" | grep -qiE "True|Strict"'
ck "hubble relay running"      bash -c 'kubectl -n kube-system get pods -l k8s-app=hubble-relay --no-headers 2>/dev/null | grep -q Running'
ck "gateway-api CRDs"          bash -c 'kubectl get crd gateways.gateway.networking.k8s.io >/dev/null 2>&1'
ck "a CiliumNetworkPolicy"     bash -c 'kubectl get ciliumnetworkpolicies -A --no-headers 2>/dev/null | grep -q .'
ck "a LB-IPAM pool"            bash -c 'kubectl get ciliumloadbalancerippools --no-headers 2>/dev/null | grep -q .'

echo "----"; printf '%d passed, %d failed\n' "$pass" "$fail"; [[ $fail -eq 0 ]]
