# 2. Plans and costs

> **Estimate:** Read: ~15 min | Exercises: ~1 h | Total: ~1¼ h

Prices in US$ before tax (with local NOK notes where available), read on 2026-12-26 from the
pages linked here. **Check them before you buy**: vendors change tiers and defaults several
times a year.

## Three ways to pay

- **Subscription**: a fixed price and a usage limit that refills (every few hours, weekly or
  monthly). Best for a person working interactively.
- **Credits**: a prepaid or included balance that metered actions draw from.
  Check how the provider prices each action and whether the balance expires.
- **API key**: pay per token, no monthly fee. For scripts, n8n, CrewAI, servers. An agent in a
  loop on an API key can spend a lot in one night: *set a cap first*.

A subscription and API access are normally separate products: Claude Pro doesn't pay for the
API calls of your n8n workflow.

## The three subscription worlds: Personal, Workplace SaaS, and Cloud Billing

The single biggest source of confusion is that vendors reuse the same brand name (such as
"Gemini" or "Copilot") across three completely separate product silos. Each silo has its own
billing mechanism, identity system, privacy guarantees, and intended audience:

| Dimension | 1. Personal / Prosumer | 2. Workplace SaaS (Office) | 3. Cloud & Developer Billing |
|---|---|---|---|
| **Examples** | Google AI Pro, ChatGPT Plus, Claude Pro, Copilot Pro | Gemini for Workspace, Microsoft 365 Copilot | Google Cloud Vertex AI, Azure AI Foundry, AWS Bedrock, OpenAI/Anthropic API |
| **How you pay** | Monthly credit card per personal account | Per user/seat on corporate domain invoice | Consumption / pay-per-token on cloud bill (invoiced) |
| **Identity & Login** | Personal Google/Apple/email ID | Corporate Identity / Google Workspace / Entra ID | Cloud IAM (Service accounts, roles, API keys, VPCs) |
| **Included products** | Web chat, mobile apps, personal CLI quota (e.g. Claude Code, Codex, Antigravity) | Integrated in Gmail/Docs/Meet or Outlook/Word/Teams/SharePoint | Raw APIs, batch jobs, custom models, backend apps |
| **Training on data** | Check the product, tier and account setting | Check the agreement, enabled features and retention | Check the API endpoint, contract and logging settings |
| **Usage model** | Time-window quotas or monthly credits, sometimes with overage | Seat charges, usage limits and sometimes metered agents | Usage, often tokens or time; verify how spending is stopped |
| **Best suited for** | Individuals, learning, solo freelancers | Office knowledge workers, meetings, corporate docs | Backend apps, n8n/CrewAI automations, CI/CD, enterprise custom agents |

Mixing these up leads to either compliance violations (putting corporate IP into personal plans)
or wasted budgets (buying $30/mo office seats for developers who need IDE/CLI tools).

## Google (Gemini, Antigravity, Workspace, Vertex AI)

Google has three completely distinct commercial silos that do not cross over:

