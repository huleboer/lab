# rancher.sh - cert-manager and Rancher on RKE2, with RKE2's own Helm controller
# (HelmChart resources in the server's manifests directory): no helm binary needed.
#   RANCHER_HOSTNAME  e.g. rancher.rancher.lab.internal (must resolve to the nodes)
#   RANCHER_PASSWORD  bootstrap password for the first login (as admin)
#   RANCHER_VERSION   chart version, empty = newest stable
#   RANCHER_REPLICAS  3 for HA
#   CERT_MANAGER_VERSION  e.g. v1.21.3, empty = newest
export PATH=$PATH:/var/lib/rancher/rke2/bin KUBECONFIG=/etc/rancher/rke2/rke2.yaml
dir=/var/lib/rancher/rke2/server/manifests
umask 077
cat > "$dir/lab-cert-manager.yaml" <<X
apiVersion: helm.cattle.io/v1
kind: HelmChart
metadata:
  name: cert-manager
  namespace: kube-system
spec:
  repo: https://charts.jetstack.io
  chart: cert-manager
  version: "${CERT_MANAGER_VERSION:-}"
  targetNamespace: cert-manager
  createNamespace: true
  valuesContent: |-
    crds:
      enabled: true
X
log "cert-manager: waiting for it to run"
wait_for 900 "cert-manager" kubectl -n cert-manager rollout status deploy/cert-manager-webhook --timeout=10s

cat > "$dir/lab-rancher.yaml" <<X
apiVersion: helm.cattle.io/v1
kind: HelmChart
metadata:
  name: rancher
  namespace: kube-system
spec:
  repo: https://releases.rancher.com/server-charts/stable
  chart: rancher
  version: "${RANCHER_VERSION:-}"
  targetNamespace: cattle-system
  createNamespace: true
  valuesContent: |-
    hostname: $RANCHER_HOSTNAME
    replicas: $RANCHER_REPLICAS
    bootstrapPassword: "$RANCHER_PASSWORD"
X
log "Rancher: waiting for it to run (10-20 minutes)"
wait_for 1800 "the rancher deployment" kubectl -n cattle-system rollout status deploy/rancher --timeout=10s
wait_for 900 "https://$RANCHER_HOSTNAME" curl -skf "https://$RANCHER_HOSTNAME/healthz"
log "Rancher is up: https://$RANCHER_HOSTNAME"
