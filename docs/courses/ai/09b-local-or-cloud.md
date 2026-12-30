# 9b. Local or cloud?

> **Estimate:** Read: ~15 min | Exercises: ~1.5 h | Total: ~1¾ h

[Module 9](09-local-models.md) shows how to run a model yourself, and [module 2](02-plans-and-costs.md) what the cloud costs. This one is about choosing between them.

**The short answer:** use the cloud for what is *difficult*, local for what is *private, simple and frequent, or must work without a network*. Most people who run local models
use both.

## What this means

### The same thing, in two places

A language model is a large file of numbers and a program that calculates with it ([module 1b](01b-how-llms-work.md)). That is true of both. The difference is whose machine does the arithmetic.

```
Cloud:   you -> app or agent -> Internet -> the vendor's data centre: a very large model on many GPUs -> answer
Local:   you -> app or agent -> Ollama or llama.cpp on your own machine: a smaller model            -> answer
```

| | In the cloud | Local |
|---|---|---|
| Where the model file is | at the vendor; you can't download Claude, or the models behind ChatGPT | on your disk |
| Where your text goes | to the vendor, over an encrypted connection. They must be able to read it to answer | nowhere, *if* the model, the app and its tools are all local |
| What limits you | the plan's limit, or the bill | memory (which models) and memory speed (how fast) |
| Several users at once | the vendor's problem | yours: they share one machine |
| New versions | arrive by themselves, and old ones are retired | nothing changes until you change it |
| When it breaks | you wait | you repair |

Two things people often believe:

- **"A local model learns from me."** No. Neither kind changes while you talk to it. What looks like memory is text that the app saves and sends again ([module 7](07-context-and-agents.md)).
- **"A local model knows less because it is offline."** It knows less because it is smaller. Neither has today's news without a search tool.

### ChatGPT is more than a model

This causes most of the confusion. What you use has three layers, and each of them can be in a different place:

| Layer | Cloud example | Local example |
|---|---|---|
| **The app**: window, history, login | chatgpt.com, claude.ai, the Gemini app | Open WebUI, LM Studio |
| **The tools**: web search, files, running code, memory | built in | you connect them yourself |
| **The model** | GPT, Claude, Gemini | Qwen, Gemma, Mistral |

So `ollama run` isn't a small ChatGPT: it is only the bottom layer. Some of the disappointment with local models is about missing tools, not the model. And the layers can be mixed:

