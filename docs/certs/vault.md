# Vault Operations Advanced (HashiCorp Certified)

**This is the short version.** The whole thing, with every objective, the Enterprise parts and a trial exam, is the course [Vault and OpenBao](../courses/vault/README.md).

**Lab:** `vault` (`mklab up vault`) — a 3-node Raft cluster (`vault1`–`vault3`, cluster
"primary") with TLS from a lab CA, **transit auto-unseal** from `unseal1`, and a one-node
DR cluster `dr1`. The UI/API is at `https://<vm>:8200/`. Work from a cluster node, where
`VAULT_ADDR` and `VAULT_CACERT` are already exported; log in with the root token from
`vault1:/root/vault-init.json`:

```
mklab ssh vault root@vault1
vault login "$(jq -r .root_token /root/vault-init.json)"
vault operator raft list-peers
```

(`openbao` is the same lab with OpenBao — the commands are `bao …`.)

**Official exam objectives:** <https://developer.hashicorp.com/certifications/vault-advanced>
(retrieved 2026-12-12; targets Vault 1.16). Lab-based + multiple choice, online proctored,
4 hours. The Vault Associate cert is strongly recommended first. Items marked **[Ent]**
below need Vault Enterprise — set `VAULT_LICENSE` in `~/etc/mkvm.local.conf` to get it.

**How to use this file:** do an exercise on `vault1`, then run:

```
mklab ssh vault root@vault1 'bash -s' < docs/certs/verify/vault.sh
```

---

## 1. Working server configuration

*Secret engines; production hardening; auto-unseal; integrated storage (Raft);
auth methods; secure initialization; regenerate a root token; rekey and rotate keys.*

**Explanation.** The cluster already runs integrated storage (Raft) with a transit
auto-unseal, which is the modern production baseline. Practise enabling engines and auth
methods, and the key-management lifecycle (`rekey`, `rotate`, `generate-root`).

**Exercises.** 1) Enable the KV v2 engine at `secret/` and write/read a secret. 2) Enable
the `transit` engine and create a key `app`, encrypt and decrypt a value. 3) Enable the
`userpass` auth method and create a user `alice` with a policy. 4) Rotate the encryption
key, and take a `generate-root` run using the recovery keys (then revoke the new root).

```bash
export VAULT_TOKEN=$(jq -r .root_token /root/vault-init.json)
vault secrets enable -path=secret kv-v2
vault kv put secret/app/config user=admin password=s3cret
vault secrets enable transit
vault write -f transit/keys/app
vault write transit/encrypt/app plaintext=$(base64 <<<"hello")
vault auth enable userpass
vault policy write app - <<'EOF'
path "secret/data/app/*" { capabilities = ["read","list"] }
EOF
vault write auth/userpass/users/alice password=changeme policies=app
vault operator rotate
```

## 2. Monitor a Vault environment

*Telemetry; audit logs; operational logs.*

**Exercises.** 1) Enable a `file` audit device at `/var/log/vault/audit.log` (make the folder on all three nodes first, owned by `vault`). 2) Scrape
Prometheus telemetry from `/v1/sys/metrics?format=prometheus`. 3) Read the operational
log with `journalctl -u vault`.

```bash
install -d -o vault -g vault -m 750 /var/log/vault      # on vault1, vault2 and vault3
vault audit enable file file_path=/var/log/vault/audit.log
curl -s --cacert "$VAULT_CACERT" -H "X-Vault-Token: $VAULT_TOKEN" \
  "$VAULT_ADDR/v1/sys/metrics?format=prometheus" | head
journalctl -u vault --no-pager | tail
```

## 3. Vault security model · 7. Access control

*Secure introduction of clients; Vault in Kubernetes; identity entities and groups; ACL
policies; **[Ent]** Sentinel, control groups, namespaces.*

**Exercises.** 1) Create an identity entity for `alice` and a group. 2) Write and test an
ACL policy that denies a path. 3) AppRole for a machine client (secure introduction).

```bash
vault write identity/entity name=alice
vault auth enable approle
vault write auth/approle/role/ci token_policies=app
vault read auth/approle/role/ci/role-id
vault write -f auth/approle/role/ci/secret-id
```

## 4. Fault-tolerant environments

*HA cluster; **[Ent]** DR replication; promote a secondary.*

**Exercises.** 1) `vault operator raft list-peers` and `autopilot state`. 2) Take a Raft
snapshot and restore it onto `dr1`. 3) Remove a peer and re-add it (join).

```bash
vault operator raft list-peers
vault operator raft autopilot state
vault operator raft snapshot save /root/snap.snap
# restore on dr1 (its own root token): vault operator raft snapshot restore snap.snap
vault operator raft remove-peer vault3      # then on vault3: stop, empty /opt/vault/data, start: retry_join does the rest
```

## 6. Scale Vault · 8. Vault Agent

*Batch tokens; **[Ent]** performance standbys, performance replication, paths filter;
Vault Agent auto-auth and token sink; templating.*

**Exercises.** 1) Create a role that issues **batch** tokens and compare to service
tokens. 2) Configure a Vault Agent with AppRole auto-auth and a token sink, and a
template rendering `secret/app/config` into a file.

```bash
vault write auth/approle/role/batch token_type=batch token_policies=app
# Agent: /etc/vault-agent.hcl with auto_auth (approle) + sink file + template {}
#   vault agent -config=/etc/vault-agent.hcl
```

## 5. HSM integration **[Ent]**

*Auto-unseal with HSM; seal wrap (PKCS#11).* Conceptual + Enterprise; study the docs.
The lab's transit auto-unseal is the community equivalent of the auto-unseal workflow.

---

## Verification

`docs/certs/verify/vault.sh` logs in with the root token and checks the exercise state
(it enables nothing; read-only beyond the login):

```
mklab ssh vault root@vault1 'bash -s' < docs/certs/verify/vault.sh
```
