# 10. The real cloud, without a surprise on the bill

> **Estimate:** Read: ~15 min | Exercises: ~2 h | Total: ~2.5 h

## What this means

Do this **before** the first `-var target=real`. Nearly all horror stories come from one of three things: a leaked key, a forgotten machine, or an alarm somebody took for a limit.

### An alarm is not a limit

| | What it does | Stops by itself? |
|---|---|---|
| **AWS free plan** (new accounts) | up to $200 in credits, up to 6 months, [no charges](https://docs.aws.amazon.com/awsaccountbilling/latest/aboutv2/free-tier.html) until you change to the paid plan | **yes** |
| **AWS Budgets** | mail when a sum is passed or expected; can attach a policy that denies (*budget actions*) | only if you set up an action |
| **Azure free account** | $200 for 30 days, with a [spending limit](https://learn.microsoft.com/en-us/azure/cost-management-billing/manage/spending-limit) | **yes**, until you take the limit away or move to pay-as-you-go |
| **Azure budgets** | mail | no |
| **Google free trial** | $300 for 90 days, [not billed](https://docs.cloud.google.com/free/docs/free-cloud-features) until you activate a full account | **yes** |
| **Google budgets** | mail | [no](https://docs.cloud.google.com/billing/docs/how-to/budgets); you can build something that takes the billing away from the project |

The numbers in a bill are hours late, sometimes a day. So a mail isn't a brake.

### The first quarter of an hour in a new account

1. **MFA on the top account** (root in AWS, Global Administrator in Entra ID, the owner in Google). No keys for it.
2. **A user of your own** for daily work, also with MFA.
3. **A budget** of, say, $5 with mail at 50, 80 and 100%. Do it even with a free plan: it tells you that something is on.
4. **A place of its own for each thing you try**: a project, a resource group, or at least a tag. Then you can find it again.
5. **Short-lived login on your machine**: `aws sso login`, `az login`, `gcloud auth application-default login`. No keys in files.

### What costs when you forget it

Machines that are on; disks and public IPv4 addresses, also when the machine is off; NAT gateways; load balancers; managed databases; Kubernetes control planes; VPN gateways; logs kept for ever.

### Cleaning up

`tofu destroy` takes what is in the state, and nothing else. What was made by hand, or by the services themselves (snapshots, log groups, disks), stays. So look afterwards:

| | |
|---|---|
| AWS | `aws resourcegroupstaggingapi get-resources --region R` for each region you used (only what has, or has had, a tag); *Billing → Bills* two days later |
| Azure | `az group list -o table`: nothing should be left |
| Google | `gcloud projects delete ID` takes everything |

## Exercises

These need an account. Skip those you don't have; two clouds are enough to see the pattern.

1. **The first quarter of an hour**, all five points, in one cloud.
2. **A price before you start.** Look at the plan for module 6, 7 or 8 with `-var target=real`. Find out in the vendor's calculator what it would cost for a month. ([AWS](https://calculator.aws/), [Azure](https://azure.microsoft.com/en-us/pricing/calculator/), [Google Cloud](https://cloud.google.com/products/calculator))
3. **The same files for real.** `apply`, look in the console, and find *one* thing that behaves differently from the emulator.
4. **Rights that bite.** Log in as the role, identity or service account from the module, and try to read the page, and then to write it.
5. **A login from GitHub Actions** with OIDC, which may only `plan`. No key stored anywhere.
6. **Clean up, and prove it.** Two days later: is the bill nothing?
7. **On paper:** a key has been on GitHub for ten minutes. What do you do, in order?

## How to solve

1. AWS: *IAM → Dashboard* tells you whether root has MFA; *Billing → Budgets*. Azure: *Cost Management → Budgets*. Google: *Billing → Budgets & alerts*.
2. Network and a few files: nothing, or cents. If something in your plan costs more than a cup of coffee, find it now.
3. Names that are taken, APIs that are off, deletion that takes minutes, and rights that need some seconds before they work.
4. AWS: `aws sts assume-role`, but only if the trust policy lets you; the one in module 6 trusts only EC2, and that is right. Google: `gcloud storage cat gs://… --impersonate-service-account=…`, which needs *Service Account Token Creator*. Reading works, writing says 403. That is what the emulator couldn't show you.
5. The idea is the same in all three: the cloud trusts `token.actions.githubusercontent.com`, *for this repository and this branch*. Leave out the condition on the repository, and everybody on GitHub can log in. The workflow needs `permissions: id-token: write`. [AWS](https://docs.github.com/en/actions/how-tos/secure-your-work/security-harden-deployments/oidc-in-aws), [Azure](https://docs.github.com/en/actions/how-tos/secure-your-work/security-harden-deployments/oidc-in-azure), [Google Cloud](https://docs.github.com/en/actions/how-tos/secure-your-work/security-harden-deployments/oidc-in-google-cloud-platform).
6. The bill, and the lists above.
7. Make the key invalid **first**. Then look in CloudTrail, the activity log or the audit logs for what it was used for, *in all regions*. Look for new users, keys and machines. Tell the ones who must know. Taking it out of git comes last, and helps the least: somebody has it already.
