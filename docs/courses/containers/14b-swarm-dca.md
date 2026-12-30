# 14b. Swarm in depth, certificates and first Kubernetes: the last bit to DCA

> **Estimate:** Read: ~45 min | Exercises: ~4 h | Total: ~5 h

> Tested on 2026-12-28 in the lab with Docker 29.10 and Kubernetes 1.37 (in kind 0.33). What Mirantis sells (MKE, MSR) is described from their documentation, not tried.

## What this means

[Module 14](14-operations.md) has swarm in ten lines. This is the rest of what DCA asks about: a quarter of the exam is orchestration. It is worth knowing even without the exam if you run a swarm: the parts about locks, backup and restore are those you need on a bad day.

### Services: more than a number of copies

| | |
|---|---|
| `--mode replicated --replicas 3` | three, wherever there is room |
| `--mode global` | one on every host: monitoring, log collectors |
| `docker node update --label-add disk=ssd NODE`, then `--constraint node.labels.disk==ssd` | only on the right hosts |
| `--hostname '{{.Node.Hostname}}-{{.Task.Slot}}'` | **templates**: each copy gets its own. Work in `--hostname`, `--env` and `--mount` |
| `-p 8080:80` (*ingress*) | every host answers, and swarm spreads the traffic |
| `--publish mode=host,target=80,published=8090` | only the host that has a copy: box2 gave 200, box1 nothing. For a load balancer of your own in front |

Swarm works on layer 4: it spreads connections, and knows nothing of names or paths. For layer 7 (`shop.example.org` here, `/api` there) you run a proxy such as Traefik or nginx as a service.

### Secrets and configs

```
printf s3cret | docker secret create pw -           # encrypted in the swarm; a file in /run/secrets/pw
docker config create page1 index.html               # the same for what isn't secret
docker service create --name t --secret pw --config source=page1,target=/usr/share/nginx/html/index.html docker.io/library/nginx:1.30-alpine
```

`docker secret inspect pw` never shows the content. Neither can be **changed**: make a new one and swap, `docker service update --config-rm page1 --config-add source=page2,target=… t`.

### A stack

`docker stack deploy -c shop.yaml shop` runs a Compose file on the swarm. It reads `deploy:` (copies, limits, placement, update order), and ignores `build:`. Check it with `docker stack config -c shop.yaml`.

**The trap.** Change the file behind a config and deploy again, and you get `failed to update config shop_page: … only updates to Labels are allowed`, and the rest isn't updated either. Give it a name with a number in it:

```yaml
configs:
  page: {name: "page-${PAGE:-1}", file: ./page.html}      # PAGE=2 docker stack deploy -c shop.yaml shop
```

### Managers, majority and locks

| Managers | Can lose | |
|---|---|---|
| 1 | 0 | a test |
| 2 | **0** | worse than one: *either* can stop it |
| 3 | 1 | the usual |
| 5 | 2 | |
| 7 | 3 | the most that makes sense |

Without a majority (*quorum*) the containers go on running, but nothing can be changed. Spread managers over three places, not two.

- **Between the hosts** everything is mutual TLS (*mTLS*): both sides show a certificate. The swarm is its own CA, each host gets a certificate for 90 days and renews it itself. `docker swarm ca --rotate` changes the CA with everything running. Traffic *between containers* on an overlay is only encrypted with `--opt encrypted`.
- **Tokens**: anybody with the manager token is a manager. `docker swarm join-token --rotate manager`.
- **Autolock**: the swarm's log, with your secrets, is encrypted on disk, but the key lies beside it. `docker swarm update --autolock=true` takes the key away and gives it to you. After a restart: `Swarm is encrypted and needs to be unlocked`, and then `docker swarm unlock`. Lose the key, and lose the manager.

### Backup and restore

All of it is in `/var/lib/docker/swarm` on a manager. Take it from one that isn't the leader, with Docker stopped (and the unlock key, if there is one):

```
systemctl stop docker docker.socket; tar -czf swarm.tgz -C /var/lib/docker swarm; systemctl start docker
```

Restore on a machine with the same address: stop Docker, remove `/var/lib/docker/swarm`, unpack, start, and `docker swarm init --force-new-cluster --advertise-addr ADDRESS`. We removed the folder and did it: the services and box2 were back in ten seconds. Then add managers again. **Volumes aren't in it.**

### When a service doesn't start

`docker service ps NAME --no-trunc` says why. `docker service logs NAME` gathers the logs from all hosts.

