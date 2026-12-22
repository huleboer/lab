# CNPA — Certified Cloud Native Platform Engineering Associate

**Lab:** `platform` (`mklab up platform`) — a kubeadm cluster (`cp1` + `w1`, `w2`) built
as an internal developer platform: **Argo CD / Rollouts / Workflows / Events**, **Flux**,
**Kyverno**, **Crossplane**, **Gitea**, cert-manager and the **kube-prometheus-stack**,
behind the Gateway API. The same lab also serves [CAPA](capa.md), [CGOA](cgoa.md),
[KCA](kca.md) and CNPE. Work from `cp1`:

```
mklab ssh platform root@cp1
kubectl get pods -A | grep -E 'argocd|flux|kyverno|crossplane|gitea|monitoring'
```

**Official exam objectives:** <https://training.linuxfoundation.org/certification/certified-cloud-native-platform-engineering-associate-cnpa/>
(retrieved 2026-12-12). Multiple-choice, 90 minutes, beginner level, no prerequisites.
Because it is knowledge-based, the "exercises" below are a guided tour of the platform —
seeing each concept running is the best way to study.

**How to use this file:** explore on `cp1`, then run the component check:

```
mklab ssh platform root@cp1 'bash -s' < docs/certs/verify/cnpa.sh
```

Domains: Platform Engineering Core Fundamentals 36% · Platform Observability, Security &
Conformance 20% · Continuous Delivery & Platform Engineering 16% · Platform APIs &
Provisioning Infrastructure 12% · IDPs & Developer Experience 8% · Measuring your
Platform 8%.

---

## Platform Engineering Core Fundamentals (36%)

*Declarative resource management; DevOps practices; app environments & infrastructure;
platform architecture & capabilities; goals/objectives/approaches; CI fundamentals;
continuous delivery and GitOps.*

**Explore.** 1) Open **Gitea** and the repos it hosts (the platform's source of truth).
2) In **Argo CD**, look at an `Application` and its sync status — this is declarative,
Git-driven delivery. 3) Note how an app's desired state lives in Git, not in `kubectl`.

```bash
kubectl -n argocd get applications
kubectl -n argocd get pods
argocd app list 2>/dev/null || true     # if the argocd CLI is installed
```

## Platform Observability, Security & Conformance (20%)

*Traces/metrics/logs/events; secure service communication; policy engines; Kubernetes
security essentials; security in CI/CD.*

**Explore.** 1) **Prometheus/Grafana** (kube-prometheus-stack) — run a PromQL query.
2) **Kyverno** as the policy engine — read an installed `ClusterPolicy` and try to create
a pod that violates it (e.g. a policy requiring labels or disallowing `latest`).

```bash
kubectl get clusterpolicy
kubectl -n monitoring get pods | grep -E 'prometheus|grafana'
kubectl run bad --image=nginx:latest --dry-run=server 2>&1 | head   # Kyverno may block/warn
```

## Continuous Delivery & Platform Engineering (16%)

*CI pipelines; incident response; CI/CD relationship; GitOps basics & workflows; GitOps
for app environments.*

**Explore.** 1) **Flux** — list `Kustomization` and `GitRepository` resources and watch a
reconcile. 2) **Argo Workflows** — look at a workflow template (CI-style pipeline).

```bash
flux get kustomizations 2>/dev/null || kubectl -n flux-system get kustomizations
kubectl -n argocd get applications -o wide
```

## Platform APIs & Provisioning Infrastructure (12%)

*The reconciliation loop; CRDs for self-service; infra provisioning from Kubernetes; the
Operator pattern.*

**Explore.** 1) **Crossplane** — list the installed providers and any `Composition`/XRD
(these extend the K8s API to provision infrastructure). 2) Note how a CRD + controller
implements the reconcile loop.

```bash
kubectl get providers.pkg.crossplane.io 2>/dev/null
kubectl get xrd,composition 2>/dev/null
kubectl api-resources | grep -iE 'crossplane|argo|kyverno' | head
```

## IDPs & Developer Experience (8%) · Measuring your Platform (8%)

*Self-service access; API-driven service catalogs; developer portals; AI/ML in
automation. Platform efficiency; DORA metrics.*

**Study.** These are conceptual. Relate them to the lab: Gitea + Argo CD give
self-service GitOps; a portal (Backstage) is the [cba](cba.md) lab; **DORA metrics**
(deployment frequency, lead time, change-fail rate, MTTR) are the standard way to measure
a platform — know the four by heart.

---

## Verification

`docs/certs/verify/cnpa.sh` confirms the platform's components are running (it does not
test exercises — this exam is knowledge-based):

```
mklab ssh platform root@cp1 'bash -s' < docs/certs/verify/cnpa.sh
```
