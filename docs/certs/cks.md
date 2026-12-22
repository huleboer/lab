# CKS — Certified Kubernetes Security Specialist

**Lab:** `cks` (`mklab up cks`) — a kubeadm cluster on Ubuntu (`cp1` + `w1`) with the CKS
toolset already installed: **Falco** (runtime detection), **gVisor** (`runsc`, sandboxed
containers via a RuntimeClass), **AppArmor**, **Trivy** (image/fs scanning), **kube-bench**
(CIS) and **kubesec** (manifest scoring). Work from `cp1`:

```
mklab ssh cks root@cp1
kubectl get nodes
```

**Official exam objectives:** <https://training.linuxfoundation.org/certification/certified-kubernetes-security-specialist-cks/>
(retrieved 2026-12-12; exam on Kubernetes v1.37). You must already hold the
[CKA](cka.md). Online, proctored, performance-based, 2 hours.

**How to use this file:** do an exercise on `cp1` (some run on `w1`), then:

```
mklab ssh cks root@cp1 'bash -s' < docs/certs/verify/cks.sh
```

Domains: Minimize Microservice Vulnerabilities 20% · Supply Chain Security 20% ·
Monitoring, Logging and Runtime Security 20% · Cluster Setup 15% · Cluster Hardening
15% · System Hardening 10%.

---

## Cluster Setup (15%)

*NetworkPolicies to restrict cluster-level access; CIS benchmark (kube-bench) on etcd/
kubelet/kubedns/kubeapi; Ingress with TLS; protect node metadata/endpoints; verify
platform binaries.*

**Exercises.** 1) Run `kube-bench` against the control plane and read the FAILs. 2) A
default-deny-ingress NetworkPolicy in a new namespace `secure`. 3) Create a TLS secret
and an Ingress that terminates TLS for `app.secure.example.com`.

```bash
kube-bench run --targets master 2>/dev/null | grep -E '\[FAIL\]' | head
kubectl create namespace secure
kubectl -n secure apply -f - <<'EOF'
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata: { name: default-deny-ingress, namespace: secure }
spec: { podSelector: {}, policyTypes: [Ingress] }
EOF
openssl req -x509 -newkey rsa:2048 -nodes -days 365 -subj /CN=app.secure.example.com \
  -keyout /tmp/t.key -out /tmp/t.crt
kubectl -n secure create secret tls app-tls --cert=/tmp/t.crt --key=/tmp/t.key
```

## Cluster Hardening (15%)

*RBAC to minimize exposure; cautious ServiceAccounts (disable defaults, least
privilege); restrict API access; upgrade Kubernetes.*

**Exercises.** 1) In `secure`, stop the `default` ServiceAccount from auto-mounting its
token. 2) A ServiceAccount `reader` with a Role allowing only `get`/`list` on `pods`.
3) Confirm anonymous access to the API server is off (`--anonymous-auth=false` is the
default to check in the apiserver manifest).

```bash
kubectl -n secure patch serviceaccount default \
  -p '{"automountServiceAccountToken": false}'
kubectl -n secure create serviceaccount reader
kubectl -n secure create role reader --verb=get,list --resource=pods
kubectl -n secure create rolebinding reader --role=reader --serviceaccount=secure:reader
grep anonymous-auth /etc/kubernetes/manifests/kube-apiserver.yaml
```

## System Hardening (10%)

*Minimize host OS footprint; least-privilege IAM; minimize external network access;
kernel hardening with AppArmor and seccomp.*

**Exercises.** 1) Run a pod with the `RuntimeDefault` seccomp profile. 2) Load an
AppArmor profile on `w1` and run a pod confined by it (K8s 1.30+ uses the
`appArmorProfile` field in the securityContext).

