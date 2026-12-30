# Using AI: my practical course

From "I have tried a chatbot" to using AI assistants and coding agents well: Claude,
ChatGPT/Codex, Gemini/Antigravity and GitHub Copilot in the browser, the terminal and VS Code; the files
that steer them; sandboxing; one agent or several; reviewing what they make; local models and the
hardware for them; n8n, CrewAI and browser agents; mail and office programs; and how AI fits into
software delivery (GitHub, GitLab) and service management (ITIL 5). And music, video and games, for fun.

This is my own learning notebook: a hands-on course about **using** AI, not
training models. The main thread is Linux operations, DevOps, SRE and automation;
audio, images, video and games are here for the fun side. Each module has a short
explanation, exercises and worked solutions. I can skip, reorder or repeat modules
as my interests and available tools change.

*This course is an active collaborative project between Claude (Anthropic), Gemini (Google), OpenAI (Codex / ChatGPT), and GitHub Copilot (Microsoft). Each model reviews and verifies the technical accuracy of its own tools, CLI arguments, and steering files.*

**Easier to read as a web site:** the same text with a menu, search and a dark theme is at <https://huleboer.github.io/lab/courses/ai/>. It is built from these files at every push
([how](../../site/build.py)).

Some details were read in vendor documentation on 2026-12-26 and 2026-12-27;
individual modules say what was read and what was actually tried. Read is not the
same as tried: see [Still to try](still-to-try.md). For my own learning, a date is
a reminder of when I checked something, not a promise to keep every page current.
I only need to recheck fast-changing details when I try the feature, hit a problem,
or am about to spend money. The ideas (context, permissions, checks, sandboxes)
change slowly; learn those and look up the rest when needed. When a command fails,
`claude --help`, `copilot help` or `agy --help` may be newer than this notebook.

**GitHub Copilot review (2026-12-27):** Copilot reviewed the curriculum and exercises,
checked Copilot-specific guidance against GitHub and VS Code documentation and the
installed Copilot CLI (1.0.129), added module 3b, and strengthened the capstone.
This was not a rerun of the lab or of exercises requiring a hosted account.

**Claude review (2026-12-27):** Claude read all modules, restored the current open models in module 9 (they had been replaced by
older ones), corrected speech engines and languages in 13 and 19, flags in 4 and the log filter in 16b, and added how to check
credits (module 2) and Norwegian speech and data (module 19). The new parts were read about, not run.

**Codex review (2026-12-27):** Codex reviewed the course structure and the personal
learning route, corrected the overbroad AI Act labelling claim in module 19, and
added a small hands-on comparison of Claude, Gemini and Copilot to module 12d.
The follow-up added Android Studio/`adb`, Proton/Wine/Gamescope/MangoHud, a local
ComfyUI plus ffmpeg workflow, and a short overview of the software developer's
work loop; it also narrowed the Norway face/voice legal statement in module 19.
The course is for my own learning: Linux operations, DevOps,
SRE and automation, plus Android app experiments and bringing older games to
Ubuntu at 4K. This review did not rerun every lab exercise or verify every
fast-changing vendor command.

## Time estimates & Structure

- **Total Course:** 38 modules | **Read:** ~11 hours | **Exercises:** ~94 hours | **Total:** ~104 hours
- **Fast-Track (Operations, DevOps, SRE):** 21 modules | **Read:** ~5 hours | **Exercises:** ~53 hours | **Total:** ~58 hours
- **Reading only (Audiobook mode):** Generate narration with `docs/courses/ai/make-audio.sh`. Playback time depends on the voice and speed; code blocks are omitted.

### Five blocks to dip into

Break the course into manageable steps so you always have a clear finish line in sight:

