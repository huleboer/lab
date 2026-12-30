# AGENTS.md

Notes for AI agents (and people) working on this repo: a set of
scripts and config, linked into `$HOME` by `setup.sh`, mostly for building test and
certification labs in VMs.

## Layout

- `bin/` - commands: `mkvm` (one VM, unattended install), `rmvm`, `mkvcsa` (vCenter on a
  nested ESXi), `mklab` (a lab: networks and several VMs, from a lab file).
- `etc/mkvm.conf` - shared defaults. Per-host/per-user values and passwords go in
  `~/etc/mkvm.local.conf`, which is never in git. **Never read or print its values.**
- `lib/iso/` - answer-file templates (kickstart, autoinstall). The install ISOs live in
  `~/var/lib/iso/` (not in git; `setup.sh` creates the folder).
- `lib/mkvm/` - shared code: `net.sh` (libvirt network/IP helpers), `console.py`
  (serial console automation), `pfsense.py` (Netgate Installer driver),
  `backend-<hypervisor>.sh` (the `mklab` backends).
- `lib/labs/<lab>.lab` - lab definitions (bash, sourced by `mklab`; see `bin/mklab` header).
- `docs/labs.md` - user documentation for the labs: prerequisites, settings, pitfalls.
  Update it with a lab (new variable, new pitfall). Not linked into `$HOME`.
- `docs/sandbox.md` - the `sandbox` lab's design, and the accounts and limits it wants. Never put account names, mail
  addresses or keys there.
- `docs/certs/<cert>.md` - per-certification study guides: the official exam objectives
  (linked and dated - verify the URL, never invent one), an explanation of each domain,
  exercises, worked solutions, and a read-only verification script
  `docs/certs/verify/<cert>.sh` that prints PASS/FAIL per exercise. `lfcs.md` is the
  template. Not linked into `$HOME`.
- `docs/courses/<course>/` - courses that aren't about one certification: numbered modules (what
  it means, exercises, how to solve), a README with the module table, and a read-only `verify.sh`.
  `ai/` was the first; then `containers/` (Docker and Podman), `opentofu/`, `cloud/` (AWS, Azure, Google Cloud, CloudStack; both on the `cloud` lab), `vault/` (Vault and OpenBao, on the `vault` and `openbao` labs) and `ubuntu/` (Canonical Academy). Prices, versions and product claims are linked and dated. Not linked into `$HOME`.
- `docs/site/` + `.github/workflows/pages.yml` - publish a web site (mdBook on GitHub Pages): a front page at the root, and each course in `COURSES` in `build.py` under `courses/<course>/` (now `ai`, `containers`, `opentofu`, `vault`, `cloud` and `ubuntu`). It takes the menu from the module table in the course's README, and stops on a dead link.
- `docs/courses/ai/img/` - screenshots. Take them in a clean profile: no real names, paths, accounts or mail addresses in the picture. Say the version and the date in the text.
- `bin/course` + `docs/progress.md` - tracks progress in the courses and guides (kept in the user's own private folder,
  never here) and makes Anki cards. It reads the texts, so keep their form: `## Exercises` and `## How to solve` with
  matching `1.` lists in courses; `**Exercises.** 1) ...` and code blocks under each `## ` in guides.
- `lib/labs/files/<lab>/` - files a lab copies to its VMs (exercise projects).
- `setup.sh` - symlinks every file under bin, etc, lib into `$HOME` (same relative path).
  After adding a file, run it again.

## Hypervisors

The scripts should normally work against:

1. **Local KVM through libvirt/virsh** (`qemu:///system`): priority 1, the only one
   implemented today.
2. **Proxmox VE**: priority 2 (planned).
3. **VMware vCenter**: lowest priority (planned).

The plan is one `mkvm`-style script per hypervisor (e.g. `mkvm` for KVM, later
`mkvm-pve`, `mkvm-vcenter`) with the same options and variants, so labs don't care.
`mklab` picks a backend with `-H` / `LAB_HYPERVISOR`; a backend implements the
functions listed at the top of `lib/mkvm/backend-kvm.sh` (`backend-pve.sh` and
`backend-vcenter.sh` are stubs). Keep lab files hypervisor-neutral: network names,
modes (`nat`/`isolated`), CIDRs and mkvm options only; no virsh in lab files.

