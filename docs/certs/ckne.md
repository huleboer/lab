# CKNE — Certified Kubernetes Network Engineer

**Lab:** `ckne` (`mklab up ckne`) — a kubeadm cluster (`cp1` + `w1`, `w2`) running
**Cilium** as the CNI **without kube-proxy**, with **Hubble** (flow observability), the
**Gateway API**, Cilium **LB IPAM** for LoadBalancer services, and **Multus** for extra
pod interfaces (a second data network, `CKNE_DATA_NET`). Work from `cp1`:

```
mklab ssh ckne root@cp1
kubectl get nodes; cilium status
```

**Official exam objectives:** <https://training.linuxfoundation.org/certification/certified-kubernetes-network-engineer-ckne/>
(retrieved 2026-12-12). Performance-based, 120 minutes, in a Linux remote desktop;
CKA-level skills required. (CKNE joins the Golden Kubestronaut requirements from
2027-02-15.) The same lab also fits **CCA** (Cilium Certified Associate, multiple-choice)
— see [cca.md](cca.md) when added.

**How to use this file:** do an exercise on `cp1`, then:

```
mklab ssh ckne root@cp1 'bash -s' < docs/certs/verify/ckne.sh
```

Domains: Service Networking and DNS 25% · Network Security and Policy 25% · Advanced
Traffic Management 20% · Core Infrastructure and CNI 15% · Observability 15%.

---

## Core Infrastructure and CNI (15%)

*Install and configure CNI plugins; IPAM and Pod CIDR allocation; the CNI in this lab is
Cilium, kube-proxy-less.*

**Exercises.** 1) Inspect Cilium's health and config: `cilium status`, confirm
kube-proxy replacement is on. 2) Show the pod CIDR per node and the Cilium IP pool.
3) Attach a second interface to a pod via a **Multus** NetworkAttachmentDefinition on the
data network.

```bash
cilium status
cilium config view | grep -i kube-proxy
kubectl get ciliumnodes -o custom-columns=NAME:.metadata.name,CIDR:.spec.ipam.podCIDRs
kubectl get network-attachment-definitions -A
```

## Service Networking and DNS (25%)

*ClusterIP/NodePort/LoadBalancer services, endpoints; CoreDNS; LoadBalancer IPs come from
Cilium LB IPAM.*

**Exercises.** 1) A Deployment `web` + a `LoadBalancer` service; confirm it gets an
external IP from the Cilium pool. 2) Resolve the service through CoreDNS from a test pod.
3) Create a headless service and inspect its EndpointSlices.

```bash
kubectl create deployment web --image=nginx:1.29 --replicas=2
kubectl expose deployment web --type=LoadBalancer --port=80
kubectl get svc web -o wide        # EXTERNAL-IP should fill in from LB IPAM
kubectl run t --rm -it --image=busybox:1.36 --restart=Never -- nslookup web.default.svc.cluster.local
```

## Advanced Traffic Management (20%)

*Gateway API; routing; L7 traffic.*

**Exercises.** 1) Create a `Gateway` and an `HTTPRoute` that routes `/` to the `web`
service. 2) Add a header-based route split (canary) to a second backend.

```bash
kubectl apply -f - <<'EOF'
apiVersion: gateway.networking.k8s.io/v1
kind: Gateway
metadata: { name: web-gw, namespace: default }
spec:
  gatewayClassName: cilium
  listeners: [{ name: http, protocol: HTTP, port: 80, allowedRoutes: { namespaces: { from: Same } } }]
---
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata: { name: web, namespace: default }
spec:
  parentRefs: [{ name: web-gw }]
  rules: [{ backendRefs: [{ name: web, port: 80 }] }]
EOF
```

## Network Security and Policy (25%)

*Restrict traffic with network policies; manage TLS certs for the Gateway API.*

**Exercises.** 1) A Kubernetes `NetworkPolicy` default-deny-ingress in a namespace.
2) A richer **CiliumNetworkPolicy** allowing only L7 HTTP GET to `web`. 3) Terminate TLS
on the Gateway with a certificate secret.

```bash
kubectl apply -f - <<'EOF'
apiVersion: cilium.io/v2
kind: CiliumNetworkPolicy
metadata: { name: web-l7, namespace: default }
spec:
  endpointSelector: { matchLabels: { app: web } }
  ingress:
    - toPorts: [{ ports: [{ port: "80", protocol: TCP }], rules: { http: [{ method: GET, path: "/" }] } }]
EOF
```

## Observability (15%)

*Flow and traffic observability — Hubble here.*

**Exercises.** 1) Watch live flows with Hubble for the `web` pods. 2) Open the Hubble UI
(`hubble.ckne.lab.internal`). 3) Find dropped packets caused by a NetworkPolicy.

```bash
cilium hubble enable 2>/dev/null; hubble status 2>/dev/null
hubble observe --namespace default --pod web --last 20
hubble observe --verdict DROPPED --last 20
```

---

## Verification

`docs/certs/verify/ckne.sh` checks Cilium, the services/policies and Hubble (read-only):

```
mklab ssh ckne root@cp1 'bash -s' < docs/certs/verify/ckne.sh
```
