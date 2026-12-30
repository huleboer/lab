# 10. The three Terraform certifications

> **Estimate:** Read: ~15 min | Exercises: ~1 h, and then the exams

Checked on 2026-12-30 at [HashiCorp's own pages](https://developer.hashicorp.com/certifications). The prices are the US list prices, without tax.

## What this means

**There is no certification for OpenTofu.** What you learn here is OpenTofu first, but HashiCorp's exams are the way to show it on paper. They have three levels:

| | [Associate](https://developer.hashicorp.com/certifications/terraform-associate) (004) | [Infrastructure Engineer Professional](https://developer.hashicorp.com/certifications/terraform-infrastructure-engineer-professional) | [Authoring & Operations Advanced](https://developer.hashicorp.com/certifications/terraform-advanced) |
|---|---|---|---|
| Form | multiple choice | multiple choice | **tasks in a real cloud**, and some multiple choice |
| Time | 1 hour | 90 minutes | 4 hours, with a break of 15 min |
| Price | $70.50 | $200 | $295, one more try included |
| Asks about | Terraform 1.12 | Terraform 1.15 | Terraform 1.6 |
| Lasts | 2 years | 2 years | 2 years |
| They say | basic knowledge | experience from production is needed | experience from production is needed |
| Open book | no | no | Terraform's and the provider's own documentation |

You take them at home, with somebody watching through the camera, in English. The order isn't compulsory, but passing a higher one also *renews* the lower ones. For Advanced you choose **AWS or Azure**; the certificate is the same. It was called *Professional* until the autumn of 2026, so older texts about "Terraform Professional" mean this one.

### Associate, objective by objective

| Objective | Module |
|---|---|
| 1 what infrastructure as code is, and why | 1 |
| 2 providers, versions, several of them, state | 1, 2, 5 |
| 3 the workflow: `init`, `validate`, `plan`, `apply`, `destroy`, `fmt` | 1 |
| 4 resources, data, variables, types, functions, dependencies, conditions, secrets with Vault | 1, 3, 5, 6 |
| 5 modules: sources, scope, versions | 3, 7 |
| 6 local and remote backend, locks, drift | 2, 7 |
| 7 import, looking in the state, logs | 2, 7 |
| 8 HCP Terraform | 8 |

### Professional, objective by objective

| Objective | Module |
|---|---|
| 1 configuration that lasts: `for_each`, functions, conditions, providers, the MCP server | 3, 5, 8 |
| 2 state and backends, drift, dependencies, upgrades | 2, 7 |
| 3 the life of infrastructure: import, several environments, troubleshooting, versions | 3, 7 |
| 4 pipelines, OIDC for several teams, `auto.tfvars` | 4, 6, 7, 8 |
| 5 secrets, rotation, policies, risky changes | 4, 6, 8 |
| 6 modules: the contract, the registry, unit tests | 3, 4, 5 |
| 7 HCP Terraform: runs, cost, several environments, upgrades, policy as code | 8 |

### Advanced, objective by objective

| Objective | Module |
|---|---|
| 1 the commands and their switches, import, drift | 1, 2, 7 |
| 2 conditions, data sources, functions, meta-arguments, complex types, secrets | 3, 5, 6 |
| 3 version rules, remote state, automation, sharing data between states | 7 |
| 4 make, use, version and refactor modules | 3, 7 |
| 5 providers: alias, login, faults | 5, 7 |
| 6 HCP Terraform (multiple choice only) | 8 |
| the provider itself, AWS or Azure | [the cloud course](../cloud/README.md), modules 2 and 3 |

HashiCorp lists [which AWS and Azure resources](https://developer.hashicorp.com/terraform/tutorials/pro-cert/adv-review) come up. For AWS that is also launch templates, autoscaling groups, IAM policy documents and instance profiles, which our cloud course touches only a little.

### Is it enough?

Estimate by Claude, 2026-12-30, of how much of the objectives you have *read about and tried* after modules 1 to 9, give or take ten points:

| Exam | Covered | What is missing |
|---|---|---|
| Associate | **95%** | many questions, for the wording |
| Professional | **85%** | HCP Terraform with a team, over time. Do module 8's exercises 5 and 6 |
| Advanced | **75%** | speed, a real AWS or Azure account, and practice. HashiCorp says itself that study without experience isn't enough |

It isn't the chance of passing, and nobody has taken the exams for this course. No course can promise it. Associate can be taken straight after this one. For the two others, use it at work or at home for some months first.

### The order I would take

1. Modules 1–8, then **Associate**.
2. The capstone ([module 9](09-capstone.md)), and the cloud course's AWS or Azure module, for real.
3. **Advanced**, if you want to show that you can *do* it, or **Professional**, if you want to show that you can *plan and run* it. You don't need both: each renews Associate.

The clouds' own exams are in [the cloud course](../cloud/09-certifications.md), and HashiCorp's Vault exams in [the Vault course](../vault/README.md).

## Exercises

1. **Say it in Terraform.** Write the six commands of the rhythm in module 1 from memory, with what each does, as for `terraform`.
2. **Try before you learn.** Take HashiCorp's sample questions for Associate and Professional, and write down which *areas* you failed.
3. **See the room.** Watch the orientation video for Advanced. What can you open during the exam, and what about the keyboard?
4. **Book it.** `course exam opentofu DATE` counts down.

## How to solve

1. `init`, `fmt`, `validate`, `plan`, `apply`, `destroy`. The explanations are in module 1; only the first word is another.
2. [Associate](https://developer.hashicorp.com/terraform/tutorials/certification-004/associate-questions-004), [Professional](https://developer.hashicorp.com/terraform/tutorials/certification-infra-professional/cert-pro-questions). More questions are in [module 11](11-trial-exams.md).
3. [The video](https://developer.hashicorp.com/terraform/tutorials/pro-cert/adv-orientation). Terraform's documentation, parts of the registry and of the cloud's documentation, and the cloud's console. No search engine. One page says that only an American keyboard works, and another that other common layouts can be had by asking: write to `certifications@hashicorp.com` in good time if you want the Norwegian one.
4. A date is worth more than a plan.
