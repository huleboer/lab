# Labs (mklab)

The detail behind the lab table in the README: what each lab needs, what it builds,
what you can change, and the pitfalls. `mklab info <lab>` shows the addresses, logins
and exercises of a lab; this file is the rest.

## Before the first lab

- **Host:** KVM with libvirt (see the end of the README), and you in the `libvirt`
  and `kvm` groups. Nested virtualization only for ESXi.
- **ISOs** in `~/var/lib/iso/` (`mkvm -V` shows which variants have one):
  - Ubuntu Server (`ubuntu-*-live-server-amd64.iso`): lfcs, cka, ckad, cks, ckne, ica,
    platform, pca, otca, cba, vault, openbao, artifactory, gitlab, elastic, splunk, pentest,
    ai, containers, cloud, cloudstack, ubuntu
  - RHEL 8 DVD (`rhel-8.*-x86_64-dvd.iso`): rancher, idm, satellite clients
  - RHEL 9 DVD: satellite, oracle; RHEL 10 DVD: pfsense clients
  - Kali installer or netinst (`kali-linux-*-installer-*amd64.iso`, cdimage.kali.org): pentest
  - Netgate Installer (`netgate-installer-*.iso[.gz]`): pfsense
- **Passwords:** labs that need one (pfsense, rancher, idm, satellite, oracle) ask once per
  `mklab up`/`setup`. To avoid the question, set it in `~/etc/mkvm.local.conf` or in
  the environment (`IPA_PASSWORD=... mklab up idm`).
- **Licences** (optional; trials will do) in `~/etc/mkvm.local.conf`: `VAULT_LICENSE`
  (Vault Enterprise), `JFROG_LICENSE_FILE` (Artifactory Pro/Enterprise),
  `GITLAB_LICENSE_FILE` (GitLab Premium/Ultimate + Duo); Splunk apps in
  `SPLUNK_APPS_DIR`. Without them the labs use the free editions.
- **Red Hat subscription** (only for `SAT_PRODUCT=satellite`, optional for the rest): in
  `~/etc/mkvm.local.conf` either
  `RHSM_ORG=` + `RHSM_ACTIVATION_KEY=` (an activation key from console.redhat.com), or
  `RHSM_USER=` + `RHSM_PASSWORD=`. Without them, RHEL VMs are made with `-D` (the
  install DVD stays attached) and use the DVD's BaseOS and AppStream as their only repos:
  enough for IdM and RKE2, but no updates.
- **Room:** RAM as in the README table, plus disk under the libvirt pool. Disks are thin,
  but count on 3-6 GiB per VM for an installed lab, ~50 GiB free for rancher (its six
  nodes took 35 GiB before Rancher itself was pulled) and ~40 GiB for
  Satellite/Foreman after a repo sync. A full host disk pauses the VMs, so check `df -h /var/lib/libvirt/images` first.

## How a lab is built

1. `lab_net`: a libvirt network per lab (`<prefix>-<name>`), NAT `10.8x.0.0/24` with
   DHCP and DNS for `<lab>.LAB_DOMAIN` (`lab.internal` by default).
2. `lab_vm`: each VM with `mkvm`, in parallel, unattended over the serial console
   (`virsh console <prefix>-<vm>` to watch, logs in `~/.local/state/mklab/<lab>/`). A
   fixed `ip=` becomes a DHCP + DNS reservation, so the VM resolves by its short name
   and FQDN inside the lab.
