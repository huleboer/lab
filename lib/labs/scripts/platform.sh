# platform.sh - on the control plane: platform engineering tools, each from its
# project's release manifests or official helm chart, with its CLI on cp1.
#   PARTS  any of: argocd argo-rollouts argo-workflows argo-events flux kyverno
#          crossplane cert-manager prometheus gitea
#   versions: ARGOCD_VERSION ARGO_ROLLOUTS_VERSION ARGO_WORKFLOWS_VERSION
#             ARGO_EVENTS_VERSION FLUX_VERSION KYVERNO_CHART KYVERNO_VERSION
#             CROSSPLANE_CHART CERT_MANAGER_CHART PROMETHEUS_CHART GITEA_CHART
#   addresses (MetalLB): ARGOCD_IP GITEA_IP GRAFANA_IP PROMETHEUS_IP WORKFLOWS_IP
#   GITEA_HOST  name for Gitea's URLs
export KUBECONFIG=/etc/kubernetes/admin.conf
gh=https://github.com
apply() { retry 3 kubectl apply --server-side --force-conflicts "$@" >/dev/null; }
ns() { kubectl get ns "$1" &>/dev/null || kubectl create ns "$1" >/dev/null; }
# a part is done when its last Deployment is there (not its namespace: a run may stop half way)
has() { kubectl -n "$1" get deploy "$2" &>/dev/null; }
for p in $PARTS; do
    case $p in
    argocd)
        if ! has argocd argocd-server; then
            log "Argo CD $ARGOCD_VERSION"
            ns argocd
            apply -n argocd -f "https://raw.githubusercontent.com/argoproj/argo-cd/$ARGOCD_VERSION/manifests/install.yaml"
        fi
        lb_service argocd argocd-server "$ARGOCD_IP"
        command -v argocd >/dev/null || install_bin argocd \
            "$gh/argoproj/argo-cd/releases/download/$ARGOCD_VERSION/argocd-linux-amd64" \
            "$gh/argoproj/argo-cd/releases/download/$ARGOCD_VERSION/cli_checksums.txt"
        kubectl -n argocd rollout status deploy/argocd-server --timeout=600s >/dev/null
        ;;
    argo-rollouts)
        if ! has argo-rollouts argo-rollouts; then
            log "Argo Rollouts $ARGO_ROLLOUTS_VERSION"
            ns argo-rollouts
            apply -n argo-rollouts -f "$gh/argoproj/argo-rollouts/releases/download/$ARGO_ROLLOUTS_VERSION/install.yaml"
        fi
        command -v kubectl-argo-rollouts >/dev/null || install_bin kubectl-argo-rollouts \
            "$gh/argoproj/argo-rollouts/releases/download/$ARGO_ROLLOUTS_VERSION/kubectl-argo-rollouts-linux-amd64" \
            "$gh/argoproj/argo-rollouts/releases/download/$ARGO_ROLLOUTS_VERSION/argo-rollouts-checksums.txt"
        ;;
    argo-workflows)
        if ! kubectl -n argo get deploy argo-server -o jsonpath='{.spec.template.spec.containers[0].args}' 2>/dev/null | grep -q auth-mode=server; then
            log "Argo Workflows $ARGO_WORKFLOWS_VERSION (UI without login, workflows run as SA 'workflow')"
            ns argo
            apply -n argo -f "$gh/argoproj/argo-workflows/releases/download/$ARGO_WORKFLOWS_VERSION/install.yaml"
            kubectl -n argo patch deploy argo-server --type=json \
                -p '[{"op":"add","path":"/spec/template/spec/containers/0/args/-","value":"--auth-mode=server"}]' >/dev/null
            # a service account for the workflows' pods (they report their results)
            kubectl apply -f - >/dev/null <<'X'
apiVersion: v1
kind: ServiceAccount
metadata: {name: workflow, namespace: argo}
---
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata: {name: workflow, namespace: argo}
rules:
- apiGroups: [argoproj.io]
  resources: [workflowtaskresults]
  verbs: [create, patch]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata: {name: workflow, namespace: argo}
roleRef: {apiGroup: rbac.authorization.k8s.io, kind: Role, name: workflow}
subjects: [{kind: ServiceAccount, name: workflow, namespace: argo}]
X
            kubectl -n argo patch cm workflow-controller-configmap --type=merge \
                -p '{"data":{"workflowDefaults":"spec:\n  serviceAccountName: workflow\n"}}' >/dev/null
            kubectl -n argo rollout restart deploy/workflow-controller >/dev/null
        fi
        lb_service argo argo-server "$WORKFLOWS_IP"
        command -v argo >/dev/null || install_bin argo \
            "$gh/argoproj/argo-workflows/releases/download/$ARGO_WORKFLOWS_VERSION/argo-linux-amd64.gz" \
            "$gh/argoproj/argo-workflows/releases/download/$ARGO_WORKFLOWS_VERSION/argo-workflows-cli-checksums.txt"
        ;;
    argo-events)
        if ! kubectl -n argo-events get eventbus default &>/dev/null; then
            log "Argo Events $ARGO_EVENTS_VERSION (EventBus 'default', JetStream)"
            ns argo-events
            apply -n argo-events -f "$gh/argoproj/argo-events/releases/download/$ARGO_EVENTS_VERSION/install.yaml"
            kubectl -n argo-events rollout status deploy/controller-manager --timeout=600s >/dev/null
            apply -f - <<'X'
