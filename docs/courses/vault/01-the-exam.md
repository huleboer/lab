# 1. The exam, and the lab

> **Estimate:** Read: ~20 min | Exercises: ~1 h | Total: ~1.5 h

## What this means

**Vault** keeps secrets: passwords, keys and certificates. Programs and people prove who they are, get exactly what a policy allows, and usually only for a while. **[OpenBao](https://openbao.org)** is the open continuation of Vault from before the licence changed in 2023, and most of this course works in both.

### Two certifications

Read on 2026-12-30 at [developer.hashicorp.com](https://developer.hashicorp.com/certifications/security-automation):

| | Vault Associate (003) | [Vault Operations Advanced](https://developer.hashicorp.com/certifications/vault-advanced) |
|---|---|---|
| Form | multiple choice, 1 hour | tasks in a real environment *and* multiple choice, 4 hours with a 15 minute break |
| Price | $70.50 | $295, with one more try included |
| Vault version | 1.19 | 1.16, the Enterprise program |
| Valid | 2 years | 2 years |

*Operations Advanced* was called *Professional* before. HashiCorp recommends Associate first. In the exam you have Vault's documentation, the web interface and VS Code, and a US keyboard unless you ask for another one in good time (the pages don't agree on which can be had: ask).

### What it asks for, and where it is

| Objective | Module | **[Ent]** needs a licence |
|---|---|---|
| 1. A working server: engines, hardening, auto unseal, integrated storage, auth methods, initialization, new root token, rekey and rotate | 2, 3, 4, 5 | |
| 2. Monitoring: telemetry, audit log, operational log | 8 | |
| 3. The security model: introducing clients safely, Kubernetes | 6, 10 | |
| 4. Fault tolerance: HA, disaster recovery | 3, 9 | DR replication and promotion |
| 5. HSM | 10 | all of it |
| 6. Scaling: batch tokens, performance standby and replication, path filters | 6, 9 | all but batch tokens |
| 7. Access: identities, groups, policies | 5, 10 | Sentinel, control groups, namespaces |
| 8. Vault Agent: auto-auth, sink, templates | 7 | |

About a third is Enterprise. That part can't be learned by reading alone. HashiCorp gives those who register for the exam a [30 day trial licence](https://developer.hashicorp.com/certifications/vault-advanced) through the certification portal: **keep it until you have done modules 2 to 8**, then use all 30 days on 9 and 10.

### The version trap

The exam runs 1.16, and the lab the newest. What differs, and matters:

| | 1.16 (the exam) | 2.x (the lab) | OpenBao |
|---|---|---|---|
| New root token, rekey | only the key shares | also a valid token | also a token; rekey is called `operator rotate-keys` |
| Audit devices | `vault audit enable` | the same | only in the configuration file |
| Namespaces | Enterprise | Enterprise | free |

## The lab

Five virtual machines, 2 GB memory each: a cluster of three (`vault1` to `vault3`), `dr1` as a cluster of its own, and `unseal1`, which opens the others. TLS everywhere ([docs/labs.md](../../labs.md)):

```
mklab up vault                    # or: mklab up openbao
mklab ssh vault root@vault1
vault login "$(jq -r .root_token /root/vault-init.json)"
```

The exercise files are in `/root/vault` on `vault1`. With a licence: put `VAULT_LICENSE` in `~/etc/mkvm.local.conf` *before* `mklab up`, and never in git.

## Exercises

1. **Look around.** Log in on `vault1`. Which node is the leader? What kind of seal does the cluster have, and how many recovery keys are needed?
2. **Follow one start.** Restart `vault2` with `systemctl restart vault`, and find in its log how it was opened without you.
3. **What if `unseal1` is gone?** Stop Vault on `unseal1`, then restart Vault on `vault3`. What happens to `vault3`, and to the cluster? Put it right.
4. **Your own plan.** Give each objective in the table 0, 1 or 2 for how sure you are. Order the modules by it, and pick a date.

## How to solve

1. `vault operator raft list-peers` and `vault status`: seal `transit`, recovery seal `shamir`, 5 shares and threshold 3. *Recovery* keys, not unseal keys: they can't open Vault, only approve things.
2. `journalctl -u vault --since -2min | grep -i seal`: "stored unseal keys supported", "vault is unsealed", "unsealed with stored key".
3. `vault3` stays sealed and tries again and again, while the other two go on: they already have the key in memory. **An auto unseal is a dependency**: if the key is gone for good, so is everything in Vault, and recovery keys don't help. Start `unseal1` again
   (`systemctl start vault lab-unseal`), and `vault3` comes by itself or after a restart.
4. No solution here. Most operations people are strong on 2 and 4 and weak on 7, and nearly everybody is weak on 5, 9 and 10.
