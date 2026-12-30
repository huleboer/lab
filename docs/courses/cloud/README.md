# Cloud: a practical course

**AWS, Azure and Google Cloud side by side**, and a cloud of your own with CloudStack. The three big ones are *emulated* on your own machine first. The same files work against the real ones when you want to, with a login and a limit on the bill.

The exercises are written in [OpenTofu](https://opentofu.org/). New to it? Take modules 1 and 2 of [the OpenTofu course](../opentofu/README.md) first.

You need to know your way around a Linux command line, and what an IP network is. Each module has a short explanation, exercises, and solutions. What was run and what wasn't is said in [Tested](#tested).

**Easier to read as a web site:** the same text with a menu and search is at <https://huleboer.github.io/lab/courses/cloud/>.

## Modules

| # | Module | You can afterwards | Time |
|---|---|---|---|
| 1 | [What the cloud is, three times](01-what-the-cloud-is.md) | translate between AWS, Azure and Google Cloud | 1 h |
| 2 | [AWS](02-aws.md) | a network, a bucket and a role | 3½ h |
| 3 | [Azure](03-azure.md) | resource groups, roles on a scope, identities | 3 h |
| 4 | [Google Cloud](04-google-cloud.md) | projects, a global network, service accounts | 3 h |
| 5 | [Your own cloud: CloudStack](05-cloudstack.md) | see the inside of a cloud, and run one | 4½ h |
| 6 | [The real cloud, without a surprise](06-real-cloud.md) | use it, stop it, and prove that it is gone | 2½ h |
| 7 | [Free tiers and training labs](07-free-and-training.md) | find free practice, and show what you can | 4 h |
| 8 | [Developer and partner programmes](08-programmes.md) | choose, with addresses and prices | 1 h |
| 9 | [Certifications](09-certifications.md) | choose, and know what is missing | 1 h |
| 10 | [All of it, once](10-capstone.md) | have a repository to show | 6–10 h |

**In a hurry:** 1, and the cloud you use at work. **Only the links and prices:** 7 and 8.

## The lab

One Ubuntu VM with the tools and the emulators, the same as in the OpenTofu course ([docs/labs.md](../../labs.md)):

```
mklab up cloud               # about a quarter of an hour the first time
mklab ssh cloud cloud1       # here you work, in ~/cloud
mklab ssh cloud cloud1 'bash -s' < docs/courses/cloud/verify.sh
```

Module 5 uses another lab, `cloudstack`, which is larger. Take the first one down while you do it, if memory is short.

`course next cloud` shows the next exercise, and `course anki cloud` makes cards: [Keeping track, and remembering](../../progress.md).

## Tested

On 2026-12-30, in the labs of this repo, with OpenTofu 1.13.14:

- **The `cloud` lab** (Ubuntu 26.04; Floci 2.7.0 for AWS, 0.20.0 for Azure, 0.16.0 for Google Cloud): the solutions of modules 2, 3 and 4 were applied, and a new `tofu plan` said *No changes*. So was the old version fetched back from the bucket.
  The capstone (module 10) has no finished solution, so its checks in `verify.sh` have only been seen to fail.
- **The `cloudstack` lab** (CloudStack 4.23, one KVM host with 4 GB instead of two): the zone came up from an empty start without help, and the solution of module 5 was applied. The machine got its address, answered on SSH and showed its web page through the
  virtual router, and `tofu destroy` took it all away. Exercises 6 to 9 of module 5, and the clicking in the web console, were not done.
- **Not tested: anything against the real clouds.** `-var target=real` has only been through `tofu validate`. An emulator says yes to things the real one refuses: it doesn't check rights, quotas or most names.
  The commands in module 6 and the vendors' training sites were read about, not used, and the prices are from the pages linked, on the date given.