3. `lab_step`: setup over SSH as root (your key; the templates allow root by key only).
   The scripts are in `lib/labs/scripts/` and check before they change anything, so
   `mklab up` or `mklab setup` can run again after a failure: it carries on where it
   stopped. Repairing one VM: `mklab up <lab> <vm>` (makes it again if it's gone).

Names on the hypervisor get the lab prefix (`cka-cp1`); in mklab commands you use the
short name (`mklab ssh cka cp1`, `mklab ssh cka root@w1`).

### Reaching a lab from the host

The VMs are reachable by address from the host (`ssh`, browser). `mklab ssh <lab> <vm>`
always works (it looks the address up itself). To `ssh <name>` directly, by any of the
names libvirt holds for a VM - the FQDN `cp1.cka.lab.internal`, the short `cp1`, or the
hypervisor name `cka-cp1` - add the block from `mklab ssh-config` to `~/.ssh/config`:

```
mklab ssh-config >> ~/.ssh/config
```

It sets `User root` (the labs allow root by key) and a `ProxyCommand` of `vm-proxy`,
which resolves the name through libvirt (so the host's resolver needn't know the lab
networks) and connects. The generated block matches `*.lab.internal`; to use the short
or hypervisor names too, add a `Host` line with your prefixes (e.g. `Host cka-* vault-*`),
as the block's comment shows. The short names (`cp1`) collide across labs - prefer the
FQDN or hypervisor name when more than one lab is up.

**From another machine** (the repo and `vm-proxy` there, libvirt on a KVM host): either
point `LIBVIRT_DEFAULT_URI` at `qemu+ssh://you@kvm-host/system` *and* add `ProxyJump
kvm-host` to the block (so the connect runs on the KVM host, which can reach the lab
address), or just `ProxyJump kvm-host` and run `vm-proxy` there.

For a browser on the host, either put the name in `/etc/hosts` (`mklab info` prints the
line), or send the lab's domain to its network (until reboot):

```
sudo resolvectl dns <bridge> 10.8x.0.1; sudo resolvectl domain <bridge> '~<lab>.lab.internal'
```

`<bridge>` is in `virsh net-info <prefix>-lan`.

## The labs

Settings marked *var* go in `~/etc/mkvm.local.conf`; the defaults are at the top of the
lab file (`lib/labs/<lab>.lab`) or in `lib/labs/include/`.

### pfsense: Netgate pfSense certification

See the pfSense parts of the README. Network `PFLAB_NET` (10.81), clients `PFLAB_CLIENT_ISO`.

### lfcs: Linux Foundation Certified System Administrator

Two plain Ubuntu Server VMs (srv1, srv2; 2 vCPU, 2 GiB), as on the exam. Nothing is
installed for you. Each has three empty 5 GiB disks (vdb, vdc, vdd, from `mkvm -e`) for
LVM, RAID, filesystems and swap, and a second NIC on an isolated network without DHCP
(`LFCS_PRIV_NET`, 10.90.1.0/24) to set up with netplan.

| var | default | |
|---|---|---|
| `LFCS_NET`, `LFCS_PRIV_NET`, `LFCS_ISO` | 10.90.0, 10.90.1, live-server | |

- The data disks are attached after the install, so the installer never touches them.
- For the virtual machine tasks, the VMs need nested virtualization (`grep -c vmx /proc/cpuinfo`).
- For Canonical Academy's exams, use the `ubuntu` lab and [its course](courses/ubuntu/README.md).

### rhel: Red Hat Certified System Administrator (EX200)

The RHEL counterpart of `lfcs`: two RHEL 10 servers (srv1, srv2; 2 vCPU, 2 GiB) with
three empty 5 GiB disks and a second NIC on an isolated network (`RHEL_PRIV_NET`), for
nmcli, firewalld, LVM/Stratis/VDO, SELinux and the rest of the RHCSA objectives. Packages
come from the install DVD (BaseOS + AppStream); set `RHSM_*` for the full Red Hat repos.

| var | default | |
|---|---|---|
| `RHEL_NET`, `RHEL_PRIV_NET`, `RHEL_ISO` | 10.78.0, 10.78.1, rhel-10 | |

- Nothing is set up beyond a working repo; the exam is about doing it. Study guide:
  [docs/certs/rhcsa.md](certs/rhcsa.md). The building blocks for EX358 (services) and
  EX442 (performance tuning) live here too.

### ansible: Red Hat Certified Engineer in Ansible (EX294)

A control node with `ansible-core` and three managed RHEL nodes. The `ansible` user
(set `ANSIBLE_USER` to rename) exists on every host with passwordless sudo and
key-based SSH from the control node, and `~/inventory` + `~/ansible.cfg` are ready. Log
in as the operator and write playbooks: `mklab ssh ansible ansible@control`.

| var | default | |
|---|---|---|
| `ANSIBLE_NET`, `ANSIBLE_ISO`, `ANSIBLE_USER` | 10.79.0, rhel-9, ansible | |

- The real EX294 runs playbooks with `ansible-navigator` against execution environments
  (container images from `registry.redhat.io`, needing a subscription); this lab uses
  `ansible-core` directly, same playbook content. Study guide:
  [docs/certs/ex294.md](certs/ex294.md).
- EX374/EX467 (Ansible Automation Platform) need a subscription and ~16 GiB — not here.

### Kubernetes labs: cka, ckad, cks, ckne, ica, platform

kubeadm on Ubuntu Server, as on the exams: containerd from Ubuntu,
kubeadm/kubelet/kubectl from pkgs.k8s.io, Calico (it enforces NetworkPolicy; Cilium in
ckne), local-path as the default StorageClass, metrics-server, helm. kubectl works for you and
for root on cp1 (`k` is an alias). The shared code is `include/k8s.sh` (versions) and
`scripts/k8s-*.sh`; add-ons are picked per lab (see `scripts/k8s-addons.sh`).

LoadBalancer services get addresses `.200`-`.250` of the lab network (MetalLB, or Cilium
LB IPAM in ckne), announced by ARP, so they're reachable from the host. The labs give
their UIs fixed addresses and DNS names there (see `mklab info`).

| var | default | |
|---|---|---|
| `K8S_VERSION` | 1.37 | minor version; the exams move to a new minor within weeks of its release |
| `K8S_ISO` | live-server | Ubuntu ISO (part of its name) |
| `CALICO_VERSION`, `CILIUM_VERSION`, `METALLB_VERSION`, `GATEWAY_API_VERSION`, `TRAEFIK_VERSION`, `ENVOY_GATEWAY_VERSION`, `MULTUS_VERSION`, `METRICS_SERVER_VERSION`, `LOCAL_PATH_VERSION`, ... | see `include/k8s.sh` | |
| `CKA_NET`, `CKAD_NET`, `CKS_NET`, `CKNE_NET`, `ICA_NET`, `PLATFORM_NET` | 10.86.0, 10.87.0, 10.88.0, 10.92.0, 10.93.0, 10.94.0 | |
| `CKA_SPARE` | 1 | cka: w3, a plain Ubuntu VM to make a node of by hand (0: none) |
| `KUBE_BENCH_VERSION` | 0.17.0 | cks |
| `CKNE_KPR` | 1 | ckne: Cilium replaces kube-proxy; 0 keeps kube-proxy (and has no Cilium Gateway API) |
| `ISTIO_VERSION`, `ICA_VM`, `ICA_BOOKINFO` | 1.32.1, 1, 1 | ica: Istio release; vm1 for mesh VM workloads; Bookinfo deployed |
| `PLATFORM_PARTS` | all | platform: any of `gitea argocd argo-rollouts argo-workflows argo-events flux kyverno crossplane cert-manager prometheus` |
| `ARGOCD_VERSION`, `FLUX_VERSION`, `KYVERNO_CHART`, ... | see `platform.lab` | |
| `PLATFORM_WORKER_MEMORY`, `PLATFORM_CP_MEMORY` | 5120, 6144 | MiB for w1 and w2, and for cp1 (its API server holds ~125 CRDs) |

- **cka:** cp1 + w1 + w2 (etcdctl on cp1 for backup/restore), and w3, plain Ubuntu, to
  prepare and join yourself. Traefik is the default IngressClass at `.200`; Envoy Gateway
  is GatewayClass `eg`.
- **ckad:** cp1 + w1, podman on cp1 for image builds, same Ingress and Gateway API.
- **cks:** cp1 (trivy, kube-bench, kubesec) + w1 (Falco with the modern eBPF driver,
  gVisor as RuntimeClass handler `runsc`, AppArmor tools, kube-bench); Traefik for the
  TLS Ingress tasks.
- **ckne** (also CCA): cp1 + w1 + w2 with Cilium as the CNI, installed with helm: kube-proxy
  replacement, Hubble relay and UI (`.201`), Gateway API (GatewayClass `cilium`), L2
  announcements, `cni.exclusive=false` so Multus can add interfaces. The workers have a
  second NIC on an isolated network (`CKNE_DATA_NET`, 10.92.1.0/24) for macvlan/ipvlan
  attachments. `cilium` and `hubble` CLIs on cp1.
- **ica:** cp1 + w1 + w2 with MetalLB, Istio installed by `istioctl install -f
  /root/istio-operator.yaml` (profile default, access logs on), the ingress gateway at
  `.200`, Kiali (`.201`), Prometheus and Jaeger from the release's samples, Bookinfo in
  namespace `bookinfo`, Gateway API CRDs. The whole release is in `/opt/istio` on cp1.
  vm1 is a plain Ubuntu VM for the mesh's VM workloads.
- **platform** (CNPE, CNPA, CAPA, CGOA, KCA): cp1 + w1 + w2 (5 GiB each) with Gitea
  (SQLite, one pod), Argo CD, Argo Rollouts, Argo Workflows (UI without login, workflows
  run as service account `workflow` in namespace `argo`), Argo Events (EventBus
  `default`), Flux (the controllers; bootstrap against Gitea is an exercise), Kyverno,
  Crossplane (core only), cert-manager (ClusterIssuer `selfsigned`), kube-prometheus-stack
  (picks up all ServiceMonitors and rules). CLIs on cp1: argocd, kubectl-argo-rollouts,
  argo, flux, kyverno. Generated passwords: `lab-passwords` on cp1. For only some parts
  (e.g. KCA): `PLATFORM_PARTS="kyverno" mklab up platform`, and `PLATFORM_WORKER_MEMORY=3072`.
- CLIs that their projects ship only as release binaries (cilium, hubble, istioctl,
  argocd, argo, flux, kyverno, kubesec) are downloaded from the pinned GitHub release and
  checked against the release's checksums.
- An upgrade exercise: change the minor in `/etc/apt/sources.list.d/kubernetes.list`,
  then `kubeadm upgrade` as usual. Don't change `K8S_VERSION` on a running lab: a new
  value applies to new VMs only.
- busybox's `nslookup kubernetes.default` gives an error even when cluster DNS works
  (search domains); use the full name `kubernetes.default.svc.cluster.local`.
- Charts and manifests are installed once: `mklab setup` doesn't upgrade them. Change
  a version on a running lab with helm/kubectl yourself, or make the lab again.

### pca: Prometheus Certified Associate

mon1 (2 GiB) with Prometheus, Alertmanager, Pushgateway, the node and blackbox exporters
from Ubuntu's packages and Grafana from apt.grafana.com (Prometheus as its data source);
app1 (2 GiB; the Ubuntu installer hangs with 1) with a node exporter to monitor. The Prometheus config scrapes all of them
and has a recording rule and an `InstanceDown` alert; it's written once, then it's yours.

| var | default | |
|---|---|---|
| `PCA_NET`, `PCA_ISO` | 10.91.0, live-server | |

- Grafana asks for a new admin password at the first login (admin/admin).
- Prometheus in Kubernetes (operator, ServiceMonitors) is in the platform lab.

### otca: OpenTelemetry Certified Associate

One Ubuntu VM (4 vCPU, 8 GiB) with Docker from Ubuntu, the OpenTelemetry Demo
(services in many languages, collector, Jaeger, Prometheus, Grafana, OpenSearch, Kafka)
and `otelcol-contrib` from its official .deb, with its service off.

| var | default | |
|---|---|---|
| `OTEL_DEMO_VERSION` | 3.2.0 | release tag of github.com/open-telemetry/opentelemetry-demo |
| `OTELCOL_VERSION` | 0.166.0 | otelcol-contrib .deb |
| `OTCA_NET`, `OTEL_ISO` | 10.89.0, live-server | |

- The demo is in `~/otel-demo`. It is split into compose files (core, full,
  observability, extras): start and stop it with `make start` / `make stop` there. A
  plain `docker compose up` starts the core services only (no Jaeger or Grafana).
- The first `up` pulls ~5 GB of images.
- The demo's collector has ports 4317/4318; run your own `otelcol-contrib --config ...`
  on other ports, or stop the demo first.
- Jaeger's API (for scripts) is at `/jaeger/ui/api/v3/...` behind the demo's proxy on 8080.

### cba: Certified Backstage Associate

dev1 (4 vCPU, 6 GiB, 30 GiB) with Node.js from NodeSource's apt repo (Ubuntu's is too old for Backstage), yarn through corepack, and a
Backstage app made with `@backstage/create-app` in `~/backstage`. It runs as the systemd
service `backstage` (`yarn start`: frontend on 3000, backend on 7007), configured in
`app-config.local.yaml` to listen on all addresses as `dev1.cba.lab.internal`.

