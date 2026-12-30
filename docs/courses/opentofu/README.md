# OpenTofu: a practical course

**Infrastructure as text:** write what you want, read the plan, and let [OpenTofu](https://opentofu.org/) do it. It is the open continuation of Terraform, and nearly everything here works in both. Where they differ, both are described, so the course also prepares for [HashiCorp's three Terraform exams](10-certifications.md). The exercises use Docker, so you need **no cloud account**.

You need to know your way around a Linux command line, and what a container is. Each module has a short explanation, exercises, and solutions. What was run and what wasn't is said in [Tested](#tested).

**Easier to read as a web site:** the same text with a menu and search is at <https://huleboer.github.io/lab/courses/opentofu/>.

## Modules

| # | Module | You can afterwards | Read | Exercises | Total |
|---|---|---|---|---|---|
| 1 | [First steps](01-first-steps.md) | write, plan and apply, without a cloud | 15 min | 1½ h | 2 h |
| 2 | [State](02-state.md) | encrypt it, share it, import and move | 15 min | 1½ h | 2 h |
| 3 | [Variables, loops and modules](03-modules.md) | make something others can use again | 15 min | 2 h | 2½ h |
| 4 | [Checks before anything happens](04-checks.md) | tflint, Trivy, tests with mocks, a pipeline | 10 min | 1½ h | 1½ h |
| 5 | [The language in depth](05-language.md) | read others' code, and say what comes out | 25 min | 2½ h | 3 h |
| 6 | [Secrets that don't stay behind](06-secrets.md) | keep passwords out of the state; OpenBao and Vault | 15 min | 2 h | 2½ h |
| 7 | [In operation: drift, repairs and upgrades](07-operations.md) | take over, divide, repair, upgrade | 20 min | 3 h | 3½ h |
| 8 | [Terraform and HCP Terraform](08-terraform.md) | know the differences; policy as code | 30 min | 3 h | 3½ h |
| 9 | [All of it, once](09-capstone.md) | have a repository to show | 5 min | 5 h | 5 h |
| 10 | [The three Terraform certifications](10-certifications.md) | choose, and know what is missing | 15 min | 1 h | 1½ h |
| 11 | [Trial exams](11-trial-exams.md) | 26 questions, and four tasks by the clock | 5 min | 4 h | 4 h |
| | **Total, 11 modules** | | **~3 h** | **~27 h** | **~30 h** |

**In a hurry:** 1 and 2. **For Terraform Associate:** 1 to 8, 10, and the questions in 11. **Next:** [the cloud course](../cloud/README.md) uses this on AWS, Azure, Google Cloud and CloudStack.

## The lab

One Ubuntu VM, `cloud`, the same as in the cloud course ([docs/labs.md](../../labs.md)). Modules 1 to 4 also work on your own machine, with OpenTofu, Docker, tflint and Trivy; only the shared state in module 2 needs the lab's emulator of S3. From module 5 on you need the lab: the AWS emulator, `terraform` and `conftest`.

```
mklab up cloud               # about a quarter of an hour the first time
mklab ssh cloud cloud1       # here you work, in ~/opentofu
mklab ssh cloud cloud1 'bash -s' < docs/courses/opentofu/verify.sh
```

`course next opentofu` shows the next exercise, and `course anki opentofu` makes cards: [Keeping track, and remembering](../../progress.md).

## Tested

On 2026-12-30, in the `cloud` lab (Ubuntu 26.04), with OpenTofu 1.13.14:

- **Modules 1 to 4:** the solutions of 1, 2 and 3 were applied, and a new `tofu plan` said *No changes*. So were the lock on a shared state, the encrypted state, `import`, `moved` and `removed`. Module 4: `tofu test`, tflint and Trivy, on the broken files and the repaired ones.
- **Modules 5 to 8:** the solutions were applied: the language, the secrets (with OpenBao 2.7.4 in a container, and the password looked for in the state), taking over, dividing and repairing, and the policy with conftest 0.71.1. `terraform` 1.17.3 read the files of
  module 3, and 1.6 in a container refused a `removed` block.
- **Module 11:** `check.sh` said 14 FAIL before, and 14 PASS with the solutions, done with OpenTofu on the emulator.
- **Not tested:** the capstone (module 9), which has no finished solution, the pipelines in module 4, and everything in HCP Terraform (module 8, exercises 5 and 6): it needs an account, and was only read about.
- **The certifications:** nobody has taken them for this course. Prices and objectives are from HashiCorp's pages, on the date given.
