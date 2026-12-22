# CCA — Cilium Certified Associate

**Lab:** `ckne` (`mklab up ckne`) — a kubeadm cluster running **Cilium** as the CNI
(kube-proxy replacement), with **Hubble** (observability), **Gateway API**, Cilium
**LB IPAM** and **Multus**. Work from the control plane:

```
mklab ssh ckne cp1          # kubectl, cilium, hubble
cilium status
```

**Official exam:** CNCF certification hub — <https://www.cncf.io/training/certification/>
(retrieved 2026-12-12; open the CCA entry for the authoritative, weighted domains).
Multiple-choice. CCA covers **connecting** (Cilium architecture, eBPF basics, the
kube-proxy replacement, routing/datapath), **securing** (network policy, CiliumNetworkPolicy,
identity, encryption) and **observing** (Hubble flows, metrics, service maps) Kubernetes
with Cilium.

**How to use this file:** explore with `cilium`/`hubble`, then:

```
mklab ssh ckne root@cp1 'bash -s' < docs/certs/verify/cca.sh
```

---

## Connecting (architecture & datapath)

*Agent/operator, eBPF, kube-proxy replacement, identities, LB IPAM, Gateway API.*

**Exercises.** 1) `cilium status` and confirm `KubeProxyReplacement: True`. 2) Inspect
endpoints and identities (`cilium endpoint list`). 3) Expose a Service via **LB IPAM** and
a **Gateway** (Gateway API).

## Securing (network policy)

*L3/L4 and L7 policy, default-deny, CiliumNetworkPolicy, clusterwide policy.*

**Exercise.** Apply a default-deny plus an allow `CiliumNetworkPolicy` for one app, and
verify traffic is blocked/allowed as intended.

```yaml
apiVersion: cilium.io/v2
kind: CiliumNetworkPolicy
metadata: { name: allow-web, namespace: default }
spec:
  endpointSelector: { matchLabels: { app: web } }
  ingress:
  - fromEndpoints: [{ matchLabels: { app: client } }]
    toPorts: [{ ports: [{ port: "80", protocol: TCP }] }]
```

## Observing (Hubble)

**Exercises.** 1) `hubble status` and `hubble observe` live flows. 2) Watch a policy
**drop** for traffic your policy denies. 3) Look at the service map / flow metrics.

```bash
hubble observe --verdict DROPPED --last 20
```

---

## Verification

`docs/certs/verify/cca.sh` confirms Cilium is healthy (with kube-proxy replacement),
Hubble is up, the Gateway API CRDs exist and you have a CiliumNetworkPolicy. Read-only.

```
mklab ssh ckne root@cp1 'bash -s' < docs/certs/verify/cca.sh
```
