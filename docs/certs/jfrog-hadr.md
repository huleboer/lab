# JFrog DevOps High Availability & Disaster Recovery (Associate)

**Lab:** `artifactory` **with `ARTIFACTORY_HA=1`** (`mklab up artifactory`, after setting
`ARTIFACTORY_HA=1`) — a 2-node Artifactory cluster behind an nginx load balancer, a shared
PostgreSQL and NFS filestore, plus a separate DR site:

```
db1   10.x.0.10   load balancer (nginx), PostgreSQL, shared /srv/filestore (NFS)
art1  10.x.0.11   cluster node 1
art2  10.x.0.12   cluster node 2
dr1   10.x.0.21   a separate Artifactory: the DR site
```

HA needs one **Enterprise** licence per node (`JFROG_LICENSE_FILE`). Work via the LB:

```
mklab ssh artifactory root@db1
curl -s http://localhost/artifactory/api/system/ping
```

**Official exam:** <https://academy.jfrog.com/associate-jfrog-devops-high-availability-disaster-recovery-certification>,
hub <https://jfrog.com/certification/> (retrieved 2026-12-12). A timed multiple-choice
exam; 80% to pass. Objectives: **artifact distribution and edge nodes**, **access
federation** and **federation repositories**, and HA/DR architecture.

**How to use this file:** explore the HA cluster and DR site, then:

```
mklab ssh artifactory root@db1 'bash -s' < docs/certs/verify/jfrog-hadr.sh
```

---

## High availability

*Cluster nodes, the shared database and binary store, the load balancer, node health.*

**Exercises.** 1) Confirm both `art1` and `art2` are **active cluster members** (System →
Monitoring, or `/api/system/ping` through the LB and per node). 2) Verify the **shared
filestore** (NFS) and **shared DB**. 3) Stop one node and confirm the LB keeps serving.

## Disaster recovery

*A second site, replication, failover.*

**Exercises.** 1) Set up **repository replication** (push or event-based) from the cluster
to `dr1`. 2) Confirm artifacts appear on `dr1`. 3) Describe the failover/runbook.

```bash
# on a cluster node, replicate a repo to dr1 (push replication):
jf rt replication-create ...     # or configure in the UI: repo -> Replications
```

## Federation, edge nodes, distribution

*Federated repositories (multi-site, bidirectional), edge nodes and artifact distribution.*

**Exercise.** Discuss where **federation repositories** and **edge nodes** fit versus
replication (the exam's named topics), using the cluster + `dr1` as the two sites.

---

## Verification

`docs/certs/verify/jfrog-hadr.sh` (run on `db1`) checks the LB, both cluster nodes, the DR
node and (if `jf` is configured) replication config. Read-only.

```
mklab ssh artifactory root@db1 'bash -s' < docs/certs/verify/jfrog-hadr.sh
```
