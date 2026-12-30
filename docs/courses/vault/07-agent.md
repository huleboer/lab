# 7. Vault Agent

> **Estimate:** Read: ~15 min | Exercises: ~2 h | Total: ~2.5 h

## What this means

Most programs don't know what Vault is. **Vault Agent** runs beside them, logs in, keeps the token alive, and writes the secrets to a file. It is the same program: `vault agent -config=agent.hcl`.

| Block | Does |
|---|---|
| `auto_auth { method … }` | logs in, and again when the token can't be renewed any more |
| `sink "file"` | puts the token in a file, for programs that know how to use it |
| `template` | writes a file with secrets, and runs a command when it changes |
| `exec` and `env_template` | starts your program with the secrets as environment variables |
| `cache`, `listener` | an address on this machine that adds the token. HashiCorp now recommends *Vault Proxy* for that |

**When does the file change?** Dynamic secrets and certificates are fetched again when about two thirds of their life is gone. For static ones (`kv`) nobody tells the agent, so it asks every fifth minute: `static_secret_render_interval`.

**The mistakes everybody makes:**

- `secret/app/config` in a template: it is the API path, so `secret/data/app/config`, and then `.Data.data.password`.
- The `secret_id` file disappears after the first login. That is the default, and right. But then a restart needs a new one.
- `error_on_missing_key` is off, so a misspelt field becomes `<no value>` in the file, and the program gets that as its password.

## Exercises

In `/root/vault/07-agent`, with `secret/app/config` and the role `ci` from modules 4 and 6.

1. **Log in.** Give `ci` a `secret_id` that may be used many times. Put `role_id` and `secret_id` in files, fill in `auto_auth` in `agent.hcl`, with a sink to `token` that only you can read. Does the token in the file work?
2. **A template.** Write `app.env` with `user=` and `password=`. Rights 600.
3. **Follow along.** Change the password in Vault. How long until the file is new? Have the agent run a command when it happens.
4. **A misspelling.** Write `.Data.data.pasword`. What is in the file? Make it an error instead.
5. **As a service.** Write a systemd unit for the agent, with a user of its own, not root.
6. **Without files.** Start a program with the password as an environment variable, with `env_template` and `exec`. What happens when the password changes?

## How to solve

1. A finished file is in `../solutions/07-agent/agent.hcl`.

   ```
   vault write auth/approle/role/ci secret_id_num_uses=0 token_ttl=1m token_max_ttl=5m
   vault read -field=role_id auth/approle/role/ci/role-id > role_id
   (umask 077; vault write -f -field=secret_id auth/approle/role/ci/secret-id > secret_id)
   vault agent -config=agent.hcl &
   VAULT_TOKEN=$(cat token) vault token lookup       # display_name approle
   ```

   The agent uses `VAULT_ADDR` and `VAULT_CACERT`. As a service it has neither: then they go in the block `vault { address = … ca_cert = … }`.
2. `{{ with secret "secret/data/app/config" }}`, see the solution. The text begins at the left edge there, since spaces in front come along into the file. `perms = "0600"`; the default is 0644, so everybody on the machine can read it.
3. Up to 10 seconds with this file, five minutes without the setting. `command = "systemctl reload app"`.
4. `password=<no value>`. `error_on_missing_key = true` in the `template` block, and the file is left as it was.
5. The usual: `User=vault-agent`, `ExecStart=/usr/bin/vault agent -config=/etc/vault-agent/agent.hcl`, `Restart=on-failure`, `RuntimeDirectory=vault-agent` and the files with secrets there: `/run` is in memory. The program's user reads the file through a common group, `perms = "0640"`.
6. Then `template` must go, the two can't be combined:

   ```
   env_template "PASSWORD" {
     contents = "{{ with secret \"secret/data/app/config\" }}{{ .Data.data.password }}{{ end }}"
   }
   exec {
     command                   = ["bash", "-c", "echo started with ${#PASSWORD} characters; sleep infinity"]
     restart_on_secret_changes = "always"
   }
   ```

   The program is started again. An environment can't be changed from outside.
