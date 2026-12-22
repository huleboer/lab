# Elastic Certified Observability Engineer

**Lab:** `elastic` (`mklab up elastic`) — the same stack as [elastic-engineer](elastic-engineer.md),
with `kb1` running **Kibana + Fleet + APM**, and `host1` running an **Elastic Agent** on
the "Linux hosts" policy (System integration + Elastic Defend). Kibana:
`http://kb1.elastic.lab.internal:5601/` (user `elastic`, password from
`es1:/root/elastic-password`).

**Official exam:** <https://www.elastic.co/training/elastic-certified-observability-engineer-exam>
(retrieved 2026-12-12). Performance-based. Confirm the current objective list there.

This exam is about the Observability solution (logs, metrics, APM, SLOs) driven mostly
through Kibana and Fleet, so much of the practice is in the UI. The lab gives you a live
Fleet + APM setup to work in.

**How to use this file:** explore in Kibana, then run the component check:

```
mklab ssh elastic root@es1 'bash -s' < docs/certs/verify/elastic-observability.sh
```

---

## Fleet and integrations

*Install Elastic Agent via Fleet; add integrations; manage policies.*

**Exercises.** 1) In **Fleet**, confirm `host1`'s agent is **Healthy** on the "Linux
hosts" policy. 2) Add the **Nginx** (or another) integration to a policy and roll it out.
3) Create a new agent policy and enrol a second agent (e.g. on `es2`).

## Logs and metrics

*Ingest and explore logs and metrics; the System integration; Discover and Lens.*

**Exercises.** 1) In **Discover**, filter `host1`'s syslog for errors. 2) In the
**Metrics** app (Infrastructure), find `host1` and inspect CPU/memory. 3) Build a Lens
chart of log volume over time.

## APM

*Instrument a service; explore traces, service maps, dependencies.*

**Exercises.** 1) Confirm the **APM** integration/server is up (`:8200`). 2) Send a trace
with an APM agent or the `apm-server` sample, and find the service in the APM UI.

## SLOs and alerting

*Define SLOs; create alert rules and connectors.*

**Exercises.** 1) Create an **SLO** on an APM latency or availability indicator. 2) Create
a **rule** (e.g. error-count threshold) with a log/index connector and confirm it fires.

---

## Verification

`docs/certs/verify/elastic-observability.sh` checks the Fleet/APM/data plumbing via the
API (read-only):

```
mklab ssh elastic root@es1 'bash -s' < docs/certs/verify/elastic-observability.sh
```