| var | default | |
|---|---|---|
| `BACKSTAGE_CREATE_APP_VERSION` | 0.9.4 | npm version of @backstage/create-app |
| `NODE_MAJOR` | 24 | Node.js major from deb.nodesource.com; create-app checks for an active LTS |
| `CBA_NET`, `CBA_ISO` | 10.95.0, live-server | |

- The frontend calls the backend by name, so the browser has to resolve
  `dev1.cba.lab.internal` (`/etc/hosts` or resolvectl, above).
- create-app and its `yarn install` take 5-15 minutes and ~2 GB.
- To run it yourself (`yarn start`, `yarn dev`), `sudo systemctl stop backstage` first.

### rancher: SUSE Rancher on RKE2, RHEL 8

3 servers (etcd + control plane, tainted `CriticalAddonsOnly`) and 3 agents, SELinux
enforcing. RKE2 and rke2-selinux come from the official RPM repo (rpm.rancher.io);
cert-manager and Rancher are Helm charts, installed by RKE2's Helm controller. Ingress
(and so the Rancher UI) is on the agents; `rancher.<lab domain>` points at w1.

| var | default | |
|---|---|---|
| `RKE2_MINOR` | 36 | RKE2/Kubernetes minor; must be one the Rancher version supports |
| `RANCHER_VERSION`, `CERT_MANAGER_VERSION` | newest stable | chart versions |
| `RANCHER_CP_MEMORY`, `RANCHER_WORKER_MEMORY` | 3072 | MiB per VM (6 VMs) |
| `RANCHER_PASSWORD` | asked | bootstrap password; Rancher asks for a new one at first login |
| `RANCHER_NET`, `RANCHER_ISO` | 10.83.0, rhel-8 | |

