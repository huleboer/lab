# OTCA — OpenTelemetry Certified Associate

**Lab:** `otca` (`mklab up otca`) — the **OpenTelemetry Demo** (a microservice shop with a
load generator, Jaeger and Grafana) on `otel1`, plus a standalone `otelcol-contrib` binary
you run yourself. Work on `otel1`:

```
mklab ssh otca otel1
cd ~/otel-demo        # make start / make stop
otelcol-contrib validate --config /etc/otelcol-contrib/config.yaml
```

Demo: `http://<otel1>:8080/`, Jaeger `…/jaeger/ui/`, Grafana `…/grafana/`, feature flags
(inject failures) `…/feature/`.

**Official exam:** CNCF certification hub — <https://www.cncf.io/training/certification/>
(retrieved 2026-12-12; open the OTCA entry for the authoritative, weighted domains).
Multiple-choice. OTCA covers the **OpenTelemetry fundamentals** (signals: traces, metrics,
logs, baggage; the data model), the **API and SDK** (instrumentation, context propagation),
the **Collector** (receivers, processors, exporters, connectors; pipelines), and
**OTLP/semantic conventions/observability concepts**.

**How to use this file:** explore the demo and build a collector pipeline, then:

```
mklab ssh otca root@otel1 'bash -s' < docs/certs/verify/otca.sh
```

---

## Signals and the data model

**Exercises.** In **Jaeger**, 1) follow a single **trace** across services and read its
spans/attributes. 2) In Grafana, find the demo's **metrics**. 3) Explain **baggage** and
**context propagation** (how trace context crosses service boundaries).

## The Collector

*Receivers, processors, exporters, connectors; pipelines; OTLP.*

**Exercise.** Write your own `otelcol-contrib` config `~/my.yaml` with an **OTLP receiver**,
a **batch** processor and a **debug/logging** exporter, validate it, and run it on spare
ports.

```yaml
receivers: { otlp: { protocols: { grpc: { endpoint: 0.0.0.0:14317 } } } }
processors: { batch: {} }
exporters:  { debug: { verbosity: detailed } }
service:
  pipelines:
    traces:  { receivers: [otlp], processors: [batch], exporters: [debug] }
```

```bash
otelcol-contrib validate --config ~/my.yaml
otelcol-contrib --config ~/my.yaml      # runs on :14317
```

## Instrumentation and sampling

**Exercises.** 1) Look at how a demo service is instrumented (API vs SDK). 2) Study the
demo collector's **tail sampling** config under `~/otel-demo/src/otel-collector/`. 3) Use a
**feature flag** to inject a failure and observe it in traces.

---

## Verification

`docs/certs/verify/otca.sh` confirms the demo is up and that your own collector config
validates. Read-only.

```
mklab ssh otca root@otel1 'bash -s' < docs/certs/verify/otca.sh
```
