# istio.sh - on the control plane: Istio with istioctl (from the release, with its
# samples in /opt/istio-VERSION), the observability addons, and Bookinfo.
#   ISTIO_VERSION  e.g. 1.32.1
#   GATEWAY_IP     address of istio-ingressgateway (MetalLB)
#   KIALI_IP       address for Kiali
#   BOOKINFO       1 = deploy Bookinfo in namespace bookinfo, behind the ingress gateway
export KUBECONFIG=/etc/kubernetes/admin.conf
d=/opt/istio-$ISTIO_VERSION
if [[ ! -x $d/bin/istioctl ]]; then
    log "Istio $ISTIO_VERSION release (istioctl, samples) in $d"
    u=https://github.com/istio/istio/releases/download/$ISTIO_VERSION/istio-$ISTIO_VERSION-linux-amd64.tar.gz
    fetch "$u" /tmp/istio.tar.gz "$u.sha256"
    tar -xzf /tmp/istio.tar.gz -C /opt && rm -f /tmp/istio.tar.gz
fi
ln -sfn "$d/bin/istioctl" /usr/local/bin/istioctl
ln -sfn "$d" /opt/istio
istioctl completion bash > /etc/bash_completion.d/istioctl

cat > /root/istio-operator.yaml <<X
# what this lab installed with 'istioctl install -f' (change and run it again)
apiVersion: install.istio.io/v1alpha1
kind: IstioOperator
spec:
  profile: default
  meshConfig:
    accessLogFile: /dev/stdout
  components:
    ingressGateways:
    - name: istio-ingressgateway
      enabled: true
      k8s:
        serviceAnnotations:
          metallb.io/loadBalancerIPs: "$GATEWAY_IP"
X
if ! kubectl -n istio-system get deploy istiod &>/dev/null; then
    log "istioctl install (profile default, ingress gateway at $GATEWAY_IP)"
    retry 3 istioctl install -y -f /root/istio-operator.yaml >/dev/null
fi
kubectl -n istio-system get deploy kiali &>/dev/null || {
    log "addons: Prometheus, Kiali, Jaeger"
    for a in prometheus kiali jaeger; do kubectl apply -f "$d/samples/addons/$a.yaml" >/dev/null; done
}
lb_service istio-system kiali "$KIALI_IP"
kubectl -n istio-system rollout status deploy/kiali --timeout=600s >/dev/null

if [[ ${BOOKINFO:-1} == 1 ]] && ! kubectl get ns bookinfo &>/dev/null; then
    log "Bookinfo in namespace bookinfo (sidecar injection on)"
    kubectl create ns bookinfo >/dev/null
    kubectl label ns bookinfo istio-injection=enabled >/dev/null
    kubectl -n bookinfo apply -f "$d/samples/bookinfo/platform/kube/bookinfo.yaml" >/dev/null
    kubectl -n bookinfo apply -f "$d/samples/bookinfo/networking/bookinfo-gateway.yaml" >/dev/null
    kubectl -n bookinfo wait --for=condition=Available deploy --all --timeout=900s >/dev/null
fi
[[ ${BOOKINFO:-1} == 1 ]] && wait_for 300 "Bookinfo through the gateway" curl -sf "http://$GATEWAY_IP/productpage"
log "Istio $ISTIO_VERSION is up"
