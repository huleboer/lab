# CKA — Certified Kubernetes Administrator

**Lab:** `cka` (`mklab up cka`) — a kubeadm cluster on Ubuntu: `cp1` (control plane) +
`w1`, `w2` (workers), with Calico, metrics-server, local-path storage, Helm, MetalLB,
Traefik and Envoy Gateway. A spare bare VM `w3` (`CKA_SPARE=1`) is there to practise
`kubeadm join` yourself. Work from the control plane, where `kubectl` is configured:

```
mklab ssh cka root@cp1
kubectl get nodes
```

**Official exam objectives:** <https://training.linuxfoundation.org/certification/certified-kubernetes-administrator-cka/>
(retrieved 2026-12-12; exam on Kubernetes v1.37, which this lab installs). Online,
proctored, performance-based, 2 hours. Set up your aliases first — on the exam every
second counts:

```bash
alias k=kubectl
export do='--dry-run=client -o yaml'      # k create deploy x --image=nginx $do > d.yaml
source <(kubectl completion bash); complete -o default -F __start_kubectl k
```

**How to use this file:** do an exercise on `cp1`, then run the checker:

```
mklab ssh cka root@cp1 'bash -s' < docs/certs/verify/cka.sh
```

Domains: Troubleshooting 30% · Cluster Architecture, Installation & Configuration 25% ·
Services & Networking 20% · Workloads & Scheduling 15% · Storage 10%.

---

## Cluster Architecture, Installation & Configuration (25%)

*RBAC; prepare infrastructure; create/manage clusters with kubeadm; cluster lifecycle;
HA control plane; Helm and Kustomize; extension interfaces (CNI/CSI/CRI); CRDs and
operators.*

**Explanation.** You install and upgrade clusters with `kubeadm`, and control access with
**RBAC** (`Role`/`ClusterRole` + `RoleBinding`/`ClusterRoleBinding` bound to users or
`ServiceAccounts`). Know `kubeadm upgrade plan/apply`, draining a node
(`kubectl drain`/`uncordon`), and `helm install`.

**Exercises.** 1) Create namespace `ops`, a ServiceAccount `deployer` in it, a Role that
allows get/list/watch/create/delete on `deployments` and `pods`, and bind it to the SA.
2) Join the spare node `w3` to the cluster (if `CKA_SPARE=1`). 3) Drain `w2`, then
uncordon it.

```bash
kubectl create namespace ops
kubectl -n ops create serviceaccount deployer
kubectl -n ops create role deployer --verb=get,list,watch,create,delete \
  --resource=deployments.apps,pods
kubectl -n ops create rolebinding deployer --role=deployer --serviceaccount=ops:deployer
# 2  on cp1: get the join command, run it on w3
kubeadm token create --print-join-command        # then run the output on w3 (as root)
# 3
kubectl drain w2 --ignore-daemonsets --delete-emptydir-data && kubectl uncordon w2
```

## Workloads & Scheduling (15%)

*Deployments, rolling updates and rollbacks; ConfigMaps and Secrets; autoscaling;
self-healing primitives; Pod admission and scheduling (limits, node affinity).*

**Exercises.** 1) Deployment `web` (image `nginx:1.27`, 3 replicas) in `ops`; roll it to
`nginx:1.29`; then roll back. 2) ConfigMap `app-cfg` with `COLOR=blue`, consumed as an
env var by a pod. 3) An HPA on `web` targeting 50% CPU, 2–6 replicas (metrics-server is
installed).

```bash
kubectl -n ops create deployment web --image=nginx:1.27 --replicas=3
kubectl -n ops set image deployment/web nginx=nginx:1.29
kubectl -n ops rollout status deployment/web
kubectl -n ops rollout undo deployment/web
kubectl -n ops create configmap app-cfg --from-literal=COLOR=blue
kubectl -n ops set resources deployment/web --requests=cpu=100m    # HPA needs requests
kubectl -n ops autoscale deployment web --cpu-percent=50 --min=2 --max=6
```

