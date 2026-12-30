# 2. State: what OpenTofu remembers

> **Estimate:** Read: ~15 min | Exercises: ~1.5 h | Total: ~2 h

## What this means

`terraform.tfstate` is a JSON file that ties `docker_container.web` in your text to container `3f2a…` in the world. Without it OpenTofu would make everything again. Three facts:

1. **It holds secrets in clear text**, passwords too, also when the variable is `sensitive`. That word only hides them on the screen.
2. **There must be one**, not one on each laptop. Two people with a copy each will undo each other's work.
3. **Never edit it by hand**, and never put it in git.

### Where it lives

A **backend** is where the state is kept. On your own: a file is fine. For a team: something with *locking*, so that only one at a time can apply, and with *versions*, so that you can go back.

```hcl
terraform {
  backend "s3" {
    bucket       = "my-state"
    key          = "prod/network.tfstate"
    region       = "eu-north-1"
    use_lockfile = true        # the lock is a file beside it; no DynamoDB table needed any more
  }
}
```

Azure has `azurerm` (a blob, with its own lock) and Google `gcs`. GitLab offers one for each project over `http`, and PostgreSQL works too (`pg`).

### Encrypt it

OpenTofu can [encrypt state and plan](https://opentofu.org/docs/language/state/encryption/) before they leave the machine. Terraform can't. Key from a passphrase (`pbkdf2`), or from the cloud's key service (`aws_kms`, `gcp_kms`, `azure_vault`) or OpenBao.
**Lose the key, and the state is lost.** Put it in your password manager before the first `apply`.

### When the world and the state disagree

| It has happened | Do |
|---|---|
| somebody made it by hand, and you want to own it | an `import` block, then `tofu plan` |
| you renamed it in the text | a `moved` block, or it is deleted and made again |
| you want OpenTofu to forget it, but let it live | a `removed` block with `lifecycle { destroy = false }` |
| somebody changed it by hand | `tofu plan` shows it. Change it back with `apply`, or change the text |
| the lock hangs after a crash | find out that nobody is running, then `tofu force-unlock ID` |

Blocks are better than `tofu state mv` and `tofu import`, since they can be reviewed in a pull request and work for everybody.

**Protect what mustn't disappear:** `lifecycle { prevent_destroy = true }` on databases and state buckets. A plan that would delete it then stops with an error.

## Exercises

Work in `~/opentofu/02-state`.

1. **See the secret.** Make a `random_password` with an output that is `sensitive`. Apply, and find the password in the state file with `jq`.
2. **Encrypt.** Add an `encryption` block with `pbkdf2` and `aes_gcm`, and a passphrase from a variable. Look at the file again. What do you have to do to go from the plain file to the encrypted one?
3. **Import.** `docker volume create old-data`. Bring it under OpenTofu without making it again.
4. **Rename** `docker_network.app` to `docker_network.main` in the text, and plan. Then do it properly.
5. **A shared state.** Make a bucket in the AWS emulator, and move the state of module 1 there with `tofu init -migrate-state`. Start two `tofu apply` at the same time.
6. **Forget, but don't delete.** Take the volume out of OpenTofu and let it live.

## How to solve

1. `jq -r '.resources[] | select(.type=="random_password") | .instances[].attributes.result' terraform.tfstate`. There it is.
2. See `solutions/02-state/main.tf`. Give the passphrase as `TF_VAR_passphrase` (at least 16 characters): `read -rs TF_VAR_passphrase; export TF_VAR_passphrase`. With an existing plain state, OpenTofu refuses to read it once encryption is on. Say that the old form is allowed for a while:

   ```hcl
   method "unencrypted" "old" {}
   state {
     method = method.aes_gcm.mine
     fallback {
       method = method.unencrypted.old
     }
   }
   ```

   `tofu apply` once, then take the `fallback` and the `unencrypted` method out and put `enforced = true` in. Afterwards `jq keys terraform.tfstate` shows `encrypted_data` and `encryption_version` and not much else. (`terraform.tfstate.backup` may still be the plain one. Delete it.)
3. An `import` block with `to` and `id`, and the resource beside it, as in the solution. The plan says `1 to import, 0 to add`. If it says that it wants to *change* or *replace*, your text doesn't match what is there: change the text.
4. The plan wants to delete one network and make another. Add `moved { from = docker_network.app  to = docker_network.main }` (one per line), and the plan says `has moved to`, with 0 to add and 0 to destroy.
5. The emulator takes any key at all, but it must have one:

   ```bash
   export AWS_ENDPOINT_URL=http://localhost:4566 AWS_ACCESS_KEY_ID=test AWS_SECRET_ACCESS_KEY=test AWS_DEFAULT_REGION=eu-north-1
   aws s3 mb s3://tofu-state
   aws s3api put-bucket-versioning --bucket tofu-state --versioning-configuration Status=Enabled
   ```

   ```hcl
   backend "s3" {
     bucket                      = "tofu-state"
     key                         = "01-first.tfstate"
     region                      = "eu-north-1"
     use_lockfile                = true
     use_path_style              = true
     skip_credentials_validation = true
     skip_requesting_account_id  = true
     skip_metadata_api_check     = true
     endpoints                   = { s3 = "http://localhost:4566" }
   }
   ```

   The second `apply` says `Error acquiring the state lock`, with who has it and since when. In a pipeline, `-lock-timeout=5m` waits instead.
6. Take the resource and the import block out, and write:

   ```hcl
   removed {
     from = docker_volume.data
     lifecycle {
       destroy = false
     }
   }
   ```

   After `tofu apply`, `docker volume ls` still shows it, and `tofu state list` doesn't.
