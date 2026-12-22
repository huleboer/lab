# KCA — Kyverno Certified Associate

**Lab:** `platform` (`mklab up platform`; for just Kyverno, `PLATFORM_PARTS=kyverno`) —
**Kyverno** installed on a kubeadm cluster. Work from the control plane:

```
mklab ssh platform cp1          # kubectl, kyverno
```

**Official exam:** CNCF certification hub — <https://www.cncf.io/training/certification/>
(retrieved 2026-12-12; open the KCA entry for the authoritative, weighted domain list).
Multiple-choice. KCA covers Kyverno **policy types** (validate, mutate, generate,
verifyImages), policy **structure** (rules, match/exclude, patterns, `anyPattern`,
preconditions), **ClusterPolicy vs Policy**, policy **reports**, policy **exceptions**,
and how Kyverno runs (admission webhooks, background scans).

**How to use this file:** write policies, then run the check:

```
mklab ssh platform root@cp1 'bash -s' < docs/certs/verify/kca.sh
```

---

## Validate policies

*Enforce rules; `validationFailureAction: Enforce` vs `Audit`; patterns and preconditions.*

**Exercise.** A `ClusterPolicy` `require-labels` that **enforces** an `app.kubernetes.io/name`
label on Pods. Test that a Pod without it is rejected.

```yaml
apiVersion: kyverno.io/v1
kind: ClusterPolicy
metadata: { name: require-labels }
spec:
  validationFailureAction: Enforce
  rules:
  - name: check-label
    match: { any: [{ resources: { kinds: [Pod] } }] }
    validate:
      message: "label app.kubernetes.io/name is required"
      pattern: { metadata: { labels: { "app.kubernetes.io/name": "?*" } } }
```

## Mutate policies

**Exercise.** A policy that **adds** a default label (or sidecar annotation) to new Pods;
confirm the mutation is applied.

## Generate policies

**Exercise.** A policy that **generates** a default NetworkPolicy (or ConfigMap) into each
new Namespace.

## Reports and exceptions

**Exercise.** 1) Read the **PolicyReport**/`ClusterPolicyReport` for a namespace. 2) Create
a **PolicyException** so one workload is exempt from `require-labels`.

```bash
kubectl get clusterpolicy
kubectl get policyreport -A
kubectl get polex -A        # PolicyException
```

---

## Verification

`docs/certs/verify/kca.sh` confirms Kyverno is running and checks for your validate,
mutate and generate policies plus a policy report. Read-only.

```
mklab ssh platform root@cp1 'bash -s' < docs/certs/verify/kca.sh
```
