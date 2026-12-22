# Splunk Enterprise Certified Admin (SPLK-1003)

**Lab:** `splunk` (`mklab up splunk`) — Splunk Enterprise on `splunk1` (Splunk Web `:8000`,
management `:8089`, receiving `:9997`, a deployment server, index `linux`) with two
Universal Forwarders `host1`/`host2` managed from the deployment server. Admin password:
`mklab ssh splunk root@splunk1 cat /root/splunk-admin-password`.

```
mklab ssh splunk root@splunk1
/opt/splunk/bin/splunk list index -auth admin:"$(cat /root/splunk-admin-password)"
```

**Official exam:** blueprint PDF
<https://www.splunk.com/en_us/pdfs/training/splunk-test-blueprint-enterprise-admin.pdf>,
track page <https://www.splunk.com/en_us/training/certification-track/splunk-enterprise-certified-admin.html>
(retrieved 2026-12-12). 56 questions, 60 minutes; prerequisite Splunk Core Certified Power
User. Covers licensing, indexes, inputs, forwarder management, config files and
distributed search.

**How to use this file:** do an exercise, then:

```
mklab ssh splunk root@splunk1 'bash -s' < docs/certs/verify/splunk-admin.sh
```

---

## Indexes and retention

**Exercise.** Create an index `web` with a max size and retention (`frozenTimePeriodInSecs`).

```bash
S=/opt/splunk/bin/splunk; A="-auth admin:$(cat /root/splunk-admin-password)"
$S add index web -maxTotalDataSizeMB 500 -frozenTimePeriodInSecs 2592000 $A
$S list index $A
```

## Inputs and forwarders

**Exercise.** 1) Confirm `host1`/`host2` forward to `:9997` and land in index `linux`.
2) Add a **monitor** input and an **HEC** token. 3) Build a **serverclass** that maps an
app to the forwarders via the deployment server.

```bash
$S add monitor /var/log/dpkg.log -index linux $A
$S http-event-collector create labhec -index linux $A    # HEC token
$S reload deploy-server $A
```

## Config files and btool

**Exercise.** Use `btool` to find where a setting comes from, and inspect
`props.conf`/`transforms.conf` for line-breaking, timestamp and masking rules.

```bash
$S btool inputs list --debug | head
$S btool props list --debug | grep -i sedcmd    # masking
```

## Users, roles and distributed search

**Exercise.** 1) Create a role `analyst` (search on index `linux` only) and a user in it.
2) (If a second indexer is available) add a **search peer**.

```bash
$S add role analyst -srchIndexesAllowed linux $A
$S add user jdoe -role analyst -password Changeme123 $A
```

---

## Verification

`docs/certs/verify/splunk-admin.sh` checks the indexes, inputs, forwarder data, roles and
HEC via the REST API (read-only):

```
mklab ssh splunk root@splunk1 'bash -s' < docs/certs/verify/splunk-admin.sh
```
