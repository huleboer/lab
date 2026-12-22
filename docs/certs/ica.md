# ICA — Istio Certified Associate

**Lab:** `ica` (`mklab up ica`) — a kubeadm cluster (`cp1` + `w1`, `w2`) with **Istio**
(`istioctl`), **Kiali**, **Jaeger**, the **Bookinfo** sample app, MetalLB and the Gateway
API, plus a standalone VM to practise mesh expansion. Work from `cp1`:

```
mklab ssh ica root@cp1
istioctl version; kubectl get pods -n istio-system
```

Kiali is at `kiali.ica.lab.internal` and Bookinfo at `bookinfo.ica.lab.internal` (add the
host's resolver per [docs/labs.md](../labs.md), or use the IP).

**Official exam objectives:** <https://training.linuxfoundation.org/certification/istio-certified-associate-ica/>
(retrieved 2026-12-12; the ICA curriculum was recently updated). 2 hours. The page lists
both "multiple-choice" and "performance-based" — treat it as hands-on and verify against
the current handbook.

**How to use this file:** do an exercise on `cp1`, then:

```
mklab ssh ica root@cp1 'bash -s' < docs/certs/verify/ica.sh
```

Domains: Traffic Management 35% · Securing Workloads 25% · Installation, Upgrade &
Configuration 20% · Troubleshooting 20%.

---

## Installation, Upgrade & Configuration (20%)

*Install with istioctl or Helm; sidecar or ambient mode; customize the install; upgrade
(canary, in-place).*

**Exercises.** 1) Verify the install and the enabled profile. 2) Label `default` for
sidecar injection and confirm new pods get a 2-container (app + `istio-proxy`) spec.
3) Inspect the `IstioOperator`/revision in use.

```bash
istioctl verify-install
kubectl label namespace default istio-injection=enabled --overwrite
istioctl proxy-status
```

## Traffic Management (35%)

*Ingress/egress; routing; DestinationRules; traffic shifting; external services;
resilience (circuit breaking, outlier detection, timeouts, retries); fault injection.*

**Explanation.** The biggest slice. Bookinfo is deployed — use it. A `VirtualService`
routes; a `DestinationRule` defines subsets and policies; combine them for shifting and
resilience.

**Exercises.** 1) Route all `reviews` traffic to `v1` (VirtualService + DestinationRule
with subsets v1/v2/v3). 2) Shift 80/20 between v1 and v3. 3) Inject a 2s delay fault on
`ratings` for a test user. 4) Add a timeout and retries to the `reviews` route.

```bash
kubectl apply -f - <<'EOF'
apiVersion: networking.istio.io/v1
kind: DestinationRule
metadata: { name: reviews, namespace: default }
spec:
  host: reviews
  subsets: [{ name: v1, labels: { version: v1 } }, { name: v2, labels: { version: v2 } }, { name: v3, labels: { version: v3 } }]
---
apiVersion: networking.istio.io/v1
kind: VirtualService
metadata: { name: reviews, namespace: default }
spec:
  hosts: [reviews]
  http:
    - route: [{ destination: { host: reviews, subset: v1 } }]
      timeout: 2s
      retries: { attempts: 3, perTryTimeout: 1s }
EOF
```

## Securing Workloads (25%)

*Authorization; authentication (mTLS, JWT); secure edge traffic with TLS.*

**Exercises.** 1) Enforce **STRICT** mTLS mesh-wide with a `PeerAuthentication`. 2) An
`AuthorizationPolicy` allowing only `productpage` to call `reviews`. 3) A default
deny-all AuthorizationPolicy in `default`.

```bash
kubectl apply -f - <<'EOF'
apiVersion: security.istio.io/v1
kind: PeerAuthentication
metadata: { name: default, namespace: istio-system }
spec: { mtls: { mode: STRICT } }
---
apiVersion: security.istio.io/v1
kind: AuthorizationPolicy
metadata: { name: reviews-allow-productpage, namespace: default }
spec:
  selector: { matchLabels: { app: reviews } }
  action: ALLOW
  rules: [{ from: [{ source: { principals: ["cluster.local/ns/default/sa/bookinfo-productpage"] } }] }]
EOF
```

## Troubleshooting (20%)

*Troubleshoot configuration, the control plane and the data plane.*

**Exercises.** 1) `istioctl analyze` the namespace for misconfig. 2) Dump a proxy's
config (`istioctl proxy-config routes/clusters/listeners`). 3) Check control-plane health
and proxy sync status.

```bash
istioctl analyze
istioctl proxy-status
istioctl proxy-config routes deploy/productpage-v1 2>/dev/null | head
kubectl -n istio-system logs deploy/istiod | tail
```

---

## Verification

`docs/certs/verify/ica.sh` checks Istio and the exercise objects (read-only):

```
mklab ssh ica root@cp1 'bash -s' < docs/certs/verify/ica.sh
```