- RHEL 8 boots with cgroup v1, and the kubelet of Kubernetes 1.35 and later refuses
  to start on it (rke2-server then hangs in "activating", and the kubelet log says
  "kubelet is configured to not run on a host using cgroup v1"). The lab's first step
  therefore switches the VMs to cgroup v2 (`systemd.unified_cgroup_hierarchy=1`) and
  reboots them. Any other Kubernetes on RHEL 8 needs the same (`rhel_cgroup2` in
  `include/rhel.sh`).
- Before raising `RKE2_MINOR`, check the Rancher chart's `kubeVersion` (Rancher refuses
  to install on a Kubernetes version it doesn't support).
- The agents join through cp1 (port 9345); with cp1 down the cluster runs, but new
  nodes can't join. Putting a load balancer in front is one of the exercises.

### idm: Red Hat Identity Management (FreeIPA), RHEL 8

ipa1 is an IdM server with integrated DNS and CA, and client1 is enrolled. ipa2 and
client2 have the packages installed but aren't set up, so you can practise
`ipa-replica-install` and `ipa-client-install` (EX362). Everything comes from the RHEL DVD.

| var | default | |
|---|---|---|
| `IPA_PASSWORD` | asked | admin and Directory Manager, 8+ characters |
| `IDM_SMALL` | empty | 1: only ipa1 and the enrolled client1 (5 GiB instead of 9) |
| `IDM_NET`, `IDM_ISO` | 10.84.0, rhel-8 | |

- The IdM domain is the lab's DNS domain (`idm.lab.internal`, realm in capitals). The
  libvirt network forwards that domain to ipa1, and all the VMs use ipa1 for DNS.
- An AD trust needs a Windows Server VM, which the lab doesn't make.

### satellite: Foreman + Katello, or Red Hat Satellite, RHEL 9

sat1 (2 vCPU, 8 GiB, 60 GiB thin disk, installer profile `--tuning development`) with one of these, plus unregistered RHEL 8
and RHEL 9 clients:

- `SAT_PRODUCT=foreman` (default): **Foreman with Katello**, the upstream project
  Satellite is built from, from its official repos (yum.theforeman.org, OpenVox from
  yum.voxpupuli.org), installed with `foreman-installer --scenario katello`. No
  subscription: RHEL's own packages come from the DVD. The UI, hammer and the concepts
  (content views, lifecycle environments, activation keys) are the same as in Satellite;
  Satellite's Capsule is Foreman's Smart Proxy. There's no Red Hat content to sync
  without a manifest: practise with AlmaLinux or Rocky repos, for example.
- `SAT_PRODUCT=satellite`: **Red Hat Satellite** with `satellite-installer`. Needs a Red
  Hat subscription that includes Satellite: its packages are only on Red Hat's CDN. Set
  `RHSM_*` (above). After `up`, export a manifest for the organization from the Hybrid
  Cloud Console and upload it in the UI before syncing.

To switch, `mklab down satellite` and `up` again with the other `SAT_PRODUCT`.

| var | default | |
|---|---|---|
| `SAT_PRODUCT` | foreman | foreman or satellite |
| `FOREMAN_VERSION` | 5.0 | foreman: Foreman and Katello release (EL9 only) |
| `OPENVOX_MAJOR` | 8 | foreman: OpenVox (Puppet) release used by the installer |
| `SAT_VERSION` | 6.18 | satellite |
| `SAT_ISO` | rhel-9 | satellite on RHEL 8 only with an older version: `SAT_ISO=rhel-8 SAT_VERSION=6.16` |
| `SAT_ORG`, `SAT_LOCATION` | Lab, Home | |
| `SAT_TUNING` | development | installer size profile: `development` wants 1 core and 6 GiB and sizes the services down; `default` wants 4 cores and 20 GiB |
| `SAT_MEMORY`, `SAT_CPUS` | 8192, 2 | MiB and vCPUs for sat1; for `SAT_TUNING=default` use 20480 and 4 |
| `SAT_DISK` | 60 | GiB, thin; enough for on-demand syncs. virt-install wants it free in the pool |
| `SAT_PASSWORD` | asked | admin |
| `SAT_NET` | 10.85.0 | |

- Sync repos with the *On Demand* download policy, or the disk fills up.

### vault, openbao: HashiCorp Vault Operations Advanced, OpenBao

unseal1 (transit server), vault1-3 (cluster "primary") and dr1 (cluster "dr"), each
2 vCPU / 2 GiB. For the course [Vault and OpenBao](courses/vault/README.md); its files are in `/root/vault`
on vault1. A lab CA made on unseal1 (`/etc/lab-ca`) signs every node's TLS
certificate. unseal1 is a one-node Shamir server that unseals itself at boot from the
key kept in `/root/vault-init.json` (`lab-unseal.service`: a lab shortcut) and gives
each cluster a transit key and a periodic token for `seal "transit"`. The clusters use
Raft with `retry_join`; their recovery keys and root token are in
`/root/vault-init.json` on vault1 and dr1. `openbao` is the same lab with OpenBao
(`bao`, `/etc/openbao`, `/opt/openbao`, `BAO_ADDR`).

