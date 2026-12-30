# lab

Scripts, config and templates for building test and certification labs in VMs
(KVM/libvirt today; Proxmox VE and vCenter planned), shared across hosts and user
IDs. Files are symlinked into `$HOME` by `setup.sh`, which also puts `~/bin` in
`PATH` (via `~/.bashrc`).

```
git clone <this repo> ~/src/lab
~/src/lab/setup.sh        # -n for a dry run
```

| Repo path       | Linked to        | What                                     |
|-----------------|------------------|------------------------------------------|
| `bin/`          | `~/bin/`         | scripts                                  |
| `etc/`          | `~/etc/`         | one config file per script               |
| `lib/iso/`      | `~/lib/iso/`     | kickstart / autoinstall templates (mkvm) |
| `lib/mkvm/`     | `~/lib/mkvm/`    | code shared by mkvm, mkvcsa, rmvm, mklab; hypervisor backends |
| `lib/labs/`     | `~/lib/labs/`    | lab definitions for mklab                |

See `AGENTS.md` for the design rules (hypervisors, many hosts/users/domains).

Not in git, kept per host/user:

- `~/var/lib/iso/*.iso` — install ISOs for mkvm, mkvcsa and mklab
  (`~/var/lib/iso/` is created by `setup.sh`)
- `~/etc/*.local.conf` — overrides and secrets, e.g. password hashes and the
  ESXi/vCenter lab passwords in `~/etc/mkvm.local.conf`

Nothing in this repo logs in for you: each user brings their own credentials.
Guest passwords are asked for at install time unless you put hashes
(`openssl passwd -6`) in `~/etc/mkvm.local.conf`. The guest user and root get
**your** SSH public key: `VM_SSH_KEY_FILE`, or else the first of
`~/.ssh/id_ed25519.pub`, `id_ecdsa.pub`, `id_rsa.pub` found on the host. mklab needs
one (`ssh-keygen -t ed25519` if you have none).

## mkvm

Create a KVM guest with an unattended install over serial console
(RHEL 8/9/10 kickstart, Ubuntu Server autoinstall, Kali preseed, ESXi, pfSense). The VM name is the
guest hostname. `mkvm -V` lists the variants and whether their ISO is there.

```
mkvm web01 rhel-9
mkvm -c 4 -m 8192 -d 50 db01 rhel-10
mkvm -u admin u01 ubuntu-26.04
mkvm -l          # list ISOs and templates
mkvm -V          # list supported variants
mkvm -N default -N lan1,ip=10.1.1.5/24 r1 rhel-10   # several NICs
mkvm -e 5 -e 5 st1 ubuntu   # two empty 5 GiB data disks (vdb, vdc)
mkvm -m 4096 -d 60 k1 kali  # Kali from the netinst ISO (packages from http.kali.org)
mkvm -G desk ubuntu         # with a screen: VNC on this machine's 127.0.0.1 ('virt-viewer desk')
mkvm -h
rmvm web01       # delete a VM with its disks and IP reservation
```

### ESXi and vCenter

`mkvm <name> esxi` installs ESXi nested in KVM from `VMware-VMvisor-Installer-*.iso`
(template `esxi-ks.cfg`), waits until it is up and prints its URL. It gets a fixed IP and
DNS name in the libvirt network. `mkvcsa` deploys vCenter onto it from
`VMware-VCSA-all-*.iso` and adds the host to a datacenter:

```
mkvm esx01 esxi             # ~10 min
mkvcsa vc01 esx01           # 20-60 min
rmvm esx01 vc01             # gone again
```

Needs nested virtualization in KVM (on by default on Ubuntu), `jq` and `udisksctl`.
Defaults (4 vCPU, 20 GiB RAM, 250 GiB thin disk; tiny vCenter) are in `~/etc/mkvm.conf`.
ESXi holds on to all of its RAM, so with vCenter the host needs about 20 GiB free.
Host disk use grows to about 35 GiB with vCenter, and space freed inside ESXi
(deleted VMs) is not given back: `rmvm` the lab and make a new one instead.

