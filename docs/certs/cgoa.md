# CGOA — Certified GitOps Associate

**Lab:** `platform` (`mklab up platform`) — the GitOps toolchain: **Argo CD** and **Flux**
both installed, with **Gitea** as the Git server (the single source of truth). Work from
the control plane:

```
mklab ssh platform cp1          # kubectl, argocd, flux
```

**Official exam:** CNCF certification hub — <https://www.cncf.io/training/certification/>
(retrieved 2026-12-12; open the CGOA entry for the authoritative, weighted domain list).
Multiple-choice. CGOA is **tool-agnostic**: it tests GitOps **principles** (declarative,
versioned, pulled automatically, continuously reconciled), terminology, related practices
(CI/CD, IaC, observability) and the tooling landscape — not one product.

**How to use this file:** practise the principles with both tools, then run the check:

```
mklab ssh platform root@cp1 'bash -s' < docs/certs/verify/cgoa.sh
```

---

## GitOps principles and terminology

The four principles (from the OpenGitOps project): the desired state is **declarative**,
**versioned and immutable** (Git), **pulled automatically**, and **continuously
reconciled**. Be able to explain *drift*, *reconciliation*, *desired vs actual state*, and
*pull vs push* deployment.

**Exercise.** Commit a manifest change in Gitea and watch a controller reconcile the
cluster back to the committed state (and revert a manual `kubectl edit` as drift).

## Reconciliation with a pull-based agent

**Exercise (Argo CD).** An auto-sync Application with self-heal: edit the live object,
confirm Argo CD reverts it.

**Exercise (Flux).** Create a `GitRepository` + `Kustomization` pointing at Gitea and
confirm Flux reconciles it.

```bash
flux create source git lab --url=http://gitea-http.gitea.svc:3000/<repo>.git --branch=main
flux create kustomization lab --source=lab --path=./k8s --prune=true --interval=1m
flux get kustomizations
```

## Related practices

CI vs CD, infrastructure as code, policy as code, progressive delivery, observability and
how they relate to GitOps. **Exercise.** Describe where Kyverno (policy), Argo Rollouts
(progressive delivery) and Prometheus (observability) fit around the GitOps loop in this
lab.

---

## Verification

`docs/certs/verify/cgoa.sh` confirms Argo CD, Flux and Gitea are running and that you have
a reconciling source (an Argo Application or a Flux Kustomization). Read-only.

```
mklab ssh platform root@cp1 'bash -s' < docs/certs/verify/cgoa.sh
```
