# Vault and OpenBao: a course for operations

Secrets in operation: start and open Vault, run a cluster, give out rights, watch it, and repair it. Everything in [HashiCorp's objectives for **Vault Operations Advanced**](https://developer.hashicorp.com/certifications/vault-advanced) (read on 2026-12-30), with exercises, solutions and a trial exam that checks itself.

You need to be at home on the command line in Linux. No programming.

**Two programs, one course.** [Vault](https://www.hashicorp.com/products/vault) is what the exam asks about. [OpenBao](https://openbao.org) is its open continuation, and nearly everything is the same: write `bao` for `vault`. Where they differ, it is said.

**About a third of the exam is Vault Enterprise.** Those parts are marked **[Ent]**. They need a licence (HashiCorp gives a 30 day trial for the exam), and were *not* tested for this course. See [Tested](#tested).

**Easier to read as a web site:** the same text with a menu and search is at <https://huleboer.github.io/lab/courses/vault/>.

## Modules

| # | Module | You can afterwards | Read | Exercises | Total |
|---|---|---|---|---|---|
| 1 | [The exam, and the lab](01-the-exam.md) | plan, and know your way around | 20 min | 1 h | 1½ h |
| 2 | [Starting, opening, and the keys](02-start-and-keys.md) | initialize safely, rekey, rotate, change the seal | 25 min | 2½ h | 3 h |
| 3 | [A cluster that can be trusted](03-cluster.md) | run Raft, restore a snapshot elsewhere, harden | 25 min | 3 h | 3½ h |
| 4 | [Secrets engines](04-secrets-engines.md) | kv, transit, PKI and database users | 25 min | 3 h | 3½ h |
| 5 | [Who may do what](05-access.md) | policies, identities and groups that hold | 25 min | 3 h | 3½ h |
| 6 | [Tokens, leases, and the first secret](06-tokens.md) | choose the right token; hand over a secret safely | 20 min | 2½ h | 3 h |
| 7 | [Vault Agent](07-agent.md) | secrets to programs that don't know Vault | 15 min | 2 h | 2½ h |
| 8 | [Seeing what goes on](08-monitoring.md) | audit log, numbers and alarms | 20 min | 2 h | 2½ h |
| 9 | [Several clusters](09-replication.md) **[Ent]** | replicate, fail over, and come home | 25 min | 3½ h | 4 h |
| 10 | [Namespaces, Sentinel, HSM and Kubernetes](10-enterprise.md) **[Ent]** | divide, and require more than a path | 30 min | 3 h | 3½ h |
| 11 | [Trial exam](11-trial-exam.md) | say whether you are ready | 5 min | 4 h | 4 h |
| | **Total, 11 modules** | | **~4 h** | **~30 h** | **~33 h** |

**In a hurry:** 1, 2, 3 and 8 for someone who must run a Vault that is already there. **For the exam:** all, with the trial licence saved for 9 and 10. **For Vault Associate first:** 2, 4, 5, 6 and 7, plus HashiCorp's [own study guide](https://developer.hashicorp.com/vault/tutorials/associate-cert-003).

## The lab

```
mklab up vault            # Vault; with VAULT_LICENSE set, Vault Enterprise
mklab up openbao          # the same with OpenBao
mklab ssh vault root@vault1
```

Five virtual machines, 10 GB memory in all ([docs/labs.md](../../labs.md)). The exercise files are in `/root/vault` on `vault1`. Modules 2 and 4 to 8 can also be done on your own machine with `vault server -dev`.

**How far are you?** `verify.sh` looks and changes nothing:

```
mklab ssh vault root@vault1 'bash -s' < docs/courses/vault/verify.sh
```

A shorter version, everything on one page: [docs/certs/vault.md](../../certs/vault.md).

## Tested

On 2026-12-30, with Vault 2.2.2 and OpenBao 2.7.3:

- **Modules 2 and 3:** as processes on one machine, with both programs: PGP, rekey, new root token, moving between Shamir and transit both ways, three Raft nodes, removing a node and taking it in again, and a snapshot restored to a cluster with another key.
- **Modules 4 to 8:** most of the solutions with both programs. On the lab as well, with Vault: the database users, the agent, the audit log with rotation and a full disk, and the metrics.
- **Module 11:** `check.sh` said 0 of 16 before and 16 of 16 after the solution, with Vault on the lab and with both as processes.
- **The lab** was built with two of the five machines (`unseal1` and `vault1`), for lack of memory. The three-node cluster is the same as before, only the exercise files are new.
- **Namespaces** in module 10 with OpenBao.
- **Not tested:** everything in modules 9 and 10 marked **[Ent]**, Kubernetes, the firewall and the new certificate in module 3, the systemd unit in module 7, and the exact numbers from `/sys/health` with Enterprise. These are written from the documentation.
- **The exam:** nobody has taken it for this course.
