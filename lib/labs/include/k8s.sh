# shellcheck shell=bash
# include/k8s.sh - kubeadm clusters on Ubuntu for the Kubernetes labs (cka, ckad, cks,
# ckne, ica, platform). Sourced by their lab files. Settings (~/etc/mkvm.local.conf to change):
K8S_VERSION=${K8S_VERSION:-1.37}          # the exams follow the newest minor within weeks
K8S_ISO=${K8S_ISO:-live-server}           # Ubuntu Server ISO (part of its name)
K8S_POD_CIDR=${K8S_POD_CIDR:-10.244.0.0/16}
CALICO_VERSION=${CALICO_VERSION:-v3.33.1}
CILIUM_VERSION=${CILIUM_VERSION:-1.20.5}            # helm chart
CILIUM_CLI_VERSION=${CILIUM_CLI_VERSION:-v0.20.3}
HUBBLE_VERSION=${HUBBLE_VERSION:-v1.20.5}
LOCAL_PATH_VERSION=${LOCAL_PATH_VERSION:-v0.0.38}
METRICS_SERVER_VERSION=${METRICS_SERVER_VERSION:-v0.9.1}
METALLB_VERSION=${METALLB_VERSION:-v0.16.2}
GATEWAY_API_VERSION=${GATEWAY_API_VERSION:-v1.7.0}
TRAEFIK_VERSION=${TRAEFIK_VERSION:-43.2.0}          # helm chart
ENVOY_GATEWAY_VERSION=${ENVOY_GATEWAY_VERSION:-v1.10.1}
MULTUS_VERSION=${MULTUS_VERSION:-v4.3.2}
KUBESEC_VERSION=${KUBESEC_VERSION:-v2.15.0}
K8S_CNI=calico                            # a lab may set cilium (and CILIUM_KPR=0|1)
K8S_LB_RANGE=""                           # a lab sets FROM-TO for LoadBalancer services
K8S_INGRESS_IP=""                         # and the Ingress controller's address in it

# k8s_cluster <control plane> "<workers>" "<addons>"
k8s_cluster() {
    local cp=$1 workers=$2 addons=$3 join
    lab_scripts "$cp $workers" k8s-node.sh K8S_VERSION
    lab_script "$cp" k8s-init.sh POD_CIDR="$K8S_POD_CIDR" CNI="$K8S_CNI" CALICO_VERSION \
        CILIUM_VERSION CILIUM_CLI_VERSION HUBBLE_VERSION CILIUM_KPR="${CILIUM_KPR:-1}" \
        GATEWAY_API_VERSION LAB_USER="$VM_USER"
    join=$(lab_ssh "$cp" kubeadm token create --print-join-command)
    lab_scripts "$workers" k8s-join.sh JOIN="$join"
    lab_ssh "$cp" KUBECONFIG=/etc/kubernetes/admin.conf kubectl wait --for=condition=Ready node --all --timeout=600s >/dev/null
    [[ -z $addons ]] || lab_script "$cp" k8s-addons.sh ADDONS="$addons" LOCAL_PATH_VERSION \
        METRICS_SERVER_VERSION METALLB_VERSION GATEWAY_API_VERSION TRAEFIK_VERSION \
        ENVOY_GATEWAY_VERSION MULTUS_VERSION KUBESEC_VERSION \
        LB_RANGE="$K8S_LB_RANGE" INGRESS_IP="$K8S_INGRESS_IP"
}