| var | default | |
|---|---|---|
| `VAULT_VERSION` | 2.2.2 | apt version prefix, HashiCorp's repo |
| `VAULT_LICENSE` | | a Vault Enterprise licence string: installs `vault-enterprise` (replication, namespaces). Needed when the lab is made, not afterwards |
| `OPENBAO_VERSION` | 2.7.3 | release .deb from GitHub, checked against `checksums.txt` |
| `VAULT_MEMORY` | 2048 | MiB for each of the five VMs |
| `VAULT_NET`, `OPENBAO_NET`, `VAULT_ISO` | 10.70.0, 10.77.0, live-server | |

- unseal1 must run for the clusters to unseal after a reboot: start it first.
- The transit tokens are periodic (24 h) and renewed by the clusters; a cluster that
  was off for more than a day needs a new token in its config (`/root/transit-*.token`
  on unseal1 shows how they were made).

### artifactory: JFrog Artifactory Associate, Security Associate, HA & DR

art1 (2 vCPU, 6 GiB, 40 GiB) with Artifactory from JFrog's apt repo, PostgreSQL from
postgresql.org's repo on the same VM (Artifactory 7.1xx refuses its old built-in Derby
database), and the JFrog CLI (`jf`, from the jfrog-debs repo). Without a licence it is Artifactory OSS (Maven,
Gradle, Ivy, SBT and Generic repositories only); with `JFROG_LICENSE_FILE` it is Pro.
`ARTIFACTORY_HA=1` adds db1 (PostgreSQL from postgresql.org's repo, an NFS export for
the shared filestore, nginx as the load balancer), art2 (second node; both share the
master and join keys and the database) and dr1 (a separate instance for the DR site).

| var | default | |
|---|---|---|
| `ARTIFACTORY_VERSION` | 7.161.26 | |
| `ARTIFACTORY_APT_SUITE` | noble | JFrog's repos have no suite for Ubuntu 26.04 yet; the noble packages work |
| `JFROG_LICENSE_FILE` | | file with the licence(s); for HA one Enterprise licence per node, separated by blank lines |
| `ARTIFACTORY_HA` | | 1: db1 + art2 + dr1 (18 GiB) |
| `ARTIFACTORY_PG_MAJOR` | 17 | PostgreSQL major |
| `ARTIFACTORY_NET`, `ARTIFACTORY_ISO` | 10.71.0, live-server | |

- The master and join keys are made by the lab (Artifactory doesn't make them itself);
  with HA they're shared, kept in `/root/jfrog-secrets.env` on db1.
- The HA nodes need their licences to start as a cluster; without them only the single
  OSS node is useful.
- Xray, Curation and Advanced Security (the Security Associate exam) aren't installed:
  they need licences of their own. A JFrog cloud trial has all of them.

### gitlab: GitLab Duo Agent Platform, GitLab CI/CD

gitlab1 (4 vCPU, 8 GiB, 40 GiB) with GitLab EE from packages.gitlab.com, on
`http://gitlab1.gitlab.lab.internal/`; root's password is generated
(`/root/gitlab-root-password`). runner1 runs gitlab-runner with the Docker executor,
registered as an instance runner with a token made through `gitlab-rails runner`.

| var | default | |
|---|---|---|
| `GITLAB_VERSION` | 19.6.3 | gitlab-ee (`-ee.0` is added) |
| `GITLAB_RUNNER_VERSION` | 19.6.2-1 | gitlab-runner and its helper images |
| `GITLAB_LICENSE_FILE` | | a `.gitlab-license` file: activated on gitlab1 (Premium/Ultimate, Duo) |
| `GITLAB_NET`, `GITLAB_ISO` | 10.72.0, live-server | |

- GitLab Duo on a self-managed instance needs a licence with a Duo add-on, seats given
  to users, and Internet access to GitLab's AI gateway. A GitLab.com Ultimate trial
  with Duo is the quickest way to the Duo Agent Platform.
- The first `apt install` of gitlab-ee takes 5-10 minutes (it runs `reconfigure`).

### elastic: Elastic Certified Engineer, Observability Engineer, SIEM Analyst

es1-es3 (cluster "lab", 2.5 GiB each), es4 (cluster "remote", for cross-cluster search
and replication), kb1 (Kibana, Fleet Server, APM) and host1 (Elastic Agent), all from
Elastic's apt repo with the packages' security auto-configuration: es2/es3 join with
node enrollment tokens, Kibana with a kibana token. Both clusters get a 30-day trial
licence. Fleet: the default output points at es1-3 with the CA fingerprint, Fleet Server
runs on kb1 with a self-signed certificate (agents enroll with `--insecure`), the APM
integration listens on kb1:8200, and the "Linux hosts" policy (System, Elastic Defend)
runs on host1. Prebuilt detection rules are loaded.

| var | default | |
|---|---|---|
| `ELASTIC_VERSION` | 9.6.0 | Elasticsearch, Kibana and Elastic Agent |
| `ELASTIC_SMALL` | | 1: es1, kb1 and host1 only (8 GiB) |
| `ELASTIC_NET`, `ELASTIC_ISO` | 10.73.0, live-server | |

- The elastic passwords are in `/root/elastic-password` on es1 and es4.
- es4 doesn't trust the lab cluster yet: setting up the remote cluster (CA trust or API
  key) is part of the exercise.
- The trial licence ends after 30 days (the cluster falls back to Basic): make the lab
  again for a new one.

### splunk: Splunk Enterprise Certified Admin, Cybersecurity Defense certifications

splunk1 (4 vCPU, 8 GiB, 60 GiB) with Splunk Enterprise from Splunk's release .deb
(checked against its .sha512), receiving on 9997, deployment server for the forwarders,
index `linux`. host1 and host2 run the Universal Forwarder as deployment clients; the app
`lab_linux_inputs` sends syslog and auth.log. The admin password is generated
(`/root/splunk-admin-password` on splunk1).

