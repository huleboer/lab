# k8s-addons.sh - on the control plane: what the exam clusters have besides the CNI.
#   ADDONS  any of:
#     metrics-server  METRICS_SERVER_VERSION    local-path  LOCAL_PATH_VERSION
#     helm, etcd-client, podman (image builds), kubesec  KUBESEC_VERSION
#     gateway-api     GATEWAY_API_VERSION: standard CRDs only
#     metallb         METALLB_VERSION, LB_RANGE (FROM-TO in the lab network): L2 mode
#     cilium-lb       LB_RANGE: Cilium's LB IPAM pool and L2 announcements instead
#     traefik         TRAEFIK_VERSION (chart), INGRESS_IP: Ingress controller, default class
#     envoy-gateway   ENVOY_GATEWAY_VERSION: Gateway API implementation, GatewayClass 'eg'
#     multus          MULTUS_VERSION: thick plugin, for extra pod interfaces
export KUBECONFIG=/etc/kubernetes/admin.conf DEBIAN_FRONTEND=noninteractive
crd_version() { kubectl get crd "$1" -o jsonpath='{.spec.versions[?(@.storage==true)].name}'; }
for a in $ADDONS; do
    case $a in
        metrics-server)
            kubectl -n kube-system get deploy metrics-server &>/dev/null && continue
            log "metrics-server $METRICS_SERVER_VERSION"
            retry 3 kubectl apply -f "https://github.com/kubernetes-sigs/metrics-server/releases/download/$METRICS_SERVER_VERSION/components.yaml" >/dev/null
            # kubeadm's kubelet certificates are self-signed
            kubectl -n kube-system patch deploy metrics-server --type=json \
                -p '[{"op":"add","path":"/spec/template/spec/containers/0/args/-","value":"--kubelet-insecure-tls"}]' >/dev/null
            ;;
        local-path)
            kubectl get sc local-path &>/dev/null && continue
            log "local-path storage class (default)"
            retry 3 kubectl apply -f "https://raw.githubusercontent.com/rancher/local-path-provisioner/$LOCAL_PATH_VERSION/deploy/local-path-storage.yaml" >/dev/null
            kubectl patch sc local-path -p '{"metadata":{"annotations":{"storageclass.kubernetes.io/is-default-class":"true"}}}' >/dev/null
            ;;
        helm) install_helm ;;
        etcd-client)
            command -v etcdctl >/dev/null && continue
            log "etcdctl (Ubuntu etcd-client)"
            retry 3 apt-get -qq install -y etcd-client
            ;;
        podman)
            command -v podman >/dev/null && continue
            log "podman (Ubuntu)"
            retry 3 apt-get -qq install -y podman
            ;;
        kubesec)
            command -v kubesec >/dev/null && continue
            log "kubesec $KUBESEC_VERSION"
            install_bin kubesec "https://github.com/controlplaneio/kubesec/releases/download/$KUBESEC_VERSION/kubesec_linux_amd64.tar.gz" \
                "https://github.com/controlplaneio/kubesec/releases/download/$KUBESEC_VERSION/kubesec_checksums.txt"
            ;;
        gateway-api) gateway_api_crds "$GATEWAY_API_VERSION" ;;
        metallb)
            if ! kubectl get ns metallb-system &>/dev/null; then
                log "MetalLB $METALLB_VERSION (L2, $LB_RANGE)"
                retry 3 kubectl apply -f "https://raw.githubusercontent.com/metallb/metallb/$METALLB_VERSION/config/manifests/metallb-native.yaml" >/dev/null
            fi
            kubectl -n metallb-system wait --for=condition=Available deploy/controller --timeout=300s >/dev/null
            # the webhook answers a little after the controller is Available
            retry 12 kubectl apply -f - >/dev/null <<X
apiVersion: metallb.io/v1beta1
kind: IPAddressPool
metadata: {name: lab, namespace: metallb-system}
spec: {addresses: ["$LB_RANGE"]}
---
apiVersion: metallb.io/v1beta1
kind: L2Advertisement
metadata: {name: lab, namespace: metallb-system}
spec: {ipAddressPools: [lab]}
X
            ;;
        cilium-lb)
            kubectl get ciliumloadbalancerippool lab &>/dev/null && continue
            log "Cilium LB IPAM pool $LB_RANGE and L2 announcements"
            wait_for 300 "Cilium's CRDs" kubectl get crd ciliuml2announcementpolicies.cilium.io
            kubectl apply -f - >/dev/null <<X
apiVersion: cilium.io/$(crd_version ciliumloadbalancerippools.cilium.io)
kind: CiliumLoadBalancerIPPool
metadata: {name: lab}
spec:
  blocks: [{start: "${LB_RANGE%-*}", stop: "${LB_RANGE#*-}"}]
---
apiVersion: cilium.io/$(crd_version ciliuml2announcementpolicies.cilium.io)
kind: CiliumL2AnnouncementPolicy
metadata: {name: lab}
spec:
  loadBalancerIPs: true
  externalIPs: true
X
            ;;
        traefik)
            install_helm; helm_repo traefik https://traefik.github.io/charts
            helm_up traefik traefik/traefik traefik --version "$TRAEFIK_VERSION" \
                --set ingressClass.isDefaultClass=true \
                --set-string "service.annotations.metallb\.io/loadBalancerIPs=$INGRESS_IP" \
                --set-string "service.annotations.lbipam\.cilium\.io/ips=$INGRESS_IP"
            ;;
        envoy-gateway)
            install_helm
            helm_up eg oci://docker.io/envoyproxy/gateway-helm envoy-gateway-system --version "$ENVOY_GATEWAY_VERSION"
            kubectl apply -f - >/dev/null <<X
apiVersion: gateway.networking.k8s.io/v1
kind: GatewayClass
metadata: {name: eg}
spec: {controllerName: gateway.envoyproxy.io/gatewayclass-controller}
X
            ;;
        multus)
            kubectl -n kube-system get ds kube-multus-ds &>/dev/null && continue
            log "Multus $MULTUS_VERSION (thick plugin)"
            retry 3 kubectl apply -f "https://raw.githubusercontent.com/k8snetworkplumbingwg/multus-cni/$MULTUS_VERSION/deployments/multus-daemonset-thick.yml" >/dev/null
            kubectl -n kube-system rollout status ds/kube-multus-ds --timeout=600s >/dev/null
            ;;
        *) fail "unknown addon $a" ;;
    esac
done
log "addons: $ADDONS"
