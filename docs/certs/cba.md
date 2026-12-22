# CBA — Certified Backstage Associate

**Lab:** `cba` (`mklab up cba`) — a **Backstage** app (`create-app`) on `dev1`, running as
the `backstage` systemd service (`yarn start`); backend on `:7007`, UI on `:3000`. Sources
in `~/backstage` (yarn workspaces: `packages/app`, `packages/backend`, `plugins/`), config
in `app-config.yaml`. Work on `dev1`:

```
mklab ssh cba dev1
sudo systemctl stop backstage      # to run 'yarn start' yourself in ~/backstage
```

**Official exam:** CNCF certification hub — <https://www.cncf.io/training/certification/>
(retrieved 2026-12-12; open the CBA entry for the authoritative, weighted domains).
Multiple-choice. CBA covers the **development workflow** (the monorepo, CLI, building),
**infrastructure** (app-config layering, databases, auth, the new backend system), the
**software catalog** (entity kinds and relations), **software templates** (scaffolder),
**TechDocs**, **search** and **plugins**.

**How to use this file:** work in `~/backstage`, then:

```
mklab ssh cba root@dev1 'bash -s' < docs/certs/verify/cba.sh
```

---

## Development workflow

*Monorepo layout, `yarn start`, `yarn tsc`, `yarn build:backend`, version bumps, the
Docker image.* **Exercise.** Run `yarn tsc` cleanly and build the backend.

## Infrastructure and config

*`app-config.yaml` layering + `${ENV}` substitution, PostgreSQL vs SQLite, auth providers,
the new backend system (`backend.add(...)`).* **Exercise.** Add an `app-config.local.yaml`
override and confirm it takes effect (e.g. `app.title`).

## The software catalog

*Entity kinds: Component, API, System, Domain, Resource, Group, User; relations; locations.*

**Exercises.** 1) Register a **catalog entity** (a `catalog-info.yaml` with a `Component`).
2) See it in the catalog and inspect its relations. 3) Add an **API** entity and link it.

```yaml
apiVersion: backstage.io/v1alpha1
kind: Component
metadata: { name: lab-service }
spec: { type: service, lifecycle: experimental, owner: guests }
```

## Templates, TechDocs, search, plugins

**Exercises.** 1) Use a **software template** (scaffolder) to generate a new component.
2) View **TechDocs** for a component. 3) Use **search**. 4) List the installed **plugins**.

---

## Verification

`docs/certs/verify/cba.sh` confirms Backstage is serving (frontend + backend) and queries
the catalog API for your registered entities. Read-only.

```
mklab ssh cba root@dev1 'bash -s' < docs/certs/verify/cba.sh
```
