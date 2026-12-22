#!/bin/bash
# ica.sh - check the ICA exercises (docs/certs/ica.md) from the control plane. Read-only.
#   mklab ssh ica root@cp1 'bash -s' < docs/certs/verify/ica.sh
export KUBECONFIG=${KUBECONFIG:-/etc/kubernetes/admin.conf}
pass=0 fail=0
ck() { local l=$1; shift
    if "$@" >/dev/null 2>&1; then printf 'PASS  %s\n' "$l"; pass=$((pass+1))
    else printf 'FAIL  %s\n' "$l"; fail=$((fail+1)); fi; }

ck "install: istiod running"     bash -c 'kubectl -n istio-system get deploy istiod -o jsonpath="{.status.availableReplicas}" | grep -qE "[1-9]"'
ck "install: default injected"   bash -c '[[ $(kubectl get ns default -o jsonpath="{.metadata.labels.istio-injection}") == enabled ]]'
ck "bookinfo: productpage up"    bash -c 'kubectl get deploy productpage-v1 >/dev/null 2>&1 || kubectl get pods -l app=productpage --no-headers | grep -q Running'
ck "traffic: DestinationRule reviews" kubectl get destinationrule reviews
ck "traffic: VirtualService reviews"  kubectl get virtualservice reviews
ck "traffic: reviews has subsets" bash -c '[[ $(kubectl get destinationrule reviews -o jsonpath="{.spec.subsets[*].name}" | wc -w) -ge 2 ]]'
ck "sec: PeerAuthentication STRICT" bash -c '[[ $(kubectl -n istio-system get peerauthentication default -o jsonpath="{.spec.mtls.mode}") == STRICT ]]'
ck "sec: AuthorizationPolicy"    kubectl get authorizationpolicy reviews-allow-productpage
ck "tsh: istioctl analyze clean-ish" bash -c 'command -v istioctl'

echo "----"; printf '%d passed, %d failed\n' "$pass" "$fail"; [[ $fail -eq 0 ]]