apiVersion: argoproj.io/v1alpha1
kind: EventBus
metadata: {name: default, namespace: argo-events}
spec:
  jetstream: {version: latest}
X
        fi
        ;;
    flux)
        if ! has flux-system kustomize-controller; then
            log "Flux $FLUX_VERSION"
            apply -f "$gh/fluxcd/flux2/releases/download/$FLUX_VERSION/install.yaml"
        fi
        command -v flux >/dev/null || install_bin flux \
            "$gh/fluxcd/flux2/releases/download/$FLUX_VERSION/flux_${FLUX_VERSION#v}_linux_amd64.tar.gz" \
            "$gh/fluxcd/flux2/releases/download/$FLUX_VERSION/flux_${FLUX_VERSION#v}_checksums.txt"
        ;;
    kyverno)
        helm_repo kyverno https://kyverno.github.io/kyverno
        helm_up kyverno kyverno/kyverno kyverno --version "$KYVERNO_CHART"
        command -v kyverno >/dev/null || install_bin kyverno \
            "$gh/kyverno/kyverno/releases/download/$KYVERNO_VERSION/kyverno-cli_${KYVERNO_VERSION}_linux_x86_64.tar.gz" \
            "$gh/kyverno/kyverno/releases/download/$KYVERNO_VERSION/checksums.txt"
        ;;
    crossplane)
        helm_repo crossplane-stable https://charts.crossplane.io/stable
        helm_up crossplane crossplane-stable/crossplane crossplane-system --version "$CROSSPLANE_CHART"
        ;;
    cert-manager)
        helm_repo jetstack https://charts.jetstack.io
        helm_up cert-manager jetstack/cert-manager cert-manager --version "$CERT_MANAGER_CHART" --set crds.enabled=true
        apply -f - <<'X'
apiVersion: cert-manager.io/v1
kind: ClusterIssuer
metadata: {name: selfsigned}
spec: {selfSigned: {}}
X
        ;;
    prometheus)
        helm_repo prometheus-community https://prometheus-community.github.io/helm-charts
        # pick up every ServiceMonitor/PodMonitor/PrometheusRule, not only the chart's
        helm_up prometheus prometheus-community/kube-prometheus-stack monitoring --version "$PROMETHEUS_CHART" \
            --set prometheus.prometheusSpec.serviceMonitorSelectorNilUsesHelmValues=false \
            --set prometheus.prometheusSpec.podMonitorSelectorNilUsesHelmValues=false \
            --set prometheus.prometheusSpec.ruleSelectorNilUsesHelmValues=false \
            --set prometheus.service.type=LoadBalancer \
            --set-string "prometheus.service.annotations.metallb\.io/loadBalancerIPs=$PROMETHEUS_IP" \
            --set grafana.service.type=LoadBalancer \
            --set-string "grafana.service.annotations.metallb\.io/loadBalancerIPs=$GRAFANA_IP"
        ;;
    gitea)
        ns gitea
        kubectl -n gitea get secret gitea-admin &>/dev/null || kubectl -n gitea create secret generic gitea-admin \
            --from-literal=username=gitea_admin --from-literal=password="$(openssl rand -base64 15)" >/dev/null
        helm_repo gitea-charts https://dl.gitea.com/charts
        # one pod with SQLite: the chart's default PostgreSQL HA and Valkey cluster are too big
        helm_up gitea gitea-charts/gitea gitea --version "$GITEA_CHART" \
            --set postgresql-ha.enabled=false --set postgresql.enabled=false \
            --set valkey-cluster.enabled=false --set valkey.enabled=false \
            --set gitea.config.database.DB_TYPE=sqlite3 \
            --set gitea.config.session.PROVIDER=memory --set gitea.config.cache.ADAPTER=memory \
            --set gitea.config.queue.TYPE=level \
            --set gitea.config.server.DOMAIN="$GITEA_HOST" \
            --set gitea.config.server.ROOT_URL="http://$GITEA_HOST:3000/" \
            --set gitea.admin.existingSecret=gitea-admin \
            --set service.http.type=LoadBalancer \
            --set-string "service.http.annotations.metallb\.io/loadBalancerIPs=$GITEA_IP"
        ;;
    *) fail "unknown part $p" ;;
    esac
done

cat > /usr/local/bin/lab-passwords <<'X'
#!/bin/bash
# lab-passwords - the generated admin passwords of the platform lab
export KUBECONFIG=${KUBECONFIG:-/etc/kubernetes/admin.conf}
s() { kubectl -n "$1" get secret "$2" -o jsonpath="{.data.$3}" 2>/dev/null | base64 -d; }
echo "Argo CD  admin / $(s argocd argocd-initial-admin-secret password)"
echo "Gitea    $(s gitea gitea-admin username) / $(s gitea gitea-admin password)"
echo "Grafana  admin / $(s monitoring prometheus-grafana admin-password)"
X
chmod 755 /usr/local/bin/lab-passwords
log "platform parts: $PARTS (passwords: lab-passwords)"
