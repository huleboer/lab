# Elastic Certified SIEM Analyst

**Lab:** `elastic` (`mklab up elastic`) — the same stack as [elastic-engineer](elastic-engineer.md).
`host1` runs an **Elastic Agent** with **Elastic Defend** (EDR) on the "Linux hosts"
policy, the prebuilt **detection rules** are installed, and the Security app is available
in Kibana (`http://kb1.elastic.lab.internal:5601/`, app → Security).

**Official certification:** Elastic certification hub —
<https://www.elastic.co/training/certification> (retrieved 2026-12-12). Find the current
Security/SIEM Analyst exam there and confirm its objective list; the certification lineup
changes, so treat the hub as the source of truth.

This is a SOC-analyst exam driven through Kibana Security (detections, alerts, Timelines,
cases, host response). The lab gives you a live EDR-instrumented host and the prebuilt
rules to hunt in.

**How to use this file:** work in Kibana Security, then run the component check:

```
mklab ssh elastic root@es1 'bash -s' < docs/certs/verify/elastic-siem.sh
```

---

## Detections and rules

*Enable prebuilt detection rules; write a custom rule; triage alerts.*

**Exercises.** 1) In **Security → Rules**, confirm the prebuilt rules are installed and
enable a Linux rule. 2) Write a **custom query rule** (e.g. `process.name:"nc"` on the
Linux hosts data view). 3) Generate activity on `host1` (run `nc`, a reverse-shell-like
command) and triage the resulting **alert**.

## Investigation

*Timelines; cases; the host/network/users views; entity analytics.*

**Exercises.** 1) Open an alert in a **Timeline** and pivot on `host.name`/`user.name`.
2) Create a **Case** from an alert and attach findings. 3) Explore the **Hosts** and
**Users** views for `host1`.

## Endpoint response (Elastic Defend)

*Host isolation; response actions; malware/behaviour protections.*

**Exercises.** 1) Confirm **Elastic Defend** shows `host1` as protected. 2) From an alert,
run a **response action** (e.g. isolate host, kill process — these need Defend). 3) Review
the Defend policy's malware/ransomware/behaviour settings.

---

## Verification

`docs/certs/verify/elastic-siem.sh` checks the SIEM plumbing (Defend agent, detection
rules, security indices) via the API (read-only):

```
mklab ssh elastic root@es1 'bash -s' < docs/certs/verify/elastic-siem.sh
```
