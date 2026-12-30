# 7. In operation: drift, repairs and upgrades

> **Estimate:** Read: ~20 min | Exercises: ~3 h | Total: ~3.5 h

## What this means

Making something new is the easy part. This is the rest: taking over what exists, finding out what has changed, dividing what has grown too large, and upgrading.

### The switches

| Command | For |
|---|---|
| `plan -out=p.tfplan`, `apply p.tfplan` | does exactly what was approved |
| `plan -refresh-only`, `apply -refresh-only` | accept that the world has changed: only the state is updated, nothing else |
| `apply -replace='docker_container.web'` | make this one again (it was called `taint` before) |
| `plan -target=module.net` | only this and what it depends on. For emergencies: the rest is not checked |
| `plan -exclude=module.db` | everything but this. OpenTofu only |
| `plan -destroy` | what would `destroy` take? |
| `plan -detailed-exitcode` | 0 nothing to do, 1 error, 2 something to do |
| `apply -parallelism=2` | ten things at a time is the default. Fewer when the API complains |
| `init -upgrade` | the newest providers and modules that the version rules allow |
| `init -reconfigure`, `init -migrate-state` | the backend has changed: forget the old one, or take the state with you |
| `init -backend-config=prod.hcl` | the rest of the backend block from a file, one for each environment |

### Looking in the state, and repairing it

`state list` → `state show ADDRESS` → `show -json` for scripts. `state mv` and `state rm` do in the state what `moved` and `removed` blocks do in the text. `state pull > copy.json` before you do anything risky. `state push` puts one back, and refuses if the serial number is older. **`force-unlock ID` only when you know that nobody is running.**

### Several states

Divide by *how often it changes* and *how bad it is when it goes wrong*: the network, the database and the app each have their own. They can find each other in three ways:

| | |
|---|---|
| `terraform_remote_state` | reads the other's outputs. Simple, but whoever reads gets access to the *whole* state |
| a data source | asks the cloud: "the network with the tag `name = prod`". No ties between the states |
| a place in between | a parameter store, or OpenBao |

**Workspaces** are several states from the same text: `tofu workspace new test`, and `terraform.workspace` holds the name. In HCP Terraform the same word means something else and more ([module 8](08-terraform.md)).

### Versions

`= 1.2.3` exactly · `>= 1.2` at least · `~> 1.2` means 1.x from 1.2 · `~> 1.2.0` means 1.2.x · `!= 1.2.5` not that one.
In a **root** folder: tight, with a lock file in git. In a **module** others use: open (`>= 6.0`), or two modules can't be used together.
`tofu providers` shows who asks for what. `providers lock -platform=linux_amd64 -platform=darwin_arm64` puts in checksums for the others' machines.

To upgrade OpenTofu itself: read the release notes, `state pull` a copy, try in test, `plan` should say *no changes*, then prod. The state can't always be read by the older version afterwards.

### When something is wrong

1. Which of the four? *Language* (`validate`), *state* (locked, out of step), *OpenTofu itself*, or *the provider* (says no: rights, quotas, names).
2. `TF_LOG=DEBUG TF_LOG_PATH=tofu.log tofu plan`. Levels: `TRACE`, `DEBUG`, `INFO`, `WARN`, `ERROR`. `TF_LOG_CORE` and `TF_LOG_PROVIDER` divide them. **The log may hold secrets.**
3. Halve it: `-target` one thing, or `console` for one expression.

### In a pipeline

`TF_IN_AUTOMATION=1`, `TF_INPUT=0`, `TF_CLI_ARGS_plan="-lock-timeout=5m"`, `TF_VAR_name`. `TF_PLUGIN_CACHE_DIR` saves downloads. `~/.tofurc` (`~/.terraformrc`) says where providers come from: a *mirror* where there is no Internet.

## Exercises

Work in `~/opentofu/07-operations`. For the ones with AWS: `. ~/opentofu/11-trial/env.sh`.

1. **Take over, with the text for free.** Make a bucket by hand: `aws s3 mb s3://old-bucket`. Write only an `import` block and the provider, and let `tofu plan -generate-config-out=made.tf` write the rest. What has to be tidied?
2. **Drift.** Give the bucket a tag by hand (`aws s3api put-bucket-tagging`). Use `plan`, and `plan -refresh-only`. What is the difference? What do you do if the change was right?
3. **Divide.** `monolith/` has the same thing three times. Run `apply`, and make it a module with `for_each`, without anything being made again.
4. **Two states.** Make `network` (a Docker network) and `app` (a container on it), with the state in the bucket `tofu-state` and the common part of the backend in one file, `backend.hcl`.
5. **Workspaces.** Make a workspace `test` in `network`. What is the network called now? Where is the state?
6. **Upgrade.** In `monolith/`, `random` is held at 3.6. Let it move to the newest 3.x. Which file shows what happened?
7. **Repairs.** Take a copy of the state, `state rm` one resource, and run `plan`. Then put it right without making anything new.
8. **Follow the noise.** Run a plan with `TF_LOG=TRACE` to a file. Find the call to the AWS emulator that asks about the bucket.

## How to solve

1. ```hcl
   import {
     to = aws_s3_bucket.old
     id = "old-bucket"
   }
   ```

   The first plan stops: `"bucket": conflicts with bucket_prefix`. The file made has *every* argument, also the empty ones, and some rule each other out. That is normal. Take away `bucket_prefix`, `tags_all` and everything that is only
   the default, until `plan` says `1 to import, 0 to add, 0 to change, 0 to destroy`. Here `bucket` alone is enough.
2. `aws s3api put-bucket-tagging --bucket old-bucket --tagging 'TagSet=[{Key=owner,Value=ops}]'`. `plan` wants to take the tag *away*. `plan -refresh-only` tells you that it has come, and offers to remember it. If the change was right: write it in the text too. `apply -refresh-only` alone isn't enough: the next `plan` would still want to take it away.
3. `solutions/07-operations/monolith/`. One `moved` for each. The plan lists six `has moved to`, and `0 to add, 0 to change, 0 to destroy`. The `moved` blocks can be deleted when everybody who has a state has run it.
4. `solutions/07-operations/`. In each: `tofu init -backend-config=../backend.hcl -backend-config=key=network.tfstate` (and `app.tfstate`). An output must be *in the state* before the other can read it, so apply `network` first.
5. `tofu workspace new test && tofu apply`: `shared-test`. In S3 it is `env:/test/network.tfstate`. The folder is the same, so there is nothing in it that shows where you are standing: `tofu workspace show`.
6. `version = "~> 3.6"` in place of `~> 3.6.0`, and `tofu init -upgrade`. `git diff .terraform.lock.hcl` shows the new version with new checksums. Without `-upgrade`, `init` keeps the one in the lock file.
7. `tofu state pull > copy.json`, `tofu state rm 'module.service["job"].random_pet.this'`. The plan wants to make a new name, and the file with it. Usually you would use an `import` block now, but a `random_pet` can't be imported
   (`Resource Import Not Implemented`): it exists nowhere but in the state. So put the copy back: `tofu state push copy.json` refuses, since the copy is *older*, and `-force` overrules it. Then the plan says *No changes*. With `-force` you
   also throw away what others have done since the copy, so stop them first.
8. `TF_LOG=TRACE TF_LOG_PATH=t.log tofu plan`, and `grep -n 'old-bucket' t.log | head`. The provider's lines have `provider.terraform-provider-aws` in them, and the address with `HTTP Request Sent`.
