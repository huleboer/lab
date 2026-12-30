# 8. Terraform and HCP Terraform, for the exams

> **Estimate:** Read: ~30 min | Exercises: ~3 h | Total: ~3.5 h

## What this means

Until 2023 they were one program. Nearly everything in this course is the same in both. This module has the rest: where they differ, and HashiCorp's own service, HCP Terraform, which all three exams ask about. The lab has `terraform` too, so you can try the same files with both.

### Where they differ

Checked in the release notes on 2026-12-30. The lab has OpenTofu 1.13 and Terraform 1.17.

| | OpenTofu | Terraform |
|---|---|---|
| Licence | MPL 2.0, open | BUSL: free to use, but not to build a competing service on |
| Registry | `registry.opentofu.org` | `registry.terraform.io` |
| Encrypted state and plan | built in, since 1.7 | no: the backend does it |
| `-exclude` | since 1.9 | no |
| `for_each` on a provider | since 1.9 | no; only in Stacks |
| `lifecycle { enabled = … }` | since 1.11 | no: `count = x ? 1 : 0` |
| Variables in a module's `source` | since 1.8 | since 1.15 |
| Ephemeral values and write-only arguments | since 1.11 | since 1.10 and 1.11 |
| `removed` blocks, `mock_provider` | since 1.7 | since 1.7 |
| Lock for S3 without DynamoDB | since 1.10 | since 1.10 |
| `terraform query` (finds what exists, `*.tfquery.hcl`) and `action` blocks | no | since 1.14 |
| Stacks (many deployments of the same) | no | in HCP Terraform |
| Files only this program reads | `*.tofu` | |

**For the exams:** answer as Terraform does. Each asks about its own version: Associate 1.12, Professional 1.15, and *Advanced 1.6*. In 1.6 there are no `removed` blocks, no `for_each` in `import`, no ephemeral values, and the lock for S3 is a table in DynamoDB.

### HCP Terraform

A service that keeps the state and does the runs. *Terraform Enterprise* is the same on your own machines. An **organization** has **projects**, and a project has **workspaces**.

A **workspace** here is one state, *with* its own variables, rights, history and Terraform version. In the program, a workspace is only one more state from the same folder. That difference is asked about.

| Word | Means |
|---|---|
| **CLI-, VCS- or API-driven** | who starts a run: you, a push to git, or a program |
| **speculative plan** | a plan that can never be applied, as on a pull request |
| **execution mode** | *remote* on their machines, *local* on yours (only the state there), *agent* on a machine inside your network |
| **run stages** | pending → plan → cost estimate → policy → apply. *Run tasks* let other services say yes or no between them |
| **variable set** | the same variables for many workspaces, or a whole project |
| **run trigger** | when `network` has been applied, start a run in `app` |
| **dynamic provider credentials** | OIDC: a key for each run. No keys stored |
| **private registry** | your own modules and providers, with versions |
| **teams** | rights on the organization, the project or the workspace: read, plan, write, admin |
| **health** | looks for drift, and runs your `check` blocks, on a schedule |
| **policy set** | rules in Sentinel or OPA, for chosen workspaces or projects |
| **`tfe_outputs`** | reads another workspace's outputs, without access to its whole state |

**Enforcement levels in Sentinel:** *advisory* only tells, *soft-mandatory* can be overridden by somebody with the right to, *hard-mandatory* can't. OPA has *advisory* and *mandatory*.