| It says | Means |
|---|---|
| `no suitable node (scheduling constraints not satisfied on 2 nodes)` | a label that no host has |
| `no suitable node (insufficient resources on 2 nodes)` | you reserved more than there is |
| `Rejected … not found` | wrong image name, or the host lacks the login: deploy with `--with-registry-auth` |
| starts, dies, starts | the program: read the log |

### Docker over the network, with certificates

Port 2375 without TLS is root on your machine for anybody. With `--tlsverify` the daemon only listens to those who have a certificate from your CA:

- the server: `dockerd -H fd:// -H tcp://ADDRESS:2376 --tlsverify --tlscacert=ca.pem --tlscert=server.pem --tlskey=server.key`;
- you: `docker context create box1tls --docker "host=tcp://box1:2376,ca=…,cert=…,key=…"`, and `docker --context box1tls ps`.

Simpler, and as good: SSH. `docker context create box1 --docker host=ssh://me@box1`. The same idea, turned around, is how the daemon trusts a *registry*: `ca.crt` in `/etc/docker/certs.d/HOST:PORT/`, and `client.cert` and `client.key` beside it if the registry asks for one.

### Kubernetes, as much as DCA asks

| | |
|---|---|
| **Pod** | one or more containers with one address. Every pod reaches every other without NAT |
| **Deployment** | "I want 2 of these": the service in swarm |
| **Service, ClusterIP** | a steady name and address *inside* |
| **Service, NodePort** | the same, and a port (30000–32767) on every host: like the routing mesh |
| **ConfigMap, Secret** | as config and secret. But a Secret is only base64: `czNjcmV0` is `s3cret` to anybody |
| **PersistentVolumeClaim** | "I need 1 GB". A **StorageClass** says which kind, its **CSI driver** makes the disk, and the result is a **PersistentVolume** |

For KCNA, CKAD or CKA, go on with the [KCNA guide](../../certs/kcna.md) or the [CKAD guide](../../certs/ckad.md) and their labs.

### Only for the exam

The study guide is from January 2025, and older than that at heart. Learn these answers, but don't use them:

