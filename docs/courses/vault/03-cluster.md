# 3. A cluster that can be trusted

> **Estimate:** Read: ~25 min | Exercises: ~3 h | Total: ~3.5 h

## What this means

### Raft: three or five

With *integrated storage* every node has all the data. One is the **leader**; the others are standbys and pass requests on to it. A change counts when a majority has it:

| Nodes | Can lose |
|---|---|
| 3 | 1 |
| 4 | 1 |
| 5 | 2 |

An even number gives nothing. Vault has two ports: 8200 for clients (`api_addr`), 8201 between the nodes (`cluster_addr`). Raft doesn't start without `cluster_addr`.

A new node finds the others through `retry_join`. It comes in as a *non-voter*, and gets a vote after some seconds of good health. **Autopilot** looks after this. It can also throw out nodes that have been dead for long, if you let it.

### A snapshot isn't replication

A snapshot is the whole data at one moment, still encrypted. To restore it *somewhere else*, that place must have the **same seal**: the same transit key, or the same unseal keys. A snapshot without the key is worth nothing, so the plan must say where both are.

### Hardening

From HashiCorp's [production hardening](https://developer.hashicorp.com/vault/docs/concepts/production-hardening), in short:

- TLS all the way to Vault, not only to the load balancer. Not run as root, and nothing else on the machine.
- No swap (or `disable_mlock = false`, though not with Raft), no core dumps: keys must not end up on a disk.
- A firewall: 8200 from clients, 8201 only between the nodes. No SSH if you can do without.
- No root token in daily use, short lifetimes, at least two audit devices.
- `unset HISTFILE`, or read secrets from a file or stdin (`key=@file`, `key=-`): the shell's history is a leak.

## Exercises

On the cluster.

1. **Who is who?** Show the peers and autopilot's opinion. How many nodes can you lose now?
2. **Change the leader.** Make it step down. How long are you without a leader? Then stop Vault on the leader the hard way, and compare.
3. **Take a node out and in again.** Remove `vault3` from the cluster and restart it. Does it come back? Make it.
4. **Snapshot.** Write a secret, take a snapshot, change the secret, restore. What does the secret say?
5. **Restore somewhere else.** Move the snapshot to `dr1`, a cluster with another transit key, and restore it. Get it open.
6. **Harden.** Go through the list above on `vault1`, and write down what the lab does and doesn't do. Repair two things.
7. **New certificate, no downtime.** Make a new certificate for `vault1` with the lab's CA on `unseal1`, and get Vault to use it without a restart.

## How to solve

1. `vault operator raft list-peers`, `vault operator raft autopilot state`: `Failure Tolerance: 1`.
2. `vault operator step-down` takes a second or two; during it you may get `local node not active but active cluster node not found`. With `systemctl stop vault` it is much the same, since it says goodbye. With `kill -9` the others must first miss it. `VAULT_ADDR` points to one node: a real client goes to a load balancer that asks `/v1/sys/health`.
3. `vault operator raft remove-peer vault3`, then `systemctl restart vault` on `vault3`: **it doesn't come back**. Its old data says that it was thrown out. On `vault3`:

   ```
   systemctl stop vault
   mv /opt/vault/data /opt/vault/data.old && install -d -o vault -g vault -m 750 /opt/vault/data
   systemctl start vault
   ```

   Then `retry_join` does the rest. (OpenBao: `/opt/openbao`, user and service `openbao`.)
4. `vault operator raft snapshot save a.snap`, and `… restore a.snap`: it has the old value. *Everything* is as it was, also tokens and policies. `vault operator raft snapshot inspect a.snap` shows what is in it (not in OpenBao; `tar tzf` works in both).
5. Without `-force`: `could not verify hash file, possibly the snapshot is using a different autoseal key`. With it, `dr1` takes the data and **closes**: it now has data that its own key can't open. Give it the primary's seal: copy `token` and `key_name` of the `seal` block in the configuration of `vault1` to `dr1`, and restart. It opens, and has the *primary's* tokens: its own root token
   is gone. That is a disaster recovery without a licence, a manual one.
   To go back, put the old block in again, empty the data folder and run `mklab setup vault`; remove `/root/vault-init.json` on `dr1` first.
6. The lab has TLS, a user of its own and Raft. It lacks a firewall, audit devices, and it has the root token in a file. Check swap with `swapon --show`, core dumps with `systemctl show vault -p LimitCORE`. Two good ones: `ufw allow from 10.70.0.0/24 to any port 8200,8201 proto tcp`, SSH, then `ufw enable`; and module 8 for the audit devices.
7. On `unseal1`, sign a new one with `/etc/lab-ca/ca.crt` and `ca.key` (with `subjectAltName`, and `IP:127.0.0.1` as well), put `tls.crt` and `tls.key` in `/opt/vault/tls`, owner `vault`, and `systemctl reload vault`: that sends SIGHUP. See it with `openssl s_client -connect localhost:8200 </dev/null | openssl x509 -noout -dates`.
