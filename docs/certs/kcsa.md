# KCSA — Kubernetes and Cloud Native Security Associate

**Lab:** any Kubernetes lab; `cks` (`mklab up cks`) is the richest for security — `cp1`
carries `trivy`, `kube-bench`, `kubesec`, `etcdctl`; `w1` carries `falco` (eBPF), `runsc`
(gVisor) and AppArmor. Work from the control plane:

```
mklab ssh cks cp1          # kubectl, kube-bench, trivy, kubesec
```

**Official exam:** CNCF certification hub — <https://www.cncf.io/training/certification/>
(retrieved 2026-12-12; open the KCSA entry on
<https://training.linuxfoundation.org/certification/> for the authoritative weighted
domains). Multiple-choice. KCSA covers the **Overview of Cloud Native Security**,
**Kubernetes Cluster Component Security** (API server, etcd, kubelet, controller manager,
scheduler, CoreDNS), **Kubernetes Security Fundamentals** (RBAC, Pod Security, secrets,
network policy), the **Kubernetes Threat Model**, **Platform Security** (supply chain,
images, admission) and **Compliance and Security Frameworks** (CIS, the 4Cs, threat
modelling).

KCSA is a **knowledge** exam; the `cks` lab lets you see each control in action (the
hands-on depth is the CKS exam — see [cks.md](cks.md)).

**How to use this file:** explore the controls, then confirm the tooling is present:

```
mklab ssh cks root@cp1 'bash -s' < docs/certs/verify/kcsa.sh
```

---

## Cluster component security

*Secure the API server, etcd, kubelet; the control-plane threat surface.* **Tour.** Run
`kube-bench` (CIS benchmark) and read the API-server findings; inspect
`/etc/kubernetes/manifests/kube-apiserver.yaml`.

## Security fundamentals

*RBAC, Pod Security Admission, secrets, network policy, ServiceAccounts.* **Tour.**
`kubectl auth can-i --list`, inspect PSA namespace labels, apply a default-deny
NetworkPolicy, look at a Secret's encoding (and why encryption-at-rest matters).

## Threat model and platform security

*The 4Cs (Cloud, Cluster, Container, Code), supply-chain, image scanning, admission.*
**Tour.** Scan an image with `trivy image`, score a manifest with `kubesec`, discuss
admission controllers and signing.

## Compliance and frameworks

*CIS Benchmarks, NIST, threat modelling (STRIDE), the shared-responsibility model.* **Tour.**
Map `kube-bench` output to CIS controls; describe where each 4C control lives in this lab.

```bash
kube-bench run --targets master | head
trivy image nginx:latest --severity HIGH,CRITICAL | head
kubesec scan /path/to/pod.yaml
```

---

## Verification

`docs/certs/verify/kcsa.sh` confirms the cluster is reachable and the security tooling
(kube-bench, trivy, kubesec, falco) is available to explore. Read-only.

```
mklab ssh cks root@cp1 'bash -s' < docs/certs/verify/kcsa.sh
```