## Services & Networking (20%)

*Pod connectivity; NetworkPolicies; ClusterIP/NodePort/LoadBalancer and endpoints;
Gateway API for ingress; Ingress controllers; CoreDNS.*

**Explanation.** MetalLB gives `LoadBalancer` services a real IP; Traefik is the Ingress
controller; Envoy Gateway serves the Gateway API. Calico enforces `NetworkPolicy`.

**Exercises.** 1) Expose `web` as a `NodePort` service `web-np` on port 80. 2) A default-
deny-ingress NetworkPolicy in `ops`, then allow ingress to `web` from pods labelled
`role=client`. 3) Resolve `web-np.ops.svc.cluster.local` from a throwaway pod (CoreDNS).

```bash
kubectl -n ops expose deployment web --name=web-np --type=NodePort --port=80
kubectl -n ops apply -f - <<'EOF'
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: { name: default-deny-ingress, namespace: ops }
spec: { podSelector: {}, policyTypes: [Ingress] }
EOF
kubectl -n ops apply -f - <<'EOF'
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: { name: allow-client-to-web, namespace: ops }
spec:
  podSelector: { matchLabels: { app: web } }
  policyTypes: [Ingress]
  ingress: [{ from: [{ podSelector: { matchLabels: { role: client } } }] }]
EOF
kubectl -n ops run t --rm -it --image=busybox:1.36 --restart=Never -- \
  nslookup web-np.ops.svc.cluster.local
```

## Storage (10%)

*StorageClasses and dynamic provisioning; volume types, access modes, reclaim policies;
PVs and PVCs.*

**Exercise.** Create a PVC `data` (1Gi, RWO) using the `local-path` StorageClass, and a
pod that mounts it at `/data`; confirm the PVC goes `Bound`.

```bash
kubectl -n ops apply -f - <<'EOF'
apiVersion: v1
kind: PersistentVolumeClaim
metadata: { name: data, namespace: ops }
spec:
  accessModes: [ReadWriteOnce]
  storageClassName: local-path
  resources: { requests: { storage: 1Gi } }
EOF
kubectl -n ops run pvpod --image=busybox:1.36 --restart=Never \
  --overrides='{"spec":{"containers":[{"name":"c","image":"busybox:1.36","command":["sleep","3600"],"volumeMounts":[{"name":"d","mountPath":"/data"}]}],"volumes":[{"name":"d","persistentVolumeClaim":{"claimName":"data"}}]}}'
```

## Troubleshooting (30%)

*Clusters and nodes; cluster components; resource usage; container output streams;
services and networking.*

**Explanation.** The biggest slice. Know where the static-pod manifests live
(`/etc/kubernetes/manifests`), how to read the kubelet (`journalctl -u kubelet`), node
conditions (`kubectl describe node`), events (`kubectl get events -A`), and
`kubectl top` (metrics-server). Many tasks are "component X is down, fix it".

**Exercises.** 1) Break the API server by editing its static-pod manifest (e.g. a bad
flag), watch it fail, then fix it and confirm the cluster recovers. 2) A pod is
`CrashLoopBackOff`; read its logs and previous logs. 3) Show node and pod resource
usage.

```bash
# 1  cp /etc/kubernetes/manifests/kube-apiserver.yaml /root/ (back it up) then edit;
#    kubelet restarts the static pod. Revert to recover: cp /root/kube-apiserver.yaml back.
kubectl logs <pod> -n <ns> --previous
kubectl top nodes; kubectl top pods -A
kubectl get events -A --sort-by=.lastTimestamp | tail
```

---

## Verification

`docs/certs/verify/cka.sh` checks the exercise state (read-only) on `cp1`:

```
mklab ssh cka root@cp1 'bash -s' < docs/certs/verify/cka.sh
```
