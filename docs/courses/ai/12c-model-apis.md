# 12c. Calling the models from code: APIs and agent SDKs

> **Estimate:** Read: ~15 min | Exercises: ~2.5 h | Total: ~3 h

> The programs were run on 2026-12-26 against Claude and OpenAI, through the [sandbox](../../sandbox.md); the numbers are from that day.
> Batches, hosted agents and Gemini from Python were only read about.

## What this means

An app like ChatGPT or Claude Code is a program that calls a **model API**: text in over HTTPS, text out, and a bill per token. When you call it
yourself you decide everything: which model, what it sees, what form the answer has, what happens when it fails. That is what you want for a script
that sorts tickets every night. For your own daily work, a subscription is cheaper and easier (module 2).

### What it costs

You pay for tokens in and tokens out, and out costs about five times more. USD per million tokens, from
[Anthropic](https://platform.claude.com/docs/en/about-claude/pricing) and [OpenAI](https://developers.openai.com/api/docs/pricing), 2026-12-26:

| Model | In | Out | In, read from the cache |
|---|---|---|---|
| Claude Haiku 5.5 (prompts up to 100,000 tokens) | 0.10 | 0.50 | 0.01 |
| GPT-6 Luna | 0.10 | 0.50 | 0.01 |
| Claude Sonnet 5.6 | 2 | 10 | 0.10 |
| GPT-6.2 Sol | 2 | 10 | 0.10 |
| Claude Opus 5.6 | 4 | 20 | 0.20 |

Between the smallest and the largest is a factor of 40. Most models also *think* before they answer. You pay for that as output, even when you don't see it.

### Seven things every program needs to know

| | Claude (`anthropic`) | OpenAI (`openai`) |
|---|---|---|
| **A first call** | `messages.create(model=, max_tokens=, messages=)` | `responses.create(model=, input=)` |
| **The answer in a fixed form** | `messages.parse(output_format=Class)` | `responses.parse(text_format=Class)` |
| **Streaming**: text as it is written | `messages.stream(...)` | `responses.create(stream=True)` |
| **Tools** | `stop_reason == "tool_use"`, answer with `tool_result` | `function_call` in `output`, answer with `function_call_output` |
| **Caching** a beginning that repeats | you mark it with `cache_control` | automatic for 1,024 tokens or more |
| **Cut off**: the answer was too long | `stop_reason == "max_tokens"` | `status == "incomplete"` |
| **Errors** | `anthropic.APIStatusError` | `openai.APIStatusError` |

Things that surprise people:

- **The model remembers nothing.** Every call sends the whole conversation again, and you pay for it again. (Module 12b.)
- **A cut-off answer is not an error.** You get HTTP 200 and half a sentence. Check the stop reason every time.
- **A right form isn't a right answer.** The schema promises that `severity` is one of three words, not that it is the right one. That is module 12d.
- **Caching works from the beginning, letter for letter.** Put what never changes first and what changes last. A date at the top of the prompt ruins it.
  Writing to the cache costs 1.25 times the normal price, and reading it a tenth or less, so it already pays at the second call.
- **Retries are built in.** Both libraries try again by themselves on overload and network errors. Don't build a loop around them.
- **Batches cost half.** If the answer can wait up to 24 hours, use
  [Claude's](https://platform.claude.com/docs/en/build-with-claude/batch-processing) or [OpenAI's](https://developers.openai.com/api/docs/guides/batch).

### Who runs the loop?

Module 12b showed that an agent is a loop. You can write it, borrow it or rent it:

| | You write | Runs | Examples |
|---|---|---|---|
| **The API** | the loop and the tools | with you | `calls.py tool`, module 12b |
| **An agent SDK** | the tools and the rules | with you | [OpenAI Agents SDK](https://openai.github.io/openai-agents-python/), [Claude Agent SDK](https://code.claude.com/docs/en/agent-sdk/overview) |
| **A hosted agent** | the task and the settings | at the vendor, who also sees the files | [Claude Managed Agents](https://platform.claude.com/docs/en/managed-agents/overview) |

The two SDKs aren't alike. OpenAI's is a small library: it starts with no tools. Claude's is **Claude Code as a library**: unless you say otherwise, it comes
with a shell and file tools. So look at three settings before you start it: `tools` (which of its own it has), `allowed_tools`
(which run without asking) and `setting_sources` (whether it reads `CLAUDE.md`, hooks and settings from the disk).

### Google's way: ADK and Agents CLI

Read in Google's documentation on 2026-12-28, not tried by us.

- **[ADK](https://adk.dev/)** (Agent Development Kit) is Google's agent SDK: open source, for Python, TypeScript, Go, Java and Kotlin, and it takes Claude, OpenAI and Gemma as well as Gemini. What sets it apart is *graph workflows*: you draw the
  steps in code, and choose for each whether an agent, one call to a model, an ordinary `if` or a person does it. That is module 12's design rule as a library.
- **[Agents CLI](https://google.github.io/agents-cli/)** is not an agent. It is a command and seven skills that teach *your* agent (Claude Code, Codex, Antigravity) to build one: make the project, test it, put it on Google Cloud. It also takes LangChain
  and the Claude Agent SDK.

```
uvx google-agents-cli setup                                  # the command, and skills for the agents it finds
agents-cli create my-agent --agent adk_python --prototype    # a project, nothing in the cloud yet
agents-cli run "Is the disk full?"
agents-cli eval run                                          # module 12d, ready-made
agents-cli deploy                                            # from here on it costs money
```

A Gemini key from AI Studio is enough up to `deploy`; after that you need a Google Cloud project, and a spend cap (module 2). Skills are instructions that run as you: read them first, and try it on the lab VM. Worth learning if you
aim for Google's Agentic Architect ([module 22](22-certifications.md)), or your company is on Google Cloud. Otherwise the two SDKs above get you as far. Google's [walkthrough](https://www.youtube.com/watch?v=sxV65DC2gdY)
(December 2026, 9 min) takes one agent all the way.

**And the screen?** With [A2UI](https://a2ui.org/) an agent answers with a form or a card, built from components *you* have approved, instead of a wall of text ([video](https://www.youtube.com/watch?v=gHULwPDLQrI), 21 min).

### The key is money

- One key per purpose, with a spending limit at the vendor, set *before* you use it.
  In Google Cloud an ordinary budget only warns; a *spend cap budget* stops ([module 2](02-plans-and-costs.md)).
- Never in the code, in git, in a chat or on the command line (it ends up in the shell history). In a file with `chmod 600`, or in a secrets manager.
- A key that has been seen by others is used up: revoke it, and make a new one.
- A loop with an error can call the API all night. Limit the number of rounds, and the money.

## Exercises

In `~/ai-course/api`. You need a key: use the [`sandbox` lab](../../sandbox.md), or your own as the folder's `README.md` shows. All of this costs a few cents.

1. **Read** `calls.py`. Find the same function in both classes: what is different, and what is the same?
2. **Run it**: `calls.py claude` and `calls.py openai`. Which calls ended in a way you must handle in a program?
3. **Do the sums.** What did the call `first` cost? And a million of them?
4. **Caching.** Run `calls.py claude cache` twice within five minutes. Then put the time first in `RULES` and run it twice again. What changed, and what would it cost?
5. **A tool of your own.** Add `load()`, which returns the load average from `/proc/loadavg`, to the tools of one vendor. Ask: "Is this machine busy, and is the disk full?"
6. **An agent SDK.** Run `agent_claude.py` and `agent_openai.py`. Could they create the file? Why not? What would you change in `agent_claude.py` so that it could, and
   where would you dare to run that?
7. **Break it.** Use a wrong model name, a wrong key, and `max_tokens=20` together with `form`. What does your program see each time?
8. **Which level?** API, SDK or hosted agent: a nightly job that sorts 500 tickets; an assistant that fixes failing builds; a chatbot for customers.

## How to solve

1. The same: the question, the tool's schema, the loop. Different: Claude wants `max_tokens`, and answers with a list of blocks; OpenAI has a list called `output`, and
   `output_text` as a short cut.
2. Our run:

   | | Claude Haiku 5.5 | GPT-6 Luna |
   |---|---|---|
   | `first` | 0.7 s, 19 tokens in, 51 out | 1.7 s, 15 in, 62 out |
   | `form` | `Mail`, `high`, 45 minutes | the same |
   | `stream` | first text after 1.23 s of 1.52 | after 0.36 s of 1.24 |
   | `tool` | 2 calls to the model | 2 calls |
   | `cache`, second call | 16,202 tokens read, 17 new | 12,616 of 12,619 from the cache |
   | `cut` | `max_tokens`, "1 2 3 4 5 6 7 8 9 10" | `incomplete`, "1 2" |
   | `wrong` | HTTP 403 | HTTP 403 |

   You must handle `cut` and `wrong`. In an earlier run Claude's first text came after 0.53 s: one measurement says little about speed. The 403 is the sandbox's gateway,
   which only lets known models through; directly at the vendor, an unknown model gives 404.
3. For Haiku: (19 × 0.10 + 51 × 0.50) / 1,000,000 = 0.0000274 dollars. A million of them: 27 dollars. The answer is nearly all of the bill.
4. The first time: 16,202 tokens written, then read. Run again within five minutes, and both calls read. With the time first, every *run* has a new beginning, so its first call writes everything again.
   (Within one run the time is the same, so the second call still reads.) Per call: 0.0016 dollars without a cache, 0.0020 to write it, 0.0002 to read it.
5. ```python
   def load():
       return open("/proc/loadavg").read()
   ```

   The schema is an object with no properties: `{"type": "object", "properties": {}, "additionalProperties": False}` (OpenAI also wants `"required": []`). Now there are two tools, so look at
   the *name* before you run anything: `{"disk_free": disk_free, "load": load}[b.name](**b.input)`. The model may ask for both in one answer. Give both results back together.
6. No. Both said that they had no tool for it. That is the best brake there is: **what isn't in the list can't be done**, whatever the prompt says. To allow it: `tools=["Write"]`, and `"Write"` in
   `allowed_tools`. Run that in a VM or container (module 8), not in your home folder.
7. 403 or 404; 401; and with `form` **no error at all**: both libraries gave us `None` instead of an incident. So check for `None` before you use the answer (`parse()` can also raise an
   exception when the JSON is broken). None of the three should be shown to a user as an answer.
8. The tickets: the API with a fixed form, one call each, as a batch if it can wait. The builds: an agent SDK in a container, since it needs a shell and many steps. The chatbot: the API with a few
   safe tools. Hosted agents fit long jobs where you don't want to run machines, and where the vendor may see the data.
