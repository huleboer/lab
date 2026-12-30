# 10. Namespaces, Sentinel, HSM and Kubernetes

> **Estimate:** Read: ~30 min | Exercises: ~3 h | Total: ~3.5 h

Namespaces can be practised for free in the `openbao` lab, and were tested there. The rest marked **[Ent]** needs a licence and is **not tested here**; it is written from HashiCorp's documentation on 2026-12-30.

## What this means

### Namespaces [Ent, free in OpenBao]

A Vault within Vault: a namespace has its own engines, auth methods, policies, tokens and identities. For teams that are to run themselves. `-namespace=team-a`, `VAULT_NAMESPACE`, or the header `X-Vault-Namespace`.

- A token from `team-a` is valid in `team-a` and below, never above or beside.
- Some paths exist only in the root: replication, seal, raft, audit.
- Few are better than many: a namespace for each team, not for each application.

**A trap:** the community edition of Vault *ignores* the option. `vault kv put -namespace=team-a …` says `Success`, and writes to the ordinary place.

### Sentinel [Ent]

ACL policies say *which path*. Sentinel can say *when, from where, and with what content*:

| | Hangs on | Example |
|---|---|---|
| **RGP** (role governing) | a token, an entity or a group | contractors only in working hours |
| **EGP** (endpoint governing) | a path, for everybody | nobody writes to `secret/prod/*` without a ticket number |

Three levels: `advisory` (only logged), `soft-mandatory` (can be overridden with `-policy-override`, and it is logged), `hard-mandatory`. Everything must say yes: ACL, RGP and EGP. **The root token isn't checked** by Sentinel any more than by ACL: test with an ordinary user.

### Control groups [Ent]

Two people for one secret. You ask, and get a *wrapping token*. Another approves with its accessor. Then you can open it. Written in the ACL policy:

```
path "secret/data/prod/*" {
  capabilities = ["read"]
  control_group = {
    factor "manager" {
      identity {
        group_names = ["managers"]
        approvals   = 1
      }
    }
  }
}
```

### HSM and seal wrap [Ent]

An HSM is a box that keeps keys and never lets them out. Vault talks to it through a **PKCS#11** library.

- **Auto unseal**: `seal "pkcs11" { lib, slot or token_label, pin, key_label, hmac_key_label, generate_key }`. The PIN belongs in the environment (`VAULT_HSM_PIN`), not in the file. It needs its own program, `vault-enterprise` with `+ent.hsm` in the version.
- **Seal wrap**: selected values are encrypted *once more*, by the HSM. Always for the root key and the like; for an engine with `vault secrets enable -seal-wrap`, only when it is mounted, not later. The reason is usually a rule (FIPS 140), and the price is speed.
- Seal wrap is a matter for each cluster: replicas can have different HSMs, or none.

### Kubernetes

Three ways to get secrets into a pod:

| | How | Suits |
|---|---|---|
| **Agent Injector** | an annotation, and an agent in every pod writes a file | the secret never becomes a Kubernetes Secret |
| **Vault Secrets Operator** | one operator writes ordinary Kubernetes Secrets | programs that expect Secrets, and GitOps |
| **CSI provider** | mounted as a volume | those who already use the CSI driver for this |

All log in with the **Kubernetes auth method**: the pod sends its service account token, Vault asks the cluster (TokenReview) whether it is genuine, and a role connects the service account and namespace to policies. Nothing to hand out.

## Exercises

1. **Namespaces** (lab `openbao`). Make `team-a`, with its own `kv` engine and a policy to read it. Make a token there. What can it do in the root?
2. **One administrator for each** (lab `openbao`). Let a user in `team-a` run everything in `team-a`, and nothing else.
3. **The trap** (lab `vault`, without a licence). Write a secret with `-namespace=team-a`. Where did it go?
4. **[Ent] Working hours.** An EGP on `secret/data/prod/*` that only lets through requests on weekdays from 7 to 17. Begin with `advisory`.
5. **[Ent] Four eyes.** The control group above, with `bob` who asks and `ellen` in `managers`.
6. **Read an HSM file.** What is wrong here?

   ```
   seal "pkcs11" {
     lib            = "/usr/lib/softhsm/libsofthsm2.so"
     pin            = "1234"
     key_label      = "vault"
     generate_key   = "true"
   }
   ```

7. **Kubernetes auth**, on paper or in the `cka` lab with Vault's Helm chart. Write the role that lets only the service account `web` in the namespace `shop` read `secret/data/shop/*`.

## How to solve

1. In order, with `bao`:

   ```
   bao namespace create team-a
   bao secrets enable -namespace=team-a -path=kv kv-v2
   bao kv put -namespace=team-a kv/x a=1
   bao policy write -namespace=team-a rd - <<<'path "kv/data/*" { capabilities = ["read"] }'
   t=$(bao token create -namespace=team-a -policy=rd -field=token)
   BAO_TOKEN=$t bao kv get -namespace=team-a kv/x      # works
   BAO_TOKEN=$t bao secrets list                       # permission denied
   ```

   In the policy the path has no `team-a/` in front, since the policy lives in the namespace.
2. `userpass` and the user *in* `team-a`, with a policy there: `path "*" { capabilities = ["create", "read", "update", "delete", "list", "sudo"] }`. "Everything" is then everything in `team-a`.
3. In the root: `vault kv get kv/x`, or whatever you called the mount. `vault namespace create` is honest: `enterprise-only feature`.
4. Something like this:

   ```
   import "time"
   workdays = rule { time.now.weekday > 0 and time.now.weekday < 6 }
   hours    = rule { time.now.hour >= 7 and time.now.hour < 17 }
   main     = rule { workdays and hours }
   ```

   `vault write sys/policies/egp/hours policy=@hours.sentinel paths="secret/data/prod/*" enforcement_level=advisory`. See what it *would* have stopped in the log, then `hard-mandatory`. The time is the server's: is it UTC?
5. As `bob`: `vault kv get secret/prod/x` gives a wrapping token and an accessor. As `ellen`: `vault write sys/control-group/authorize accessor=ACCESSOR`. As `bob`: `vault write sys/control-group/request accessor=ACCESSOR` shows `approved true`, and `vault unwrap TOKEN` gives the secret. Both must have an *entity*, and `ellen` a policy with `update` on `sys/control-group/authorize`.
6. `slot` or `token_label` is missing, and `hmac_key_label` (Vault needs a key for HMAC as well). The PIN is in the file. And `generate_key` should be off again once the key exists. SoftHSM is a *program* that plays an HSM: fine for practice, no protection.
7. In order:

   ```
   vault auth enable kubernetes
   vault write auth/kubernetes/config kubernetes_host=https://API_SERVER:6443
   vault write auth/kubernetes/role/web bound_service_account_names=web \
         bound_service_account_namespaces=shop policies=shop ttl=1h
   ```

   A role with `*` for both lets every pod in the cluster in. If Vault runs *outside* the cluster, it also needs the cluster's CA and a service account that may ask TokenReview.
