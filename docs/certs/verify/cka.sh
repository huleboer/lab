#!/bin/bash
# cka.sh - check the CKA exercises (docs/certs/cka.md) from the control plane. Read-only.
#   mklab ssh cka root@cp1 'bash -s' < docs/certs/verify/cka.sh
export KUBECONFIG=${KUBECONFIG:-/etc/kubernetes/admin.conf}
pass=0 fail=0
ck() { local l=$1; shift
    if "$@" >/dev/null 2>&1; then printf 'PASS  %s\n' "$l"; pass=$((pass+1))
    else printf 'FAIL  %s\n' "$l"; fail=$((fail+1)); fi; }
jp() { kubectl "$@" 2>/dev/null; }   # helper

ck "arch: namespace ops"         kubectl get ns ops
ck "arch: sa deployer"           kubectl -n ops get sa deployer
ck "arch: role deployer"         kubectl -n ops get role deployer
ck "arch: rolebinding deployer"  kubectl -n ops get rolebinding deployer
ck "arch: all nodes Ready"       bash -c '! kubectl get nodes --no-headers | grep -qvw Ready'
ck "wl: deployment web"          kubectl -n ops get deploy web
ck "wl: web replicas available"  bash -c '[[ $(kubectl -n ops get deploy web -o jsonpath="{.status.availableReplicas}") -ge 1 ]]'
ck "wl: configmap app-cfg=blue"  bash -c '[[ $(kubectl -n ops get cm app-cfg -o jsonpath="{.data.COLOR}") == blue ]]'
ck "wl: hpa on web"              kubectl -n ops get hpa web
ck "net: service web-np NodePort" bash -c '[[ $(kubectl -n ops get svc web-np -o jsonpath="{.spec.type}") == NodePort ]]'
ck "net: default-deny-ingress"   kubectl -n ops get netpol default-deny-ingress
ck "net: allow-client-to-web"    kubectl -n ops get netpol allow-client-to-web
ck "net: CoreDNS running"        bash -c 'kubectl -n kube-system get deploy coredns -o jsonpath="{.status.availableReplicas}" | grep -qE "[1-9]"'
ck "storage: local-path SC"      kubectl get storageclass local-path
ck "storage: pvc data Bound"     bash -c '[[ $(kubectl -n ops get pvc data -o jsonpath="{.status.phase}") == Bound ]]'
ck "tsh: metrics-server (top)"   kubectl top nodes

echo "----"; printf '%d passed, %d failed\n' "$pass" "$fail"; [[ $fail -eq 0 ]]
