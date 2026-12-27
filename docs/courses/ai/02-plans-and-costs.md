# 2. Plans and costs

> **Estimate:** Read: ~8 min | Exercises: ~50 min | Total: ~1 h

Prices in US$ before tax, read on 2026-12-26 from the pages linked here. **Check them before
you buy**: they change several times a year.

## Three ways to pay

- **Subscription**: a fixed price and a usage limit that refills (every few hours, weekly or
  monthly). Best for a person working interactively.
- **Credits**: a subscription with a pot that each request draws from, by model and tokens.
- **API key**: pay per token, no monthly fee. For scripts, n8n, CrewAI, servers. An agent in a
  loop on an API key can spend a lot in one night: *set a cap first*.

A subscription and API access are normally separate products: Claude Pro doesn't pay for the
API calls of your n8n workflow.

## Claude (Anthropic)

<https://claude.com/pricing>

| Plan | Per month | For the course |
|---|---|---|
| Free | $0 | web and apps only |
| **Pro** | $20 ($17 paid yearly) | **includes Claude Code**; enough to learn on |
| Max | from $100 | 5x Pro; daily heavy use |
| Ultra | $200 | the largest individual plan |
| Team | $25 per seat ($20 yearly), premium $125 ($100) | shared admin, from 2 people |
| Enterprise | $20 per seat plus usage at API prices | from 20 seats |

Limits count per five hours and per week, shared by web and Claude Code. `/usage` shows them.

API, per million tokens in / out: Haiku 5.5 $0.10 / $0.50 (prompts up to 100K tokens; more
above), Sonnet 5.6 $2 / $10, Opus 5.6 $4 / $20, Fable 5.2 $8 / $40. Batch is half price,
cached input much cheaper.

## ChatGPT and Codex (OpenAI)

<https://chatgpt.com/pricing/> and <https://learn.chatgpt.com/docs/pricing>

| Plan | Per month | For the course |
|---|---|---|
| Free | $0 | ChatGPT; limited Codex in the desktop app |
| Go | $8 | more of the same |
| **Plus** | $20 | **includes Codex** in app, CLI, editor and cloud; about like Claude Pro |
| Pro | $100, $200 or $500 | much more of it |
| Business | $25 per seat ($20 yearly), from 2 users | shared admin |
| Enterprise | by agreement | |

Codex has no price of its own: it draws on the ChatGPT plan's allowance (per five hours on
Plus, and weekly), and you can buy credits when it runs out. Or give Codex an API key and pay
per token. The page shows local prices when you are logged in.

## GitHub Copilot

<https://docs.github.com/en/copilot/get-started/plans>

| Plan | Per month | AI credits per month |
|---|---|---|
| **Free** | $0 | a small amount, automatic model choice only; 2,000 completions |
| **Pro** | $10 | 1,500 |
| Pro+ | $39 | 7,000 |
| Max | $100 | 20,000 |
| Business / Enterprise | $19 / $39 per user | pooled by the organisation |

One credit is $0.01. Chat, agents, CLI and code review draw credits by model and tokens;
code completion is not charged on the paid plans. Credits reset on the 1st and don't carry
over. The automatic model choice gives a 10% discount. Students get a free plan.

**Two different Copilots.** *GitHub Copilot* is for code. *Microsoft 365 Copilot* is in Word,
Excel, Outlook and Teams, is licensed per user on top of Microsoft 365, and doesn't include
GitHub Copilot, or the other way round: <https://www.microsoft.com/microsoft-365-copilot/pricing>.

## Google (Gemini, Antigravity)

<https://gemini.google/subscriptions/> and <https://antigravity.google/pricing/>

| Plan | Per month | What you get |
|---|---|---|
| **Free** | $0 | Gemini app with Canvas; Antigravity with a weekly quota |
| AI Pro | $19.99 | higher limits; Antigravity quota refills every 5 hours, within a weekly limit |
| AI Ultra | from $99.99 | much higher limits, two sizes |

Google shows local prices (in Norway: Pro 259 NOK, from a search result, not checked on the
order page). Standard Google Workspace subscriptions don't include Antigravity. Antigravity
can also run on your own Gemini API key.

**Gemini CLI**, which many guides still show, stopped serving free, Pro and Ultra personal
accounts on 18 June 2026. It still works with a paid API key or an enterprise licence.
Personal users move to Antigravity CLI (`agy`):
<https://developers.googleblog.com/an-important-update-transitioning-gemini-cli-to-antigravity-cli/>

## The rest

| Tool | Cost |
|---|---|
| Ollama, llama.cpp, Open WebUI | free; your hardware and electricity. Ollama also sells cloud models |
| n8n | Community Edition free when you host it yourself; cloud from €20: <https://n8n.io/pricing/> |
| CrewAI | the framework is open source; you pay for the model it calls |
| VS Code | free; the AI in it comes from Copilot or another account |
| GitLab Duo | GitLab Credits, see module 16 |

## What should I choose?

- **Learning**: Copilot Free + Antigravity free + local models. Add one month of Claude Pro.
- **One tool for work in terminal and editor**: Claude Pro, ChatGPT Plus *or* Copilot Pro. Go up when you
  hit the limit often, not before.
- **Your company pays**: a business plan (Team, Business, Enterprise). The reason is not the
  limits but the terms: no training on your data, central login, logs, policy.
