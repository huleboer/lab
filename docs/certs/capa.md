# CAPA — Certified Argo Project Associate

**Lab:** `platform` (`mklab up platform`) — a kubeadm cluster with the **whole Argo
project** installed: Argo CD, Argo Rollouts, Argo Workflows and Argo Events, plus Gitea as
the Git server. Work from the control plane:

```
mklab ssh platform cp1          # kubectl, argocd, kubectl argo rollouts, argo, flux
```

**Official exam:** CNCF certification hub — <https://www.cncf.io/training/certification/>
(retrieved 2026-12-12; open the CAPA entry for the authoritative, weighted domain list).
Multiple-choice, pre-professional. CAPA covers all four Argo projects: **Argo CD**
(GitOps/CD), **Argo Rollouts** (progressive delivery), **Argo Workflows** (workflow
engine) and **Argo Events** (event-driven automation), plus core Kubernetes concepts the
Argo tools build on.

**How to use this file:** explore each tool, then run the component check:

```
mklab ssh platform root@cp1 'bash -s' < docs/certs/verify/capa.sh
```

---

## Argo CD (GitOps continuous delivery)

*Applications, sync/health, sync policies, projects, the app-of-apps pattern.*

**Exercises.** 1) Create an **Application** from a Gitea repo path and sync it. 2) Make it
**auto-sync** with self-heal and prune. 3) Inspect sync/health status.

```bash
argocd login "$ARGOCD_IP" --username admin --password "$(lab-passwords | awk '/argocd/{print $2}')" --insecure
argocd app create guestbook --repo http://gitea-http.gitea.svc:3000/<repo>.git \
  --path k8s --dest-server https://kubernetes.default.svc --dest-namespace default
argocd app set guestbook --sync-policy automated --self-heal --auto-prune
```

## Argo Rollouts (progressive delivery)

*Canary and blue-green strategies, analysis, promotion.*

**Exercise.** Deploy a **Rollout** with a canary strategy (steps + pauses) and promote it.

```bash
kubectl argo rollouts get rollout <name> --watch
kubectl argo rollouts promote <name>
```

## Argo Workflows

*DAG/steps templates, parameters, artifacts.*

**Exercise.** Submit a two-step **Workflow** (a DAG) and watch it complete.

```bash
argo submit --watch - <<'EOF'
apiVersion: argoproj.io/v1alpha1
kind: Workflow
metadata: { generateName: hello- }
spec:
  entrypoint: main
  templates:
  - name: main
    steps: [[{name: a, template: echo}], [{name: b, template: echo}]]
  - name: echo
    container: { image: alpine, command: [echo], args: ["hi"] }
EOF
```

## Argo Events

*EventSources, Sensors, EventBus, triggers.*

**Exercise.** The lab ships the `default` **EventBus**. Create an EventSource (e.g. a
calendar/webhook) and a Sensor that triggers a Workflow.

---

## Verification

`docs/certs/verify/capa.sh` confirms all four Argo projects are running and that you have
created an Application, a Rollout and a Workflow. Read-only.

```
mklab ssh platform root@cp1 'bash -s' < docs/certs/verify/capa.sh
```