| You run | The program is | The model is | Does your text leave the house? |
|---|---|---|---|
| Claude Code, Codex, `agy` in the terminal | local | **in the cloud** | yes: the files it reads and the output of commands |
| the same, pointed at Ollama ([module 9](09-local-models.md#connecting-the-agents)) | local | local | not to the model. The program itself may still contact its maker |
| Ollama with a `:cloud` model | local | **in the cloud** | yes |
| Open WebUI at home with an API key from OpenAI | local | **in the cloud** | yes |
| Open WebUI and Ollama, with web search on | local | local | the search words do |
| n8n on your server, calling Gemini | local | **in the cloud** | yes, what the workflow sends |

**The question to ask is always: where does the model run, and what else does the program contact?** Not: where is the program installed?

### Three kinds of cloud

| | What it is | Examples | For |
|---|---|---|---|
| **A finished app** | you log in and write; fixed price | ChatGPT, Claude, Gemini, Gemini Notebook | a person at a keyboard |
| **An API** | your program sends text and gets text; you pay per token | OpenAI, Anthropic, Gemini API; the same through Google Cloud, AWS, Azure | scripts, n8n, your own services |
| **A rented GPU** | an empty machine with a card, by the hour; you install the model | RunPod, Vast.ai, the large clouds | trying an open model that is too big for you |

The third is in between: *your* model on *somebody else's* machine. You can also buy open models as an API, so "open model" doesn't mean "local".

**Google** is confusing because everything is called Gemini. *The Gemini app* is the chat. *Gemini in Workspace* sits in Gmail and Docs. *AI Studio and the Gemini API* are for trying and programming
with a key. *Google Cloud's agent platform* (once Vertex AI) is the same for companies, with access control and invoices. *Gemini Notebook* (once NotebookLM) answers from documents you upload. All of those run at Google.
**Gemma** is Google's open model, the one you can run at home. ([Module 2](02-plans-and-costs.md) says what is paid where.)

### What happens to my text in the cloud?

It depends on the *agreement*, not only on the company. Read 2026-12-31:

| Service | Used for training? | Kept |
|---|---|---|
| [OpenAI's API](https://developers.openai.com/api/docs/guides/your-data) | no, unless you turn it on | logs up to 30 days, as a rule; some functions store until you delete |
| [Anthropic's API](https://privacy.claude.com/en/articles/7996866-how-long-do-you-store-my-organization-s-data) | governed by the commercial terms | deleted within 30 days, with exceptions such as text flagged for breaking the rules (up to 2 years) |
| [Gemini API](https://aistudio.google.com/docs/terms), paid | no | for a limited time, to detect misuse |
| Gemini API, unpaid | **yes, and people may read it.** In the EEA (Norway too), Switzerland and the UK the terms for paid use apply also to the free use | see the terms |
| Personal chat plans | a setting: look for it ([module 2](02-plans-and-costs.md#is-my-data-used-for-training)) | until you delete, and somewhat longer |

"Not used for training" isn't the same as "not stored". For personal data at work you also need a data processing agreement and your employer's yes ([module 17](17-itil-and-governance.md)).

**Local isn't automatically safe either.** Ollama has no login, the history lies unencrypted on your disk, nobody but you installs the updates, and an agent with a local model can delete files just as well as
one in the cloud ([module 8](08-sandboxing.md)).

### Which one for what?

| Job | Start with | Why |
|---|---|---|
| Coding agent on a real project | **cloud** | many steps after each other: small errors add up, and the long context is slow at home |
| A hard question, a plan, a long text | **cloud** | quality decides |
| Deep research with web search | **cloud** | the tools are ready |
| Pictures and video, now and then | **cloud** | good ones need a large card |
| Pictures, many, with your own set-up | local, with a 16 GB card or more | no price per picture ([module 19](19-music-images-video.md)) |
| Health, personnel, customers' data | **local**, or a cloud service your employer has approved | the agreement decides, not the technology |
| Logs with names and addresses | **local** to clean them, then perhaps cloud | a small model or plain rules can do it ([module 16b](16b-operations.md)); check that it found them all |
| Sorting thousands of mails or tickets | **local**, or the cheapest cloud model | simple and frequent; can take all night |
| Speech to text | **local** | small models are good, and recordings are private |
| Search in your own notes | **local** | embeddings are light, also for a CPU ([module 11](11-python-and-cuda.md)) |
| Voice control at home | **local** | works when the Internet is down |
| On a plane, in a cabin, on a closed network | **local** | nothing else works |
| Learning how it works | **local** | you can see and break all of it |

### Five questions, in this order

1. **May the text leave the house?** No: local, and you are finished. Not sure: ask whoever owns the data.
2. **Must it work without a network?** Yes: local.
3. **Is a small model good enough?** Test with ten real examples ([module 12d](12d-evaluation.md)). No: cloud.
4. **Is it fast enough on what you have?** ([Module 10](10-hardware.md), or [10c](10c-amd-cpu-pi.md) without an NVIDIA card.) No: cloud.
5. **Do you want to run it?** Updates, disk, noise, and repairs on a Sunday. No: cloud.

Five times "yes, local is fine" means local. Otherwise the cloud is the reasonable choice, and there is nothing second-rate about it.

### Is local cheaper?

Rarely. An example with electricity only: a card that writes 35 tokens per second, in a machine that draws 400 W, needs 1,000,000 ÷ 35 ≈ 28,600 seconds, or 8 hours, for a million tokens. That is 3.2 kWh:
about 5 kroner at 1.50 per kWh. The smallest Claude model costs $0.50 for the same million out ([module 2](02-plans-and-costs.md)), which is also about 5 kroner. And you haven't paid for the card yet.

Reading is much faster than writing on a card, and serving many requests at once changes the sum in favour of local. So does a machine that you already own and that is on anyway. But buy hardware for privacy, independence and
learning, not to save money.

### Both at once

The usual set-up for somebody who likes to tinker:

- **A subscription** for the difficult work and the coding agent.
- **Ollama on the machine with the most suitable memory** for private text, sorting, speech and search.
- **One address in front**: a LiteLLM gateway ([module 16b](16b-operations.md)) gives each model a name, so a script can switch by changing one word.

Decide in advance *which kinds of data* go where, and write it down. "The local one gave a poor answer, so I pasted it into ChatGPT" is how private text gets out. An automatic fallback from local to cloud does the same without asking you.

## Exercises

1. **Where is the model?** List the AI programs you use, also on the phone. For each: where does the program run, where does the model run, and what is sent? Which one surprised you?
2. **Pull the plug.** Load a local model (`ollama run`), then turn off the network. Does it still answer? Try your cloud agent as well. Then ask the local one about something from last week.
3. **The same five tasks.** Choose five real tasks without private content: one to summarize, one to sort, one to translate, one to explain an error, one hard one. Give them to a local model and to a cloud model. Note for each: right or wrong,
   seconds, and whether you would *notice* the difference in daily use.
4. **Put it in its place.** Local, cloud, or both? Give the reason in one sentence: a) summarize the minutes of a meeting about a named employee, b) port a 20,000-line program, c) sort 50,000 support tickets by topic,
   d) a doorbell that says "a parcel has arrived", e) plan a holiday, f) explain a stack trace with customer names in it.
5. **Your own rule.** Write at most ten lines: what may go to which service, what stays at home, and what never goes into any AI. Put it where you will see it.

## How to solve

1. The usual surprises: the terminal agents are local programs with the model in the cloud, and a phone does both, with small jobs on the device and the rest sent away. If you can't find out where the model runs, assume the cloud.
2. The local one answers without a network; that is also the proof that it really is local. If it fails, you probably chose a `:cloud` model. The cloud agent starts, but can't answer. About last week the local one either says that it doesn't know, or
   makes something up: it has no search.
3. Typical result: little difference in sorting, translating to English and short summaries; a clear one in the hard task, and often in Norwegian. The tasks where you *don't* notice the difference are the candidates for local. Five tasks are an impression, not a
   measurement: [module 12d](12d-evaluation.md) does it properly.
4. a) Local, or a service the employer has approved: personal data. b) Cloud: hard, and many steps. c) Local or the cheapest cloud model: simple, frequent, no hurry. Is there personal data in the tickets? Then question 1 decides.
   d) Local: small, and should work without the Internet. e) Cloud: needs search, and is hardly secret. f) Both: replace the names first, *look* at the result, then send it to the best model.
5. A good rule names kinds of data, not products: "Passwords and keys: never, anywhere. Customer data: only the approved service. My own notes: local. Public code: anything." If it needs exceptions every day, it is too strict, and you will stop following it.