| var | default | |
|---|---|---|
| `SPLUNK_VERSION`, `SPLUNK_BUILD` | 10.4.0, f798d4d49089 | the version and the hash in the download's file name (from Splunk's "copy wget link") |
| `SPLUNK_MEMORY` | 8192 | Enterprise Security wants 12288 or more |
| `SPLUNK_APPS_DIR` | ~/lib/splunk-apps | `.tgz`/`.spl` apps to install (Enterprise Security, Security Essentials, add-ons: they need a Splunk login to download) |
| `SPLUNK_BOTS` | | 1: the Boss of the SOC v3 dataset (index botsv3, 335 MB download) |
| `SPLUNK_NET`, `SPLUNK_ISO` | 10.74.0, live-server | |

- The Enterprise trial licence lasts 60 days; then switch to the Free licence group.
- BOTS v3 needs Splunkbase add-ons (listed in its README) for all its fields.

### pentest: OSCP, CompTIA PenTest+, CompTIA SecAI+

kali1 (Kali Linux, 4 GiB, 60 GiB) installed from the Kali netinst ISO by mkvm's
preseed, then `kali-linux-default`, the xfce desktop with xrdp, seclists, netexec,
bloodhound.py and garak (pipx). dc1 is a Samba AD domain controller for
`corp.pentest.lab.internal` with weak passwords, an AS-REP roastable user, a
Kerberoastable service account, a member of Backup Operators and a readable share; the
lab network forwards the domain to dc1. web1 runs Juice Shop, DVWA and WebGoat in
containers, plus anonymous FTP, a weak SSH password, a sudo rule and a writable root
cron job. ai1 runs Ollama with a small model and Open WebUI, CPU only.

| var | default | |
|---|---|---|
| `KALI_ISO` | kali-linux | the Kali installer or netinst ISO in ~/var/lib/iso (cdimage.kali.org) |
| `KALI_PACKAGES` | kali-linux-default kali-desktop-xfce xrdp seclists bloodhound.py netexec | |
| `PENTEST_AI` | 1 | 0: no ai1 (saves 6 GiB) |
| `OLLAMA_MODELS` | llama3.2:1b | models pulled on ai1 |
| `PENTEST_AD_DOMAIN`, `PENTEST_AD_NETBIOS` | corp.pentest.lab.internal, CORP | |
| `JUICE_IMAGE`, `DVWA_IMAGE`, `WEBGOAT_IMAGE`, `OLLAMA_IMAGE`, `OPENWEBUI_IMAGE` | pinned | |
| `PENTEST_NET`, `PENTEST_ISO` | 10.75.0, live-server | |

- The targets are vulnerable on purpose. The lab's NAT network is reachable from this
  host only; don't bridge it, and take the lab down when you're done.
- OSCP's AD set is Windows; Samba covers enumeration, password spraying, AS-REP
  roasting and the LDAP/SMB attacks, but not Windows privilege escalation, and
  Kerberoasting only enumerates: Samba's TGS issuance to impacket/netexec fails with
  `KRB_AP_ERR_INAPP_CKSUM`, so extracting the ticket wants a real Windows DC. A Windows
  target needs a Windows variant in mkvm (not there yet).
- Spoilers: `/root/corp-accounts.txt` on dc1.
- Kali's metapackages are a few GB: the attacker step takes 15-30 minutes.

### ai: using AI tools (a course, not one certification)

The machine for the course in [docs/courses/ai/](courses/ai/README.md). ai1 (Ubuntu) has the
coding agents Claude Code, GitHub Copilot CLI, Codex CLI and Antigravity CLI; bubblewrap and
Anthropic's sandbox-runtime (`srt`); Ollama with two small models, Open WebUI, and llama.cpp
(off until asked for); n8n; and in `~/ai-course` the exercise projects, each a git repo, with
CrewAI, PyTorch and Playwright in virtualenvs. Everything runs on the CPU.

| var | default | |
|---|---|---|
| `AI_MODELS` | qwen3.5:2b qwen3.5:0.8b nomic-embed-text:latest | models for Ollama |
| `AI_CONTEXT` | 32768 | Ollama's context length in tokens; more takes more RAM |
| `AI_VCPUS`, `AI_MEMORY`, `AI_DISK` | 6, 10240, 35 | raise them for bigger models |
| `CLAUDE_CHANNEL` | stable | Claude Code's apt channel (or latest) |
| `COPILOT_VERSION`, `CODEX_VERSION`, `SRT_VERSION`, `UV_VERSION`, `CREWAI_VERSION`, `AI_TORCH_VERSION`, `AI_ST_VERSION`, `AI_PLAYWRIGHT_VERSION`, `AI_PLAYWRIGHT_MCP_VERSION`, `AI_NODE_MAJOR`, `AI_ANTHROPIC_VERSION`, `AI_OPENAI_VERSION`, `AI_CLAUDE_AGENT_VERSION`, `AI_OPENAI_AGENTS_VERSION` | pinned | |
| `AI_OLLAMA_IMAGE`, `AI_OPENWEBUI_IMAGE`, `N8N_IMAGE`, `LLAMACPP_IMAGE`, `AI_GGUF_URL`, `AI_GGUF_SHA256` | pinned | |
| `AI_PGVECTOR_IMAGE`, `AI_EMBED_MODEL` | pinned, nomic-embed-text:latest | the database and the model Open WebUI uses to search in uploaded documents |
| `AI_NET`, `AI_ISO` | 10.96.0, live-server | |

- **Logins are yours.** Nothing is signed in, and no key is copied to the VM. The local models need no account.
- **Disk:** the VM uses about 28 GB. mkvm refuses a disk larger than the free space in the pool, and a host
  that runs full pauses its VMs.
- The Ollama image is the `-rocm` one: it runs on the CPU just as well, and is half the size of
  the one with CUDA libraries. With an NVIDIA GPU passed through, use the ordinary tag.
- Ubuntu's own AppArmor profile for `bwrap` stops the sandbox of Claude Code (and `srt`). The lab
  replaces it with the one from Claude Code's documentation, which lets any program get a user
  namespace through `bwrap`: fine here, think about it on a shared server.
- CrewAI doesn't support Ubuntu 26.04's Python 3.14, so the virtualenvs get Python 3.13 from uv.
- Ollama, Open WebUI and n8n listen on the lab network without TLS, and Ollama has no login. Whoever
  opens Open WebUI and n8n first becomes the administrator: do it right away.
