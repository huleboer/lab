# JFrog Certified Artifactory Associate

**Lab:** `artifactory` (`mklab up artifactory`) — JFrog Artifactory on PostgreSQL with the
`jf` CLI on `art1`. Web UI `http://art1.artifactory.lab.internal:8082/` (admin / password
at first login). Pro features need `JFROG_LICENSE_FILE`. Work on `art1`:

```
mklab ssh artifactory root@art1
jf c add lab --url=http://localhost:8082 --user=admin --interactive   # once
jf rt ping
```

**Official exam:** <https://academy.jfrog.com/associate-jfrog-artifactory-certification>,
hub <https://jfrog.com/certification/> (retrieved 2026-12-12). A multiple-choice exam plus
a hands-on lab; 80% to pass. Topics: **repositories**, **permissions / RBAC v2**,
**resolution troubleshooting**, build integration and **Xray setup**.

**How to use this file:** do an exercise with `jf`, then (with `jf` configured):

```
mklab ssh artifactory root@art1 'bash -s' < docs/certs/verify/jfrog-associate.sh
```

---

## Repositories

*Local, remote and virtual repositories; package types (Maven, npm, PyPI, Docker, Helm,
Generic).*

**Exercises.** 1) A **local** Generic repo `lab-generic-local`. 2) A **remote** repo
proxying a public registry (e.g. npm). 3) A **virtual** repo aggregating them.

```bash
jf rt repo-create --spec - <<'EOF'
{ "key": "lab-generic-local", "rclass": "local", "packageType": "generic" }
EOF
```

## Resolving and deploying with jf

*`jf rt upload`/`download`, file specs, `jf mvn`/`npm`/`docker`, build-info and promotion,
properties and AQL.*

**Exercises.** 1) **Upload** a file to the local repo and **download** it back. 2) Attach
**properties** and find it with **AQL**. 3) Publish **build-info** and promote a build.

```bash
echo hello > /tmp/a.txt
jf rt upload /tmp/a.txt lab-generic-local/demo/ --build-name=lab --build-number=1
jf rt build-publish lab 1
jf rt search "lab-generic-local/*"
```

## Users, groups, permissions, tokens

*Users, groups, permission targets (RBAC v2), access tokens, cleanup policies, backups.*

**Exercises.** 1) A **group** `developers` and a **user** in it. 2) A **permission target**
granting the group read/deploy on the repo. 3) An **access token**.

```bash
jf rt curl -XPOST /access/api/v2/tokens -d '{"subject":"lab","scope":"applied-permissions/user"}'
```

---

## Verification

`docs/certs/verify/jfrog-associate.sh` pings Artifactory and (if `jf` is configured)
checks for your repositories, an uploaded artifact, a group and a permission target.
Read-only.

```
mklab ssh artifactory root@art1 'bash -s' < docs/certs/verify/jfrog-associate.sh
```
