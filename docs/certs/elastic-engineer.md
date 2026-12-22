# Elastic Certified Engineer

**Lab:** `elastic` (`mklab up elastic`) — Elastic Stack 9.x: a 3-node cluster `es1`–`es3`
(cluster "lab"), a one-node remote cluster `es4`, `kb1` (Kibana + Fleet + APM) and `host1`
(an Elastic Agent). Work from a data node, authenticating as `elastic`:

```
mklab ssh elastic root@es1
P=$(cat /root/elastic-password); CA=/etc/elasticsearch/certs/http_ca.crt
curl -s -u elastic:$P --cacert $CA https://es1:9200/_cluster/health?pretty
```

**Official exam:** <https://www.elastic.co/training/elastic-certified-engineer-exam>
(retrieved 2026-12-12). Performance-based on live clusters, no multiple choice; the
authoritative objective list is on that page. The competencies below (data management,
mappings & text analysis, queries & aggregations, cluster management) are the
long-standing Engineer areas and match this lab.

**How to use this file:** do an exercise on `es1`, then:

```
mklab ssh elastic root@es1 'bash -s' < docs/certs/verify/elastic-engineer.sh
```

---

## Data management

*Index templates, data streams, ILM, reindex/update_by_query, aliases, snapshots.*

**Exercises.** 1) An **index template** `logs-tmpl` for `logs-*` with a data stream and a
3-field mapping. 2) An **ILM policy** `logs-ilm` (rollover at 1 day / 50mb, delete at
7 days), referenced by the template. 3) A **snapshot repository** `backup` (filesystem,
`path.repo` is set to `/var/lib/elasticsearch/backups` in the lab) and a snapshot.

```bash
P=$(cat /root/elastic-password); CA=/etc/elasticsearch/certs/http_ca.crt
C="curl -s -u elastic:$P --cacert $CA -H content-type:application/json"
$C -XPUT https://es1:9200/_ilm/policy/logs-ilm -d '{"policy":{"phases":{"hot":{"actions":{"rollover":{"max_age":"1d","max_primary_shard_size":"50mb"}}},"delete":{"min_age":"7d","actions":{"delete":{}}}}}}'
$C -XPUT https://es1:9200/_index_template/logs-tmpl -d '{"index_patterns":["logs-*"],"data_stream":{},"template":{"settings":{"index.lifecycle.name":"logs-ilm"},"mappings":{"properties":{"@timestamp":{"type":"date"},"msg":{"type":"text"},"level":{"type":"keyword"}}}}}'
$C -XPUT "https://es1:9200/_snapshot/backup" -d '{"type":"fs","settings":{"location":"/var/lib/elasticsearch/backups"}}'
$C -XPUT "https://es1:9200/_snapshot/backup/snap-1?wait_for_completion=true"
```

## Mappings and text analysis

*Custom analyzers, multi-fields, runtime fields.*

**Exercise.** Create index `books` with a custom analyzer (lowercase + stop) on a `title`
field and a `title.raw` keyword multi-field.

```bash
$C -XPUT https://es1:9200/books -d '{"settings":{"analysis":{"analyzer":{"en_simple":{"type":"custom","tokenizer":"standard","filter":["lowercase","stop"]}}}},"mappings":{"properties":{"title":{"type":"text","analyzer":"en_simple","fields":{"raw":{"type":"keyword"}}}}}}'
$C "https://es1:9200/books/_analyze" -d '{"analyzer":"en_simple","text":"The Quick Brown Fox"}'
```

## Queries and aggregations

*bool queries, full-text vs term, metric and bucket aggregations.*

**Exercise.** Index a few docs into `logs-app` and run a `terms` aggregation on `level`
with a nested `date_histogram`.

```bash
$C -XPOST https://es1:9200/logs-app/_doc -d '{"@timestamp":"2026-12-12T10:00:00Z","level":"error","msg":"boom"}'
$C "https://es1:9200/logs-app/_search" -d '{"size":0,"aggs":{"by_level":{"terms":{"field":"level"}}}}'
```

## Cluster management

*Roles and users; shard allocation and awareness; cluster health and recovery;
cross-cluster search/replication to `es4`.*

**Exercises.** 1) A **role** `log_reader` (read on `logs-*`) and a user with it. 2)
Register `es4` as a **remote cluster** and run a cross-cluster search. 3) Inspect shard
allocation and explain an unassigned shard.

```bash
$C -XPUT https://es1:9200/_security/role/log_reader -d '{"indices":[{"names":["logs-*"],"privileges":["read","view_index_metadata"]}]}'
$C -XPUT https://es1:9200/_security/user/loguser -d '{"password":"Changeme123","roles":["log_reader"]}'
$C "https://es1:9200/_cluster/allocation/explain" -d '{}' | head
```

---

## Verification

`docs/certs/verify/elastic-engineer.sh` curls the cluster API to check the exercise
state (read-only):

```
mklab ssh elastic root@es1 'bash -s' < docs/certs/verify/elastic-engineer.sh
```
