# OpenTofu: a practical course

**Infrastructure as text:** write what you want, read the plan, and let [OpenTofu](https://opentofu.org/) do it. It is the open continuation of Terraform, and nearly everything here works in both. The exercises use Docker, so you need **no cloud account**.

You need to know your way around a Linux command line, and what a container is. Each module has a short explanation, exercises, and solutions. What was run and what wasn't is said in [Tested](#tested).

**Easier to read as a web site:** the same text with a menu and search is at <https://huleboer.github.io/lab/courses/opentofu/>.

## Modules

| # | Module | You can afterwards | Time |
|---|---|---|---|
| 1 | [First steps](01-first-steps.md) | write, plan and apply, without a cloud | 2 h |
| 2 | [State](02-state.md) | encrypt it, share it, import and move | 2 h |
| 3 | [Variables, loops and modules](03-modules.md) | make something others can use again | 2½ h |
| 4 | [Checks before anything happens](04-checks.md) | tflint, Trivy, tests with mocks, a pipeline | 2 h |
| 5 | [All of it, once](05-capstone.md) | have a repository to show | 4–6 h |
| 6 | [The certification](06-certification.md) | choose, and know what is missing | 1 h |

**In a hurry:** 1 and 2. **Next:** [the cloud course](../cloud/README.md) uses this on AWS, Azure, Google Cloud and CloudStack.

## The lab

One Ubuntu VM, `cloud`, the same as in the cloud course ([docs/labs.md](../../labs.md)). Modules 1 to 4 also work on your own machine, with OpenTofu, Docker, tflint and Trivy; only the shared state in module 2 needs the lab's emulator of S3.

```
mklab up cloud               # about a quarter of an hour the first time
mklab ssh cloud cloud1       # here you work, in ~/opentofu
mklab ssh cloud cloud1 'bash -s' < docs/courses/opentofu/verify.sh
```

`course next opentofu` shows the next exercise, and `course anki opentofu` makes cards: [Keeping track, and remembering](../../progress.md).

## Tested

On 2026-12-30, in the `cloud` lab (Ubuntu 26.04), with OpenTofu 1.13.14:

- **Modules 1 to 4:** the solutions of 1, 2 and 3 were applied, and a new `tofu plan` said *No changes*. So were the lock on a shared state, the encrypted state, `import`, `moved` and `removed`. Module 4: `tofu test`, tflint and Trivy, on the broken files and the repaired ones.
- **Not tested:** the capstone (module 5), which has no finished solution, and the pipelines in module 4.
- **The certification:** nobody has taken it for this course. The price is from HashiCorp's page, on the date given.
