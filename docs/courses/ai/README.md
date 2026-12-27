# Using AI: a practical course

From "I have tried a chatbot" to using AI assistants and coding agents well: Claude,
ChatGPT/Codex, Gemini/Antigravity and GitHub Copilot in the browser, the terminal and VS Code; the files
that steer them; sandboxing; one agent or several; reviewing what they make; local models and the
hardware for them; n8n, CrewAI and browser agents; mail and office programs; and how AI fits into
software delivery (GitHub, GitLab) and service management (ITIL 5). And music, video and games, for fun.

The course is about **use**, not about training models. Each module has a short
explanation, exercises you do for real, and solutions.

**Everything here was checked against the vendors' own pages on 2026-12-26** unless a line
says otherwise (module 15b, the Antigravity part of 7 and the model table in 9: 2026-12-27). Read is not the same as tried: see [Still to try](still-to-try.md). This field changes monthly: prices, model names and menu labels above all.
The ideas (context, permissions, checks, sandboxes) change slowly: learn those, look the
rest up. When a command fails, `claude --help`, `copilot help`, `agy --help` win over this text.

## Modules

| # | Module | You can afterwards | Time |
|---|---|---|---|
| 1 | [How it works](01-foundations.md) | explain tokens, context, agents; prompt well; spot made-up answers | 2 h |
| 2 | [Plans and costs](02-plans-and-costs.md) | choose what to pay for, and cap it | 1 h |
| 3 | [In the browser](03-web-apps.md) | use Projects, Artifacts, Canvas, Deep Research; build an app without an editor | 2 h |
| 4 | [In the terminal](04-cli-agents.md) | work with Claude Code, Codex, Copilot CLI and Antigravity CLI; script them | 3 h |
| 4b | [Really good at the command line](04b-cli-mastery.md) | steer, run in the background, remote control, hooks in all four, tmux and "is it done?"; [full reference](cli-reference.md) | 4 h |
| 5 | [In the editor](05-editors.md) | plan, review and steer agents in VS Code and Antigravity | 3 h |
| 6 | [Files that steer agents](06-steering-files.md) | write AGENTS.md, CLAUDE.md, skills, custom agents, hooks; add MCP servers | 4 h |
| 7 | [Context, memory, many agents](07-context-and-agents.md) | keep a session sharp; improve the harness, not just the prompt; decide between one agent and several; run a swarm in Antigravity | 3 h |
| 8 | [Sandboxing and security](08-sandboxing.md) | let an agent work alone without betting your machine on it | 3 h |
| 9 | [Local models](09-local-models.md) | run Ollama and llama.cpp, and point agents at them; know the current open models, and Gufo for AMD | 2 h |
| 10 | [Hardware](10-hardware.md) | say what a model needs and how fast it will be; NVIDIA, AMD, Intel, Apple; share a GPU between VMs | 2 h |
| 11 | [Hugging Face, PyTorch, CUDA](11-python-and-cuda.md) | know what the pieces are, and use a model from Python | 2 h |
| 12 | [n8n and CrewAI](12-automation.md) | build an AI workflow, and a crew of agents in Python | 3 h |
| 12b | [Build an agent yourself](12b-build-an-agent.md) | write the loop, the tools and the brakes in plain Python | 2 h |
| 12c | [Calling the models from code](12c-model-apis.md) | use the Claude and OpenAI APIs: tools, fixed forms, caching, cost; agent SDKs | 3 h |
| 12d | [Is it good enough?](12d-evaluation.md) | test models and prompts against each other, and choose by quality and price | 2 h |
| 13 | [AI in the browser](13-browser-agents.md) | use browser agents safely, and turn them into scripts | 2 h |
| 14 | [Working well, and vibe coding](14-working-well.md) | get reliable results; know when vibe coding is fine | 3 h |
| 15 | [Reviewing what the AI made](15-reviewing-ai-code.md) | get useful summaries from agents, and review at your own level | 2 h |
| 15b | [Automatic and interactive review](15b-automatic-review.md) | have Copilot, Claude, Gemini, Codex or Duo review on GitHub and GitLab, and go through a change with an agent | 3 h |
| 16 | [AI in the SDLC](16-sdlc.md) | use agents from issue to production, on GitHub and GitLab | 3 h |
| 16b | [Operations, DevOps, SRE](16b-operations.md) | investigate incidents, give an agent safe access, automate, run AI as a service | 4 h |
| 17 | [ITIL 5 and governance](17-itil-and-governance.md) | place AI in service management; know the rules that apply | 2 h |
| 18 | [Mail, calendar, documents](18-office-apps.md) | use Gemini in Workspace and Copilot in Microsoft 365 | 2 h |
| 19 | [Songs, images, video](19-music-images-video.md) | make them, and know where the limits go | 2 h |
| 20 | [Games, new and old](20-games.md) | make a game with an agent; modernize an old one the right way | 4 h |
| 20b | [Apps, and a swarm of testers](20b-apps.md) | plan a phone app; let several agents test at once | 2 h |
| 21 | [Capstone and cheat sheet](21-capstone.md) | do it all once, end to end; find your way in tools not covered | 4 h |
| 22 | [Certifications](22-certifications.md) | pick one that says something about use | ½ h |

