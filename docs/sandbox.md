# The AI sandbox: agents, real accounts, and a limit they can't move

The [`sandbox`](labs.md) lab is a place where AI agents can use real models, and later real clouds, without being able to
spend more than you decided. Prices and rules below were read on 2026-12-26; check them before you pay.

Three rules carry the design:

1. **The provider holds the real limit.** Set it in their console, with a login the agent never has.
2. **The agent never sees a provider's key.** It gets a short-lived key to a gateway that counts the cost.
3. **Everything expires.** The gateway key after a week, cloud resources after the test.

```
 you (own login, 2FA) -- set the limits at the providers
        |
 +------v------ keys1 ----------+       +------ agent1 -----------+
 | API keys (root only)         |       | claude-sandbox          |
 | LiteLLM: price list, budget  |<------| codex-sandbox           |
 | nginx: model calls only      | :4000 | firewall: Internet yes, |
 +------+-----------------------+       | your own network no     |
        v                               +-------------------------+
 Anthropic, OpenAI, Gemini
```

## Start

```bash
mklab up sandbox                     # two VMs, 9 GiB RAM
mklab ssh sandbox root@keys1         # then: sandbox provider add anthropic
mklab ssh sandbox agent1             # then: claude-sandbox
```

On keys1, as root:

| | |
|---|---|
| `sandbox status` | what is spent, the limit, the agent's key, the models |
| `sandbox provider add NAME` | `anthropic`, `openai` or `gemini`; asks for the key without showing it |
| `sandbox test` | proves that the budget stops calls, with a model that costs nothing |
| `sandbox stop` | closes the gate and deletes the agent's key |
| `sandbox start`, then `mklab setup sandbox` | opens it again, with a new key |

### A desktop

`SANDBOX_DESKTOP=1 mklab setup sandbox` adds VS Code (with the Claude and Codex extensions), Chrome and a screen to agent1. See it with
`ssh -L 5901:127.0.0.1:5901 USER@10.98.0.11` and a VNC viewer on `localhost:5901`. VNC listens on the VM only and has no password, so
every user and agent on agent1 sees the screen, and can type on it. Sign in there with sandbox accounts only.

For VS Code's Copilot chat, add a *Custom Endpoint* ([module 5](courses/ai/05-editors.md)) with `http://10.98.0.10:4000/v1/responses`
(OpenAI) or `/v1/messages` (Claude). The key is in `~/.config/sandbox.env`, and changes at every `mklab setup sandbox`.

### The budget

The budget is `SANDBOX_BUDGET` (20 USD per 30 days) for all agents together. A new key doesn't reset it. LiteLLM starts a `30d` period on the first of the month.

## The accounts

You make them yourself: they want your phone, your card and your consent to their terms. Use one mail address for all of
them, a password manager, and two-factor login. **The mailbox is the master key**, since it can reset every password: no
agent gets to read it, and it isn't logged in on agent1.

Never paste a key into a chat or a file in this repository. Type it at `sandbox provider add`.

| Service | The limit to set before you make a key | Source |
|---|---|---|
| **Claude Console** | prepaid credit, auto-reload **off**, and your own monthly spend limit | [limits](https://platform.claude.com/docs/en/api/rate-limits) |
| **OpenAI API** | a project of its own, a monthly spend limit with *Enforce a hard limit* **on** | [projects](https://help.openai.com/en/articles/9186755-managing-projects-in-the-api-platform) |
| **Gemini API** | the free tier, or Prepay with a monthly spend cap on the project | [billing](https://ai.google.dev/gemini-api/docs/billing) |
| **Google account** | one made for this, for AI Studio and Antigravity: a login on agent1 must not lead to your mail | |
| **GitHub** | a private test repository, and for Copilot on agent1 a [fine-grained token](https://github.com/settings/personal-access-tokens/new) with *Copilot Requests* and nothing else: `copilot login --with-token` | |
| **AWS** | the Free plan: no charges, ends after 6 months or when the credit is used. Keep it out of AWS Organizations, which upgrades it | [plans](https://docs.aws.amazon.com/awsaccountbilling/latest/aboutv2/free-tier-plans.html) |
| **AWS, paid** | a spend limit on the project, which pauses everything in it | [spend limit](https://docs.aws.amazon.com/accounts/latest/reference/create-spend-limit.html) |
| **Azure** | the free account, with its spending limit left on. Pay-as-you-go has none | [spending limit](https://learn.microsoft.com/en-us/azure/cost-management-billing/manage/spending-limit) |
| **Google Cloud** | the Free Trial (300 USD, 90 days), not upgraded. New accounts can't use the credit for Gemini | [free trial](https://docs.cloud.google.com/free/docs/free-cloud-features) |

The free periods run from the day you sign up, so open the clouds one at a time, when you are going to use them.
Limits aren't instant: most providers say that spending can pass them a little.

## What this doesn't protect against

- **A login on agent1** (`claude`, `codex`, `copilot`, `agy` with your own account) goes around the gateway. The limit is then
  the plan's, so keep buying of extra usage off. An agent there can use that session and read its token.
- **An agent on your own machine** with your SSH key can log in to keys1. The wall is between agent1 and keys1.
- **The keys lie unencrypted** in a file on keys1 that only root can read. `mklab down sandbox` deletes it; revoke the keys too.
- **Root on agent1** can turn off its firewall. The agents run as your user, who needs a password for sudo: don't give it to them.
- **The Internet is open** from agent1, so an agent can send out what it can read. Put nothing private there.
- **The gateway is a program with holes of its own.** LiteLLM had [several critical ones](https://github.com/BerriAI/litellm/security/advisories)
  in December 2026. That is why nginx lets only a few addresses through, only from agent1. Keep `SANDBOX_LITELLM_IMAGE` current.

## What was tested

On 2026-12-26, without any account: Claude Code and Codex through the gateway against a pretend provider with real prices, where
every call was counted and the next one refused over the budget, also after a new key and a reboot. From agent1: the admin
API, other paths, SSH to keys1, this host and private networks were all refused, and so was a caller's own price or address.
Then with a real Anthropic key: Haiku, Sonnet and Opus answered, also through Claude Code, and a call with caching was charged
exactly by [the price list](https://platform.claude.com/docs/en/about-claude/pricing). Claude Code's own cost figure was nearly
twice as high: it didn't know the newest models' prices. Trust `sandbox status` and the provider's Console.
OpenAI (two models, and Codex) works as well. Gemini's free tier works too, but Gemini 3.8 Flash
took three minutes for one word that day, or timed out; 3.5 Flash-Lite took half a second. `sandbox status` counts free calls at the paid
price. Not tested yet: the price of the providers' own tools (web search).

Claude Code with a window (`claude-sandbox` without `-p`, also with `--bg`, and the VS Code extension) wants credit you have *bought* in the Console.
With only the API credit that came with a Max plan, all three answered "Credit balance is too low", while `claude -p` and the Agent SDK worked.

In VS Code, Copilot's chat, plan mode, inline chat and *Compare models*, and the Codex extension, work through the gateway.

Calls that break off may keep a part of the budget reserved: agents are refused while `sandbox status` shows room.
`sandbox apply` clears it.