```bash
kubectl -n secure apply -f - <<'EOF'
apiVersion: v1
kind: Pod
metadata: { name: seccomp-pod, namespace: secure }
spec:
  securityContext: { seccompProfile: { type: RuntimeDefault } }
  containers: [{ name: c, image: busybox:1.36, command: ["sh","-c","sleep 3600"] }]
EOF
# AppArmor: load a profile on w1 (apparmor_parser), then set in the pod:
#   securityContext: { appArmorProfile: { type: Localhost, localhostProfile: <name> } }
```

## Minimize Microservice Vulnerabilities (20%)

*Pod Security Standards; manage secrets; isolation (multi-tenancy, sandboxed containers);
Pod-to-Pod encryption (Cilium/Istio).*

**Explanation.** Enforce **Pod Security Standards** with the namespace label
`pod-security.kubernetes.io/enforce=restricted`. Run untrusted workloads sandboxed with
**gVisor** via a `RuntimeClass` (`runsc`). (Pod-to-Pod encryption needs Cilium/Istio;
this lab runs Calico, so study that topic in the [ckne](ckne.md)/[ica](ica.md) labs.)

**Exercises.** 1) Label `secure` to enforce the `restricted` PSS. 2) Create a
`RuntimeClass` `gvisor` (handler `runsc`) and run a pod with it. 3) A Secret consumed as
a file (not env), mounted read-only.

```bash
kubectl label namespace secure pod-security.kubernetes.io/enforce=restricted --overwrite
kubectl apply -f - <<'EOF'
apiVersion: node.k8s.io/v1
kind: RuntimeClass
metadata: { name: gvisor }
handler: runsc
EOF
kubectl -n secure run sandboxed --image=busybox:1.36 --restart=Never \
  --overrides='{"spec":{"runtimeClassName":"gvisor","containers":[{"name":"c","image":"busybox:1.36","command":["sh","-c","sleep 3600"],"securityContext":{"allowPrivilegeEscalation":false,"runAsNonRoot":true,"runAsUser":1000,"capabilities":{"drop":["ALL"]},"seccompProfile":{"type":"RuntimeDefault"}}}]}}'
```

## Supply Chain Security (20%)

*Minimize base image footprint; understand your supply chain (SBOM, CI/CD, registries);
secure it (permitted registries, sign/validate); static analysis of workloads and images
(Kubesec, KubeLinter).*

**Exercises.** 1) Scan an image with **Trivy** and read the HIGH/CRITICAL CVEs. 2) Score
a pod manifest with **kubesec**. 3) Generate an SBOM for an image with Trivy.

```bash
trivy image --severity HIGH,CRITICAL nginx:1.29
kubesec scan /dev/stdin <<'EOF'
apiVersion: v1
kind: Pod
metadata: { name: p }
spec: { containers: [{ name: c, image: nginx }] }
EOF
trivy image --format spdx-json -o /root/sbom.json nginx:1.29
```

## Monitoring, Logging and Runtime Security (20%)

*Behavioral analytics to detect malicious activity; detect threats; investigate attack
phases; container immutability at runtime; Kubernetes audit logs.*

**Exercises.** 1) Confirm **Falco** is running and trigger a rule (e.g. `shell in a
container`) by exec'ing into a pod, then find the alert. 2) Enforce immutability:
a pod with `readOnlyRootFilesystem: true`. 3) Enable API server **audit logging** with a
policy that logs metadata for all requests.

```bash
systemctl status falco* --no-pager | head       # or: journalctl -u falco -f
kubectl -n secure exec -it seccomp-pod -- sh -c 'echo hi'   # then look for the Falco alert
journalctl -t falco --no-pager | tail
# Audit: write /etc/kubernetes/audit-policy.yaml, add --audit-policy-file and
# --audit-log-path flags (+ a hostPath volume) to kube-apiserver.yaml.
```

---

## Verification

`docs/certs/verify/cks.sh` checks state and tool availability on `cp1` (read-only):

```
mklab ssh cks root@cp1 'bash -s' < docs/certs/verify/cks.sh
```