1. **Personal: Google AI Pro & Ultra** (<https://gemini.google/subscriptions/> and <https://antigravity.google/pricing/>)
   - **Cost:** AI Pro is $19.99/mo (in Norway: ~259 NOK/mo). AI Ultra starts from $99.99/mo.
   - **What it includes:** Gemini Advanced web app, 2 TB Google Drive storage, and an **Antigravity** quota (IDE and CLI agent `agy`) that refills every 5 hours within a weekly envelope.
   - **What it does NOT include:** Cannot be attached to a corporate Google Workspace account. Does not include Google Cloud API tokens.
   - *Note on Gemini CLI:* The older `gemini` CLI stopped serving personal accounts on 18 June 2026. Personal users use Antigravity CLI (`agy`): <https://developers.googleblog.com/an-important-update-transitioning-gemini-cli-to-antigravity-cli/>.

2. **Workplace SaaS: Gemini for Google Workspace** ([Workspace pricing](https://workspace.google.com/pricing.html), checked 2026-12-27)
   - **Cost:** Workspace editions include Gemini features; compare the included apps and limits rather than adding a flat Gemini seat charge. Starter includes Gmail features; Standard adds Gemini in Docs, Meet and more.
   - **What it includes:** Deep integration into Gmail, Google Docs, Sheets, Slides, Drive, and Google Meet (real-time notes and summaries).
   - **Privacy:** Google's [Workspace privacy hub](https://knowledge.workspace.google.com/admin/gemini/generative-ai-in-google-workspace-privacy-hub) explains how Workspace data is handled; verify enabled services and policies in your tenant.
   - **Developer usage:** Workspace lists Antigravity access with [separate usage options](https://antigravity.google/docs/workspace). The Workspace seat does not pay for a Vertex AI workload.

3. **Cloud & Developer: Google Cloud Billing (Vertex AI & AI Studio)** (<https://cloud.google.com/vertex-ai/pricing>)
   - **Cost:** Pure consumption (pay-per-token / per-image), billed monthly to a Google Cloud Billing Account.
   - **What it includes:** Direct API access to the current Gemini and image models, Claude (via Model Garden), and embeddings. Authenticated via IAM Service Accounts or API keys, secured behind VPC Service Controls.
   - **When to use:** Automated scripts, CI/CD pipelines, n8n, CrewAI, backend applications, or running `gemini` CLI on enterprise service accounts.

## Microsoft and GitHub (The Licensing Maze: M365 vs. GitHub vs. Copilot)

Microsoft 365, GitHub and Azure have different entitlements, even when bought through the
same account team. Examples from the linked vendor pages, checked 2026-12-27:

| Ecosystem | Base Platform Licence | AI Add-on Licence | Where the AI works | Who it is for |
|---|---|---|---|---|
| **Office & Productivity (M365)** | M365 Business or Enterprise | [Microsoft 365 Copilot](https://www.microsoft.com/en-us/copilot/pricing/business), standalone or bundled depending on plan | Word, Excel, Teams, Outlook, PowerPoint, SharePoint | Knowledge workers, HR, finance, sales |
| **Code & DevOps (GitHub)** | [GitHub Free / Team / Enterprise Cloud](https://github.com/pricing) | Business or Enterprise seats, or metered Copilot access for eligible enterprises | VS Code, Visual Studio, JetBrains, GitHub.com, terminal CLI (`copilot`) | Software engineers, DevOps, technical leads |
| **Cloud & API (Azure)** | Azure Subscription (pay-as-you-go or commit) | **Azure AI Foundry / Azure OpenAI** (pay per token) | REST API, Python/Node SDKs, private VNet endpoints | Backend services, automated pipelines (n8n), custom RAG |

### The GitHub platform vs. Copilot add-ons

GitHub Free, Team ($4/user/mo) and Enterprise Cloud ($21/user/mo) are platform plans.
Compare [Copilot plans](https://docs.github.com/en/copilot/get-started/plans) separately:

- **Individual:** Free includes 2,000 completions/mo and limited chat and CLI. Pro
  ($10), Pro+ ($39) and Max ($100) include 1,500, 7,000 and 20,000 monthly AI credits,
  respectively, including variable flex allotments. Check [billing and model access](https://docs.github.com/en/copilot/concepts/billing/usage-based-billing-for-individuals)
  rather than relying on an old model list.
- **Organization seats:** Business ($19/user/mo) and Enterprise ($39/user/mo)
  include pooled credits. Copilot Enterprise seats require GitHub Enterprise Cloud;
  at public list prices those two seat fees total $60/user/mo before overage.
- **Copilot access:** Eligible GitHub Enterprise Cloud customers can instead use
  [metered Copilot access](https://docs.github.com/en/copilot/get-started/whats-changing-with-github-enterprise-and-copilot).
  No extra Copilot seat fee for licensed Enterprise Cloud users; $10/user/mo
  Standalone for others in the enterprise. Neither includes usage credits. Seats
  still need to be assigned; confirm eligibility and budget before switching.

Microsoft 365 Copilot does not license GitHub Copilot in VS Code. Azure API spend
does not buy an editor seat either, and a GitHub Copilot seat is not a general-purpose
model API licence. Decide what the team actually needs: editor access, office features,
or an approved account for programmatic workloads.

## Claude (Anthropic)

<https://claude.com/pricing> (personal plans checked 2026-12-27)

1. **Personal:**
   - **Free ($0):** Web, desktop and mobile chat; no Claude Code in the plan.
   - **Pro ($20/mo, $17 yearly):** Includes **Claude Code** CLI; 5-hour and weekly refill quotas.
   - **Max ($100/mo) / Ultra ($200/mo):** Higher limits and separately listed
     Claude Platform API credits. Check how to claim them and where they apply.

2. **Workplace & Team:**
   - **Team ($25 per seat/mo, $20 yearly):** Minimum 2 seats. Shared administrative console, central billing, higher limits than Pro. Zero training on customer data.
   - **Enterprise ($20 per seat/mo base plus usage at API prices):** Minimum 20 seats. Includes SSO (SAML), SCIM directory sync, audit logs, and compliance integrations.

3. **Cloud & API:**
   - **Direct Anthropic API:** Pay per million tokens (Haiku 5.5 $0.10/$0.50, Sonnet 5.6 $2/$10, Opus 5.6 $4/$20, Fable 5.2 $8/$40).
   - **Hyperscaler Hosting:** Anthropic models are also available directly on **AWS Bedrock** and **Google Cloud Vertex AI**, allowing enterprises to draw from existing AWS or Google Cloud commitments and maintain enterprise IAM security.

## ChatGPT and Codex (OpenAI)

<https://chatgpt.com/pricing/> and <https://learn.chatgpt.com/docs/pricing> (Codex access checked 2026-12-27)

1. **Personal:**
   - **Free ($0) / Go ($8/mo):** Limited Codex in the desktop app, subject to rollout.
   - **Plus ($20/mo) / Pro ($100, $200 or $500/mo):** Include Codex CLI and IDE
     access. Check the usage dashboard for allowances and reset times.

2. **Workplace & Team:**
   - **Business / Team ($25 per seat/mo, $20 yearly):** Minimum 2 seats. Shared workspace, admin controls, no model training on company data.
   - **Enterprise (by agreement):** Unlimited high-speed frontier model access, enterprise SSO, domain verification, and analytics.

3. **Cloud & API:**
   - **OpenAI Platform API:** Pay-per-token with organization spend caps.
   - **Azure OpenAI Service:** Enterprise-governed endpoints within Microsoft Azure.

## The rest

| Tool | Cost |
|---|---|
| Ollama, llama.cpp, Open WebUI | free; your hardware and electricity. Ollama also sells cloud models |
| n8n | Community Edition free when you host it yourself; cloud from €20: <https://n8n.io/pricing/> |
| CrewAI | the framework is open source; you pay for the model it calls |
| VS Code | free; the AI in it comes from Copilot or another account |
| GitLab Duo | GitLab Credits ($19 / $39 seat or consumption), see module 16 |

## What should I choose? (Decision framework)

### 1. By role and use case

| You are... | What you should buy | Why |
|---|---|---|
| **A student or learner** | Start with the assistant you already have, Copilot Free or Ollama. | Do the core exercises first; API and workplace exercises can require separate access. |
| **A solo developer / freelancer** | Trial one CLI or editor plan before buying a second. | Check included usage and overage against your own workload. |
| **An office knowledge worker** | An approved Workspace or Microsoft 365 plan with the features you need. | Works with the appropriate permissions inside the office apps. |
| **A software team in a company** | Compare GitHub Copilot Business, Claude Team and your existing agreements. | Verify training, retention, access, audit and legal terms for the selected features. |
| **Building backend apps / automations** | An approved API or an explicitly supported automation integration. | Give each workload its own credentials and enforce request, rate and spend limits. |

### 2. The four golden rules

1. **Use an approved account for work data.** A training opt-out is not a retention
   policy or a substitute for your company's agreement and permission to share the data.
2. **Buy for the job and environment.** An office add-on does not license an IDE agent.
3. **Use supported automation access.** Check the vendor's terms and workload identity.
   Keep credentials scoped to the workflow, not borrowed from someone's browser session.
4. **Measure before choosing a billing model.** A subscription can be cheaper or more
   expensive than API usage. Check quotas and overage; an alert is not a stop.

## What everyday AI tasks actually cost (USD and Credits)

Use the vendor's input, output and cache rates on the *total* reported tokens across all
turns. At illustrative rates of $2 per million input and $10 per million output tokens,
50,000 input and 2,000 output tokens cost `$0.10 + $0.02 = $0.12`, before additional
tool or hosting charges. Measure a few representative tasks, then multiply by their
expected frequency. See [module 12d](12d-evaluation.md) for a measured comparison.

One GitHub AI credit is US$0.01 of **GitHub** usage. That does not convert an Anthropic
API bill into GitHub charges or make credits comparable to other vendors' credits.
For audio and video, price the provider's actual unit, such as characters or minutes.

## Checking credits: used, left, and what a task will cost

Read in the vendors' documentation and the programs' own help on 2026-12-27; the pages behind a login were not opened.

### What have I used, and what is left?

| | In the program | On the web | When the plan is empty |
|---|---|---|---|
| **Claude Code**, with a plan | `/usage`: bars for the 5-hour and weekly limits | claude.ai > Settings > Usage: credit balance, spend this month, monthly limit | `/usage-credits`, if you have turned on extra use |
| **Claude API** | `/usage`: tokens and *estimated* cost of this session | <https://platform.claude.com/cost> | calls fail, or your limit stops them |
| **Codex**, with a plan | `/status`: what is left; `/usage` | the usage dashboard, Settings > Usage: also reset times | Plus and Pro can buy credits |
| **Copilot** | `/usage`: this session's credits, and *used / limit* for the plan with the reset date | <https://github.com/settings/copilot>, and Billing and licensing | stops, unless you have allowed additional paid use |
| **Antigravity** | `/usage`, or `agy usage --json` in the shell; `/credits` for bought credits | Settings > Usage in the app | Pro and Ultra can use bought credits |

A **percentage** is a share of the plan's limit; a **credit** is a unit of account; **dollars** in Claude Code are what the tokens would
have cost by API, and *not your bill* when you have a plan. Copilot's session figure covers this session only, while its *Plan* line
includes the editor and everything else on the account. To have it in sight all the time in Copilot, turn on `quota` in `/statusline`.

After a script, take the number from the output:

```bash
claude -p "Summarize README.md" --output-format json | jq '{total_cost_usd, usage}'
copilot -p "Summarize README.md" --usage-output-file usage.json    # totalNanoAiu / 1e9 = credits
```

### What will this task cost?

**None of the four shows a price before you press Enter.** An agent decides on the way how many files to read and how many rounds to take.
If you ask the model itself, you get a guess. What you can do, from quick to accurate:

1. **Use the vendor's typical figure.** OpenAI: a typical Codex task with GPT-6.2 Sol takes
   [2–15 credits](https://learn.chatgpt.com/docs/pricing). GitHub: a Copilot code review is about $0.25, $1.50 or $10, by depth (module 15b).
2. **Count the input first**, when you call the API yourself. Claude's
   [token counting](https://platform.claude.com/docs/en/build-with-claude/token-counting) is free, and close but not exact:

   ```python
   n = client.messages.count_tokens(model="claude-sonnet-5-6", messages=messages).input_tokens
   print(f"input: ${n * 2 / 1e6:.4f}")      # $2 per million; the answer comes on top
   ```

   Gemini has [`count_tokens`](https://ai.google.dev/gemini-api/docs/tokens) too. Count with the model you will use: they split text differently.
3. **Do the sum for an agent**: *rounds × context*, most of it from the cache, plus the output. 30 rounds with 40,000 tokens on Sonnet 5.6, 90%
   cached, 500 tokens out per round:

   | | Tokens | Price per million | |
   |---|---|---|---|
   | new input | 120,000 | $2 | $0.24 |
   | from the cache | 1,080,000 | $0.10 | $0.11 |
   | output | 15,000 | $10 | $0.15 |
   | **together** | | | **about $0.50** |

   (Writing to the cache costs a little more; module 12c.) At the same rates that is about 50 GitHub credits.
4. **Try a small piece and multiply.** Best for bulk work: run 5 of 500 files, read the cost, times 100, plus half again for surprises.
5. **Set a cap anyway**: `claude -p --max-budget-usd 2`, `copilot --max-ai-credits 100` (at least 30, and it can go over by one answer).

**A cap that really stops, in Google Cloud.** An ordinary budget there only sends mail. A **spend cap budget** also *pauses the service* for the rest of the month
([docs](https://docs.cloud.google.com/billing/docs/how-to/budgets-spend-caps), read 2026-12-28, not tried; [video](https://www.youtube.com/watch?v=yiqabpMJJNE), 5 min). You make it under *Budgets & alerts* in the console. Know this first:

- One cap covers **one service in one project**, per calendar month. It exists for the Gemini API, the Agent Platform (once Vertex AI), Cloud Run and Cloud Run functions, and for nothing else: a forgotten VM or disk goes on costing.
- It counts list prices, without your discounts and credits, so it can stop you before the bill gets that high.
- It isn't instant. What is used before it takes hold, you pay for. Set it lower than what would hurt.
- You get mail at 50, 80 and 100%. If you lift the cap by hand, it won't stop you again that month unless you raise the amount.
- It stops *everything* that uses the service in that project. So: one project per purpose, and never experiments in the same project as something people depend on.

**Sound, pictures and songs** are counted in other units, and their sites show the balance on the account page. ElevenLabs: 1 credit per character
for speech and 330 per minute for transcription ([prices](https://elevenlabs.io/pricing)). Suno: 50 credits a day free, 2,500 a month on Pro
([prices](https://suno.com/pricing)). A credit at one of them is worth nothing at the others.

## Is my data used for training?

A setting on personal plans, and normally ruled out by contract on business plans. Claude: Settings > Privacy. ChatGPT: Settings > Data controls.
GitHub: Copilot settings. Gemini: Gemini Apps Activity. Read the free tiers twice.

## Keeping it cheap

1. **Short sessions.** The whole context is sent every turn. New task, new session.
2. **The right model.** Middle model by default; the big one for the plan or the hard bug.
3. **Fewer tools.** Every MCP server and every long instruction file rides along each turn.
4. **Point at the file** instead of letting the agent read the whole repository.
5. **Don't run five agents** where one will do (module 7).
6. **Count the price of a finished task, not of a token.** A cheap model that needs four attempts is expensive, and so is a large one that does what a small one could. NVIDIA [tells of a customer](https://www.youtube.com/watch?v=MkbepPfaeMU) where developers always chose the largest model, and
   only 8–16% of the tasks needed it. (They sell the machines, but this argues for using less.) Try your ten most common tasks one size down.
7. **Set limits at more than one layer.** Check whether the provider budget stops
   requests or only notifies you. Bound turns and retries. For scripted runs, see
   `claude -p --max-budget-usd 2` and `--max-turns`, and
   `copilot -p … --max-ai-credits N`; a completed call can already have incurred cost.

## Exercises

1. Find the training setting in each account you have, and decide.
2. Find where each account shows what you have used. In the tools: `/usage` in `claude`,
   `codex`, `copilot` and `agy`.
3. An agent session has 60,000 input tokens per turn, 40 turns and 1,000 output
   tokens per turn. At $2/M input and $10/M output, what does it cost without caching?
   Assume cache hits cost a tenth of normal input, 90% of input hits, and ignore cache writes.
4. Your team of six wants AI in VS Code and must not have its code used for training.
   Management says: "We already pay for Microsoft 365 E5 with Microsoft 365 Copilot for all
   employees, just use that." How do you answer, what do you actually need to buy, and what
   does it cost per year?
5. Your company has 40 office workers using Google Workspace, 10 developers writing code in
   VS Code, and wants to run nightly automated customer triage in n8n. Which subscriptions
   and accounts should you set up, what does each cover, and why can't Google AI Pro or
   Gemini for Workspace cover the developers and n8n?
6. **Estimate, then measure.** Choose a small task, such as "write tests for one function". Note what you have left, and write down what you
   think it will cost. Run it in a *new* session, and look again. How far off were you, and what did you forget?

## How to solve

1. See above. Write down the date; vendors change defaults.
2. A subscription user looks at the percentage of the limit. The dollar figure in Claude Code
   is an estimate at API prices, not your bill.
3. In: 60,000 × 40 = 2.4 M tokens × $2 = $4.80. Out: 40,000 × $10/M = $0.40. Total **$5.20**.
   With caching: 0.24 M × $2 + 2.16 M × $0.20 = $0.48 + $0.43 = $0.91, plus $0.40: about
   **$1.31**. This is why a stable context matters, and why input dominates.
4. Microsoft 365 Copilot is not the entitlement for the GitHub Copilot extension. Six
   **GitHub Copilot Business** seats are 6 × $19/mo × 12 = **$1,368/year** before
   platform costs, tax or usage overage. Verify the organization policy and the
   applicable data terms before sending company code.
5. You need three distinct channels:
   - **Office workers:** Check what the existing Workspace edition includes. Use
     a plan such as Standard if the team needs Gemini in Gmail, Docs and Meet.
   - **Developers:** 10 seats of **GitHub Copilot Business** ($19/user/mo = $190/mo) or Claude Team.
     Verify VS Code access and contractual data terms.
   - **n8n automation:** A **Google Cloud Billing Account** with Vertex AI enabled (or direct API key).
     Use a budget alert plus a workflow-side quota that stops submissions.
   - **Why separate them:** Personal Google AI Pro is not the company workspace.
     Workspace's coding features and quotas must be checked separately, and the
     Workspace licence does not cover n8n's model API calls.
6. Most people forget that the context is sent again in every round, and that instructions and tools count before the first question (`/context`).
   Being off by a factor of two is good. Do it three times, and you have a figure of your own for that kind of task, which is worth more than any table.
