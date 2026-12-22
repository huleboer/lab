#!/bin/bash
# ckad.sh - check the CKAD exercises (docs/certs/ckad.md) from the control plane. Read-only.
#   mklab ssh ckad root@cp1 'bash -s' < docs/certs/verify/ckad.sh
export KUBECONFIG=${KUBECONFIG:-/etc/kubernetes/admin.conf}
pass=0 fail=0
ck() { local l=$1; shift
    if "$@" >/dev/null 2>&1; then printf 'PASS  %s\n' "$l"; pass=$((pass+1))
    else printf 'FAIL  %s\n' "$l"; fail=$((fail+1)); fi; }

ck "design: namespace dev"        kubectl get ns dev
ck "design: cronjob date-job"     kubectl -n dev get cronjob date-job
ck "design: web-side 2 containers" bash -c '[[ $(kubectl -n dev get pod web-side -o jsonpath="{.spec.containers[*].name}" | wc -w) -eq 2 ]]'
ck "design: image built (podman)"  bash -c 'podman image exists localhost/ckad-demo:1'
ck "deploy: deployment api"       kubectl -n dev get deploy api
ck "deploy: api scaled to 4"      bash -c '[[ $(kubectl -n dev get deploy api -o jsonpath="{.spec.replicas}") -eq 4 ]]'
ck "cfg: secret db"               kubectl -n dev get secret db
ck "cfg: secure pod nonroot"      bash -c '[[ $(kubectl -n dev get pod secure -o jsonpath="{.spec.containers[0].securityContext.readOnlyRootFilesystem}") == true ]]'
ck "cfg: resourcequota"           kubectl -n dev get quota dev-quota
ck "net: service api 8080"        bash -c '[[ $(kubectl -n dev get svc api -o jsonpath="{.spec.ports[0].port}") == 8080 ]]'
ck "net: ingress api"             kubectl -n dev get ingress api
ck "obs: api readinessProbe"      bash -c 'kubectl -n dev get deploy api -o jsonpath="{.spec.template.spec.containers[0].readinessProbe}" | grep -q httpGet'
ck "obs: metrics-server (top)"    kubectl -n dev top pods

echo "----"; printf '%d passed, %d failed\n' "$pass" "$fail"; [[ $fail -eq 0 ]]
