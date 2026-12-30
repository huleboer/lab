# 11. Trial exam

> **Estimate:** Read: ~5 min | Exercises: ~4 h | Total: ~4 h

## What this means

The real exam is four hours, tasks and questions, with one break. This one is two parts: a practical one of two hours with a check, and questions about what the check can't measure, most of it Enterprise. **The questions are written for this course**, from HashiCorp's published objectives. They aren't from the exam, and nobody here has taken it.

**How to work under a clock**

- Read *all* the tasks first, and begin with those you are sure of. They usually don't depend on each other.
- Look at which machine and which `VAULT_ADDR` you are on before every task. Half of all odd errors are that.
- `vault path-help PATH`, `-h` and `-output-policy` are quicker than the web pages.
- Check every task as the *user* it is for, not with the root token. Root can do everything, so it proves nothing.
- Try the vim or VS Code you get. And the US keyboard: where are `{`, `|`, `~` and `/`?

**Ready?** 80 % on both parts, on time, and nothing in the table in module 1 that you have never *done*.

## Exercises

1. **The practical part, 2 hours.** On `vault1`: `cd /root/vault/11-trial`, read `README.md`, `./make.sh`, start the clock. Afterwards `./check.sh`: 16 points, of which you want 13.
2. **HA.** Five Raft nodes, two die at the same time, and then a third. What works after each?
3. **Keys.** An administrator with a share quits. Rotate, rekey or generate-root?
4. **Seal.** The cloud key that auto-unseals was deleted, and can't be brought back. The cluster runs. What do you do *now*?
5. **Recovery keys.** Same case, but the cluster has been restarted. You have all the recovery keys and a fresh snapshot. What can you do?
6. **Policy.** One policy has `secret/data/*` with `read`, another `secret/data/hr/*` with `deny`. What may a token with both do on `secret/data/hr/pay`? And `secret/metadata/hr/`?
7. **Tokens.** A thousand short jobs a minute make the cluster slow to write. Two things you change?
8. **Leases.** A role in `database` asks for 48 hours, the mount has at most 24, the system 768. What comes out?
9. **Audit.** Vault is unsealed, has a leader, and answers nobody. First guess, and first command?
10. **Audit.** You must prove that the password `Summer1` has *not* been read. How?
11. **[Ent] DR or PR.** Which of them keeps the clients' tokens after a failover?
12. **[Ent] Failover.** The primary has lost its network, but runs. You promote the DR secondary. Then the network returns. What is the danger, and what should you have done?
13. **[Ent] Filter.** Customer data has already gone to a PR secondary in another country. Is adding a `deny` filter enough?
14. **[Ent] Standby.** `/sys/health` on a node gives 473. Should the load balancer send reads to it?
15. **[Ent] Namespaces.** Someone has a token from `team-a/dev`. May they read in `team-a`? In `team-a/dev/api`?
16. **[Ent] Sentinel or ACL?** a) Only read under `secret/app`. b) No writes on Fridays. c) Every secret under `prod/` must have a field `owner`.
17. **[Ent] Seal wrap.** Transit was mounted without `-seal-wrap`, and the auditor requires it. What now?
18. **Wrapping.** A server says `wrapping token is not valid or does not exist` at its first start. Two explanations. Which one do you act on?
19. **Agent.** After a restart the agent can't log in: `invalid role or secret ID`. Nothing has been changed. Why?
20. **Agent.** The password was changed in `kv` two minutes ago, and the file still has the old one. A fault?
21. **Kubernetes.** A program can only read ordinary Kubernetes Secrets. Agent Injector, Secrets Operator or CSI?
22. **Upgrade.** Three nodes to a new version. In what order?

## How to solve

1. `../solutions/11-trial/solve.sh` is one way, step by step. Read it only afterwards, then clean up and do it again a week later.
2. After two: three of five is a majority, all is well, but there is nothing left to lose. After three: no leader. No writes, and no reads through it either. Get one node up again; if that is impossible, `peers.json` on a node that lives, or the latest snapshot.
3. **Rekey**: the share must become worthless. `rotate` changes the encryption key and has nothing to do with it. `generate-root` makes a token. If they may have seen the root token as well, revoke it.
4. The key is still in memory. **Don't restart anything, and don't seal.** Take a snapshot, but remember that it is locked with the same lost key. Migrating to a new seal needs the old one, so read the important data *out* to a new cluster while it runs.
5. Nothing. Recovery keys approve operations on a Vault that is open; they can't decrypt the root key. The snapshot needs the same seal. That is why cloud keys get protection against deletion, and why Vault has support for several seals at once (Enterprise).
6. `deny` on the first. On the second: nothing is said about `metadata`, so it is forbidden as well. A `read` on `secret/metadata/*` would have *shown* the names under `hr/`: close both.
7. Batch tokens for the jobs, and shorter or fewer logins (an agent for each machine that shares one token). Also shorter TTL, so that fewer leases lie waiting.
8. 24 hours, and a warning. The shortest wins.
9. No audit device can write, typically a full disk. `df -h` on the leader, then `journalctl -u vault`.
10. HMAC with `sys/audit-hash/PATH` for **each** audit device, and search the logs of *all* nodes for as long back as they go. It proves it only for the time there are logs, and only for that device's key. Safer: change the password.
11. DR. In PR each cluster has its own tokens.
12. Two primaries that both take writes, and one side's changes are lost. Before promotion: make sure that the old one can't be reached or is stopped. Afterwards: demote it before clients get to it.
13. It is removed from the secondary's Vault when the filter comes, but it *has been* there, and lies in snapshots and backups. That is a case for whoever is responsible for privacy, not only for you.
14. Yes, reads. Writes are passed on to the leader. For a load balancer that only accepts 200: `/sys/health?perfstandbyok=true`.
15. No in `team-a`, which is above. In `team-a/dev/api` yes, if the policy in `team-a/dev` has a path that covers `api/…`.
16. a) ACL. b) and c) an EGP: time and content are more than a path.
17. It can't be turned on afterwards. Mount a new one with `-seal-wrap`, and move: keys that are `exportable` or have a backup can be restored there, otherwise rewrap by decrypting and encrypting the data.
18. It has expired, or **somebody else has opened it**. Act on the second until you have shown that it was the first: revoke the `secret_id`, and look in the audit log for who unwrapped.
19. The `secret_id` was single-use, or had expired, or the agent deleted the file after the first login (the default). A new one must be delivered at each start, or the platform should vouch for it.
20. No: static secrets are read every fifth minute. `static_secret_render_interval`, or a dynamic secret.
21. Vault Secrets Operator: it writes ordinary Secrets. Then they also lie in etcd: turn on encryption there.
22. A snapshot first. The standbys one at a time, wait for autopilot to say healthy after each, then `step-down` and the old leader last. Never from new to old: a newer version may change the data. With replication, secondaries before primary.
