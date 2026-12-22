# PCA — Prometheus Certified Associate

**Lab:** `pca` (`mklab up pca`) — Prometheus, Alertmanager, Pushgateway, node/blackbox
exporters and Grafana on `mon1`, with `app1` as a scrape target (stop its node exporter to
fire `InstanceDown`). Work on `mon1`:

```
mklab ssh pca mon1
promtool check config /etc/prometheus/prometheus.yml
```

**Official exam:** CNCF certification hub — <https://www.cncf.io/training/certification/>
(retrieved 2026-12-12; open the PCA entry for the authoritative, weighted domains).
Multiple-choice, 90 minutes. Domains: **Observability concepts**, **Prometheus
fundamentals** (architecture, data model, service discovery), **PromQL**,
**instrumentation & exporters**, and **alerting & dashboarding**.

**How to use this file:** edit config/rules on `mon1`, then:

```
mklab ssh pca root@mon1 'bash -s' < docs/certs/verify/pca.sh
```

---

## Data model and PromQL

*Metric types (counter/gauge/histogram/summary), labels, series; `rate` vs `irate`,
aggregation `by`/`without`, `histogram_quantile`, `offset`, subqueries, vector matching.*

**Exercises.** In the Prometheus UI (`:9090`): 1) `rate(node_cpu_seconds_total[5m])` summed
`by (mode)`. 2) A 95th-percentile latency with `histogram_quantile`. 3) A binary operation
with `on`/`ignoring` vector matching.

## Recording and alerting rules

**Exercises.** 1) A **recording rule** (e.g. `job:node_cpu:rate5m`). 2) An **alerting rule**
`InstanceDown` (`up == 0 for: 1m`). Put them in `/etc/prometheus/rules/` and validate.

```bash
promtool check rules /etc/prometheus/rules/*.yml
curl -s localhost:9090/api/v1/rules | head
```

## Alertmanager

*Routing trees, grouping, inhibition, silences, receivers.*

**Exercise.** Edit `/etc/prometheus/alertmanager.yml` to route `InstanceDown` to a receiver,
group by `alertname`, and add a silence with `amtool`.

```bash
amtool check-config /etc/prometheus/alertmanager.yml
amtool --alertmanager.url=http://localhost:9093 silence add alertname=InstanceDown -c "test" -d 1h
```

## Exporters and instrumentation

**Exercise.** 1) Confirm `node_exporter` targets are **up**. 2) Push a metric to the
**Pushgateway**. 3) Add a **blackbox** probe target. 4) Stop `app1`'s node exporter and
watch `InstanceDown` fire.

```bash
echo 'lab_metric 42' | curl --data-binary @- http://localhost:9091/metrics/job/labjob
```

---

## Verification

`docs/certs/verify/pca.sh` validates the config/rules with `promtool`/`amtool`, checks the
recording and alerting rules are loaded and targets are up. Read-only.

```
mklab ssh pca root@mon1 'bash -s' < docs/certs/verify/pca.sh
```
