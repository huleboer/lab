# 6. Secrets that don't stay behind

> **Estimate:** Read: ~15 min | Exercises: ~2 h | Total: ~2.5 h

## What this means

Module 2 showed that the state holds passwords in clear text. Encryption is one answer. The better one is that the secret is never written there at all.

| | On the screen | In the plan and the state | Since |
|---|---|---|---|
| nothing | visible | visible | |
| `sensitive = true` | hidden | **visible** | |
| `ephemeral = true` on a variable, or an `ephemeral` block | hidden | **not there** | OpenTofu 1.11, Terraform 1.10 |
| a *write-only* argument (`…_wo`) | hidden | **not there** | OpenTofu 1.11, Terraform 1.11 |
| encrypted state | as before | there, but unreadable without the key | OpenTofu 1.7. Terraform leaves it to the backend |

An **ephemeral resource** is fetched or made anew in each run, and forgotten afterwards. The value may only go to places that don't write it down: a provider, a write-only argument, another ephemeral value.

A **write-only argument** is sent to the provider and not remembered. So OpenTofu can't see that it has changed, and each has a number beside it (`…_wo_version`). Raise the number, and the value is sent again.

### A place for secrets

[OpenBao](https://openbao.org/) (open) and HashiCorp Vault are safes with an API. Three gains: one place to look, a log of who read what, and **dynamic secrets**: a database user made for you, that disappears after an hour. The provider `hashicorp/vault` works with both. How to run one is [the Vault course](../vault/README.md).

### Where the pipeline's own key comes from

The best secret is one that doesn't exist. With **OIDC** the pipeline shows a proof signed by GitHub, GitLab or HCP Terraform, saying "I am repository X, branch main". The cloud checks it, and gives a key that lasts minutes. Tie it to the branch, or anybody with a pull request can use it. One role for `plan` that may only read, and another for `apply`.

### Rotation

Change a secret without anybody noticing: make the new one, let both work, move the users over, take the old one away. With dynamic secrets you never do it by hand.

## Exercises

Work in `~/opentofu/06-secrets`. Start a safe for practice. It keeps everything in memory, and the token is not a secret here:

```bash
docker run -d --name bao -p 127.0.0.1:8200:8200 openbao/openbao:2.7.4 server -dev -dev-root-token-id=lab
export VAULT_ADDR=http://127.0.0.1:8200 VAULT_TOKEN=lab
```

1. **Write without a trace.** Make a password with an *ephemeral* `random_password`, and put it in `secret/app/db` with a write-only argument. Find the password in OpenBao. Then look for it in the state.
2. **Read, the old way and the new.** Read the same secret with a *data source*, and with an *ephemeral* block. Which one leaves it in the state?
3. **Rotate.** Change the password without changing anything else. How many versions does OpenBao have afterwards?
4. **Not allowed.** Try to put an ephemeral value in an ordinary `output`, and in `local_file`. What does it say?
5. **A sensitive one.** Give an output a `sensitive` variable without saying so. Then: `tofu output -json`. Is it hidden?
6. **Choose.** What do you use for: (a) the password of a database that OpenTofu makes; (b) the key the pipeline uses towards AWS; (c) an API key a program reads when it starts; (d) an old module that only takes the password in an ordinary argument?

Afterwards: `docker rm -f bao`.

## How to solve

1. `solutions/06-secrets/writer/main.tf`. To look: `docker exec -e BAO_ADDR=http://127.0.0.1:8200 -e BAO_TOKEN=lab bao bao kv get -mount=secret app/db`. In the state, `jq '.resources[].instances[].attributes.data_json_wo' terraform.tfstate` says `null`.
2. `solutions/06-secrets/reader/main.tf`. With `-var old_way=true` the password is there: `grep -c '"password"' terraform.tfstate`. Without it, after a new `apply`, it is gone from `terraform.tfstate`, but still in `terraform.tfstate.backup`. That is worth knowing.
3. `tofu apply -var password_version=2`. The plan shows only that `data_json_wo_version` goes from 1 to 2. `bao kv metadata get` shows two versions, so the old one can be fetched back.
4. `Output does not allow ephemeral value`, and `Ephemeral value used in non-ephemeral context`. In a *child* module an output may be ephemeral, with `ephemeral = true`; in the root it may not.
5. First it stops: `Output refers to sensitive values`. With `sensitive = true` on the output, the screen says `(sensitive value)`, but `tofu output -json` and `-raw` show all of it. In a pipeline, that lands in the log.
6. (a) A write-only argument, from an ephemeral value, with a copy in the safe. Many databases can keep their own in the cloud's safe instead. (b) None: OIDC. (c) OpenTofu gives the program the *right* to read it, and the program fetches it itself. (d) It ends up in the state. Encrypt the state, limit who may read it, and change the password when somebody leaves.
