# 8. Seeing what goes on

> **Estimate:** Read: ~20 min | Exercises: ~2 h | Total: ~2.5 h

## What this means

Three sources, and each answers one question:

| | Question | Where |
|---|---|---|
| **Audit log** | who did what? | audit devices: `file`, `syslog`, `socket` |
| **Operational log** | what is wrong with Vault? | `journalctl -u vault`, `vault monitor` |
| **Telemetry** | how is it doing? | `/v1/sys/metrics?format=prometheus` |

### The audit log stops Vault, on purpose

Every request and every answer is written, with secrets as HMAC. If **no** device can write, Vault answers nobody: better no service than one without a trace. So:

- Have **two**, of different kinds or on different disks.
- A full disk is a classic break-down: Vault runs, is unsealed, and everything hangs.
- After log rotation, send SIGHUP. Otherwise Vault goes on writing to the old file.
- The file must be possible to write **on every node**, for the user Vault runs as.

`sys/audit-hash/PATH` turns a value into the same HMAC, so you can search the log for a secret without it being there.

### Numbers worth an alarm

| Metric | Says |
|---|---|
| `vault_core_unsealed` | 0: somebody must get up |
| `vault_audit_log_request_failure`, `…_response_failure` | over 0: the next step is a full stop |
| `vault_raft_leader_lastContact` | rises: network or disk is slow. Only the leader has it |
| `vault_core_leadership_lost` | the leader changes often |
| `vault_expire_num_leases` | grows without end: somebody fetches and never lets go |
| `vault_token_creation`, `vault_core_handle_request` | the load, and what is normal |

`/v1/sys/health` answers with a number that a load balancer understands: 200 leader, 429 standby, 472 DR secondary, 473 performance standby, 501 not initialized, 503 sealed.

## Exercises

1. **Two audit devices.** One `file` and one `syslog`. Read one secret, and find your request in both.
2. **Who read it?** Find in the log every read of `secret/data/app/config`, with time and name. Then find out if the password `s3cret` has been given to anybody.
3. **Rotate the log.** Rename the file. Where does Vault write now? Put it right, and write a `logrotate` file.
4. **Stop Vault with a full disk.** On the *practice server* from module 2: put the audit log on a tiny file system, fill it, and see what happens.
5. **Numbers.** Fetch the metrics, and find five of those in the table.
6. **More talkative.** Turn on `debug` without a restart, on one node, and off again.
7. **A brake.** Let `secret/` take at most 5 requests a second. See 429.

## How to solve

1. On **each** node: `install -d -o vault -g vault -m 750 /var/log/vault`. Then once: `vault audit enable file file_path=/var/log/vault/audit.log` and `vault audit enable syslog`. If the folder is missing on one of the nodes, it goes wrong first when that one becomes leader. In OpenBao they go in the configuration file on every node: `audit "file" "file" { options = { file_path = "…" } }`; `bao audit enable` answers `cannot enable audit device via API`.
   Read with `tail -1 /var/log/vault/audit.log | jq` and `journalctl -t vault`.
2. In order:

   ```
   jq -r 'select(.type == "response" and .request.path == "secret/data/app/config" and .request.operation == "read")
          | [.time, .auth.display_name, .request.remote_address] | @tsv' /var/log/vault/audit.log
   h=$(vault write -field=hash sys/audit-hash/file input=s3cret)
   grep -c "$h" /var/log/vault/audit.log
   ```

   Each audit device has its own key, so the HMAC from one says nothing in another.
3. In the renamed file: it holds the file open. `systemctl reload vault` makes a new one. In `/etc/logrotate.d/vault`: `daily`, `rotate 90`, `compress`, `delaycompress`, `missingok`, `create 0600 vault vault`, and `postrotate systemctl reload vault endscript`.
4. `mount -t tmpfs -o size=64k tmpfs audit`, turn on `file` there, and then `vault token lookup` until it says no. With one device, everything after that fails, also turning off the device. The way out is to make room: that is worth knowing at 3 in the morning. With a second device that works, nothing happens, except a line in the operational log.
5. `curl -s --cacert $VAULT_CACERT $VAULT_ADDR/v1/sys/metrics?format=prometheus | grep -E 'unsealed|lastContact|num_leases'`. The lab allows it without a token (`unauthenticated_metrics_access`); normally it takes one with `read` on `sys/metrics`. Each node answers for itself: collect from all three.
6. `log_level = "debug"` in the file, and `systemctl reload vault`. Or through the API: `vault write sys/loggers level=debug`, and `vault delete sys/loggers` to go back. `vault monitor -log-level=debug` shows it without changing anything.
7. `vault write sys/quotas/rate-limit/kv path=secret/ rate=5`. **With a path.** Without one it holds for everything, and then the command that is to remove it gets 429 as well.
