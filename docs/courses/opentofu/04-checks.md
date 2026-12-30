# 4. Checks before anything happens

> **Estimate:** Read: ~10 min | Exercises: ~1.5 h | Total: ~1.5 h

## What this means

The good thing about infrastructure as text is that it can be tested without making it. From the cheapest to the dearest:

| Check | Finds | Needs a login |
|---|---|---|
| `tofu fmt -check` | untidy layout | no |
| `tofu validate` | wrong names and types | no |
| [`tflint`](https://github.com/terraform-linters/tflint) | what is valid, but won't work or isn't used: a machine type that doesn't exist, a variable nobody reads | no |
| [`trivy config`](https://trivy.dev/docs/latest/guide/scanner/misconfiguration/) | what works but is unsafe: SSH open to the world, disks without encryption | no |
| [`tofu test`](https://opentofu.org/docs/cli/commands/test/) | that *your* rules hold; with `mock_provider` it needs no cloud | no, with mocks |
| `tofu plan` | what would really happen | yes, reading is enough |
| `tofu test` with `command = apply` | that it works: makes it, looks, deletes it | yes, and costs |

### In a pipeline

- **On a pull request:** the four first, then `tofu plan -out=plan.tfplan`, with the plan shown in the pull request. The person who approves reads the *plan*, not only the text.
- **After merging:** `tofu apply plan.tfplan`, exactly the plan that was approved.
- **No key in the pipeline.** GitHub and GitLab can log in to all three clouds with OIDC: a proof that lasts minutes, tied to this repository and this branch.
- **Every night:** `tofu plan -detailed-exitcode`. Exit code 2 means that somebody has changed something by hand.

A plan file holds secrets, like the state. Encrypt it (module 2), and don't keep it as an open artifact.

### When to ignore a finding

A scanner that gives forty warnings is one nobody reads. Fix it, or write down why not, on the line it is about: `#trivy:ignore:AWS-0107 public web server`. Then let the pipeline fail on *new* ones.

## Exercises

`~/opentofu/04-checks/main.tf` has six faults. Don't read it first. Let the tools find them.

1. **Layout and sense.** `tofu fmt -diff`, then `tofu init` and `tofu validate`. What is wrong, and is it said well?
2. **tflint.** `tflint --init` and `tflint`. Two more.
3. **Security.** `trivy config .`. Which findings do you fix, and which do you let be in a lab?
4. **Your own rules.** Write `tests/main.tftest.hcl`: dev gets a `t3.micro`, prod a `t3.small`, and SSH from `0.0.0.0/0` is refused. No login: use a mock.
5. **Break it.** Change the code so that a test fails. Is the message good enough for somebody who didn't write it?
6. **A hook.** Make `git commit` refuse files that don't pass `fmt` and `validate`.

## How to solve

1. `fmt` puts the indentation right by itself. `validate`: `Reference to undeclared input variable … Did you mean`, since the variable is spelled `enviroment`. Correct it first: tflint stops at the same error.
2. `"t3.mikro" is an invalid value as instance_type` (from the AWS rules, which have the list), and `variable "unused" is declared but not used`. It also misses `required_version`.
3. Eleven findings. *Fix:* SSH from everywhere (`AWS-0107`), the disk that isn't encrypted (`AWS-0131`), and the metadata service without a token (`AWS-0028`, `http_tokens = "required"`), which has been the way in for real break-ins. Four are about the bucket's *public access block*: AWS has switched that on for new buckets since 2023, but Trivy reads only your text. Write it out (`aws_s3_bucket_public_access_block`) if the bucket matters. *Let be in a lab:* access logging, versions, and a key of your own on the bucket. The solution leaves those eight.
4. `solutions/04-checks/`. `mock_provider "aws" {}` answers instead of AWS, and `expect_failures` says that the test passes when the variable refuses. `tofu init && tofu test` says `3 passed, 0 failed`.
5. A good message says what was expected and what to do: "prod should be a t3.small", not "assertion failed".
6. `.git/hooks/pre-commit`, made executable. It is a help for you, not a fence: `--no-verify` goes around it, so the pipeline must check the same.

   ```bash
   #!/bin/sh
   tofu fmt -check -recursive && tofu validate
   ```
