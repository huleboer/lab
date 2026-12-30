# 5. Who may do what

> **Estimate:** Read: ~25 min | Exercises: ~3 h | Total: ~3.5 h

## What this means

Three steps: an **auth method** finds out who you are, **identity** connects your logins to one person, and **policies** say what you may do. The result is a token.

### Policies

```
path "secret/data/app/*"      { capabilities = ["read"] }
path "secret/metadata/app/*"  { capabilities = ["list"] }
path "secret/data/app/hidden" { capabilities = ["deny"] }
path "secret/data/+/shared"   { capabilities = ["read"] }
path "secret/data/team/{{identity.entity.name}}/*" { capabilities = ["create", "update", "read"] }
```

- What isn't allowed is forbidden. `deny` always wins on the same path.
- `*` only at the end, and matches everything after it. `+` is exactly one level.
- When several paths match, the **most precise** one counts, not the sum.
- With several policies on one token the *same* path adds up.
- `sudo` is needed for some system paths, in addition to the ordinary capability.
- `create` is for something new, `update` for something that exists. Most API writes need `update`.
- The path is the API's path. `vault kv get -output-policy secret/app/config` writes the policy for you.

### Identity

An **entity** is a person or a program. An **alias** is a login that belongs to it: `alice` in userpass and `alice@company` in OIDC can be the same entity. **Groups** have entities as members (*internal*), or follow a group in LDAP or OIDC (*external*). Give policies to groups. The token shows both `token_policies` (from the login) and `identity_policies` (from entity and groups).

### Which auth method?

| For | Method |
|---|---|
| people | OIDC or LDAP; `userpass` for practice and emergencies |
| a server or a pipeline | AppRole; better, something the platform already vouches for |
| in Kubernetes, AWS, Azure, Google Cloud | the method for that platform: no secret to hand out |

## Exercises

1. **A policy that holds.** Write `app` as above, with everything in it. Before you try: what may a token with it do on `secret/data/app/config`, `secret/data/app/hidden` and `secret/data/x/shared`?
2. **A user.** `userpass` with the user `alice` and the policy `app`. Ten minutes, thirty at most. Test the rights without logging in as `alice`.
3. **Her own folder.** The line with `identity.entity.name` gives `alice` nothing yet. Why? Make it work.
4. **A group.** A group `ops` with the policy `ops`, which may read `sys/health` and list the auth methods. Put `alice` in it. Does she have to log in again?
5. **The smallest policy.** What is the smallest policy that lets somebody run `vault operator raft snapshot save`? Find it without guessing.
6. **An administrator who isn't root.** Write a policy `admin` for daily work: engines, auth methods, policies, but not the secrets in `secret/`. Can such an administrator still get at them?

## How to solve

1. `read`, `deny` and `read`. Check with `vault token capabilities TOKEN PATH`: it is the fastest test there is.
2. In order:

   ```
   vault policy write app app.hcl
   vault auth enable userpass
   vault write auth/userpass/users/alice password=x1 token_policies=app token_ttl=10m token_max_ttl=30m
   t=$(vault login -token-only -method=userpass username=alice password=x1)
   vault token capabilities "$t" secret/data/app/config
   ```

   `-token-only` prints the token without storing it, so you stay yourself.
3. An entity is made at the first login, but it is called something like `entity_5deb561e`, not `alice`. Make it properly, *before* she logs in, or rename the one that is there:

   ```
   accessor=$(vault auth list -format=json | jq -r '."userpass/".accessor')
   id=$(vault write -field=id identity/entity name=alice)
   vault write identity/entity-alias name=alice canonical_id=$id mount_accessor=$accessor
   ```

   If she already had one, her alias is moved, and the old entity stands empty: look with `vault list identity/entity/name`.
4. `vault write identity/group name=ops policies=ops member_entity_ids=$id`. She doesn't have to log in again: identity policies are looked up at every request, while the token's own policies are fixed. `vault token lookup` as her shows `identity_policies [ops]`.
5. `path "sys/storage/raft/snapshot" { capabilities = ["read"] }`. For most commands `-output-policy` writes it for you, for example `vault kv get -output-policy secret/app/config`. For this very one it answers `output-policy is not implemented for this request`. Then do it once as root, and read the path and the operation in the audit log (module 8).
6. A start: `sys/mounts/*`, `sys/auth/*`, `sys/policies/acl/*`, `auth/*`, `identity/*`, with `create`, `read`, `update`, `delete`, `list` and `sudo`. And yes: whoever may write policies can give themselves one. ACL policies can't stop that. It shows in the audit log, and Sentinel or control groups (module 10) can.
