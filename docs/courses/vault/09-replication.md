# 9. Several clusters

> **Estimate:** Read: ~25 min | Exercises: ~3.5 h | Total: ~4 h

**[Ent]** All of this needs Vault Enterprise, and the exercises are **not tested here**: there was no licence. They are written from [HashiCorp's documentation](https://developer.hashicorp.com/vault/docs/enterprise/replication) on 2026-12-30.

## What this means

### Two kinds, for two problems

| | Disaster recovery (DR) | Performance (PR) |
|---|---|---|
| Solves | the whole cluster is gone | users far away, too many reads |
| Secondary answers clients | **no** | yes: reads itself, sends writes to the primary |
| Tokens and leases | **are copied**: clients go on as before | **aren't**: each cluster has its own; log in again |
| Policies, engines, secrets, identities | copied | copied, except mounts made with `-local` and what a filter keeps out |

Remember the third line: it is the most asked question about replication. A common set-up has both: a PR secondary on another continent, and a DR secondary for each of the two.

### In the same cluster

**Performance standby**: with Enterprise the standby nodes answer reads themselves, instead of passing everything on. Nothing to turn on. Writes still go to the leader. `vault status` says `Performance Standby Node  true`, and `/v1/sys/health` answers 473.

### Path filters

`paths-filter` says which mounts and namespaces a PR secondary gets, `allow` or `deny`. Typical: personal data that mustn't leave the country. Set it **before** the secondary has fetched the data.

### When the primary dies

1. Is it really gone? **Two primaries at once lose data.**
2. Make a *DR operation token* on the secondary, with the **primary's** unseal or recovery keys: the secondary has taken over the primary's keys.
3. Promote the secondary, and move the clients (DNS or load balancer).
4. When the old one comes back: demote it *before* it meets clients, and point it at the new primary (`update-primary`).

At 3 in the morning the key holders are asleep. So prepare a batch token: orphan, with a policy only for this, made on the primary. It is valid on the secondary as well, since a batch token isn't stored anywhere.

## Exercises

With `VAULT_LICENSE` set. `vault1` is the primary, `dr1` the secondary.

1. **On paper first**, no licence needed. Two data centres, Oslo and Singapore. Personal data must stay in Oslo. Singapore needs fast reads. Each must survive losing its cluster. Draw it: which clusters, which replication, which filter?
2. **Turn on DR.** Primary on, a token for the secondary, secondary on. What does `dr1` answer when you ask for a secret?
3. **Prepare the emergency token.** The policy, a role, and a batch token.
4. **The accident.** Stop Vault on all of `vault1` to `vault3`. Promote `dr1`. Does an *old* token still work?
5. **Home again.** Start the old cluster and give it back the job, in the right order.
6. **Performance instead.** Turn off DR, turn on PR to `dr1`, with a filter that keeps `personal/` at home. What about your token on the secondary?
7. **Are the standbys working?** Read a secret directly from `vault2`, and see from the health code and the metrics who answered.

## How to solve

1. PR primary in Oslo, PR secondary in Singapore, a DR secondary for each: four clusters. On the primary a filter with `deny` for `personal/`. DR secondaries take no filter, so Oslo's must also stand in the country.
2. On `vault1`, then on `dr1`:

   ```
   vault write -f sys/replication/dr/primary/enable
   vault write sys/replication/dr/primary/secondary-token id=dr1        # a wrapping token
   # on dr1. Everything it had is wiped:
   vault write sys/replication/dr/secondary/enable token=WRAPPING_TOKEN ca_file=/opt/vault/tls/ca.crt
   vault read sys/replication/dr/status
   ```

   `state stream-wals` on the secondary is good. It answers no ordinary requests, whatever token you have.
3. The policy needs `update` on `sys/replication/dr/secondary/promote`, and on `…/update-primary` and `…/disable` if they are to be used. Then:

   ```
   vault write auth/token/roles/failover-handler allowed_policies=dr-secondary-promotion \
         orphan=true renewable=false token_type=batch
   vault token create -role=failover-handler -ttl=8h
   ```

   It expires, so it is made at the start of every shift, or with a longer life and a very good hiding place.
4. On `dr1`: `vault write sys/replication/dr/secondary/promote dr_operation_token=THE_BATCH_TOKEN`. Without a prepared one: `vault operator generate-root -dr-token -init`, the shares, and `-decode`, as in module 2. Yes, the old token works: tokens are copied. That is the difference from PR.
5. Take the old cluster up without clients, `vault write -f sys/replication/dr/primary/demote` there, make a new secondary token on `dr1`, and `update-primary` on the old one with it. When it is up to date (`last_remote_wal` close to the primary's `last_dr_wal`): **demote `dr1` first**, then promote the old one, and point `dr1` at it with `update-primary`.
6. The same calls with `performance` instead of `dr`. The filter, *before* the secondary is turned on:

   ```
   vault write sys/replication/performance/primary/paths-filter/ID mode=deny paths=personal/
   ```

   Your token is unknown on the secondary: log in there. `userpass` and its users are copied, so the password is the same.
7. `curl -s -o /dev/null -w '%{http_code}\n' --cacert $VAULT_CACERT https://vault2:8200/v1/sys/health`: 473. In the community edition: 429, and every read passes through the leader.