Names are `<name>.lab.internal` (`LAB_DOMAIN`) unless `DOMAIN` is set; they resolve
in the libvirt network. For the vCenter login in a browser on this host, let it use
that DNS too (until reboot):
`sudo resolvectl dns virbr0 192.168.122.1; sudo resolvectl domain virbr0 '~lab.internal'`

### pfSense

`mkvm <name> pfsense` installs pfSense CE from `netgate-installer-*.iso` (a `.iso.gz`
is unpacked on first use). The Netgate Installer has no answer file, so mkvm drives it
over the serial console and writes the firewall's `config.xml` itself: no setup wizard.
NICs come from `-N` in order (WAN, LAN, OPT1...); the WAN needs DHCP and Internet while
installing. `pfsense-2.8` picks an older version. Admin password: `PFSENSE_PASSWORD`
in `~/etc/mkvm.local.conf`, or asked for.

```
mkvm -N default -N lan1,ip=10.1.1.1/24,dhcp=10.1.1.100-10.1.1.199 fw1 pfsense
```

## mklab

A lab is a set of networks and VMs, described in `~/lib/labs/<lab>.lab` and made
with mkvm (the firewalls in parallel). Local KVM now; Proxmox and vCenter backends
are planned (`-H`).

```
mklab list
mklab info pfsense       # topology, addresses, logins, exercises
mklab up pfsense         # ~15 min; again to finish/repair, or 'up pfsense fw-a1'
mklab status pfsense     # VMs, state and addresses
mklab ssh cka cp1        # log in (root@cp1 for root)
mklab ssh-config >> ~/.ssh/config   # then: ssh cp1.cka.lab.internal (by name)
mklab setup cka          # run the setup steps again (they skip what is done)
mklab down pfsense
```

| Lab         | What                                                                  | RAM     |
|-------------|-----------------------------------------------------------------------|---------|
| `pfsense`   | pfSense: HA pair with 2 WANs, second site, 2 clients                  | ~7 GiB  |
| `lfcs`      | 2 plain Ubuntu servers, 3 spare disks each, a second network          | 4 GiB   |
| `rhel`      | 2 RHEL 10 servers, 3 spare disks each, a second network (RHCSA)        | 4 GiB   |
| `ansible`   | a control node (ansible-core) + 3 managed RHEL nodes, SSH+sudo wired up | 7 GiB  |
| `cka`       | kubeadm on Ubuntu: 1 control plane + 2 workers + a bare VM; Calico, MetalLB, Traefik, Envoy Gateway, helm, etcdctl | 10 GiB |
| `ckad`      | kubeadm on Ubuntu: 1 + 1, podman, MetalLB, Traefik, Envoy Gateway      | 6 GiB   |
| `cks`       | kubeadm 1 + 1, plus Falco, gVisor, AppArmor, Trivy, kube-bench, kubesec, Traefik | 6 GiB |
| `ckne`      | kubeadm 1 + 2 with Cilium (no kube-proxy, Hubble, Gateway API, LB IPAM), Multus | 9 GiB |
| `ica`       | kubeadm 1 + 2, MetalLB, Istio (istioctl), Kiali, Jaeger, Bookinfo, a VM for the mesh | 12 GiB |
| `platform`  | kubeadm 1 + 2: Gitea, Argo CD/Rollouts/Workflows/Events, Flux, Kyverno, Crossplane, cert-manager, kube-prometheus-stack | 16 GiB |
| `pca`       | Prometheus, Alertmanager, Pushgateway, exporters, Grafana + a target  | 4 GiB   |
| `otca`      | OpenTelemetry Demo (docker compose) + otelcol-contrib on Ubuntu       | 8 GiB   |
| `cba`       | a Backstage app (create-app) in dev mode on Ubuntu                    | 6 GiB   |
| `vault`     | HashiCorp Vault: 3-node Raft cluster, TLS, transit auto-unseal, a DR cluster; Enterprise with `VAULT_LICENSE` | 10 GiB |
| `openbao`   | the same with OpenBao                                                 | 10 GiB  |
| `artifactory` | JFrog Artifactory on PostgreSQL + JFrog CLI (OSS; Pro with a licence); `ARTIFACTORY_HA=1`: 2 nodes, LB, NFS, DR node | 6 GiB, HA 18 GiB |
| `gitlab`    | GitLab EE (Omnibus) + a runner (Docker executor); Duo with a licence  | 11 GiB  |
| `elastic`   | Elasticsearch 3 nodes + a remote cluster, Kibana, Fleet Server, APM, an agent with Elastic Defend | 15 GiB (`ELASTIC_SMALL=1`: 8) |
| `splunk`    | Splunk Enterprise (trial) + 2 Universal Forwarders, deployment server, optional BOTS v3 | 12 GiB |
| `pentest`   | Kali (desktop over RDP), Samba AD with weak accounts, a vulnerable web/Linux box, a local LLM (Ollama, Open WebUI) | 15 GiB (`PENTEST_AI=0`: 9) |
| `containers` | the containers course: Docker Engine, Podman, Buildah, Skopeo, Trivy, Cosign on 2 Ubuntu servers, and 12 broken containers to repair | 6 GiB |
| `cloud`     | the OpenTofu and cloud courses: OpenTofu, Terraform, the CLIs of AWS, Azure and Google Cloud, and local emulators of all three (no account needed) | 4 GiB |
| `cloudstack` | Apache CloudStack: a management server and nested KVM hosts, with a zone ready to use | 15 GiB (`CLOUDSTACK_HOSTS=1`: 10) |
| `ubuntu`    | the Ubuntu SysAdmin course: Ubuntu with a desktop on a VNC screen, 3 spare disks, LXD | 6 GiB |
| `ai`        | the AI course: coding agents (Claude Code, Copilot CLI, Codex, Antigravity), Ollama, llama.cpp, Open WebUI, n8n, CrewAI, PyTorch | 10 GiB |
| `sandbox`   | [AI agents with a spending limit](docs/sandbox.md): coding agents on one VM, the API keys and a budget (LiteLLM) on another | 9 GiB |
| `oracle`    | Oracle AI Database 26ai Free on RHEL 9, JDK 21                        | 6 GiB   |
| `rancher`   | Rancher on RKE2 (official RPMs) on RHEL 8: 3 servers + 3 agents       | 18 GiB, ~50 GiB disk |
| `idm`       | Red Hat IdM on RHEL 8: server, replica-to-be, 2 clients               | 9 GiB   |
| `satellite` | Foreman + Katello (or Red Hat Satellite) on RHEL 9 + RHEL 8 and 9 clients | 11 GiB |