- Open WebUI's slim image can't read uploaded documents by itself, so the lab adds PostgreSQL with pgvector and lets
  Ollama make the embeddings. Open WebUI remembers its settings from the first start. In a lab from before 2026-12-28,
  run `mklab setup ai`, and if uploads still fail, start it from empty. **This deletes its accounts and chats:**
  `cd /opt/ai-lab && docker compose rm -sf open-webui && docker volume rm ai-lab_open-webui && docker compose up -d`.
- n8n 3.7.6 answers 404 for the ticket flow from before 2026-12-28. Take the new `triage.json` from
  `lib/labs/files/ai/n8n/`: the setup doesn't overwrite the one in `~/ai-course`.
- The lab's user is in the `docker` group, which is the same as root on this VM.
- Existing files in `~/ai-course` are never overwritten. For a fresh start of one project, delete it and run
  `mklab setup ai`.

### sandbox: AI agents with a spending limit

agent1 has the same coding agents as the `ai` lab; keys1 holds the API keys behind LiteLLM (with PostgreSQL) and
nginx, counts the cost and stops at a budget. The design, the accounts to make and what it doesn't protect against:
[sandbox.md](sandbox.md).

| var | default | |
|---|---|---|
| `SANDBOX_BUDGET`, `SANDBOX_PERIOD` | 20, 30d | USD for all agents together, and when it starts again |
| `SANDBOX_KEY_DAYS` | 7 | life of the agent's gateway key; `mklab setup sandbox` makes a new one |
| `SANDBOX_MODELS` | see the lab file | `provider/model`, only these work; each must be in the price list |
| `SANDBOX_PRICES` | pinned | commit of LiteLLM's price list; a newer one for newer models |
| `SANDBOX_DESKTOP` | 0 | 1: VS Code, Chrome and a screen (VNC through SSH) on agent1; see sandbox.md |
| `SANDBOX_ALLOW` | empty | private networks agent1 may reach, e.g. another lab's `10.70.0.0/24` |
| `SANDBOX_MEMORY`, `SANDBOX_DISK` | 6144, 30 | agent1 |
| `SANDBOX_LITELLM_IMAGE`, `SANDBOX_POSTGRES_IMAGE`, `SANDBOX_NGINX_IMAGE` | pinned | |
| `SANDBOX_NET`, `SANDBOX_ISO` | 10.98.0, live-server | |

- API keys don't go in `mkvm.local.conf`: type them on keys1, at `sandbox provider add`.
- A model without a price would be free in the budget, so then the gate stays closed and the step fails.
- agent1 can't reach private networks, this host included. A browser on this host can reach agent1.

### containers: Docker and Podman (a course; EX188, DCA)

