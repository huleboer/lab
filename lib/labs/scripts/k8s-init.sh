# k8s-init.sh - kubeadm init on the first control plane node, then the CNI.
#   POD_CIDR        e.g. 10.244.0.0/16
#   CNI             calico (default; enforces NetworkPolicy) or cilium
#   CALICO_VERSION  e.g. v3.33.1
#   cilium: CILIUM_VERSION (chart), CILIUM_CLI_VERSION, HUBBLE_VERSION,
#           CILIUM_KPR (1 = kube-proxy replacement, needed for its Gateway API),
#           GATEWAY_API_VERSION
#   LAB_USER        gets ~/.kube/config
export KUBECONFIG=/etc/kubernetes/admin.conf
CNI=${CNI:-calico}
if [[ ! -f $KUBECONFIG ]]; then
    log "kubeadm init"
    skip=()
    [[ $CNI == cilium && ${CILIUM_KPR:-1} == 1 ]] && skip=(--skip-phases=addon/kube-proxy)
    kubeadm init --pod-network-cidr="$POD_CIDR" --control-plane-endpoint="$(hostname -f):6443" \
        --node-name "$(hostname -s)" --upload-certs "${skip[@]}"
fi
user_kubeconfig "$KUBECONFIG"

case $CNI in
calico)
    if ! kubectl -n kube-system get ds calico-node &>/dev/null; then
        log "Calico $CALICO_VERSION"
        retry 3 curl -fsSL -o /root/calico.yaml \
            "https://raw.githubusercontent.com/projectcalico/calico/$CALICO_VERSION/manifests/calico.yaml"
        sed -i "s|# - name: CALICO_IPV4POOL_CIDR|- name: CALICO_IPV4POOL_CIDR|; s|#   value: \"192.168.0.0/16\"|  value: \"$POD_CIDR\"|" /root/calico.yaml
        grep -q "value: \"$POD_CIDR\"" /root/calico.yaml || fail "couldn't set the pod CIDR in calico.yaml"
        kubectl apply -f /root/calico.yaml >/dev/null
    fi ;;
cilium)
    install_helm
    kpr=false gw=false
    if [[ ${CILIUM_KPR:-1} == 1 ]]; then
        kpr=true gw=true
        gateway_api_crds "$GATEWAY_API_VERSION"     # before Cilium, which looks for them at start
    fi
    helm_repo cilium https://helm.cilium.io
    # cni.exclusive=false: leave other CNI configs alone (Multus); L2 announcements and
    # LB IPAM give LoadBalancer services an address in the lab network
    helm status -n kube-system cilium &>/dev/null || {
        log "Cilium $CILIUM_VERSION (kube-proxy replacement: $kpr)"
        retry 3 helm install cilium cilium/cilium --version "$CILIUM_VERSION" -n kube-system \
            --set kubeProxyReplacement=$kpr \
            --set k8sServiceHost="$(ip -4 route get 1.1.1.1 | awk '{for (i = 1; i < NF; i++) if ($i == "src") print $(i + 1)}')" \
            --set k8sServicePort=6443 \
            --set ipam.mode=kubernetes \
            --set operator.replicas=1 \
            --set hubble.relay.enabled=true --set hubble.ui.enabled=true \
            --set gatewayAPI.enabled=$gw \
            --set l2announcements.enabled=true --set externalIPs.enabled=true \
            --set k8sClientRateLimit.qps=20 --set k8sClientRateLimit.burst=40 \
            --set cni.exclusive=false >/dev/null
    }
    command -v cilium >/dev/null || { log "cilium CLI $CILIUM_CLI_VERSION"
        u=https://github.com/cilium/cilium-cli/releases/download/$CILIUM_CLI_VERSION/cilium-linux-amd64.tar.gz
        install_bin cilium "$u" "$u.sha256sum"; }
    command -v hubble >/dev/null || { log "hubble CLI $HUBBLE_VERSION"
        u=https://github.com/cilium/hubble/releases/download/$HUBBLE_VERSION/hubble-linux-amd64.tar.gz
        install_bin hubble "$u" "$u.sha256sum"; }
    ;;
*) fail "unknown CNI $CNI" ;;
esac
wait_for 600 "$(hostname -s) Ready" sh -c "kubectl get node $(hostname -s) | grep -qw Ready"
log "control plane is up"