### Which lab for which certification

The Golden Kubestronaut exams, and the others the labs are for. *Hands-on* exams are
done in a live terminal: practise them in the lab. The multiple-choice ones only need
a place to try things out.

| Certification | Exam | Lab |
|---|---|---|
| CKA, Certified Kubernetes Administrator | hands-on | `cka` |
| CKAD, Certified Kubernetes Application Developer | hands-on | `ckad` (or `cka`) |
| CKS, Certified Kubernetes Security Specialist | hands-on | `cks` |
| LFCS, Linux Foundation Certified System Administrator | hands-on | `lfcs` |
| RHCSA, Red Hat Certified System Administrator (EX200) | hands-on | `rhel` |
| RHCE, Red Hat Certified Engineer in Ansible (EX294) | hands-on | `ansible` |
| Canonical Academy: Using Linux Terminal, Ubuntu Desktop, Ubuntu Server | multiple choice + hands-on | `ubuntu`; [course](docs/courses/ubuntu/README.md) |
| CNPE, Certified Cloud Native Platform Engineer | hands-on | `platform` |
| CKNE, Certified Kubernetes Network Engineer | hands-on | `ckne` |
| ICA, Istio Certified Associate | hands-on (mostly) | `ica` |
| KCNA, Kubernetes and Cloud Native Associate | multiple choice | any Kubernetes lab (`ckad` is the smallest) |
| KCSA, Kubernetes and Cloud Native Security Associate | multiple choice | any Kubernetes lab; `cks` has the security tools |
| PCA, Prometheus Certified Associate | multiple choice | `pca` (Prometheus in Kubernetes: `platform`) |
| CCA, Cilium Certified Associate | multiple choice | `ckne` |
| CAPA, Certified Argo Project Associate | multiple choice | `platform` |
| CGOA, Certified GitOps Associate | multiple choice | `platform` (Argo CD, Flux, Gitea) |
| CBA, Certified Backstage Associate | multiple choice | `cba` |
| OTCA, OpenTelemetry Certified Associate | multiple choice | `otca` |
| KCA, Kyverno Certified Associate | multiple choice | `platform` (`PLATFORM_PARTS=kyverno` for just Kyverno) |
| CNPA, Certified Cloud Native Platform Engineering Associate | multiple choice | `platform` |
| Netgate pfSense | | `pfsense` |
| Red Hat EX362 (IdM) | hands-on | `idm` |
| Red Hat Satellite (EX403) | hands-on | `satellite` |
| SUSE Rancher | | `rancher` |
| HashiCorp Vault Operations Advanced | hands-on (lab-based) and multiple choice | `vault` (Enterprise features: `VAULT_LICENSE`), `openbao`; [course](docs/courses/vault/README.md) |
| OpenBao | | `openbao` |
| JFrog Certified Artifactory Associate | multiple choice | `artifactory` (Pro features: `JFROG_LICENSE_FILE`) |
| JFrog Certified Security Associate | multiple choice | `artifactory` for the platform; Xray, Curation and Advanced Security need a JFrog cloud trial |
| JFrog Artifactory HA & DR | | `artifactory` with `ARTIFACTORY_HA=1` and Enterprise licences |
| GitLab Duo Agent Platform | | `gitlab` with a Premium/Ultimate + Duo licence (`GITLAB_LICENSE_FILE`), or a GitLab.com trial |
| Elastic Certified Engineer | hands-on | `elastic` |
| Elastic Certified Observability Engineer | hands-on | `elastic` (Fleet, APM, agent) |
| Elastic Certified SIEM Analyst | hands-on | `elastic` (Elastic Defend, prebuilt detection rules) |
| Splunk Enterprise Certified Admin | multiple choice | `splunk` |
| Splunk Certified Cybersecurity Defense Analyst / Engineer / Architect | multiple choice | `splunk` with `SPLUNK_BOTS=1`; Enterprise Security is a paid app: put it in `SPLUNK_APPS_DIR` |
| OSCP, OffSec Certified Professional | hands-on | `pentest` (AD here is Samba, not Windows) |
| CompTIA PenTest+ | multiple choice + simulations | `pentest` |
| CompTIA SecAI+ | multiple choice + simulations | `pentest` (ai1: a local LLM to attack, garak on Kali) |
| Red Hat EX188 (containers with Podman), Docker Certified Associate | hands-on / multiple choice | `containers`; [course](docs/courses/containers/README.md), [which certification](docs/courses/containers/16-certifications.md) |
| AWS (CLF, SAA, SOA), Azure (AZ-900, AZ-104), Google Associate Cloud Engineer | multiple choice, some with labs | `cloud`; [course](docs/courses/cloud/README.md), [which certification](docs/courses/cloud/09-certifications.md) |
| Terraform Associate, Infrastructure Engineer Professional, Authoring & Operations Advanced | multiple choice, multiple choice, hands-on (lab-based) | `cloud`; [course](docs/courses/opentofu/README.md), [the exams](docs/courses/opentofu/10-certifications.md), [trial exams](docs/courses/opentofu/11-trial-exams.md) |
| GitHub Copilot (GH-300), Agentic AI Developer (GH-600) | scenario questions | `ai`; [course](docs/courses/ai/README.md), [notes on AI certifications](docs/courses/ai/22-certifications.md) |
| Oracle Certified Professional: Database Administrator | multiple choice | `oracle` |
| Oracle Certified Professional: Java SE 21 Developer | multiple choice | `oracle` (JDK 21), or any Linux VM with a JDK |

