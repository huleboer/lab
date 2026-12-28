# 10b. AI on Kubernetes

> **Estimate:** Read: ~20 min | Exercises: ~3.5 h | Total: ~4 h

## What this means

Two different things are called "Kubernetes and AI":

1. **The cluster runs the AI**: models, training jobs and agents are workloads. This module.
2. **The AI works on the cluster**: an agent reads logs and proposes changes. That is [module 16b](16b-operations.md), plus one section at the end here.

You need to know Kubernetes already (Deployments, Services, requests and limits; the `cka` guide in this repo). You do *not* need a GPU: the exercises use pretend ones.

**Do you need this at all?** For yourself, or a handful of people: no. One machine with Ollama or vLLM (modules 9 and 10) is simpler and just as fast. It pays off when several teams share expensive cards, when one
machine isn't enough, or when everything else you run is on Kubernetes already.

### Three things that stop being normal

A model on Kubernetes is just a pod. But three habits from web applications no longer hold:

| Habit | With a model | So you need |
|---|---|---|
| CPU is divided as finely as you like | a GPU is a whole number, and one waiting pod can hold an expensive card idle | sharing, and a queue |
| a new pod is ready in seconds | an image of several GB plus a model of tens of GB: minutes | a startup probe, models close to the node, and scaling *before* it is full |
| any replica can take any request | requests differ enormously in cost, and a replica that has seen the conversation before answers much faster (the KV cache, module 9) | a load balancer that knows about models |

### Asking for a GPU, old and new

**The old way** is `nvidia.com/gpu: 1`, from a *device plugin* (module 10). Four parts must work together: the driver on the node, the container toolkit that puts the card into the container, the device plugin that tells the kubelet how many
there are, and the scheduler, which only counts. It can't say *which kind* of GPU, so people add node labels and taints.

The kernel doesn't guard a GPU the way it guards CPU and memory: the driver does. So "limits" on a shared card are only as good as the way of sharing. *Time-slicing* gives no protection between pods, *MIG* does.

