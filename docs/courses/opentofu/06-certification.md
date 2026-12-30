# 6. The certification

> **Estimate:** Read: ~5 min | Exercises: ~1 h, and then the exam

Checked on 2026-12-30 at the vendor's own page. The price is the US list price.

## What this means

There is no certification for OpenTofu. HashiCorp's **Terraform Associate** is the nearest. It asks about version 1.12 of *Terraform*, and about HCP Terraform, which you must read about.

| Exam | Form | Price | Lasts |
|---|---|---|---|
| **[Terraform Associate](https://developer.hashicorp.com/certifications/terraform-associate)** (004) | 1 hour | $70.50 | 2 years |

| Areas | Here |
|---|---|
| IaC, providers, the workflow | module 1 |
| state | module 2 |
| configuration, modules | module 3 |
| HCP Terraform | *missing*: read [HashiCorp's own pages](https://developer.hashicorp.com/terraform/cloud-docs) |

Estimate by Claude, 2026-12-30: this course covers about **80%** of it, give or take ten points. It isn't the chance of passing.

### Where OpenTofu and Terraform differ

The exam expects Terraform's answers. *Encrypted state*, module 2, is only in OpenTofu, so don't answer with it. The command is `terraform`, not `tofu`, and the registry is `registry.terraform.io`.

The clouds' own exams are in [the cloud course](../cloud/09-certifications.md).

## Exercises

1. **Say it in Terraform.** Write the six commands of the rhythm in module 1 from memory, with what each does, as for `terraform`.
2. **Try before you learn.** Take HashiCorp's sample questions now, and write down which *areas* you failed.
3. **HCP Terraform.** Read about workspaces, remote runs, variable sets and policies. What does it do that a bucket and a pipeline don't?
4. **Book it.** `course exam opentofu DATE` counts down.

## How to solve

1. `init`, `fmt`, `validate`, `plan`, `apply`, `destroy`. The explanations are in module 1; only the first word is another.
2. They are among [HashiCorp's tutorials for the exam](https://developer.hashicorp.com/terraform/tutorials/certification-004).
3. State, locking and history come ready made, runs happen on their machines, and policies can stop a plan. You pay with money, and by depending on one vendor.
4. A date is worth more than a plan.
