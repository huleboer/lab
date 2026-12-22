# SCA — SUSE Certified Administrator in SUSE Rancher Prime

**Lab:** `rancher` (`mklab up rancher`) — Rancher on an **RKE2** cluster (RHEL 8, SELinux
enforcing): three servers `cp1`–`cp3` (etcd + control plane) and three agents `w1`–`w3`.
Rancher UI `https://$RANCHER_HOSTNAME/` (admin / `RANCHER_PASSWORD`). Work on a server:

```
mklab ssh rancher cp1          # kubectl / k against the local RKE2 cluster
```

**Official exam:** <https://www.suse.com/training/exam/sca_ran_prime> (retrieved
2026-12-12). Objectives: Rancher **architecture**, deployment, UI navigation, **node and
cluster agents**, **importing and provisioning** clusters (incl. cloud), **security
scanning**, command-line access, and **backup, restore, migration and upgrades**. (Related
SUSE exams the lab also supports: SCA in **RKE2** <https://www.suse.com/training/exam/sca_rke2>,
SCA in **Longhorn** <https://www.suse.com/training/exam/sca-longhorn>.)

**How to use this file:** work in Rancher and on the cluster, then:

```
mklab ssh rancher root@cp1 'bash -s' < docs/certs/verify/rancher.sh
```

---

## Architecture and agents

*The Rancher management cluster, `cattle-cluster-agent` and `cattle-node-agent`, the
local vs downstream clusters.* **Tour.** `kubectl -n cattle-system get pods`; find the
agents on a downstream cluster.

## Importing and provisioning clusters

**Exercises.** 1) **Import** an existing cluster (register another kubeconfig). 2)
**Provision** a downstream cluster (node driver / custom). 3) Explore cloud provisioning
(credentials + node templates) conceptually.

## RBAC, projects, Fleet

**Exercises.** 1) Create a **project** and a namespace in it; assign a member with a role.
2) Enable **Fleet** (GitOps) and point it at a Git repo to deploy a workload.

## Backup, restore, upgrades, security

**Exercises.** 1) Install **rancher-backup** and take a backup. 2) Take an **etcd snapshot**
(`rke2 etcd-snapshot`). 3) Run a **CIS scan**. 4) Describe the RKE2 server-by-server
**upgrade** (dnf).

```bash
rke2 etcd-snapshot save
kubectl get clusters.management.cattle.io -A
```

---

## Verification

`docs/certs/verify/rancher.sh` confirms the RKE2 cluster is healthy, Rancher is running,
and checks for Fleet, an etcd snapshot, rancher-backup and any downstream clusters.
Read-only.

```
mklab ssh rancher root@cp1 'bash -s' < docs/certs/verify/rancher.sh
```
