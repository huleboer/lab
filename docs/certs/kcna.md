# KCNA — Kubernetes and Cloud Native Associate

**Lab:** any Kubernetes lab; the smallest is `ckad` (`mklab up ckad`) — a kubeadm cluster
(`cp1` + `w1`). Work from the control plane:

```
mklab ssh ckad cp1          # kubectl, k, helm
```

**Official exam:** <https://training.linuxfoundation.org/certification/kubernetes-cloud-native-associate/>
(retrieved 2026-12-12). Multiple-choice, online proctored. Domains and weights:

| Domain | Weight |
|---|---|
| Kubernetes Fundamentals | 44% |
| Container Orchestration | 28% |
| Cloud Native Application Delivery | 16% |
| Cloud Native Architecture | 12% |

KCNA is a **knowledge** exam — this lab is a place to *see* the concepts rather than
something to configure to pass. Each section below is a guided tour.

**How to use this file:** explore with `kubectl`, then confirm the lab is ready:

```
mklab ssh ckad root@cp1 'bash -s' < docs/certs/verify/kcna.sh
```

---

## Kubernetes fundamentals (44%)

*API primitives, Pods, workloads (Deployment/ReplicaSet/StatefulSet/DaemonSet/Job),
Services, namespaces, config (ConfigMap/Secret), the scheduler, kubelet/API server/etcd.*

**Tour.** `kubectl api-resources`, `kubectl get pods -A`, `kubectl explain deployment.spec`,
`kubectl get componentstatuses`, create a Deployment and expose it as a Service.

## Container orchestration (28%)

*Container runtimes and the CRI, networking (CNI) and the Service/DNS model, storage (PV/PVC,
CSI), security basics (RBAC, SecurityContext), observability.*

**Tour.** `kubectl get nodes -o wide`, inspect the CNI pods, `kubectl get sc,pv,pvc -A`,
`kubectl auth can-i --list`.

## Cloud native application delivery (16%)

*GitOps, CI/CD, Helm/package management, the delivery pipeline.*

**Tour.** `helm list -A`, discuss how a Deployment rollout works (`kubectl rollout`).

## Cloud native architecture (12%)

*Autoscaling, serverless, open standards, the CNCF landscape, roles and personas.*

**Tour.** Explain where Prometheus, containerd, CoreDNS, Helm (all CNCF projects) sit in
this cluster.

---

## Verification

`docs/certs/verify/kcna.sh` confirms the cluster is reachable and the fundamental objects
are observable (it is a knowledge exam, so there is nothing to "solve"). Read-only.

```
mklab ssh ckad root@cp1 'bash -s' < docs/certs/verify/kcna.sh
```
