# 2. Starting, opening, and the keys

> **Estimate:** Read: ~25 min | Exercises: ~2.5 h | Total: ~3 h

## What this means

### Three layers of keys

Everything Vault stores is encrypted with an *encryption key*. That key is encrypted with the *root key*. And the root key is protected by the **seal**:

| Seal | Opened by | You get at initialization |
|---|---|---|
| **Shamir** | people: a number of key shares, of which some are needed | *unseal keys* |
| **Auto unseal** (transit, cloud KMS, HSM) | a key somewhere else | *recovery keys*: they approve, but don't open |

Vault starts **sealed**: it runs, but can't read its own data. The keys are in memory only while it is open.

### The words that get mixed up

| Command | Does | Needs |
|---|---|---|
| `operator rotate` | new *encryption key* for new data. Old data stays readable | a token |
| `operator rekey` | new *key shares*, or another number of them | the old shares |
| `operator generate-root` | a new *root token* | the shares |
| `operator seal` | closes at once | a token with `sudo` |

**The root token** can do everything and lasts for ever. Use it to set up a login for administrators, then `vault token revoke -self`. If you need one again, make it with `generate-root` and the shares.

### Initialization without anyone seeing all the keys

`operator init` prints all shares to *one* person's screen. With `-pgp-keys` each share is encrypted to its owner's public key, and the one who types never sees them. `-root-token-pgp-key` does the same for the root token.

### Moving from one seal to another

Vault must be down or on its way up: change the `seal` block in the file, restart, and open with `operator unseal -migrate` and the existing keys.

- *Shamir to transit*: add the `seal "transit"` block. The unseal keys become recovery keys.
- *Transit to Shamir*: keep the block, but add `disabled = "true"`. The recovery keys become unseal keys. **The old key must still be there while you do it.**
- In a cluster: the standby nodes one by one first, then `operator step-down`, and the last one.

## Exercises

These use a practice server of your own, beside the cluster, on port 8300:

```
cd /root/vault/02-start; mkdir -p data
vault server -config=server.hcl > server.log 2>&1 &
export VAULT_ADDR=http://127.0.0.1:8300; unset VAULT_TOKEN
```

(`BAO_ADDR` for OpenBao. Open a new shell when you want the cluster again.)

1. **Initialize with PGP.** Make keys for three people with `gpg`, and initialize with three shares, two needed, each encrypted to its owner. Keep the answer in `init.json`. Decrypt two, and open Vault.
2. **Rotate.** Look at `operator key-status`, rotate, and look again.
3. **Rekey.** Change to five shares, three needed. Try to open with the old ones afterwards.
4. **Lost root token.** Revoke the root token, and make a new one.
5. **From Shamir to auto unseal.** Start a second Vault in development mode on port 8310 with a transit key. Move the practice server to it. Restart: does it open by itself?
6. **And back.** Move it back to Shamir, and stop the development server for good. Does it still start?

## How to solve

1. One key for each, without a password since this is practice:

   ```
   export GNUPGHOME=$PWD/gpg; mkdir -m 700 gpg
   for u in anna bo cecil; do
       gpg --batch --passphrase '' --quick-gen-key $u default default never
       gpg --export $u | base64 -w0 > $u.asc
   done
   vault operator init -key-shares=3 -key-threshold=2 -pgp-keys=anna.asc,bo.asc,cecil.asc \
         -root-token-pgp-key=anna.asc -format=json > init.json
   open() { jq -r "$1" init.json | base64 -d | gpg -dq; }
   vault operator unseal "$(open '.unseal_keys_b64[0]')"
   vault operator unseal "$(open '.unseal_keys_b64[1]')"
   export VAULT_TOKEN=$(open .root_token)
   ```

   A key that can only sign gives `no valid encryption keys`: `default default` makes one that can also encrypt. Without `-format=json` the shares come out in the same order as the names.
2. `Key Term` goes from 1 to 2. Vault also does this by itself after a number of encryptions (`operator rotate-config`).
3. `vault operator rekey -init -key-shares=5 -key-threshold=3` gives a *nonce*. Then `vault operator rekey -nonce=NONCE SHARE` once for each of two old shares; the last answer has the five new ones: **save them before you do anything else**. `-verify` on the first command makes you prove that you have them. The old ones no longer open it.
   In OpenBao: `bao operator rotate-keys` with the same options; `rekey` answers `unsupported operation`.
4. Here is the version trap: in 2.x this needs a valid token, so make the new one *before* you revoke the last, or allow it without in the configuration (`enable_unauthenticated_access`; OpenBao has a similar one). In 1.16, on the exam, the shares are enough.

   ```
   vault operator generate-root -init -format=json > g.json     # has nonce and otp
   vault operator generate-root -nonce=NONCE SHARE              # once for each share needed
   vault operator generate-root -decode=ENCODED -otp=OTP
   ```

5. The other Vault, and the key:

   ```
   vault server -dev -dev-root-token-id=root -dev-listen-address=127.0.0.1:8310 > dev.log 2>&1 &
   VAULT_ADDR=http://127.0.0.1:8310 VAULT_TOKEN=root vault secrets enable transit
   VAULT_ADDR=http://127.0.0.1:8310 VAULT_TOKEN=root vault write -f transit/keys/practice
   ```

   In `server.hcl`:

   ```
   seal "transit" {
     address    = "http://127.0.0.1:8310"
     token      = "root"
     key_name   = "practice"
     mount_path = "transit/"
   }
   ```

   Restart (`kill %1`, and start again). `vault status` says `Seal Migration in Progress  true`. Then `vault operator unseal -migrate SHARE` until the threshold is reached. From now on it opens by itself. In real life the token in that file is one with rights to *encrypt* and *decrypt* with one key, and nothing else: look at `/etc/vault.d/vault.hcl`.
6. Add `disabled = "true"` in the `seal` block, restart, `unseal -migrate` with the shares. Without `-migrate` it says `migrate option not provided and seal migration is pending`. Then take the block away, restart, and open with the shares as usual. If you had stopped the development server *first*, everything would have been lost.