The machines for the course in [docs/courses/containers/](courses/containers/README.md). box1 is where you
work; box2 is another machine that pulls from your registry, tests published ports and joins a swarm.
Both have Docker Engine (Docker's apt repo) and Ubuntu's Podman, Buildah and Skopeo.

| var | default | |
|---|---|---|
| `CONTAINERS_MEMORY`, `CONTAINERS_DISK` | 4096, 30 | box1 |
| `HADOLINT_VERSION`, `TRIVY_VERSION`, `COSIGN_VERSION` | pinned | release binaries, checksums verified |
| `CONTAINERS_NET`, `CONTAINERS_ISO` | 10.97.0, live-server | the course's text uses 10.97.0.11 |

- No registry and no containers run after `up`: making them is the exercise.
- Docker and Podman follow their repos, so the versions move. The exercises use image tags such as `nginx:1.30-alpine`.
- **Docker Hub's limit** on pulls without a login is per public address. The whole course uses some dozens; a `toomanyrequests` means wait, or `docker login`.
- The lab's user is in the `docker` group, which is the same as root on these VMs.
- Ubuntu 26.04's AppArmor profile for `pasta` refuses signals from Podman, so removing the last container of a rootless
  network fails with "rootless netns: kill network process: permission denied". The lab adds one line to the profile.
- `~/containers` is never overwritten. For a fresh start of one folder, delete it and run `mklab setup containers`.

### cloud: OpenTofu and emulated clouds (two courses)

The machine for [docs/courses/opentofu/](courses/opentofu/README.md) and [docs/courses/cloud/](courses/cloud/README.md): cloud1 with OpenTofu, `terraform` (from HashiCorp's apt repository, to compare with), conftest, `aws`, `az`, `gcloud`, tflint and
Trivy, and the [Floci](https://github.com/floci-io/floci) emulators of AWS, Azure and Google Cloud in containers.

| var | default | |
|---|---|---|
| `CLOUD_MEMORY`, `CLOUD_DISK` | 4096, 40 | |
| `FLOCI_AWS_IMAGE`, `FLOCI_AZURE_IMAGE`, `FLOCI_GCP_IMAGE` | pinned by digest | |
| `TFLINT_VERSION`, `TRIVY_VERSION`, `CONFTEST_VERSION` | pinned | release binaries, checksums verified |
| `CLOUD_NET`, `CLOUD_ISO` | 10.80.0, live-server | |

- No account and no login at any cloud. The emulators listen on the VM's 127.0.0.1 only: they have no login, and they
  hold the Docker socket (some services start real containers), which is the same as root on the VM.
- The VM trusts the Azure emulator's own certificate, because the `azurerm` provider insists on HTTPS.
- Emulators don't check rights, quotas or prices. A green `apply` here isn't proof that it works in the real cloud.
- `~/opentofu` and `~/cloud` are never overwritten; new exercise files come with `mklab setup cloud`.

### cloudstack: Apache CloudStack

mgmt1 (management server, MySQL, NFS for primary and secondary storage) and kvm1..n (KVM hosts, nested). `up` makes a
whole zone: pod, cluster, hosts, storage and the two system VMs. It is module 5 of the cloud course.

| var | default | |
|---|---|---|
| `CLOUDSTACK_VERSION` | 4.23 | the apt repo |
| `CLOUDSTACK_HOSTS`, `CLOUDSTACK_KVM_MEMORY` | 2, 5120 | hosts, and MiB for each |
| `CLOUDSTACK_MGMT_MEMORY`, `CLOUDSTACK_DISK` | 5120, 40 | mgmt1 |
| `CLOUDSTACK_ZONE` | 1 | 0: make the zone yourself in the web console |
| `CMK_VERSION`, `CMK_SHA256` | pinned | CloudMonkey, the CLI |
| `CLOUDSTACK_NET` | 10.82.0 | .200-.219 system VMs, .220-.250 public addresses |

- Needs **nested virtualization** on the host. A download of about 2 GB.
- The admin password is made by the lab: `/root/cloudstack-admin-password` on mgmt1.
- Memory is promised twice over in the cluster, and each instance still starts with all it asked for
  (`vm.min.memory.equals.memory.divided.by.mem.overprovisioning.factor=false`): with half of it, a 512 MB machine doesn't boot.
- Templates from a URL: CloudStack doesn't follow redirects, so give the address of the file itself.
- All traffic shares one bridge, and libvirt on the hosts runs without a security driver: a lab, not a pattern to copy.

### ubuntu: Canonical Academy (Linux Terminal, Ubuntu Desktop, Ubuntu Server)

The machine for [docs/courses/ubuntu/](courses/ubuntu/README.md): desk1 with GNOME, three spare 5 GiB disks (vdb, vdc,
vdd), a second NIC on an isolated network, and LXD for more machines.

| var | default | |
|---|---|---|
| `UBUNTU_ISO` | live-server | `ubuntu-24.04` with that ISO in `~/var/lib/iso`: the release the 2024 exams use |
| `UBUNTU_MEMORY`, `UBUNTU_DISK` | 6144, 50 | |
| `UBUNTU_NET`, `UBUNTU_PRIV_NET` | 10.80.1, 10.80.2 | |

- **The screen** is VNC on the *hypervisor's* 127.0.0.1, without a password: `virt-viewer ub-desk1`, or
  `virsh vncdisplay ub-desk1` and any VNC program (from another machine through `ssh -L`). It shows GRUB and
  single user mode too, which a VNC server inside the VM couldn't.
- The desktop is installed on top of Ubuntu Server, so the *installer* you meet is the server's. NetworkManager runs the network.
- `~/ubuntu/break.sh` makes faults to repair. Take a snapshot first: `virsh snapshot-create-as ub-desk1 clean`.

### oracle: Oracle Certified Professional (DBA, Java SE)

db1 (RHEL 9, 2 vCPU, 6 GiB, 50 GiB): the preinstall RPM from yum.oracle.com (its
signature checked), Oracle AI Database 26ai Free from oracle.com (SHA-256 checked),
configured as CDB `FREE` with PDB `FREEPDB1`; JDK 21 from the RHEL DVD. The SYS/SYSTEM
password is asked once (`ORACLE_PASSWORD`).

| var | default | |
|---|---|---|
| `ORACLE_RPM`, `ORACLE_RPM_SHA256` | 23.26.4 el9 | from the download page of Oracle AI Database Free |
| `ORACLE_PREINSTALL` | oracle-ai-database-preinstall-26ai-1.0-4.el9 | |
| `ORACLE_NET`, `ORACLE_ISO` | 10.76.0, rhel-9 | |

- Free is limited to 2 CPUs, 2 GB of SGA+PGA and 12 GB of user data, and has no Data
  Guard. For Enterprise Edition (19c), the installer zip needs an Oracle login.
- The download is 1.5 GB and `configure` takes 10-20 minutes.

## When something fails

- Read the step's output: every script line is prefixed with the VM name. The install
  logs are in `~/.local/state/mklab/<lab>/<vm>.log`.
- Fix and run `mklab up <lab>` again; finished steps are skipped.
- A VM that won't install: `mklab up <lab> <vm>` after `rmvm <prefix>-<vm>`.
- Ubuntu 26.04's installer hangs (silently, nothing written to disk) with 1 vCPU or
  1 GiB RAM: give Ubuntu VMs at least 2 vCPUs and 2 GiB.
- A VM made again right after `rmvm` may get a pool address instead of its fixed one:
  the network's DHCP server still holds the old VM's lease (one hour). Reboot the VM
  after that, or wait before making it again.
- Packages not found on RHEL: was the VM made with `-D` (DVD attached), or are `RHSM_*`
  set? `mklab ssh <lab> root@<vm> dnf repolist`.
- Clean up: `mklab down <lab>` removes the VMs, their disks, reservations and networks.

## Writing a new lab

1. Copy the lab closest to it in `lib/labs/` and change the header: `LAB_DESC`,
   `LAB_PREFIX`, a free `10.7x.0`-`10.9x.0` network in a `<LAB>_NET` variable, versions at the
   top as `VAR=${VAR:-default}`.
2. VMs with `lab_vm` (mkvm options; `-N lan,ip=...` for a fixed address, `-D` for RHEL
   without RHSM), secrets with `lab_password`, files from this host (licences) with
   `lab_copy VM FILE PATH`.
3. Setup with `lab_step` functions that call `lab_script VM script.sh VAR...`. The
   scripts (`lib/labs/scripts/`) run as root with `scripts/lib.sh` in front (`log`,
   `retry`, `wait_for`, `fail`, `os_major`, `install_bin`, `helm_up`, `lb_service`, ...),
   and must be idempotent. A script can't
   reboot its VM: change what needs it, then call `lab_reboot "VM..."` from the step.
4. Install from official packages, repos, release manifests or helm charts; no `curl |
   sh`. A CLI shipped only as a release binary: `install_bin` (pinned, checksum checked).
5. `lab_info` with the addresses, logins and the exam topics as exercises.
6. Keep the file hypervisor-neutral (no virsh); run `./setup.sh` to link the new files.

The lab language is in the header of `bin/mklab`; the rules behind it are in `AGENTS.md`.
