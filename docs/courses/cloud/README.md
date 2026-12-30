# Cloud and OpenTofu: a practical course

**AWS, Azure and Google Cloud side by side**, described in text with **[OpenTofu](https://opentofu.org/)**. Everything runs on your own machine first: the first modules need no cloud at all, and the three clouds are *emulated*. The same files work against the real ones when you want to, with a login and a limit on the bill.

You need to know your way around a Linux command line, and what an IP network is. Each module has a short explanation, exercises, and solutions. What was run and what wasn't is said in [Tested](#tested).

**Easier to read as a web site:** the same text with a menu and search is at <https://huleboer.github.io/lab/courses/cloud/>.

## Modules

| # | Module | You can afterwards | Time |
|---|---|---|---|
| 1 | [What the cloud is, three times](01-what-the-cloud-is.md) | translate between AWS, Azure and Google Cloud | 1 h |
| 2 | [OpenTofu: first steps](02-opentofu.md) | write, plan and apply, without a cloud | 2 h |
| 3 | [State](03-state.md) | encrypt it, share it, import and move | 2 h |
| 4 | [Variables, loops and modules](04-modules.md) | make something others can use again | 2½ h |
| 5 | [Checks before anything happens](05-checks.md) | tflint, Trivy, tests with mocks, a pipeline | 2 h |
| 6 | [AWS](06-aws.md) | a network, a bucket and a role | 3½ h |
| 7 | [Azure](07-azure.md) | resource groups, roles on a scope, identities | 3 h |
| 8 | [Google Cloud](08-google-cloud.md) | projects, a global network, service accounts | 3 h |
| 9 | [Your own cloud: CloudStack](09-cloudstack.md) | see the inside of a cloud, and run one | 4½ h |
| 10 | [The real cloud, without a surprise](10-real-cloud.md) | use it, stop it, and prove that it is gone | 2½ h |
| 11 | [Free tiers and training labs](11-free-and-training.md) | find free practice, and show what you can | 4 h |
| 12 | [Developer and partner programmes](12-programmes.md) | choose, with addresses and prices | 1 h |
| 13 | [Certifications](13-certifications.md) | choose, and know what is missing | 1 h |
| 14 | [All of it, once](14-capstone.md) | have a repository to show | 6–10 h |

**In a hurry:** 1–4, and the cloud you use at work. **Only the links and prices:** 11 and 12. **Terraform Associate:** 2–5, and then 13.

## The lab

One Ubuntu VM with the tools and the emulators ([docs/labs.md](../../labs.md)):

```
mklab up cloud               # about a quarter of an hour the first time
mklab ssh cloud cloud1       # here you work, in ~/cloud
mklab ssh cloud cloud1 'bash -s' < docs/courses/cloud/verify.sh
```

Module 9 uses another lab, `cloudstack`, which is larger. Take the first one down while you do it, if memory is short.

`course next cloud` shows the next exercise, and `course anki cloud` makes cards: [Keeping track, and remembering](../../progress.md).

## Tested

On 2026-12-30, in the labs of this repo, with OpenTofu 1.13.14:

- **The `cloud` lab** (Ubuntu 26.04; Floci 2.7.0 for AWS, 0.20.0 for Azure, 0.16.0 for Google Cloud): the solutions of modules 2, 3, 4, 6, 7 and 8 were applied, and a new `tofu plan` said *No changes* in 2, 4, 6, 7 and 8. So were
  the lock on a shared state, the encrypted state, `import`, `moved` and `removed`, and the old version fetched back from the bucket. Module 5: `tofu test`, tflint and Trivy, on the broken files and the repaired ones.
  `verify.sh` gave 26 of 30; the last four belong to the capstone (module 14), which has no finished solution.
- **The `cloudstack` lab** (CloudStack 4.23, one KVM host with 4 GB instead of two): the zone came up from an empty start without help, and the solution of module 9 was applied. The machine got its address, answered on SSH and showed its web page through the
  virtual router, and `tofu destroy` took it all away. Exercises 6 to 9 of module 9, and the clicking in the web console, were not done.
- **Not tested: anything against the real clouds.** `-var target=real` has only been through `tofu validate`. An emulator says yes to things the real one refuses: it doesn't check rights, quotas or most names.
  The commands in module 10 and the vendors' training sites were read about, not used, and the prices are from the pages linked, on the date given.
