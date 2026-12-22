# CKAD — Certified Kubernetes Application Developer

**Lab:** `ckad` (`mklab up ckad`) — a kubeadm cluster on Ubuntu: `cp1` + `w1`, with
metrics-server, local-path storage, Helm, Podman (to build images), MetalLB, Traefik
and Envoy Gateway. Work from `cp1`:

```
mklab ssh ckad root@cp1
kubectl get nodes
```

**Official exam objectives:** <https://training.linuxfoundation.org/certification/certified-kubernetes-application-developer-ckad/>
(retrieved 2026-12-12; exam on Kubernetes v1.37, which this lab installs). Online,
proctored, performance-based, 2 hours. Set up aliases (see [cka.md](cka.md)); the
`$do` dry-run trick to scaffold YAML fast is especially useful here.

**How to use this file:** do an exercise on `cp1`, then run:

```
mklab ssh ckad root@cp1 'bash -s' < docs/certs/verify/ckad.sh
```

Domains: Application Environment, Configuration and Security 25% · Application Design and
Build 20% · Application Deployment 20% · Services and Networking 20% · Application
Observability and Maintenance 15%.

---

## Application Design and Build (20%)

*Define/build/modify container images; choose the right workload resource (Deployment,
DaemonSet, CronJob…); multi-container Pod patterns (sidecar, init); persistent and
ephemeral volumes.*

**Exercises.** 1) A CronJob `date-job` running `busybox date` every minute. 2) A Pod
`web-side` with an `nginx` main container and a busybox **sidecar** that tails a shared
`emptyDir` log. 3) Build an image with Podman on `cp1` (`podman build`) from a tiny
Dockerfile and run it as a Pod via the local containerd? (keep it simple — just build
and verify the image exists locally).

```bash
kubectl create namespace dev
kubectl -n dev create cronjob date-job --image=busybox:1.36 --schedule='* * * * *' -- date
kubectl -n dev apply -f - <<'EOF'
apiVersion: v1
kind: Pod
metadata: { name: web-side, namespace: dev }
spec:
  volumes: [{ name: logs, emptyDir: {} }]
  containers:
    - { name: web, image: nginx:1.29, volumeMounts: [{ name: logs, mountPath: /var/log/nginx }] }
    - { name: side, image: busybox:1.36, command: ["sh","-c","tail -F /var/log/nginx/access.log"],
        volumeMounts: [{ name: logs, mountPath: /var/log/nginx }] }
EOF
printf 'FROM busybox:1.36\nCMD ["echo","hi"]\n' > /root/Dockerfile
podman build -t localhost/ckad-demo:1 /root
```

## Application Deployment (20%)

*Deployment strategies (blue/green, canary); Deployments and rolling updates; Helm to
deploy existing packages; Kustomize.*

**Exercises.** 1) Manage a deployment `api` (`hashicorp/http-echo`) with **Kustomize**,
using an overlay to set 4 replicas; apply it. 2) Roll `api` to a new image and watch the
rollout. 3) A **canary**: a second deployment `api-canary` with 1 replica sharing the
service's label selector, so the service load-balances across both.

```bash
# 1  scaffold a CLEAN manifest with --dry-run (never round-trip a live object into
#    Kustomize - its resourceVersion/status cause apply conflicts), then overlay replicas
mkdir -p /root/k
kubectl create deployment api --image=hashicorp/http-echo --replicas=3 \
  --dry-run=client -o yaml -- /http-echo -text=stable > /root/k/api.yaml
cat > /root/k/kustomization.yaml <<'EOF'
namespace: dev
resources: [api.yaml]
replicas: [{ name: api, count: 4 }]
EOF
kubectl apply -k /root/k
kubectl -n dev rollout status deployment/api
# 2
kubectl -n dev set image deployment/api http-echo=hashicorp/http-echo:1.0 && \
  kubectl -n dev rollout status deployment/api
```

## Application Environment, Configuration and Security (25%)

*CRDs/Operators; authn/authz/admission; requests/limits/quotas; ConfigMaps; Secrets;
ServiceAccounts; SecurityContexts and capabilities.*

**Exercises.** 1) Secret `db` with `password=s3cret`, mounted as env `DB_PASSWORD` in a
pod. 2) A pod with a SecurityContext running as user 1000, read-only root filesystem,
dropping all capabilities. 3) A ResourceQuota in `dev` limiting pods to 10 and 2Gi memory.

```bash
kubectl -n dev create secret generic db --from-literal=password=s3cret
kubectl -n dev apply -f - <<'EOF'
apiVersion: v1
kind: Pod
metadata: { name: secure, namespace: dev }
spec:
  securityContext: { runAsUser: 1000, runAsNonRoot: true }
  containers:
    - name: c
      image: busybox:1.36
      command: ["sh","-c","sleep 3600"]
      securityContext: { readOnlyRootFilesystem: true, capabilities: { drop: ["ALL"] } }
      env:
        - name: DB_PASSWORD
          valueFrom: { secretKeyRef: { name: db, key: password } }
EOF
kubectl -n dev create quota dev-quota --hard=pods=10,requests.memory=2Gi
```

## Services and Networking (20%)

*NetworkPolicies; provide and troubleshoot access via services; Ingress rules.*

**Exercises.** 1) Expose `api` as a ClusterIP service on port 8080→5678. 2) A Traefik
Ingress routing `api.dev.example.com` to it. 3) A default-deny-ingress NetworkPolicy in
`dev` (see [cka.md](cka.md) for the YAML).

```bash
kubectl -n dev expose deployment api --name=api --port=8080 --target-port=5678
kubectl -n dev apply -f - <<'EOF'
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata: { name: api, namespace: dev }
spec:
  rules:
    - host: api.dev.example.com
      http: { paths: [{ path: /, pathType: Prefix,
             backend: { service: { name: api, port: { number: 8080 } } } }] }
EOF
```

## Application Observability and Maintenance (15%)

*API deprecations; probes and health checks; CLI monitoring; container logs; debugging.*

**Exercise.** Add a `readinessProbe` (HTTP GET `/` on 5678) and a `livenessProbe` to
`api`, and read a pod's logs and `kubectl top`.

```bash
kubectl -n dev set probe deployment/api --readiness --liveness --get-url=http://:5678/ \
  2>/dev/null || kubectl -n dev patch deployment api --type=json -p='[{"op":"add","path":"/spec/template/spec/containers/0/readinessProbe","value":{"httpGet":{"path":"/","port":5678}}}]'
kubectl -n dev logs deploy/api | tail
kubectl -n dev top pods
```

---

## Verification

```
mklab ssh ckad root@cp1 'bash -s' < docs/certs/verify/ckad.sh
```
