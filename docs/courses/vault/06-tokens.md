# 6. Tokens, leases, and the first secret

> **Estimate:** Read: ~20 min | Exercises: ~2.5 h | Total: ~3 h

## What this means

### Service or batch

| | Service (`hvs.`) | Batch (`hvb.`) |
|---|---|---|
| Stored | yes, on every node: it costs a write | no, everything is in the token itself |
| Renew, revoke | yes | no: it lives its time |
| Children, accessor, use limit | yes | no |
| Fits | people, long-running programs | thousands of short jobs |

A cluster that is slow because everything logs in all the time is often helped by batch tokens.

### How long does it live?

- **TTL**: how long from now. Can be renewed up to **max TTL**, 32 days unless something else is set.
- **Periodic** (`-period`): can be renewed for ever, a period at a time. For what mustn't be interrupted. The lab's auto unseal uses one.
- **Explicit max TTL**: a hard end, also for periodic ones.
- **Orphan**: has no parent. Otherwise a token dies with the token that made it, *with everything it has fetched*. That is how a pipeline can take everybody down when its administrator leaves.
- **Accessor**: a handle to a token without being it. You can look up and revoke with it, not log in. It is what stands in lists and logs.

### The first secret

A program needs a secret to fetch its secrets. That can't be solved entirely, only made small:

1. **The platform vouches**: Kubernetes, a cloud's machine identity. Best: nothing to hand out.
2. **AppRole in two halves**: `role_id` (like a user name) comes with the image, `secret_id` (like a password) with the deployment, *wrapped*, valid once.
3. **Response wrapping**: instead of the secret you get a token that can be opened **once**. If the receiver can't open it, somebody else has, and you know it. That is the point: not that it can't be stolen, but that it is *noticed*.

## Exercises

1. **AppRole.** The role `ci`: policy `app`, token for 1 minute, at most 5, and a `secret_id` that works once within 10 minutes. Log in, and try the same `secret_id` again.
2. **Wrapped.** Hand over a `secret_id` wrapped for 60 seconds. See who made it without opening it. Open it, and open it again.
3. **Batch.** Make a batch token. Look it up, and try to renew it, to revoke it, and to make a child.
4. **Family.** Make a token A, use A to make B, and revoke A. What about B? How do you avoid it?
5. **Always alive.** Make a periodic token for a service, 10 minutes at a time. What stops it from living for ever if it is stolen?
6. **Clean up after a leak.** Someone put a token in a chat. You have only its accessor from the audit log. What do you do, in what order?

## How to solve

1. In order:

   ```
   vault auth enable approle
   vault write auth/approle/role/ci token_policies=app token_ttl=1m token_max_ttl=5m \
         secret_id_num_uses=1 secret_id_ttl=10m
   rid=$(vault read -field=role_id auth/approle/role/ci/role-id)
   sid=$(vault write -f -field=secret_id auth/approle/role/ci/secret-id)
   vault write auth/approle/login role_id=$rid secret_id=$sid
   ```

   The second time: `invalid role or secret ID`. The message doesn't say *which*, on purpose.
2. `w=$(vault write -f -wrap-ttl=60s -field=wrapping_token auth/approle/role/ci/secret-id)`, then `vault write sys/wrapping/lookup token=$w`: `creation_path` must be the one you expect, otherwise someone has put their own in its place. `VAULT_TOKEN=$w vault unwrap -field=secret_id`. The second time: `wrapping token is not valid or does not exist`. When a *program* sees that, it must raise the alarm, not try again.
3. `vault token create -type=batch -policy=app -ttl=5m`. `accessor n/a`, `batch tokens cannot be renewed`, `batch tokens cannot be revoked`, and `permission denied` for the child. To get rid of one: wait, or remove what its policy allows.
4. B dies with A. `vault token create -orphan` (needs `sudo` or root), or a role: `vault write auth/token/roles/r allowed_policies=app orphan=true` and `vault token create -role=r`. Tokens from a *login* are always orphans.
5. `vault token create -orphan -period=10m -policy=app`. Nothing stops it, as long as the thief renews it. So: narrow rights, `-bound-cidrs` through a role, an explicit max TTL if the service can take a restart, and an audit log somebody reads.
6. First `vault token lookup -accessor A`: whose, and which policies. Then at once `vault token revoke -accessor A`; the children and leases go with it. Then the audit log: what has that token (its HMAC, see module 8) read since the leak? What it read, must be changed too. Static secrets don't go away by themselves.