| Block | Focus | Modules | Read | Exercises | Total |
|---|---|---|---|---|---|
| **Block 1: Foundations & Terminal** | Basics, how a model works, pricing, evidence checks, CLI agents (`claude`, `codex`, `copilot`, `agy`, `aider`), terminal mastery | 1, 1b, 2, 3b, 4, 4b | ~1.4 h | ~15 h | ~16.5 h |
| **Block 2: Steering, Context & Safety** | Steering files (`AGENTS.md`, skills), context hygiene, prompt injection & sandboxes, cybersecurity & review, the languages of operations | 6, 7, 8, 8b, 14, 14b, 15 | ~1.7 h | ~19.5 h | ~21 h |
| **Block 3: Operations, SRE & CI/CD** | Incident response, safe rights, log sanitization, IaC linters, LiteLLM gateway, a resident agent, CI review bots, pipelines, ITIL 5 | 16b, 15b, 16, 16c, 17 | ~1.4 h | ~14.5 h | ~16 h |
| **Block 4: Automation & Agent Building** | Workflows (n8n, CrewAI), coding an agent in Python, model APIs, prompt caching, evaluation | 12, 12b, 12c, 12d, 11 | ~1.2 h | ~10.5 h | ~11.5 h |
| **Block 5: Local Models, Media & Capstone** | Local open models (Ollama, vLLM, Gufo), local or cloud, hardware (also AMD, CPU only and Raspberry Pi), AI on Kubernetes, TTS/voice, games/media, your own capstone | 9, 9b, 10, 10b, 10c, 19, 20, 20b, 21, 22 | ~3 h | ~24.5 h | ~27.5 h |
| *(Optional Extras)* | Browser web apps, phone and tablet, editor UI, browser automation, office apps | 3, 3c, 5, 13, 18 | ~1.7 h | ~10 h | ~11.5 h |
| **Everything** | | **38 modules** | **~11 h** | **~94 h** | **~104 h** |

## Modules

