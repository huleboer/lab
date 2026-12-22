# JFrog Certified Security Associate

**Lab:** `artifactory` (`mklab up artifactory`) — Artifactory on `art1` for the platform
side. **Note:** the deep security products (**Xray**, **Curation**, **Advanced Security**)
are not in the free self-hosted edition used here; for the full scanning experience use a
**JFrog cloud trial**. This lab covers the Artifactory-side security (access control,
tokens, signed/validated artifacts) and lets you practise the platform parts.

**Official certification:** JFrog certification hub — <https://jfrog.com/certification/>
(retrieved 2026-12-12; open the Security Associate entry for the authoritative topic list,
which JFrog does not publish in full on the public hub). 80% to pass; certificate valid two
years. It validates securing modern application deployments: software composition analysis
(Xray), policies and watches, violations and remediation, and secure artifact management.

**How to use this file:** practise the access-control parts on `art1`, and the scanning
parts on a JFrog cloud trial. The checker verifies the platform side:

```
mklab ssh artifactory root@art1 'bash -s' < docs/certs/verify/jfrog-security.sh
```

---

## Access control and secure artifact management

*Users, groups, RBAC v2 permission targets, access tokens and scopes, repository
isolation.* **Exercises.** 1) A least-privilege **permission target** (read-only vs
deploy). 2) A scoped **access token** with an expiry. 3) Discuss why virtual repos and
remote-repo credentials matter for supply-chain security.

## Software composition analysis (Xray) — cloud trial

*Indexing repositories, security/licence policies, watches, violations, the impact graph,
remediation.* On a JFrog cloud trial: 1) Enable **Xray** on a repo. 2) Create a **policy**
(e.g. block Critical CVEs) and a **watch**. 3) Upload a vulnerable artifact and review the
**violation** and impact graph.

## Curation and Advanced Security — cloud trial

*Curation (blocking risky packages at download), secrets detection, IaC scanning, SAST.*
Study these on the cloud trial; they are not in the self-hosted free edition.

---

## Verification

`docs/certs/verify/jfrog-security.sh` checks the Artifactory access-control objects
(permission targets, a scoped token capability) on `art1`; Xray/Curation/Advanced Security
are verified in the JFrog cloud trial, not here. Read-only.

```
mklab ssh artifactory root@art1 'bash -s' < docs/certs/verify/jfrog-security.sh
```
