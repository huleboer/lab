# 4. Secrets engines

> **Estimate:** Read: ~25 min | Exercises: ~3 h | Total: ~3.5 h

## What this means

An engine is mounted on a path, and everything under the path belongs to it. The same kind may be mounted many times.

| Engine | Does | Remember |
|---|---|---|
| `kv-v2` | keeps what you write, with versions | the path in policies and API has `data/` in it: `secret/data/app`, and `secret/metadata/app` for lists |
| `database` | makes a user when somebody asks, and removes it again | what you get is a *lease* |
| `pki` | issues certificates | a root in one mount, an intermediate in another |
| `transit` | encrypts for others, and never gives away the key | it stores no data |
| `cubbyhole` | a private box for one token | behind response wrapping |

**Static or dynamic?** A static secret is the same for everybody until somebody changes it. A dynamic one is made for *you*, expires, and shows in the log whose it was. If you can choose, choose dynamic.

**kv-v2, delete in three degrees:** `delete` hides a version (`undelete` brings it back), `destroy` removes it for good, `metadata delete` removes everything about it.

**`tune`** changes a mount without making it again: lifetimes, description, what is written to the audit log. `secrets move` changes the path, and all leases go.

## Exercises

1. **Versions.** Mount `kv-v2` on `secret/`. Write `secret/app/config` with `user` and `password`, refuse a write that would overwrite blindly (`-cas=0`), change only the password, go back to version 1. Then delete, undelete and destroy. Keep at most five versions.
2. **Encrypt for others.** `transit` with the key `app`: encrypt a text, rotate, move the text to the new version, and refuse the old version.
3. **A certificate authority.** A root in `pki/`, an intermediate in `pki_int/`, and the role `web` for names under `lab.test`, at most 72 hours. Issue `a.lab.test`. Then try `a.other.test`.
4. **A database user for one hour.** Start PostgreSQL in the cluster's neighbourhood (`apt install postgresql` on `dr1`, or a container), and let Vault make users who can only read.
5. **Revoke.** Take away one of these users before time, then all of them at once.
6. **Tune.** At most 24 hours for the database mount. What does a role that asks for more get?

## How to solve

1. In order:

   ```
   vault secrets enable -path=secret kv-v2
   vault kv put secret/app/config user=app password=s3cret
   vault kv put -cas=0 secret/app/config user=x          # check-and-set parameter did not match
   vault kv patch secret/app/config password=better      # version 2
   vault kv rollback -version=1 secret/app/config        # makes version 3: it copies
   vault kv delete secret/app/config
   vault kv undelete -versions=3 secret/app/config
   vault kv destroy -versions=2 secret/app/config
   vault kv metadata put -max-versions=5 secret/app/config
   ```

2. `plaintext` is always base64, and that is no encryption:

   ```
   vault secrets enable transit
   vault write -f transit/keys/app
   c=$(vault write -field=ciphertext transit/encrypt/app plaintext="$(printf hello | base64)")   # vault:v1:…
   vault write -f transit/keys/app/rotate
   vault write -field=ciphertext transit/rewrap/app ciphertext="$c"                              # vault:v2:…
   vault write transit/keys/app/config min_decryption_version=2
   vault write transit/decrypt/app ciphertext="$c"       # disallowed by policy (too old)
   ```

   `rewrap` is the point: the one who does it never sees the text.
3. The long one. Learn the *order*, and look up the names:

   ```
   vault secrets enable pki
   vault secrets tune -max-lease-ttl=87600h pki
   vault write -field=certificate pki/root/generate/internal common_name="Lab root" ttl=87600h > root.crt
   vault secrets enable -path=pki_int pki
   vault secrets tune -max-lease-ttl=43800h pki_int
   vault write -field=csr pki_int/intermediate/generate/internal common_name="Lab int" > int.csr
   vault write -field=certificate pki/root/sign-intermediate csr=@int.csr format=pem_bundle ttl=43800h > int.crt
   vault write pki_int/intermediate/set-signed certificate=@int.crt
   vault write pki_int/roles/web allowed_domains=lab.test allow_subdomains=true max_ttl=72h
   vault write pki_int/issue/web common_name=a.lab.test ttl=24h
   ```

   The other name: `common name a.other.test not allowed by this role`. `internal` means that the private key never leaves Vault.
4. A user `vault` in PostgreSQL that may make others, then (more in [the documentation](https://developer.hashicorp.com/vault/docs/secrets/databases/postgresql)):

   ```
   vault secrets enable database
   vault write database/config/shop plugin_name=postgresql-database-plugin allowed_roles=reader \
         connection_url='postgresql://{{username}}:{{password}}@dr1:5432/postgres' username=vault password=PASSWORD
   vault write -f database/rotate-root/shop      # now only Vault knows it
   vault write database/roles/reader db_name=shop default_ttl=1h max_ttl=24h \
         creation_statements="CREATE ROLE \"{{name}}\" LOGIN PASSWORD '{{password}}' VALID UNTIL '{{expiration}}'; GRANT SELECT ON ALL TABLES IN SCHEMA public TO \"{{name}}\";"
   vault read database/creds/reader
   ```

   Vault runs on three machines, so PostgreSQL must listen on the network and allow all three in `pg_hba.conf`.
5. `vault lease revoke LEASE_ID`, and `vault lease revoke -prefix database/creds/reader`. Look with `\du` in `psql`: they are gone.
6. `vault secrets tune -max-lease-ttl=24h database`. The role gets 24 hours and a warning: the shortest of system, mount and role wins.