| # | Module | You can afterwards | Read | Lab / Exercises | Total |
|---|---|---|---|---|---|
| 1 | [How it works](01-foundations.md) | explain tokens, context, agents; prompt well; spot made-up answers | 10 min | 1.8 h | ~2 h |
| 1b | [Inside a language model](01b-how-llms-work.md) | explain how a model is made, what tokens, parameters, attention and temperature are, and why it makes things up; no programming, around Karpathy's 3.5-hour video | 15 min | 5 h | ~5¼ h |
| 2 | [Plans and costs](02-plans-and-costs.md) | choose what to pay for, cap it, see what is used and left, and estimate a task | 15 min | 1 h | ~1¼ h |
| 3 | [In the browser](03-web-apps.md) | use Projects, Artifacts, Canvas, Deep Research; build an app without an editor | 17 min | 1.8 h | ~2 h |
| 3b | [Work from evidence](03b-grounded-work.md) | verify sources and numbers, handle missing evidence, choose when to use RAG | 12 min | 1 h | ~1¼ h |
| 3c | [On the phone and tablet](03c-phone.md) | get help through camera and voice on Android and iPhone; know what works in Norwegian; make one-tap shortcuts; follow your agents from the sofa | 13 min | 1.5 h | ~1¾ h |
| 4 | [In the terminal](04-cli-agents.md) | work with Claude Code, Codex, Copilot CLI, Antigravity CLI and Aider; script them | 15 min | 2.5 h | ~3 h |
| 4b | [Really good at the command line](04b-cli-mastery.md) | steer, run in the background, remote control, hooks in all four, tmux and "is it done?"; [full reference](cli-reference.md) | 20 min | 3.5 h | ~4 h |
| 5 | [In the editor](05-editors.md) | plan, review and steer agents in VS Code and Antigravity, step by step with pictures | 40 min | 3 h | ~3.5 h |
| 6 | [Files that steer agents](06-steering-files.md) | write AGENTS.md, CLAUDE.md, skills, custom agents, hooks; add and discover MCP servers | 15 min | 3.5 h | ~4 h |
| 7 | [Context, memory, many agents](07-context-and-agents.md) | keep a session sharp; needle in a haystack; improve the harness, not just the prompt; one agent or many | 15 min | 2.5 h | ~3 h |
| 8 | [Sandboxing and security](08-sandboxing.md) | let an agent work alone without betting your machine on it; know the attacks of 2026 | 17 min | 2.5 h | ~3 h |
| 8b | [AI in cybersecurity](08b-cybersecurity.md) | triage network alerts, interpret Trivy and Semgrep findings, review integrity checks; know the AI scanners; when the attacker is an agent | 20 min | 3.5 h | ~4 h |
| 9 | [Local models](09-local-models.md) | run Ollama and llama.cpp; know the current open models (Qwen, Gemma, Mistral, DeepSeek), and Gufo for AMD; find out why a local model answers worse than it should | 18 min | 2.2 h | ~2½ h |
| 9b | [Local or cloud?](09b-local-or-cloud.md) | say where the model runs and where your text goes; choose between your own machine, ChatGPT, Claude, Google and an API, for each job | 15 min | 1.5 h | ~1¾ h |
| 10 | [Hardware](10-hardware.md) | say what a model needs and how fast it will be; choose, specify and set up CPU, NVIDIA, AMD, Intel and Apple; judge a GPU, CPU or ready-made machine; put each job on the right machine; share a GPU between VMs | 42 min | 4 h | ~4¾ h |
| 10b | [AI on Kubernetes](10b-kubernetes.md) | ask for GPUs (DRA), queue jobs (Kueue), serve a model and scale on the right number, cage an agent; all without a GPU | 20 min | 3.5 h | ~4 h |
| 10c | [AMD, CPU only, and Raspberry Pi](10c-amd-cpu-pi.md) | run models without an NVIDIA card: ROCm or Vulkan, the right number of threads, what a Pi can and can't do | 15 min | 2 h | ~2¼ h |
| 11 | [Hugging Face, PyTorch, CUDA](11-python-and-cuda.md) | know what the pieces are, and use a model from Python | 12 min | 1.8 h | ~2 h |
| 12 | [n8n and CrewAI](12-automation.md) | build an AI workflow, and a crew of agents in Python | 20 min | 2.5 h | ~3 h |
| 12b | [Build an agent yourself](12b-build-an-agent.md) | write the loop, the tools and the brakes in plain Python | 12 min | 1.8 h | ~2 h |
| 12c | [Calling the models from code](12c-model-apis.md) | use Claude and OpenAI APIs: tools, structured outputs, prompt caching, cost; agent SDKs | 15 min | 2.5 h | ~3 h |
| 12d | [Is it good enough?](12d-evaluation.md) | test models and prompts against each other, and choose by quality and price; let an agent raise the score without fooling you | 14 min | 1.8 h | ~2 h |
| 13 | [In the browser & desktop](13-browser-agents.md) | use browser & desktop agents, voice access vs computer use, control apps (Teams, WhatsApp, Chrome, PDF) | 15 min | 1.8 h | ~2 h |
| 14 | [Working well, and vibe coding](14-working-well.md) | get reliable results; know when vibe coding is fine | 20 min | 3 h | ~3.5 h |
| 14b | [Python, Go, C++, Bash and Ansible](14b-languages.md) | choose the language by its checks; know what linters find and what only tests find; stop text from becoming a command | 13 min | 2.5 h | ~2¾ h |
| 15 | [Reviewing what the AI made](15-reviewing-ai-code.md) | get useful summaries from agents, and review at your own level | 12 min | 1.8 h | ~2 h |
| 15b | [Automatic and interactive review](15b-automatic-review.md) | have Copilot, Claude, Gemini, Codex or Duo review on GitHub and GitLab, and go through a change with an agent | 19 min | 2.5 h | ~3 h |
| 16 | [AI in the SDLC](16-sdlc.md) | use agents from issue to production, on GitHub and GitLab; let one work on a schedule behind a fence | 15 min | 3 h | ~3¼ h |
| 16b | [Operations, DevOps, SRE](16b-operations.md) | investigate incidents, safe rights, log sanitization, IaC linters, LiteLLM gateway, a resident agent (Hermes), run AI as a service | 22 min | 4.5 h | ~5 h |
| 16c | [CI/CD, and the rest of GitHub](16c-cicd-github.md) | have an agent write a pipeline that can be red; lock actions, roll out without giving away the key; rulesets, environments, `gh`, GitLab | 15 min | 2.5 h | ~2¾ h |
| 17 | [ITIL 5 and governance](17-itil-and-governance.md) | place AI in service management; know the rules that apply | 12 min | 1.8 h | ~2 h |
| 18 | [Mail, calendar, documents](18-office-apps.md) | use Gemini in Workspace and Copilot in Microsoft 365 | 16 min | 1.8 h | ~2 h |
| 19 | [Voice, audio, music, video](19-music-images-video.md) | talk to AI hands-free, voice access setup (Windows, Android, Linux), speech and data in Norwegian, turn text to audio, make songs and video | 25 min | 2.3 h | ~2¾ h |
| 20 | [Games, new and old](20-games.md) | make a game with an agent; modernize an old one the right way | 15 min | 3.5 h | ~4 h |
| 20b | [Apps, and a swarm of testers](20b-apps.md) | plan a phone app; let several agents test at once | 12 min | 1.8 h | ~2 h |
| 21 | [Capstone and cheat sheet](21-capstone.md) | do it all once, end to end; find your way in tools not covered | 10 min | 3.8 h | ~4 h |
| 22 | [Certifications](22-certifications.md) | pick one that says something about use; see how much of each exam the course covers | 14 min | 20 min | ~½ h |
| | **Total, 38 modules** | | **~11 h** | **~94 h** | **~104 h** |

**Only reading: about 11 hours. With all the exercises: about 104 hours**, or 21 weeks at 5 hours a week. The totals add up the unrounded
reading and exercise times.

**[Still to try](still-to-try.md)** is a checklist of what was not tested when the course was written (everything that needs
a login or a GPU: the cloud tools, VS Code, Gmail, Outlook), of cloud topics that are
missing and the access needed to write them, and of the certifications to look into.