**Price:** the free edition takes up to 500 resources, and has one policy set of up to five policies. Drift detection and cost estimates are in the paid ones ([the plans](https://developer.hashicorp.com/terraform/cloud-docs/overview), read 2026-12-30).

### The same, open

| HCP Terraform | With OpenTofu |
|---|---|
| state with a lock and history | a bucket with versions, or GitLab |
| runs on a pull request | GitHub Actions, GitLab CI, [Atlantis](https://www.runatlantis.io/) |
| policies | [conftest](https://www.conftest.dev/) with OPA, before `apply` |
| private registry | git with tags, or an OCI registry |
| drift detection | `plan -detailed-exitcode` every night |

### Policy as code

A test (module 4) asks whether *your module* does what you meant. A policy asks whether *anybody's plan* breaks the company's rules. It reads the plan as JSON: `resource_changes[]`, each with `address`, `type`, and `change.actions` and `change.after`.

### The MCP server

[Terraform's MCP server](https://developer.hashicorp.com/terraform/mcp-server) lets an AI look things up in the registry, so that it writes for today's provider and not the one it remembers. The Professional exam asks about it. It can also run things in HCP Terraform: give it only a token that can read.

## Exercises

1. **The same files, another program.** Copy `solutions/03-modules` to `~/opentofu/08-terraform`, and run `terraform init` and `terraform plan` there. What is different in `.terraform.lock.hcl`?
2. **What it can't read.** Do the same with `solutions/02-state`. What does Terraform say about the `encryption` block?
3. **The exam's own version.** Run Terraform 1.6 in a container, and look for what isn't there:

   ```bash
   docker run --rm -v "$PWD:/w" -w /w hashicorp/terraform:1.6 validate
   ```

   Use it on a folder with a `removed` block.
4. **A policy.** `08-policy` has a plan that breaks three rules, and one of them is written. Write the other two in Rego: only `t3.micro` and `t3.small`, and no SSH from everywhere.
5. **HCP Terraform.** Sign up for the [free edition](https://app.terraform.io/public/signup/account). `terraform login`, a `cloud` block, and move the state from exercise 1 there. (Docker is on your machine, not on theirs: which execution mode do you need?)
6. **Look around in it.** Make a project, a variable set for the project, and a run trigger between two workspaces. Find where the Terraform version of a workspace is set.
7. **Which kind of run?** (a) Everybody who opens a pull request must see the plan. (b) The network can only be reached from the inside. (c) A portal of your own orders machines. (d) You want only the state there, as before.
8. **Upgrade without fear.** You have 40 workspaces on 1.12, and are going to 1.15. In which order?

## How to solve

1. The plans are alike. In the lock file the addresses are `registry.terraform.io/…`, not `registry.opentofu.org/…`. Therefore: don't let some use one program and some the other in the same folder.
2. `Unsupported block type: Blocks of type "encryption" are not expected here`. To go from OpenTofu to Terraform you must first take the encryption off. Put what only OpenTofu understands in a file that ends in `.tofu`, and Terraform won't see it.
3. `Blocks of type "removed" are not expected here`. In 1.6 you use `terraform state rm`.
4. `solutions/08-policy/policy/main.rego`. How to run it:

   ```bash
   . ~/opentofu/11-trial/env.sh
   tofu init && tofu plan -out=p.tfplan && tofu show -json p.tfplan > plan.json
   conftest test plan.json
   ```

   The finished one says `3 failures`: a bucket without an owner, too large a machine, and SSH. In a pipeline this stands between `plan` and `apply`, and its exit code stops it. In HCP Terraform, the same thing is a policy set.
5. *Local*: the run must reach your Docker. (Set it in the workspace: Settings → General.) Then:

   ```hcl
   terraform {
     cloud {
       organization = "your-organization"
       workspaces { name = "course" }
     }
   }
   ```

   `terraform init` asks whether to move the state. The Terraform of the lab is used, but the state and the lock are there.
6. Projects → New; Settings → Variable sets; the workspace's Settings → Run Triggers, set on the one that is to be *started*. The version is under Settings → General.
7. (a) VCS-driven, with speculative plans. (b) Agent. (c) API-driven. (d) Execution mode *local*.
8. A copy of the state first. One unimportant workspace, where the plan should say no changes. Then test, then prod, one project at a time. Put `required_version` in the text, so that nobody goes back. A state written by a newer version can't always be read by an older one.