- **Automation**: an API key per purpose, each with its own cap.

**Is my data used for training?** Look for yourself; it is a setting on personal plans, and
off by contract on business plans. Claude: Settings > Privacy. ChatGPT:
Settings > Data controls. GitHub: Copilot settings.
Gemini: Gemini Apps Activity. Free tiers are the ones to read twice.

## What everyday AI tasks actually cost (USD and Credits)

When working with APIs or plans that draw from credit pots (GitHub Copilot, Cursor, GitLab, or prepaid API accounts where 1 credit = $0.01), it is easy to lose track of what an action actually costs. Here is what typical actions cost across model tiers:

| Task | Small / Fast Model (Haiku 5.5, Luna, Flash) | Mid-tier Workhorse (Sonnet 5.6, Sol, Pro) | Frontier / Heavy Reasoning (Opus 5.6, o3, R1) | In Credits ($0.01/credit) |
|---|---|---|---|---|
| **A single short question** (500 tokens in, 200 out) | $0.00015 | $0.003 | $0.006 | ~0.02 to 0.6 credits |
| **Complex code generation** (4,000 tokens in, 1,200 out) | $0.001 | $0.020 | $0.040 | ~0.1 to 4 credits |
| **CLI agent task** (reading 6 files, 3 turns, running tests; 50k tokens in, 2k out) | $0.006 | $0.120 | $0.240 | ~1 to 24 credits |
| **Large refactoring session** (25 turns, cached context; 1.2M tokens in, 15k out) | $0.025 | $0.350 | $0.700 | ~3 to 70 credits |
| **Automated PR review** (diff + repo guidelines, 8k tokens in, 800 out) | $0.001 | $0.024 | $0.048 | ~0.1 to 5 credits |
| **Visual Desktop Agent (Computer Use)** (15 screenshot steps, ~25k tokens in, 2k out) | *not supported* | $0.075 | $0.150 | ~8 to 15 credits |
| **Audiobook MP3 conversion** (1 module, ~12k chars) | $0.00 (`edge-tts` / `Kokoro`) | $0.19 (Azure/Google Cloud TTS) | $3.60 (ElevenLabs) | **0 credits** (free) or ~19 credits |
| **Audiobook MP3 conversion** (full course, 29 modules, ~360k chars) | $0.00 (`edge-tts` / `Kokoro`) | $5.75 (Azure/Google Cloud TTS) | $108.00 (ElevenLabs) | **0 credits** (free) or ~575 credits |
| **AI Song generation** (Suno / Udio, 1 complete track) | $0.00 (free daily tier) | $0.04 (paid plan credit) | – | ~4 to 10 music credits |
| **AI Image generation** (1 image: Flux / DALL-E 3) | $0.00 (local Flux / ComfyUI) | $0.003 (Flux Schnell on fal.ai) | $0.040–$0.080 (DALL-E 3 HD) | 0 to 8 credits |
| **AI Video generation** (5-second HD clip: Runway / Kling) | $0.00 (local Wan 2.1) | $0.25–$0.50 (cloud video credits) | – | ~25 to 50 video credits |

**The rule of thumb:**
- Fast models and local tools are effectively free for individuals.
- An interactive workday of agentic coding on a mid-tier model costs between **$1.50 and $4.00 (150–400 credits)** on API pricing. This is why subscriptions ($20/mo) are a bargain for heavy daily interactive use.
- Cloud video and premium voice cloning scale by the minute or character and are drastically more expensive than text models.

## Keeping it cheap

1. **Short sessions.** The whole context is sent every turn. New task, new session.
2. **The right model.** Middle model by default; the big one for the plan or the hard bug.
3. **Fewer tools.** Every MCP server and every long instruction file rides along each turn.
4. **Point at the file** instead of letting the agent read the whole repository.
5. **Don't run five agents** where one will do (module 7).
6. **Set a cap**: the API console's spend limit; for scripted runs `claude -p --max-budget-usd 2`
   and `--max-turns`, `copilot -p … --max-ai-credits N`.

## Exercises

1. Find the training setting in each account you have, and decide.
2. Find where each account shows what you have used. In the tools: `/usage` in `claude`,
   `codex`, `copilot` and `agy`.
3. An agent session has 60,000 tokens of context on average, 40 turns, and writes 1,000
   tokens per turn. What does it cost on Sonnet 5.6 by API, without caching? Assume cached
   input costs a tenth, and 90% of the input is cached: now what?
4. Your team of six wants AI in VS Code and must not have its code used for training. What do
   you buy, and what does it cost per year?

## How to solve

1. See above. Write down the date; vendors change defaults.
2. A subscription user looks at the percentage of the limit. The dollar figure in Claude Code
   is an estimate at API prices, not your bill.
3. In: 60,000 × 40 = 2.4 M tokens × $2 = $4.80. Out: 40,000 × $10/M = $0.40. Total **$5.20**.
   With caching: 0.24 M × $2 + 2.16 M × $0.20 = $0.48 + $0.43 = $0.91, plus $0.40: about
   **$1.31**. This is why a stable context matters, and why input dominates.
4. For example Copilot Business: 6 × $19 × 12 = $1,368 plus use beyond the included credits.
   Claude Team standard: 6 × $20 × 12 = $1,440 paid yearly. Choose after a trial, not from the table.