**[Videos](videos.md)** lists the few talks and videos from 2026 that are worth the time (vendors, KubeCon, DevConf, FOSDEM, podcasts), and which module they belong to.

**My route:** Start with 1, 3b and 14, then focus on the work I already know:
Linux and terminal agents (4, 4b), steering and safety (6, 8), operations (16b),
automation and building agents (12, 12b, 12c, 12d), then local models (9, 10) and AI on Kubernetes (10b).
When I wonder whether something should run at home or in the cloud: 9b. For a machine without an NVIDIA card: 10c.
For the tools I write and the pipelines around them: 14b and 16c.
Use 8b, 15b, 16 and 17 when I want the security, review, delivery and governance
depth. Finish with 21 using a home lab or automation project. For the fun track,
do 19 for voice, audio, music and video, then 20 or 20b if I feel like making a
game or app. Module 20b is the Android app path; module 20 is the old-game path,
with Ubuntu compatibility and 4K as goals. The browser, phone and office modules (3, 3c, 5,
13, 18) are there when useful.

When comparing Claude, Gemini and Copilot, I can give each the same small task
and inputs, then keep a private note of what happened. A useful note is just:
date and tool/model, task, what it got right or wrong, how much steering I did,
and whether I would use it again. No need to turn that into a formal benchmark.

The route above is the default for me. If I want a different session, I can pick
one small module instead: browser tools (3), editors (5), app and mail workflows
(13, 18), or the creative track (19, 20, 20b). I don't need to finish every
module in order.

## Tracking progress & Countdown (`course`)

The repository includes a dedicated CLI tracker (`course`) that handles progress and Anki cards so you can see your countdown at every step:

```bash
# 1. Initialize your private progress directory (done once):
course init ~/progress

# 2. Start the course and find the next step:
course next ai

# 3. Mark an exercise after doing it:
course done ai 3b.1 -m "verified the current policy"

# 4. Show progress totals, or individual exercises:
course
course show ai
```

Two tools are recommended for going through the course, besides `course` in this repo:

