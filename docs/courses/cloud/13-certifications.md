# 13. Certifications

> **Estimate:** Read: ~15 min | Exercises: ~1 h, and then the exam

Checked on 2026-12-30 at the vendors' own pages. Prices are the US list price; in other countries it differs.

## What this means

| Exam | Form | Price | Lasts |
|---|---|---|---|
| **[AWS Cloud Practitioner](https://aws.amazon.com/certification/certified-cloud-practitioner/)** (CLF-C02) | multiple choice, the ideas | $100 | 3 years |
| **[AWS Solutions Architect – Associate](https://aws.amazon.com/certification/certified-solutions-architect-associate/)** (SAA-C03) | 65 questions, 130 min | $150 | 3 years |
| **[AWS CloudOps Engineer – Associate](https://aws.amazon.com/certification/certified-cloudops-engineer-associate/)** (SOA-C03) | 65 questions, 130 min | $150 | 3 years |
| **[Azure Fundamentals](https://learn.microsoft.com/en-us/credentials/certifications/azure-fundamentals/)** (AZ-900) | the ideas | by country | doesn't expire |
| **[Azure Administrator](https://learn.microsoft.com/en-us/credentials/certifications/azure-administrator/)** (AZ-104) | 100 min, pass at 700 | by country | 1 year, renewed free on the web |
| **[Google Associate Cloud Engineer](https://cloud.google.com/learn/certification/cloud-engineer)** | 50–60 questions, 2 hours | $125 | 3 years (renewal $75) |
| **[Terraform Associate](https://developer.hashicorp.com/certifications/terraform-associate)** (004) | 1 hour | $70.50 | 2 years |

There is no certification for OpenTofu. Terraform Associate is the nearest, and asks about version 1.12 of *Terraform*, and about HCP Terraform, which you must read about.

### What they ask about, and where it is here

| Exam | Areas | Here |
|---|---|---|
| **SAA-C03** ([guide](https://docs.aws.amazon.com/aws-certification/latest/examguides/solutions-architect-associate-03.html)) | secure 30%, resilient 26%, fast 24%, cheap 20% | 1, 6, 10: the network, IAM and S3. *Missing:* most of the services, and choosing between them |
| **AZ-104** ([guide](https://learn.microsoft.com/en-us/credentials/certifications/resources/study-guides/az-104)) | identity and governance 20–25%, storage 15–20%, compute 20–25%, network 15–20%, monitoring 10–15% | 1, 7, 10. *Missing:* machines, App Service, backup, Monitor. Take [Microsoft's labs](https://microsoftlearning.github.io/AZ-104-MicrosoftAzureAdministrator/) |
| **Google ACE** | setting up ~20%, planning and implementing ~30%, operating ~30%, access and security ~20% | 1, 8, 10. *Missing:* GKE, Cloud Run, operations, and much `gcloud` |
| **Terraform Associate** | IaC, providers, the workflow, configuration, modules, state, HCP Terraform | 2–5: nearly all but HCP Terraform |

Estimates by Claude, 2026-12-30, of how much this course covers, give or take ten points: Terraform Associate **80%**, Cloud Practitioner and AZ-900 **40%**, Google ACE, AZ-104 and SAA-C03 **20–25%** each. It isn't the chance of passing. The course gives you the hands; the rest is each vendor's own material, in module 11.

### Which one?

- **You are in operations and use Azure at work:** AZ-104. Its renewal is free and done at home.
- **You want what most advertisements ask for:** SAA-C03. It is about *choosing*, so read many questions.
- **Cheapest useful proof after this course:** Terraform Associate.
- **All three clouds?** One properly, and Applied Skills or skill badges in the others. The second goes much faster than the first.

## Exercises

1. **Choose one**, and write one sentence about why.
2. **Try before you learn.** Take the vendor's free practice questions now, and write down which *areas* you failed.
3. **Twenty questions a day** for three weeks. For each wrong answer: why is the right one right, and *when* would yours have been?
4. **Book it.** A date is worth more than a plan. `course exam cloud DATE` counts down.

## How to solve

1. "Because work uses it" is a better reason than "because it is popular".
2. Microsoft has free practice assessments on Learn; AWS has an official set on Skill Builder; Google has sample questions on the exam's page; HashiCorp has them among its tutorials.
3. The exams love *most cost-effective*, *least operational overhead* and *without changing the application*. Those words decide between two answers that both work.
4. AWS, Google and Microsoft let you sit at home with a webcam, or at a test centre. At home: an empty table, a door that shuts, and a test of the machine the day before.
