#!/bin/bash
# ckne.sh - check the CKNE exercises (docs/certs/ckne.md) from the control plane. Read-only.
#   mklab ssh ckne root@cp1 'bash -s' < docs/certs/verify/ckne.sh
export KUBECONFIG=${KUBECONFIG:-/etc/kubernetes/admin.conf}
pass=0 fail=0
ck() { local l=$1; shift
    if "$@" >/dev/null 2>&1; then printf 'PASS  %s\n' "$l"; pass=$((pass+1))
    else printf 'FAIL  %s\n' "$l"; fail=$((fail+1)); fi; }

ck "cni: cilium pods ready"      bash -c 'kubectl -n kube-system get pods -l k8s-app=cilium --no-headers | grep -q Running'
ck "cni: kube-proxy replacement" bash -c 'kubectl -n kube-system get cm cilium-config -o jsonpath="{.data.kube-proxy-replacement}" | grep -qiE "true|strict"'
ck "cni: multus NADs present"    bash -c 'kubectl get network-attachment-definitions -A 2>/dev/null | grep -q .'
ck "svc: deployment web"         kubectl get deploy web
ck "svc: web is LoadBalancer"    bash -c '[[ $(kubectl get svc web -o jsonpath="{.spec.type}") == LoadBalancer ]]'
ck "svc: web got external IP"    bash -c 'kubectl get svc web -o jsonpath="{.status.loadBalancer.ingress[0].ip}" | grep -qE "[0-9]+\.[0-9]+"'
ck "svc: CoreDNS running"        bash -c 'kubectl -n kube-system get deploy coredns -o jsonpath="{.status.availableReplicas}" | grep -qE "[1-9]"'
ck "traffic: gateway web-gw"     kubectl get gateway web-gw
ck "traffic: httproute web"      kubectl get httproute web
ck "sec: cilium L7 policy"       kubectl get ciliumnetworkpolicy web-l7
ck "obs: hubble relay"           bash -c 'kubectl -n kube-system get pods -l k8s-app=hubble-relay --no-headers 2>/dev/null | grep -q Running'

echo "----"; printf '%d passed, %d failed\n' "$pass" "$fail"; [[ $fail -eq 0 ]]