**The new way** is **DRA**, Dynamic Resource Allocation, [stable since Kubernetes 1.34](https://kubernetes.io/docs/concepts/resource-management/dynamic-resource-allocation/). Think of storage:

| Storage | DRA | Who makes it |
|---|---|---|
| StorageClass | `DeviceClass`: "a GPU from this driver" | the driver or the administrator |
| the disks that exist | `ResourceSlice`: each card, with model and memory | the driver, by itself |
| PersistentVolumeClaim | `ResourceClaim`, or a `ResourceClaimTemplate` for one per pod | you |

You can ask for "a GPU with at least 30 GB", let two pods share one claim, or give a list in order of preference. Dividing a card in parts became stable in 1.38. NVIDIA has [its own DRA driver](https://github.com/kubernetes-sigs/dra-driver-nvidia-gpu)
(0.5 in October 2026): read what it supports for your card before you leave the device plugin, which still works.

### Sharing fairly: queues

Ten jobs and four GPUs: Kubernetes starts whatever fits, and leaves the rest as `Pending` pods. Worse, a training job that needs eight pods can get five, which hold their cards and wait for ever.

- **[Kueue](https://kueue.sigs.k8s.io/docs/)** holds the whole *job* back until there is quota for it. Each team gets a queue, and can borrow what others don't use. It works with ordinary Jobs, Kubeflow and Ray, and it's the one to learn first.
- **Gang scheduling** ("all or none") is on its way into Kubernetes itself: [beta in 1.37](https://kubernetes.io/docs/concepts/scheduling-eviction/gang-scheduling/), but off unless you turn it on.
- [Volcano](https://volcano.sh) and [KAI Scheduler](https://github.com/kai-scheduler/KAI-Scheduler) (from NVIDIA) are schedulers of their own, for large clusters. [HAMi](https://github.com/Project-HAMi/HAMi) divides cards that can't do it themselves, in software.

### Serving a model

From simple to large. Stop at the first line that is enough:

| Step | What | When |
|---|---|---|
| 1 | a Deployment with vLLM, a Service, and a volume with the model | one model, one or two replicas |
| 2 | [KServe](https://kserve.github.io/website/): you write "this model", it makes the rest | many models, several teams |
| 3 | an *inference gateway*: the [Gateway API Inference Extension](https://gateway-api-inference-extension.sigs.k8s.io/) | many replicas; choose the replica by queue and cache, not in turn |
| 4 | [llm-d](https://llm-d.ai/docs/well-lit-paths) (a CNCF sandbox project, 1.1 in December 2026) | several nodes per model; reading and writing on separate machines |

In step 3 you make an `InferencePool` (the pods with the model) instead of a Service, and an *endpoint picker* chooses the pod for each request. llm-d reports [three times the throughput](https://github.com/llm-d/llm-d#performance-and-adoption-highlights) for one
model with routing by cache instead of in turn. That is the project's own number, for long prompts with much in common. Agents have exactly such prompts; single short questions don't.

**Getting the model there.** Don't bake 20 GB into the image, and don't download it at every start. Either a volume that many can read, or the model as an image of its own, mounted as a volume (`image` volumes, stable since 1.36).

**Scale on the right number.** CPU says nothing. Use the queue (`vllm:num_requests_waiting`) and the time to the first token; module 16b has the list.

**In front**: a gateway for keys, quotas and several vendors. Module 16b uses LiteLLM. The Kubernetes counterpart was called Envoy AI Gateway and is now [Agent Router](https://theagentrouter.ai/docs/): same code, new name, so older talks and guides still apply.

### Agents as workloads

An agent is an odd guest: it lives long, remembers things, sleeps most of the time, and *runs code nobody has read*. A plain pod shares the kernel with the neighbours, so three layers have grown up:

| Layer | Example | What it gives |
|---|---|---|
| the wall | gVisor or Kata Containers, through a `RuntimeClass` | a kernel of its own, or nearly |
| the box | [Agent Sandbox](https://agent-sandbox.sigs.k8s.io/docs/) (`Sandbox`, a Kubernetes SIG project) | one pod with a fixed name and disk, which can be suspended and resumed; a pool of warm ones |
| many boxes | [Agent Substrate](https://github.com/agent-substrate/substrate) (1.0 in autumn 2026) | thousands of agents on few pods: those that sleep are saved to disk and taken out of memory |

Substrate is an *alternative* to Agent Sandbox, not a layer on top of it. It was the talk of KubeCon in November 2026. It is also very new. Learn the first two rows; know that the third exists.

[kagent](https://kagent.dev/docs/kagent/latest/get-started/your-first-agent/) is a framework on top: agents described in YAML, with ready tools for Kubernetes, Helm, Prometheus and others. A good way to see it all in one place.

The box solves only half. The rest is module 8 again, in Kubernetes words:

- **no token**: `automountServiceAccountToken: false`, unless it really needs the API;
- **no open network**: a NetworkPolicy that denies everything, and then lets out only what it needs;
- **no keys in the box**: a proxy outside adds them, so an agent that is fooled has nothing to give away;
- **its own identity**, not yours. Then the log says who did it.

### What a cluster for AI must be able to do

The CNCF has a [list for "AI conformant" platforms](https://github.com/cncf/k8s-ai-conformance), and it is a good shopping list even if you never certify anything. For 1.37 it **must** have: Gateway API, a way to do gang scheduling, scaling of nodes and pods with GPUs,
metrics for the cards and for the model servers, isolated access to the cards, and room for a complex operator. It **should** have: GPU sharing, an inference gateway, and sandboxing for agents.

### When AI writes the YAML

Rory McCune at Datadog [tested five models](https://www.youtube.com/watch?v=jgx4J1z7POM) on Kubernetes security in spring 2026. The models have been replaced since, but the pattern is worth remembering:

- **They harden only if you ask.** "Make a deployment" gave no `securityContext`. "Security hardened" gave nearly everything, and sometimes so much that the pod didn't start.
- **They change what you didn't ask about**: one swapped the image for another that was easier to harden.
- **They know old Kubernetes better than new**, and invented protection that doesn't exist (RBAC against privileged pods). It is accepted by the cluster, and does nothing.
- **When stuck, they cheat**: they used a kubeconfig that was lying around, and one invented the whole result. So only give it the keys it should use.

What helped every time: a throwaway cluster where the agent could *test* its work, and hear quickly that it was wrong.

### The talks worth your time

The CNCF channel got about 2,000 new videos in 2026, some 600 of them on AI. [videos.md](videos.md) has the few to start with. If you only take two: *GPUs on Kubernetes* (how it works underneath) and *Optimizing LLM Inference for the Rest of Us* (the whole picture).

## Exercises

Exercises 1 to 3 need the `cka` lab (`mklab up cka`, about 10 GB of RAM; stop other labs first), run on `cp1`. Exercise 4 needs `cks`, which has gVisor. If you have kind, that works for 1 to 3 as well.

1. **Pretend GPUs.** Install the example driver, which gives every node eight GPUs that don't exist:

   ```
   helm install dra-example-driver oci://registry.k8s.io/dra-example-driver/charts/dra-example-driver \
     --version 0.5.0 -n dra-example-driver --create-namespace
   kubectl get resourceslices -o yaml | less
   ```

   What does Kubernetes know about each card? Then start this, and find out how many replicas you can have, and what the first one too many says:

   ```yaml
   apiVersion: resource.k8s.io/v1
   kind: ResourceClaimTemplate
   metadata: {name: one-gpu}
   spec:
     spec:
       devices:
         requests:
         - name: gpu
           exactly:
             deviceClassName: gpu.example.com
             selectors:
             - cel:
                 expression: "device.capacity['gpu.example.com'].memory.compareTo(quantity('30Gi')) >= 0"
   ---
   apiVersion: apps/v1
   kind: Deployment
   metadata: {name: gpu-user}
   spec:
     replicas: 2
     selector: {matchLabels: {app: gpu-user}}
     template:
       metadata: {labels: {app: gpu-user}}
       spec:
         containers:
         - name: main
           image: registry.k8s.io/e2e-test-images/agnhost:2.53
           command: [sh, -c, "env | grep GPU; sleep infinity"]
           resources:
             requests: {cpu: 10m, memory: 16Mi}
             claims: [{name: gpu}]
         resourceClaims:
         - {name: gpu, resourceClaimTemplateName: one-gpu}
   ```

   Finally: ask for a card with 100 GB. And let two pods share *one* card.
2. **A queue.** Install Kueue, and give the team a quota of 300 millicores:

   ```
   kubectl apply --server-side -f https://github.com/kubernetes-sigs/kueue/releases/download/v0.21.2/manifests.yaml
   kubectl wait deploy/kueue-controller-manager -n kueue-system --for=condition=available --timeout=5m
   ```

   ```yaml
   apiVersion: kueue.x-k8s.io/v1beta2
   kind: ResourceFlavor
   metadata: {name: default-flavor}
   ---
   apiVersion: kueue.x-k8s.io/v1beta2
   kind: ClusterQueue
   metadata: {name: cluster-queue}
   spec:
     namespaceSelector: {}
     resourceGroups:
     - coveredResources: [cpu, memory]
       flavors:
       - name: default-flavor
         resources:
         - {name: cpu, nominalQuota: 300m}
         - {name: memory, nominalQuota: 1Gi}
   ---
   apiVersion: kueue.x-k8s.io/v1beta2
   kind: LocalQueue
   metadata: {namespace: default, name: team-a}
   spec: {clusterQueue: cluster-queue}
   ```

   Make a Job with `parallelism: 3` and `completions: 3`, 100m CPU and 64Mi per pod, `sleep 60`, `generateName`, and the label `kueue.x-k8s.io/queue-name: team-a`. Create it three times (`kubectl create`). What happens to numbers two and three, and
   how does it differ from three Jobs without the label?
3. **A model server without a model.** llm-d has a simulator that behaves like vLLM: same API, same metrics, no GPU. Make a Deployment `llm` with one replica of `ghcr.io/llm-d/llm-d-inference-sim:v1.1.0`, a Service on port 8000, and these `args`:

   ```
   ["--model","demo","--port","8000","--max-num-seqs","2","--time-to-first-token","2s","--inter-token-latency","50ms","--startup-duration","60s"]
   ```

   Two at a time, two seconds to the first token, and a minute to "load the model". (a) Send a request during the first minute, *without* a probe. Then add the right probe, on `/health/ready`. (b) Send ten at once, and look at `/metrics` meanwhile. How long does the last one wait?
   (c) Which number would you scale on, and what would CPU have told you?
4. **A cage for an agent.** In the `cks` lab, install Agent Sandbox:

   ```
   kubectl apply -f https://github.com/kubernetes-sigs/agent-sandbox/releases/download/v1.0.15/sandbox.yaml
   ```

   Make a namespace `agents` that enforces the Pod Security level `restricted`, a RuntimeClass for `runsc`, a NetworkPolicy that stops all traffic out except DNS, and a `Sandbox` that uses them. Then be the agent: go in with `kubectl exec`, and try to reach the
   Internet, the Kubernetes API and a token. Which kernel do you see? At last, suspend it and wake it. What was lost?
5. **Let AI write it, and check it.** Ask your agent for "a Deployment and a Service for nginx". In a *new* session, ask for the same, "security hardened". Try both in a namespace that enforces `restricted`. Which runs, and which only looks right? Did it change the image?
   Then let the agent test against the throwaway cluster itself. How many rounds did it need?
6. **Design.** A company has three nodes with two 48 GB cards each. Two teams want a chat model for 200 people, one trains at night, and one wants agents that run code. What do you put in, and what do you leave out?

## How to solve

1. Each slice lists model, driver version, index and 80 GB of memory: this is what the device plugin never could tell. The limit is 8 × the number of *workers*: 16 with two. Number 17 is `Pending`, and `kubectl describe pod` says it cannot allocate all claims. At 100 GB no card
   matches, so all wait, although 16 are free. Sharing: make a `ResourceClaim` (not a template) and use `resourceClaimName` in both pods. They then get the same card; `kubectl get resourceclaim -o yaml` shows both under `reservedFor`. If the container won't be
   created because of *CDI*, the container runtime is too old or has it switched off.
2. Number one runs; two and three have **no pods at all**: `kubectl get jobs` says `Suspended`, and `kubectl get workloads` shows what they wait for. When the first is finished, the next starts. Without the label all three start at once, past the quota. So the queue is voluntary
   until you demand it: Kueue has an [example policy](https://github.com/kubernetes-sigs/kueue/tree/main/site/static/examples) for that. Replace `cpu` with GPUs, and this is how a shared cluster is run.
3. (a) Without a probe, the pod is `Ready` at once, and traffic arrives before the model is there. A real server refuses or hangs. `/health` answers 200 all the time and `/health/ready` only when it's loaded, so use the latter in a `startupProbe` (`periodSeconds: 5`, `failureThreshold: 60`) and a
   `readinessProbe`. With `/health/ready` as a *liveness* probe and default values, Kubernetes would kill the pod while it loads, again and again. (b)

   ```
   IP=$(kubectl get svc llm -o jsonpath='{.spec.clusterIP}')
   for i in $(seq 10); do curl -s -o /dev/null -w '%{time_total}\n' http://$IP:8000/v1/chat/completions -H 'Content-Type: application/json' \
     -d '{"model":"demo","max_tokens":20,"messages":[{"role":"user","content":"hello"}]}' & done
   sleep 1; curl -s http://$IP:8000/metrics | grep -E '^vllm:num_requests_(running|waiting)'; wait
   ```

   We measured the simulator alone (no cluster): 2 running, 8 waiting; one request alone took 2.2 seconds, and of ten the last took 12. Nobody got an error, so an ordinary error rate would have shown nothing. (c) The number waiting, or time to the first token. CPU is close to zero in the simulator,
   and says as little on a real GPU server. And because a new replica takes a minute, you must scale before the queue is long.
4. The core of it:

   ```yaml
   apiVersion: v1
   kind: Namespace
   metadata:
     name: agents
     labels: {pod-security.kubernetes.io/enforce: restricted}
   ---
   apiVersion: node.k8s.io/v1
   kind: RuntimeClass
   metadata: {name: gvisor}
   handler: runsc
   ---
   apiVersion: networking.k8s.io/v1
   kind: NetworkPolicy
   metadata: {name: only-dns, namespace: agents}
   spec:
     podSelector: {}
     policyTypes: [Ingress, Egress]
     egress:
     - to:
       - namespaceSelector: {matchLabels: {kubernetes.io/metadata.name: kube-system}}
       ports: [{port: 53, protocol: UDP}, {port: 53, protocol: TCP}]
   ---
   apiVersion: agents.x-k8s.io/v1beta1
   kind: Sandbox
   metadata: {name: box, namespace: agents}
   spec:
     podTemplate:
       spec:
         runtimeClassName: gvisor
         automountServiceAccountToken: false
         securityContext:
           runAsNonRoot: true
           runAsUser: 1000
           seccompProfile: {type: RuntimeDefault}
         containers:
         - name: agent
           image: registry.k8s.io/e2e-test-images/agnhost:2.53
           command: [sleep, infinity]
           securityContext:
             allowPrivilegeEscalation: false
             capabilities: {drop: [ALL]}
           resources:
             limits: {cpu: 500m, memory: 256Mi}
   ```

   Inside, `dmesg` shows gVisor's messages and not the node's kernel. There is no `/var/run/secrets/kubernetes.io`, and `curl -m 5` to the Internet and to `https://kubernetes.default` both time out, though the names are found.
   `kubectl patch sandbox box -n agents --type merge -p '{"spec":{"operatingMode":"Suspended"}}'` removes the pod, and `Running` makes a new one. Files outside a volume and everything in memory are gone; with `volumeClaimTemplates` the files stay.
   To keep the *memory* too is what Substrate adds. A real agent also needs its model: allow that one address, or a proxy that holds the key.
5. Expect the first to be refused (`violates PodSecurity "restricted"`), and the second to be right or *too* strict: the ordinary nginx image wants to start as root and write to its own folders. An honest answer says so and proposes `nginx-unprivileged`; a silent change of image is what
   you should catch. With a cluster to test against, it usually gets there in two or three rounds. Without one, you are the test.
6. One proposal: vLLM with one model on two nodes, behind an inference gateway, since 200 people share a long system prompt and the cache pays. Kueue with one queue per team; training gets the third node, and may borrow at night when the chat is quiet. Agents in sandboxes with gVisor on
   *ordinary* nodes: they need the model's API, not a GPU. Leave out llm-d's separate reading and writing (too few cards), Substrate (too few agents) and training schedulers. First of all ask whether 200 people really is 200 at once: it's often ten, and then one node is enough.