## Many machines, users and domains

These scripts run on different computers, under different user IDs, with different
DNS domains. So:

- No hardcoded user names, home paths, hostnames, domains or addresses. Use `$HOME`,
  `$USER`, `XDG_*` paths, and config variables (`DOMAIN`, `LAB_DOMAIN`, `VM_USER`,
  `POOL`, `NETWORK`, `PFLAB_NET`, ...) with sensible defaults.
- Find shared code relative to the script (`readlink -f "$0"`), not by an absolute path.
- Anything host-specific or secret goes in `~/etc/mkvm.local.conf`, never in git.
- Don't assume optional tools exist: check (`command -v`) and say what to install.
- Never use sudo in the scripts; print the command for the user to run instead.

## Conventions

- Bash with `set -euo pipefail`; python3 with the standard library only (no pip
  packages); run python helpers with `python3 -B` (no `__pycache__` in the repo).
- Unattended installs over the serial console (`--graphics none`); the user may watch
  with `virsh console`.
- VM names are hostnames. Networks reservations (DHCP + DNS) are made in the libvirt
  network for VMs that need a stable address (`net.sh`); `rmvm` removes them.
- Big temporary files go under `~/.cache` or `$XDG_STATE_HOME`, not `/tmp` (often tmpfs).
- New OS/appliance support = a new variant in `mkvm`: add it to `VARIANTS` (shown by
  `mkvm -V`), detect it from the ISO name, and give it defaults in `etc/mkvm.conf`.
- New lab = a new `lib/labs/<name>.lab` (see the `bin/mklab` header for the lab
  language). Done: pfsense, lfcs, cka, ckad, cks, ckne, ica, platform, pca, otca, cba,
  vault, openbao, artifactory, gitlab, elastic, splunk, pentest (Kali), ai (AI tools), containers (Docker, Podman), cloud (OpenTofu, emulated clouds), cloudstack, ubuntu (Canonical Academy, desktop over VNC), sandbox (AI agents with a budget), oracle,
  rancher, idm, satellite (Foreman + Katello, or Red Hat Satellite with
  `SAT_PRODUCT=satellite`), rhel (RHCSA), ansible (RHCE EX294). Planned: OpenShift
  (single-node OKD/CRC), SUSE (openSUSE Leap base), OpenStack. The README maps
  certifications to labs: keep that table up to date. Labs install and address the machines and
  the product; the exam topics themselves are left as exercises, listed in `lab_info`.
- Setup inside VMs = `lab_step` functions calling `lab_script VM script.sh VAR=...`:
  the scripts in `lib/labs/scripts/` run as root over SSH (key; the templates allow
  root by key), get `scripts/lib.sh` in front, and must be idempotent (check first):
  `mklab up` and `mklab setup` run every step again. Shared step code goes in
  `lib/labs/include/`.
- Install from official packages/repos (distro, pkgs.k8s.io, rpm.rancher.io, vendor apt
  repos, release .deb/.rpm, release manifests, official helm charts); no curl|sh
  installers. CLIs shipped only as release binaries/tarballs (istioctl, cilium, argocd,
  flux...): `install_bin` in `scripts/lib.sh`, pinned, checked against the release's
  checksums. Pin versions in
  variables at the top of the lab file, overridable in `~/etc/mkvm.local.conf`.
- Each lab gets its own NAT network (10.7x-10.9x.0.0/24, a `<LAB>_NET` variable) and DNS
  domain `<lab>.LAB_DOMAIN`; VMs get fixed addresses (`-N net,ip=...`), which mkvm
  turns into DHCP+DNS reservations.
- Commercial products: install the free edition or the trial by default; a licence
  from `~/etc/mkvm.local.conf` (a string, or a file copied in with `lab_copy`) unlocks
  the rest. Never put licences in git. Generated admin passwords live in a root-only
  file on the VM (`/root/...`); `lab_info` says how to read it.
- Kubernetes labs: `include/k8s.sh` + `k8s_cluster cp "workers" "addons"`; LoadBalancer
  services get `.200`-`.250` of the lab network (MetalLB or Cilium LB IPAM), UIs a fixed
  address there plus a name (`lab_dns`).