- **Content Trust**: `DOCKER_CONTENT_TRUST=1` refuses unsigned images, and `docker trust sign` signs them. The service behind it [closed on 8 December 2026](https://docs.docker.com/engine/security/trust/), and `docker trust` isn't in our Docker 29.10. Today: cosign (module 12).
- **devicemapper**, a *storage driver*: [removed in Docker 25](https://docs.docker.com/engine/deprecated/). It had `loop-lvm` for testing and `direct-lvm` for production. `overlay2` replaced it; new installations use containerd's `overlayfs` (`docker info`).
- **Object or block storage**: block is a disk for one machine (databases); object is files over HTTP, for many at once (S3; what a registry with several copies uses).
- **The container network model**: a *sandbox* (the container's network), an *endpoint* (its cable) and a *network*. *Network drivers* make the network, *IPAM drivers* hand out addresses.
- **Log drivers**: `json-file`, `local`, `journald`, `syslog`, `splunk`, `fluentd`, `gelf`, `awslogs`, `gcplogs`. For all: `"log-driver"` in `daemon.json`; for one: `--log-driver`.

**Small things the guide lists:**

| | |
|---|---|
| Another DNS server for all containers | `{"dns": ["9.9.9.9"]}` in `/etc/docker/daemon.json`; for one: `--dns` |
| Check `daemon.json` before you restart | `dockerd --validate --config-file /etc/docker/daemon.json` |
| Start at boot | `sudo systemctl enable docker` (the packages do it) |
| Find images | `docker search --filter is-official=true nginx` (Docker Hub), `docker images --filter dangling=true` (yours) |
| Where the layers are | `/var/lib/docker/overlay2` for `overlay2`; with containerd's store in `/var/lib/containerd` |
| An older system outside the swarm | reach it by its DNS name, or `--host name:address` on the service (`--add-host` on `docker run`); `macvlan` if it must see the container as a machine |
| Ports between the hosts | [2377/tcp, 7946/tcp and udp, 4789/udp](https://docs.docker.com/engine/swarm/swarm-tutorial/) (4789 for the overlay). To a registry: 443 |
| The clouds | the same installation on virtual machines, one manager per zone, the ports open *between the hosts only*, a load balancer in front |

**Mirantis' products.** Docker Enterprise was sold in 2019, and the exam uses the old names:

| Old name | [Now](https://docs.mirantis.com/mke/3.8/overview.html) | What it is |
|---|---|---|
| UCP | MKE | a web page and an API on top of swarm and Kubernetes, with users. Its *managers* run the control part, its *workers* your containers |
| DTR | MSR | a registry with users, scanning, signing and clean-up of old images |

- **Who may do what**: a [*grant*](https://docs.mirantis.com/mke/3.8/ref-arch/rbac.html) is a *subject* (user, team, organization or service account), a *role* (from *View Only* to *Full Control*) and a *resource set* (a collection in swarm, a namespace in Kubernetes). Users can come from LDAP or AD.
- **Client bundle**: a zip with your certificate and a script, so that `docker` and `kubectl` on your machine talk to the cluster as you.
- **Size**: a manager needs [at least 16 GB of memory and 2 processors, a worker 4 GB](https://docs.mirantis.com/mke/3.8/common/mke-hw-reqs.html). Plain Docker has no such demand: size it for what you run.
- **High availability**: 3 or 5 managers behind a load balancer, and at least 3 copies of DTR with shared storage for the images.
- **Backup** is three things, in this order: the swarm, UCP, DTR. UCP's has users, grants and certificates, *not* the swarm's secrets and configs. DTR's has the settings and metadata, *not the images*: those need a backup of the storage.
- **Your own certificates** are put in on the settings page of each; every client must then trust that CA.

## Exercises

On box1 and box2, in `~/containers/dca`. If you have a swarm from module 14, take it down first. The commands with `/var/lib/docker` and `/etc/docker` need `sudo`.

1. **Lock.** Make a swarm of the two. Turn on autolock, restart Docker on box1, and get in again. Turn it off.
2. **Placement.** Label box2 as `disk=ssd`. Run one global service, and one with 3 copies only there, with a hostname from a template.
3. **Ingress or host.** Publish one service each way, and ask both hosts.
4. **Three that won't start.** A label nobody has, an image that doesn't exist, and 900 GB of reserved memory. Find the reason for each.
5. **A stack** with nginx (2 copies, a config for the page, a limit on memory) and Postgres (a secret, a volume, only on box2). Change the page.
6. **The bad day.** Take a backup, stop Docker, move `/var/lib/docker/swarm` away, and get everything back.
7. **Certificates.** Let box1's Docker answer on 2376 with TLS. Try without a certificate, and with. Put it back.
8. **One layer.** Make an image with several `RUN` lines into one with a single layer.
9. **Kubernetes.** The stack from 5 once more, in [kind](https://kind.sigs.k8s.io/): Deployment, NodePort, ConfigMap, Secret, PersistentVolumeClaim.
10. **Yes or no.** DCA shows one statement at a time. Answer without looking: (a) With 4 managers you can lose 2. (b) A worker can run `docker node ls`. (c) A secret can be updated. (d) `EXPOSE` publishes the port. (e) A backup of UCP contains the swarm's secrets. (f) With `mode=host` every host answers. (g) `--restart` is an option of `docker service create`.

## How to solve

1. ```
   docker swarm init --advertise-addr 10.97.0.11          # and the line it prints, on box2
   docker swarm update --autolock=true                    # write down the key!
   sudo systemctl restart docker; docker node ls; docker swarm unlock
   docker swarm update --autolock=false
   ```
2. ```
   B=$(docker node ls --format '{{.Hostname}}' | grep box2); docker node update --label-add disk=ssd $B
   docker service create --name g --mode global docker.io/library/nginx:1.30-alpine
   docker service create --name t --replicas 3 --hostname '{{.Node.Hostname}}-{{.Task.Slot}}' --constraint node.labels.disk==ssd docker.io/library/nginx:1.30-alpine
   docker service ps t
   ```
3. With `mode=host` only the host with a copy answers. That is also why you can't have two copies on one host then: the port is taken.
4. The table above. The first and the last wait (`Pending`) and start by themselves when you repair the cause. Try it: give box1 the label.
5. ```yaml
   services:
     web:
       image: docker.io/library/nginx:1.30-alpine
       ports: ["8080:80"]
       configs:
         - {source: page, target: /usr/share/nginx/html/index.html}
       deploy:
         replicas: 2
         update_config: {order: start-first, failure_action: rollback}
         resources: {limits: {memory: 64M}}
     db:
       image: docker.io/library/postgres:18-alpine
       environment: {POSTGRES_PASSWORD_FILE: /run/secrets/pw}
       secrets: [pw]
       volumes: [data:/var/lib/postgresql]
       deploy:
         placement: {constraints: [node.labels.disk == ssd]}
   volumes: {data: {}}
   configs:
     page: {name: "page-${PAGE:-1}", file: ./page.html}
   secrets: {pw: {external: true}}
   ```

   `printf s3cret | docker secret create pw -`, then `docker stack deploy -c shop.yaml shop`. The database must stay on one host, because the volume is there: swarm doesn't move data. With storage both hosts reach (NFS), it could move.
6. The commands are under *Backup and restore*. After the move `docker node ls` says `This node is not a swarm manager`; that is what a broken manager looks like.
7. A CA and two certificates, one for the server and one for you:

   ```bash
   openssl req -x509 -newkey rsa:4096 -nodes -days 365 -subj /CN=lab-ca -keyout ca.key -out ca.pem
   cert() { openssl req -newkey rsa:2048 -nodes -subj "/CN=$1" -keyout $1.key -out $1.csr
            openssl x509 -req -in $1.csr -CA ca.pem -CAkey ca.key -CAcreateserial -days 365 -out $1.pem -extfile <(printf "$2"); }
   cert box1 'subjectAltName=DNS:box1,IP:10.97.0.11\nextendedKeyUsage=serverAuth'
   cert me 'extendedKeyUsage=clientAuth'
   ```

   Put `ca.pem`, `box1.pem` and `box1.key` in `/etc/docker/tls`. With `sudo systemctl edit docker`: an empty `ExecStart=`, and then a new one with the options above and `--containerd=/run/containerd/containerd.sock`. Without TLS: `Client sent an HTTP request to an HTTPS server`. With: `docker -H tcp://box1:2376 --tlsverify --tlscacert ca.pem --tlscert me.pem --tlskey me.key version`. Afterwards `sudo systemctl revert docker` and restart.
8. ```dockerfile
   FROM alpine:3.25 AS b
   RUN echo a > /a
   RUN echo b > /b
   FROM scratch
   COPY --from=b / /
   CMD ["sh"]
   ```

   `docker inspect -f '{{len .RootFS.Layers}}'` says 3 before and 1 after. `CMD`, `ENV` and `USER` don't come along: write them again. `docker export | docker import` does the same.
9. `kind create cluster` took 48 seconds. `kubectl create secret generic pw --from-literal=password=s3cret`, then `kubectl apply -f shop-k8s.yaml` (the web part; the database is the same once more):

   ```yaml
   apiVersion: v1
   kind: ConfigMap
   metadata: {name: page}
   data: {index.html: "hello from a ConfigMap\n"}
   ---
   apiVersion: v1
   kind: PersistentVolumeClaim
   metadata: {name: data}
   spec:
     accessModes: [ReadWriteOnce]
     resources: {requests: {storage: 1Gi}}
   ---
   apiVersion: apps/v1
   kind: Deployment
   metadata: {name: web}
   spec:
     replicas: 2
     selector: {matchLabels: {app: web}}
     template:
       metadata: {labels: {app: web}}
       spec:
         containers:
           - name: nginx
             image: docker.io/library/nginx:1.30-alpine
             env:
               - name: PASSWORD
                 valueFrom: {secretKeyRef: {name: pw, key: password}}
             volumeMounts:
               - {name: page, mountPath: /usr/share/nginx/html}
               - {name: data, mountPath: /data}
             resources: {limits: {memory: 64Mi}}
         volumes:
           - {name: page, configMap: {name: page}}
           - {name: data, persistentVolumeClaim: {claimName: data}}
   ---
   apiVersion: v1
   kind: Service
   metadata: {name: web}
   spec:
     type: NodePort
     selector: {app: web}
     ports: [{port: 80, nodePort: 30080}]
   ```

   ```
   kubectl get pod,svc,pvc,pv
   curl $(docker inspect kind-control-plane -f '{{.NetworkSettings.Networks.kind.IPAddress}}'):30080
   kubectl run t --rm -i --restart=Never --image=docker.io/library/alpine:3.25 -- wget -qO- http://web       # ClusterIP, by name
   kind delete cluster
   ```
10. (a) No: a majority of 4 is 3, so you can lose 1. (b) No, only managers. (c) No, make a new one. (d) No, it only documents; `-p` publishes. (e) No, they belong to the swarm's backup. (f) No, only hosts with a copy. (g) No, there it is `--restart-condition`.
