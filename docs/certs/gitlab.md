# GitLab — CI/CD Associate and GitLab Duo

**Lab:** `gitlab` (`mklab up gitlab`) — GitLab EE on `gitlab1` with a Docker-executor
instance runner on `runner1`. Web UI `http://gitlab1.gitlab.lab.internal/` (root; password
`mklab ssh gitlab root@gitlab1 cat /root/gitlab-root-password`). The **Duo** exercises need
a Premium/Ultimate + Duo licence (`GITLAB_LICENSE_FILE`).

**Official certifications:** GitLab University — <https://university.gitlab.com/pages/certifications>;
the hands-on **CI/CD Associate** exam: <https://university.gitlab.com/courses/gitlab-ci-cd-certification-exam>
(retrieved 2026-12-12). Exams require 80% to pass; hands-on submissions are graded by
GitLab. GitLab University does **not** currently list a standalone public "GitLab Duo"
exam — treat Duo here as a skill set to practise (and check the certifications page for a
current Duo listing). The CI/CD portion below maps to the CI/CD Associate exam; the Duo
portion maps to the lab's Duo exercises.

**How to use this file:** do an exercise in the UI, then run the checker (it uses
`gitlab-rails runner`, so no API token is needed):

```
mklab ssh gitlab root@gitlab1 'bash -s' < docs/certs/verify/gitlab.sh
```

---

## Projects, groups, permissions

**Exercise.** Create a group `lab`, a project `lab/app`, protect the default branch and
require **merge-request approvals**.

## CI/CD pipelines (.gitlab-ci.yml)

*stages, rules, needs, artifacts, caches, environments, includes, components.*

**Exercise.** Add a `.gitlab-ci.yml` to `lab/app` with a build→test→deploy pipeline that
runs on the `runner1` instance runner, produces an **artifact**, uses a **cache**, and has
a manual `deploy` job tied to an **environment**. Push and watch the pipeline go green.

```yaml
stages: [build, test, deploy]
build:
  stage: build
  script: ["echo building > app.txt"]
  artifacts: { paths: ["app.txt"] }
test:
  stage: test
  needs: ["build"]
  script: ["test -f app.txt"]
deploy:
  stage: deploy
  when: manual
  environment: { name: staging }
  script: ["echo deploying"]
```

## Registries and security templates

**Exercise.** Enable the **container registry**, push an image from a job, and include a
security scanning template (e.g. SAST) with `include:`.

```yaml
include:
  - template: Jobs/SAST.gitlab-ci.yml
```

## GitLab Duo (licence)

*Duo Chat, Code Suggestions, the Duo Agent Platform, Duo in MRs/issues, root-cause
analysis of failed jobs, governance.*

**Exercises** (UI, needs the Duo licence): 1) Use **Duo Chat** to explain code in
`lab/app`. 2) Enable **Code Suggestions** in the IDE. 3) On a failed pipeline, use Duo
**root-cause analysis**. 4) In **Admin → GitLab Duo**, control **who may use Duo**
(governance). These are UI-driven and not scriptable; the checker only confirms a Duo
licence is active.

---

## Verification

`docs/certs/verify/gitlab.sh` queries GitLab via `gitlab-rails runner` (root, no token) to
check the group/project, protected branch, MR approvals, the instance runner, a successful
pipeline, the container registry and whether a Duo-capable licence is active. Read-only.

```
mklab ssh gitlab root@gitlab1 'bash -s' < docs/certs/verify/gitlab.sh
```