**[Still to try](still-to-try.md)** is a checklist of what was not tested when the course was written (everything that needs
a login or a GPU: the cloud tools, VS Code, Gmail, Outlook), of cloud topics that are
missing and the access needed to write them, and of the certifications to look into.

In a hurry: 1, 2, 4, 6, 8, 14 and 15 are the core. No programming: 1, 2, 3, 8, 13, 18 and 19.
**Operations, DevOps or SRE**: 1, 2, 4, 4b, 6, 8, **16b**, 12, 12b, 12c, 12d, 9, 10, 15b, 16, 17; then the rest as you like.

## Read, tick and remember

Two tools are recommended for going through the course, besides `course` in this repo, which keeps track of what you have read, done and passed in the lab:

- **[Obsidian](https://obsidian.md/download)** to read it, tick the exercises and write your own notes.
- **[Anki](https://apps.ankiweb.net/)** to remember it: `course anki ai` makes cards of the exercises and solutions.

```
course next ai
```

How to set it up, with a private backup in git: [Keeping track, and remembering](../../progress.md).

## The lab

One Ubuntu VM with everything installed, and the exercise projects in `~/ai-course`:

```
mklab up ai              # about half an hour the first time
mklab info ai            # addresses and URLs
mklab ssh ai ai1
```

If the VM exists but is off, start it: `virsh -c qemu:///system start <name>` (`virsh -c qemu:///system list --all` shows the name).

Needs about 10 GB of RAM and 28 GB of disk while it runs; see [docs/labs.md](../../labs.md).
The VM is not only convenient: it is the outer sandbox. Agents run commands, and in here
the worst they can do is ruin a VM you can rebuild (`mklab down ai`, `mklab up ai`).

You need accounts for the cloud tools. The cheapest way through the course:

- **Free**: GitHub Copilot Free, a Google account (Gemini and Antigravity), Claude Free and
  ChatGPT Free (web and apps).
- **One paid month**: Claude Pro (US$20), for Claude Code, or ChatGPT Plus (US$20), for Codex.
  Or run Claude Code on a local
  model (module 9): free, good enough to learn the mechanics, not to do real work.

Log in on the VM (each prints a URL or a code to use in the browser on your own machine):

```
claude            # then /login
copilot login
codex login --device-auth
agy
gh auth login     # for the GitHub exercises
```

A login leaves a token on the VM. `mklab down ai` deletes it with the VM; also revoke it in the
account's settings if you lend the machine to anybody.

## Checking your work

Many exercises leave a file behind. This prints PASS/FAIL for each, and changes nothing:

```
mklab ssh ai ai1 'bash -s' < docs/courses/ai/verify.sh
```

## Do you know AI now? A checklist

You can say yes when you can, without looking it up:

- [ ] explain why the model "forgot" something, and what to do about it
- [ ] say what a month of your use costs, and where the cap is set
- [ ] get a plan from an agent, reject half of it, and have the rest built and tested
- [ ] write an `AGENTS.md` that changes what an agent does, and a skill it uses by itself
- [ ] turn a rule that must never be broken into a hook or a deny rule instead of a sentence
- [ ] name what your sandbox does *not* protect
- [ ] say when three agents are worse than one
- [ ] run a model locally, and say what it is good enough for
- [ ] show how a hidden text in a document can take over an agent, and how to limit the damage
- [ ] review AI-written code or text and find the error in it