- Lab names get a prefix (`LAB_PREFIX`) on the hypervisor, so labs don't collide.

## AI Course Collaboration (Claude, Gemini, OpenAI Codex, GitHub Copilot)

The course `docs/courses/ai/` is an active collaborative project between **Claude (Anthropic)**,
**Gemini (Google)**, **OpenAI (Codex / ChatGPT)**, and **GitHub Copilot (Microsoft)**.

When working on this course, every AI agent should inspect and maintain the accuracy of its own tools:
- **Claude (Anthropic):** Oversee Claude Code CLI (`claude`), `CLAUDE.md`, `.claude/` hooks and settings, Anthropic Python/TypeScript SDKs, and prompt caching.
- **Gemini (Google):** Oversee Gemini CLI, Antigravity CLI (`agy`), `GEMINI.md`, Google Workspace, NotebookLM study audio overviews, and Gemini Live.
- **OpenAI:** Oversee Codex CLI (`codex`), OpenAI API / structured outputs, ChatGPT Canvas, and Advanced Voice Mode.
- **GitHub Copilot (Microsoft):** Oversee Copilot CLI (`copilot`), VS Code Copilot agent mode, `.github/` instructions, and GitHub Actions review bots.

**Collaboration rules for all models:**
- Verify commands, options, and model names against your vendor's latest official documentation.
- Maintain collective work: refine and correct without wiping out valid additions from other models.
- Keep `bin/course` compatibility: every module must have `## Exercises` and `## How to solve` with matching `1.` numbered lists and bold titles.
- Keep `verify.sh` tests and the `ai.lab` VM environment working.

## Variant notes (learned the hard way)

- **ESXi in KVM**: q35 + UEFI without secure boot, host-passthrough CPU, SATA disk,
  vmxnet3 NIC, the install CD on USB (qemu-xhci): ESXi can't read QEMU's SATA CD.
  The kickstart goes on a per-VM copy of the ISO (`ks=cdrom:/KS.CFG`). ESXi 9 takes up
  to 128 GB for OSDATA, so disks are 250 GB (thin).
- **vCenter**: needs a FQDN with forward and reverse DNS, hence `LAB_DOMAIN` and the
  libvirt network's DNS host entries.
- **Kubernetes on RHEL 8**: RHEL 8 boots with cgroup v1; the kubelet of Kubernetes
  1.35+ refuses v1. Labs call `rhel_cgroup2` (kernel argument + `lab_reboot`) first.
- **Kali**: the Debian installer from the installer or netinst ISO (`install.amd/`);
  mkvm injects `preseed.cfg` into the initrd, which d-i reads by itself, plus
  `auto=true priority=critical`. Kali has no security/updates suites: without
  `apt-setup/services-select` empty, d-i stops on "Cannot access repository". Kali
  leaves SSH off and has no root password: the late_command enables ssh and adds the key.
- **pfSense (Netgate Installer)**: no answer file. The CD boots on the video console
  only, so mkvm makes a copy with `console="comconsole"` patched into
  `/boot/loader.conf` in place (same size; a rebuilt ISO loses the boot images).
  `pfsense.py` goes to the installer's rescue shell and calls the installer's HTTP API
  with curl, then writes `config.xml` itself and removes `trigger_initial_wizard`.
  The installer needs Internet on the WAN (DHCP) while installing; in a VM it offers
  pfSense CE only.
- **A desktop in a VM**: `mkvm -G` gives the VM a VNC screen on the hypervisor's 127.0.0.1 (no password, so never
  on another address); without it there is only the serial console.
- **Vault, OpenBao**: an audit file must be writable by the service's user on *every* node (`/var/log/vault`), or it fails when that node becomes leader. A node removed with `raft remove-peer`
  comes back only with an empty data folder. OpenBao takes audit devices from the configuration file only, and `rekey` is `rotate-keys`. Vault 2.x wants a token for `generate-root` and `rekey`.
- **CloudStack**: MySQL 8.4 needs `allowPublicKeyRetrieval=true` in `db.properties` (`db.*.url.params`), or the
  management server is refused whenever MySQL has restarted. The system's SSH key is in `/var/lib/cloudstack/management/.ssh`.