- **[Obsidian](https://obsidian.md/download)** to read it, tick the exercises and write your own notes.
- **[Anki](https://apps.ankiweb.net/)** to remember it: `course anki ai` makes cards of the exercises and solutions.

## The lab

One Ubuntu VM with everything installed, and the exercise projects in `~/ai-course`:

```
mklab up ai              # about half an hour the first time
mklab info ai            # addresses and URLs
mklab ssh ai ai1
```

If the VM exists but is off, start it: `virsh -c qemu:///system start <name>` (`virsh -c qemu:///system list --all` shows the name).

Needs about 10 GB of RAM and 28 GB of disk while it runs; see [docs/labs.md](../../labs.md).
The VM also limits what local commands can change. It does not isolate credentials,
network access or cloud permissions you give the agent. Use test accounts and
synthetic data; rebuild the VM if needed (`mklab down ai`, `mklab up ai`).

You need accounts for the cloud tools. Start without paying and add access only
for the exercises you choose:

- **Free**: GitHub Copilot Free, a Google account (Gemini and Antigravity), Claude Free and
  ChatGPT Free (web and apps).
- **One paid month**: Claude Pro (US$20), for Claude Code, or ChatGPT Plus (US$20), for Codex.
  Or run Claude Code on a local
  model (module 9): free, good enough to learn the mechanics, not to do real work.
- **Separate access**: model API exercises and workplace integrations may require
  an API budget or an eligible tenant; neither is included by default in the plans above.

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

## Audio and video: listen or watch instead of reading

Reading hours of technical documentation on a screen causes fatigue, especially if you have a physical injury or prefer learning by listening. Here are the three ways to turn this course into audio or video:

**Hear and see how it turns out:** [podcast (Norwegian, 16 min) and video (English, 18 min) of module 16b](https://github.com/huleboer/lab/releases/tag/ai-course-media-2026-12-27),
made with the recipes below.

### Duration, file size, cost, and credits estimates

| Format | Per Module | Entire Course (38 modules) | Open / Free Cost | Cloud API Cost | Typical Size |
|---|---|---|---|---|---|
| **MP3 Audiobook (`make-audio.sh`)** | 5–25 min (4–20k chars), the hardware module ~50 | ~6.5 hours (~340k chars) | `edge-tts` (online) or Kokoro (local) | per character or plan | 2–9 MB / module (~140 MB total) |
| **Podcast (Gemini Notebook, Deep Dive)** | about 15 min | ~8 hours (or ~1.5 h grouped by block) | Google account, subject to limits | model and voice usage if generated separately | ~11 MB / episode |
| **Video with Slides (`make-video.py`)** | as the MP3 | ~6.5 hours | local slides + audio | per video minute or plan | ~20 MB for 18 min (~450 MB total) |

Estimated from the modules made so far (December 2026), not provider quotes. The free speech service can be slow: count on hours for all modules. For paid speech or video,
multiply the measured character count or duration by the provider's current rate and
check its minimums and quotas. GitHub AI Credits do not pay for other providers' APIs.

### 1. Batch MP3 Audiobooks (`make-audio.sh`)

Use `make-audio.sh` to strip Markdown formatting and generate MP3s via
[`edge-tts`](https://github.com/rany2/edge-tts). It sends the text to Microsoft's online
speech service; use only text you can share with it.

1. **Prerequisite:** Install `edge-tts`:
   ```bash
   uv tool install edge-tts
   ```
2. **Convert all modules in one run:**
   ```bash
   docs/courses/ai/make-audio.sh
   ```
   All generated files are saved to `docs/courses/ai/audio/*.mp3` (ignored by git).
3. **Convert a single module or certification guide:**
   ```bash
   # A specific course module:
   docs/courses/ai/make-audio.sh 16b-operations.md

   # Or any certification study guide:
   docs/courses/ai/make-audio.sh docs/certs/rhcsa.md
   ```
4. **Change the voice or language:**
   The default voice is `en-US-GuyNeural`. Change it via `AI_VOICE`:
   ```bash
   AI_VOICE="en-US-JennyNeural" docs/courses/ai/make-audio.sh 01-foundations.md
   # For Norwegian text:
   AI_VOICE="nb-NO-FinnNeural" docs/courses/ai/make-audio.sh notater.md
   ```
   Play with `mpv docs/courses/ai/audio/*.mp3` or transfer the folder to your phone or audio player.

### 2. Conversational Podcasts (Gemini Notebook, formerly NotebookLM)

If you prefer an engaging two-person discussion instead of a straight narrator:

1. Open **[Gemini Notebook](https://notebooklm.google.com)** with a Google account, and create a new notebook.
2. Add the module as a source: upload the file, or paste its *raw* address on GitHub under **Websites**.
3. In the **Studio** panel, choose **Audio Overview**: format *Deep Dive*, the language (Norwegian works), the length, and what the hosts should
   concentrate on. The dialog shows what you have used and an estimate of what this one will use.
4. Generate. It takes some minutes; you can close the page.
5. The three dots by the finished episode have **Download** (`.m4a`).

The hosts are AI, and so is what they say: they can be wrong about the module. Use it for an overview, not as the answer.

### 3. Video with Slides and Narration

To watch the course as a video presentation with on-screen text and synchronized voiceover:

1. **Option A: slides and narrator with [`make-video.py`](make-video.py)** (Marp, `edge-tts`, `ffmpeg`):
   ```bash
   docs/courses/ai/make-video.py docs/courses/ai/16b-operations.md 16b.mp4 --slides-only   # look at the slides first
   docs/courses/ai/make-video.py docs/courses/ai/16b-operations.md 16b.mp4
   ```
   It divides long sections over several slides and makes one piece of speech per slide, so picture and voice follow each other. If the speech
   service stops answering, run it again: it goes on where it was.
2. **Option B: AI Talking Head / Presenter:**
   Take an image of an instructor or presenter and feed the generated MP3 into an avatar service such as **Hedra** (hosted, paid) to produce a realistic speaking presenter video.

## Checking your work

This prints PASS/FAIL for checks the lab can automate. It checks local files and
services, including a synthetic POST to the local n8n triage exercise. Check
source quality and the other exercises yourself using the solutions and rubrics.

```
mklab ssh ai ai1 'bash -s' < docs/courses/ai/verify.sh
```

## Do you know AI now? A checklist

You can say yes when you can, without looking it up:

- [ ] explain why the model "forgot" something, and what to do about it
- [ ] say what a month of your use costs, what is left, and where the cap is set
- [ ] get a plan from an agent, reject half of it, and have the rest built and tested
- [ ] write an `AGENTS.md` that changes what an agent does, and a skill it uses by itself
- [ ] turn a rule that must never be broken into a hook or a deny rule instead of a sentence
- [ ] name what your sandbox does *not* protect
- [ ] say when three agents are worse than one
- [ ] run a model locally, and say what it is good enough for
- [ ] show how a hidden text in a document can take over an agent, and how to limit the damage
- [ ] review AI-written code or text and find the error in it
- [ ] verify a claim and a calculation against their sources, and tell when evidence is missing
- [ ] compare AI with a simple baseline using held-out cases, then decide when to fall back to a person
