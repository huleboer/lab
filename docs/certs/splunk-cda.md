# Splunk Certified Cybersecurity Defense Analyst (SPLK-5001)

**Lab:** `splunk` (`mklab up splunk`, ideally with **`SPLUNK_BOTS=1`** to load the
**Boss of the SOC v3** dataset for threat hunting) — the same `splunk1` as
[splunk-admin](splunk-admin.md), plus the forwarders feeding index `linux`. Splunk Web
`http://splunk1.splunk.lab.internal:8000/`.

**Official exam:** blueprint PDF
<https://www.splunk.com/en_us/pdfs/training/splunk-test-blueprint-cybersecurity-defense-analyst.pdf>,
track page <https://www.splunk.com/en_us/training/certification-track/splunk-certified-cybersecurity-defense-analyst.html>
(retrieved 2026-12-12). 66 questions, 75 minutes, intermediate level. Covers the cyber
landscape and frameworks, SPL for detection and investigation, CIM/data models,
correlation searches and notables. (The Defense **Engineer** and **Architect** tracks
build on the same lab — Engineer on building detections and ES content, Architect on
data/ES design.)

This is a SOC-analyst exam; most practice is **SPL in Splunk Web**. BOTS v3 gives you a
realistic incident to hunt through.

**How to use this file:** run searches in Splunk Web; the checker verifies the data and
saved artefacts:

```
mklab ssh splunk root@splunk1 'bash -s' < docs/certs/verify/splunk-cda.sh
```

---

## Frameworks and the landscape

Map your hunt to **MITRE ATT&CK** and the **Cyber Kill Chain**. Study-only: for each
finding, record the ATT&CK technique ID (e.g. T1059 Command and Scripting Interpreter).

## SPL for detection and investigation

*search, stats, tstats, eval, rex, transaction, lookups, subsearches.*

**Exercises** (against BOTS v3 or index `linux`): 1) Top source IPs by event count with
`stats`. 2) Extract a field at search time with `rex`. 3) Reconstruct a session with
`transaction`. 4) Use `tstats` against an accelerated data model.

```spl
index=linux | stats count by host, source | sort -count
index=linux sourcetype=linux_secure | rex "from (?<src_ip>\d+\.\d+\.\d+\.\d+)" | stats count by src_ip
```

## CIM and data models

**Exercise.** Confirm the **Common Information Model** app is installed and a data model
(e.g. Authentication) is present; run a `tstats` / `datamodel` search.

```spl
| datamodel Authentication Authentication search | head 5
```

## Correlation searches and notables

**Exercise.** Create a **saved search** that alerts on repeated failed logins (a
correlation-search pattern) and schedule it; in Enterprise Security this becomes a
**notable**.

```spl
index=linux sourcetype=linux_secure "Failed password"
  | stats count by src_ip | where count > 5
```

Save as `cda_bruteforce` with a schedule and a trigger.

---

## Verification

`docs/certs/verify/splunk-cda.sh` checks the hunting data (BOTS/linux events), the CIM app
and your saved correlation search via the REST API (read-only):

```
mklab ssh splunk root@splunk1 'bash -s' < docs/certs/verify/splunk-cda.sh
```
