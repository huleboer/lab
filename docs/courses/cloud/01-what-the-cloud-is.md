# 1. What the cloud is, three times

> **Estimate:** Read: ~15 min | Exercises: ~45 min | Total: ~1 h

## What this means

A cloud is somebody else's data centre with an **API** in front. Everything you click in the web console is an HTTP call, and everything that can be called can be written down in a file. That is the
whole reason for OpenTofu, and for this course.

The three big ones sell the same things under different names. Learn the thing once:

| The thing | AWS | Azure | Google Cloud |
|---|---|---|---|
| What holds everything, and gets the bill | account | subscription, in a tenant (Entra ID) | project, under a billing account |
| A box to group things in | (tags) | **resource group**: delete it, and all in it goes | the project itself |
| A place | region, availability zone | region, availability zone | region, zone |
| Private network | VPC (in one region) | virtual network (in one region) | VPC (**global**) |
| Subnet | in one *zone* | in the whole region | in the whole region |
| Firewall | security group, on the machine's network card | network security group, on a subnet or a card | firewall rules, by tag or service account |
| Virtual machine | EC2 | Virtual Machines | Compute Engine |
| Files as objects | S3 bucket | Blob container, in a storage account | Cloud Storage bucket |
| Managed database | RDS | Azure SQL, Database for PostgreSQL | Cloud SQL |
| Function without a server | Lambda | Functions | Cloud Run functions |
| Container without a server | ECS on Fargate | Container Apps | Cloud Run |
| Kubernetes | EKS | AKS | GKE |
| Who may do what | IAM users, roles, policies | Entra ID, and roles on a scope (RBAC) | IAM roles on a resource |
| An identity for a program | role | managed identity | service account |
| Secrets | Secrets Manager, Parameter Store | Key Vault | Secret Manager |
| Logs and numbers | CloudWatch | Monitor, Log Analytics | Cloud Logging, Cloud Monitoring |
| Who did what | CloudTrail | Activity log | Cloud Audit Logs |
| Command line | `aws` | `az` | `gcloud` |
| Infrastructure as code of its own | CloudFormation, CDK | Bicep | Infrastructure Manager (runs Terraform) |

### Five ideas that hold everywhere

1. **Shared responsibility.** They look after the building, the hardware and the hypervisor. *You* look after who gets in, what is open, and your data. The more managed the service, the less is left for you, but never nothing.
2. **Regions and zones.** A zone is one or more data centres; a region is several zones close to each other. One machine in one zone will be down some day.
3. **Identity is the new firewall.** Most break-ins are a leaked key with too many rights, not a clever hole. Programs get a role, not a key in a file.
4. **You pay for what is switched on**, not for what you use. A forgotten machine costs as much as a busy one. Data *out* costs, data in is usually free.
5. **Everything is an API**, so everything can be described in a file, reviewed, repeated and deleted. The last one matters most when you are learning.

### Why OpenTofu, and not each cloud's own tool

[OpenTofu](https://opentofu.org/docs/) is the open continuation of Terraform, under the Linux Foundation, made when Terraform changed its licence in 2023. The language is the same, nearly all providers work in both, and the command is `tofu` instead of `terraform`.
One language for AWS, Azure, Google, CloudStack, Docker, DNS and GitHub. What it does **not** do is hide the differences: an `aws_instance` doesn't become an `azurerm_linux_virtual_machine`. You still have to know each cloud.

### The lab: three clouds on your own machine

The `cloud` lab runs three emulators from [Floci](https://github.com/floci-io/floci) (MIT licence, no account). They answer on the same API as the real clouds, so the real `aws`, the real provider and the real error messages can be used, and nothing costs anything.

What an emulator can't teach you: speed, prices, quotas, and most of all **rights**. By default it lets everybody do everything. That is why module 10 is about the real thing.

(LocalStack was the usual choice for AWS. Its free community edition ended in March 2026, and it now wants an account.)

## Exercises

1. **Translate.** Cover the table's right side. For each AWS name, say Azure's and Google's. Which three do you get wrong?
2. **The three CLIs.** In the lab, ask the AWS emulator who you are, make a bucket, put a file in it and list it.
3. **See the API.** Run one of the commands again with `--debug`. Which address does it call, and where is the login?
4. **Whose fault?** For each, say whether it is yours or the vendor's: a disk dies under your VM; a bucket is open to the world; the database engine has a hole in a managed database; the operating system in your VM has one.
5. **What is already running?** Make a list of what *your* workplace or home has that would be a VM, a bucket, a managed database or a function. Which one would you move last, and why?

## How to solve

1. Most people mix up *project* and *resource group*, *role* in AWS (something you become) and in Azure and Google (a list of rights), and where a subnet lives.
2. The CLI needs an address and any key at all:

   ```bash
   export AWS_ENDPOINT_URL=http://localhost:4566 AWS_ACCESS_KEY_ID=test AWS_SECRET_ACCESS_KEY=test AWS_DEFAULT_REGION=eu-north-1
   aws sts get-caller-identity
   aws s3 mb s3://my-first-bucket
   echo hello > hello.txt && aws s3 cp hello.txt s3://my-first-bucket/
   aws s3 ls s3://my-first-bucket
   ```

   Close the terminal, or `unset AWS_ENDPOINT_URL`, before you ever use the real AWS from the same machine.
3. `aws s3 ls --debug 2>&1 | grep -E 'Making request|Authorization'`. An ordinary HTTP call to `localhost:4566`, with a *signature* in the header `Authorization`: the secret key itself is never sent.
4. The vendor's; yours; the vendor's (but you choose when to upgrade); yours.
5. There is no right answer. Good reasons to wait: much data out, a licence tied to hardware, a delay that matters, or that nobody knows who owns it.