Kubernetes labs install the exam's version (`K8S_VERSION`, 1.37). Labs don't depend
on each other, but RAM does: on a 32 GiB host run one big lab at a time
(`mklab down` the last one first).

Every lab has its own NAT network (10.7x-10.9x.0.0/24) and DNS domain `<lab>.lab.internal`.
VMs get fixed addresses; after the install mklab runs setup steps in them as root
(scripts in `lib/labs/scripts/`, by SSH key). Packages come from official repos
(pkgs.k8s.io, rpm.rancher.io, the vendors' apt repos and release packages); RHEL labs use the RHEL DVD
as their repo, or Red Hat's when `RHSM_ORG`/`RHSM_ACTIVATION_KEY` are set in
`~/etc/mkvm.local.conf` (`SAT_PRODUCT=satellite` needs that; the default, Foreman, doesn't). Versions and sizes are at the top of
each lab file and can be overridden in `~/etc/mkvm.local.conf`.

`pfsense`: for the Netgate pfSense certification. An HA pair (fw-a1/fw-a2) with two
WANs and a sync network, a second site (fw-b1) to build VPNs to, and a client on each
LAN. 3 GiB RAM for the firewalls plus 2 GiB per client; `PFLAB_NET` (10.81) and
`PFLAB_CLIENT_ISO` (rhel-10) can be changed in `~/etc/mkvm.local.conf`. HA, VPN and
multi-WAN are left to you to configure; `mklab info pfsense` suggests the addresses.

Per-lab details (prerequisites, settings, reaching a lab from the host, pitfalls,
writing a new lab): [docs/labs.md](docs/labs.md).

Per-certification study guides — official objectives (linked and dated), explanations,
exercises, worked solutions and a PASS/FAIL verification script — are under
[docs/certs/](docs/certs/), one Markdown file per certification (with its checker in
[docs/certs/verify/](docs/certs/verify/)). More are added over time.

Courses that aren't about one certification are under [docs/courses/](docs/courses/):
[Using AI](docs/courses/ai/README.md), a practical course on Claude, ChatGPT/Codex, Gemini and
Copilot, coding agents, sandboxing, local models and automation, with the `ai` lab;
[Containers](docs/courses/containers/README.md), Docker and Podman from the first container to your own registry,
networks, limits and troubleshooting, with the `containers` lab;
[OpenTofu](docs/courses/opentofu/README.md), infrastructure as text without a cloud account, with the `cloud` lab;
[Vault and OpenBao](docs/courses/vault/README.md), secrets in operation, with the `vault` and `openbao` labs;
[Cloud](docs/courses/cloud/README.md), AWS, Azure and Google Cloud side by side on local emulators, with free
tiers, training labs and partner programmes, with the `cloud` and `cloudstack` labs; and
[Ubuntu SysAdmin](docs/courses/ubuntu/README.md), for Canonical Academy's exams, with the `ubuntu` lab.

How long they take (each module says it at the top, and each course has a table):

| Course | Modules | Read | Exercises | Total |
|---|---|---|---|---|
| [Using AI](docs/courses/ai/README.md) | 36 | ~10 h | ~90 h | ~100 h |
| [Containers](docs/courses/containers/README.md) | 18 | ~6 h | ~42 h | ~48 h |
| [OpenTofu](docs/courses/opentofu/README.md) | 11 | ~3 h | ~27 h | ~30 h |
| [Vault and OpenBao](docs/courses/vault/README.md) | 11 | ~4 h | ~30 h | ~33 h |
| [Cloud](docs/courses/cloud/README.md) | 10 | ~2.5 h | ~29 h | ~31 h |
| [Ubuntu SysAdmin](docs/courses/ubuntu/README.md) | 15 | ~4.5 h | ~46 h | ~50 h |
| **All six** | **101** | **~30 h** | **~263 h** | **~293 h** |

These are estimates, from the length of the text and what the exercises ask for. Nobody has been timed. Reading includes the solutions; installing a lab for the first time comes in addition.

**Keeping track:** `course` remembers what you have read and done in the courses and guides, in a private repo of
your own, and makes flash cards for Anki. See [docs/progress.md](docs/progress.md), also for reading it all in Obsidian.

Host setup (Ubuntu): `sudo apt install qemu-system-x86 qemu-utils libvirt-daemon-system
libvirt-clients virtinst ovmf xorriso && sudo usermod -aG libvirt,kvm $USER`

## License

MIT, see [LICENSE](LICENSE).
