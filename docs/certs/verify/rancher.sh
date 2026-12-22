#!/bin/bash
# rancher.sh - check the SUSE Rancher (SCA) exercises (docs/certs/rancher.md) on cp1.
# Read-only.
#   mklab ssh rancher root@cp1 'bash -s' < docs/certs/verify/rancher.sh
export KUBECONFIG=${KUBECONFIG:-/etc/rancher/rke2/rke2.yaml}
export PATH="$PATH:/var/lib/rancher/rke2/bin:/usr/local/bin"
pass=0 fail=0
ck() { local l=$1; shift
    if "$@" >/dev/null 2>&1; then printf 'PASS  %s\n' "$l"; pass=$((pass+1))
    else printf 'FAIL  %s\n' "$l"; fail=$((fail+1)); fi; }

ck "RKE2 nodes Ready"          bash -c 'kubectl get nodes --no-headers 2>/dev/null | grep -qw Ready'
ck "rancher (cattle-system)"   bash -c 'kubectl -n cattle-system get pods --no-headers 2>/dev/null | grep -q Running'
ck "fleet installed"           bash -c 'kubectl get ns cattle-fleet-system >/dev/null 2>&1 || kubectl -n fleet-system get pods >/dev/null 2>&1'
ck "a management cluster CR"   bash -c 'kubectl get clusters.management.cattle.io -A --no-headers 2>/dev/null | grep -q .'
ck "an etcd snapshot exists"   bash -c 'ls /var/lib/rancher/rke2/server/db/snapshots/ 2>/dev/null | grep -q . || rke2 etcd-snapshot ls >/dev/null 2>&1'
ck "rancher-backup installed"  bash -c 'kubectl get ns cattle-resources-system >/dev/null 2>&1 || kubectl get crd backups.resources.cattle.io >/dev/null 2>&1'

echo "----"; printf '%d passed, %d failed\n' "$pass" "$fail"
echo "(Fleet, rancher-backup and downstream clusters appear once you have set them up.)"
[[ $fail -eq 0 ]]
