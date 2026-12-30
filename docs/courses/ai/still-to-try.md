# Still to try: what nobody has tested here yet

The lab parts of this course were run for real (sandboxes, local models, n8n, CrewAI, PyTorch, Playwright, the hooks,
the home-made agent, the incident, the SSH key that can only look). The parts
below were **not**: they need your login, your money or hardware the lab doesn't have. They are written from the
vendors' own pages, read on 2026-12-26. So menus, names and limits may differ from the text.

Tick them off as you go. When something is different, correct the module: that is what the list is for.

The [Copilot curriculum review](README.md) checked documentation and local CLI
help, not the hosted features on this list. Module 3b has a self-contained source
packet and answer key; no hosted account is needed to check the answers by hand.

## Needs a login

**Browser** ([module 3](03-web-apps.md))

- [x] Claude: a Project with files and an instruction, and an Artifact that was changed afterwards (2026-12-28)
- [ ] Claude: publish an Artifact and take it down again
- [x] ChatGPT: a Project with files and an instruction (2026-12-28)
- [ ] ChatGPT: *Sites*
- [x] Gemini: an app in **Canvas**, changed, broken and repaired with *Fix error*; a notebook with sources, citations and audio (2026-12-28)
- [ ] Gemini: change a Canvas app by *selecting* a part
- [ ] Deep Research in one of them, with five of the sources opened

**Terminal** ([module 4](04-cli-agents.md))

- [x] `claude`: plan mode and `/context` ([module 7](07-context-and-agents.md)), run without the screen (`claude -p`) with Sonnet
      through the [sandbox](../../sandbox.md). In plan mode it read and tested, and wrote only its plan. An almost empty project
      took 16,000 tokens before the first question, most of it Claude Code's own tools
- [ ] `claude`: log in with a plan, and change the permission mode with `Shift+Tab`
- [ ] `codex`: log in. Only run here with a local model
- [x] `copilot`: log in, with a token that has only the *Copilot Requests* permission (`copilot login --with-token`), and `copilot -p`
- [x] `agy`: log in, and `agy -p`. Without the screen it can't ask: a tool that needs a yes is refused, and the answer is **empty**
      with status `SUCCESS`. Allow the command in the settings, or use `--dangerously-skip-permissions` in a sandbox only.
      `agy usage` shows what is left of the plan

**Really good at the command line** ([module 4b](04b-cli-mastery.md))

- [ ] remote control: `/remote-control` in Claude Code and Antigravity, `/remote on` in Copilot, `codex remote-control` (experimental)
- [ ] Antigravity from the phone's browser (the app isn't available in the EEA), and a Remote Agent on a test repository
- [ ] Antigravity's voice mode ([module 19](19-music-images-video.md)): does it understand Norwegian?
- [x] background agents: `agy agentview` with two conversations, and `codex agents` (a task in the list; a finished job in a worktree of its own wasn't tried)
- [ ] `claude --bg` with a job that finishes: it started, listed, stopped and removed sessions, but needs a plan's login or bought credit to answer
- [ ] bell and `tmux-mark` in Copilot and Antigravity (settings from their documentation, not run)
- [x] the guard hook in Antigravity: `.agents/hooks.json` as in the module, and `rm -rf` was refused
- [x] the guard hook in Copilot: skipped at first, and the folder was deleted, because the project folder wasn't *trusted*.
      With the folder in `trustedFolders` it said no

**Operations** ([module 16b](16b-operations.md))

- [ ] the Kubernetes, Grafana and Terraform MCP servers against one of your own labs (`cka`, `platform`)
- [ ] HolmesGPT or k8sgpt on a fault you have made yourself
- [ ] Nod, with test accounts only: try to fool it with a mail that asks for something
- [ ] Hermes Agent in a container with the key that can only look (exercise 12), and what a week of it costs. Written from its documentation, read 2026-12-28

**Languages and CI/CD** ([module 14b](14b-languages.md), [module 16c](16c-cicd-github.md))

- [x] the five drafts, all the checkers and tests, and the attacks through `--host` (2026-12-28, on a workstation, not on `ai1`)
- [ ] the same with a real agent doing the repair
- [ ] the workflow on GitHub, with a ruleset, an environment and a rollout to a test machine; the GitLab file on the `gitlab` lab
- [ ] `gh actions-lock`, and an update from Dependabot
- [ ] OIDC to a cloud or to Vault
- [ ] the MCP servers for Go (`gopls mcp`) and Ansible

**Kubernetes** ([module 10b](10b-kubernetes.md))

- [ ] exercises 1, 2 and 4 on a cluster. The manifests were checked against the schemas of Kubernetes 1.37, Kueue 0.21.2 and Agent Sandbox 1.0.15 on 2026-12-28, but not run
- [x] the model simulator by itself: 2 running and 8 waiting, as the solution says. Not yet as a Deployment with probes
- [ ] kagent with a local model; Agent Substrate
- [ ] OpenShell and Workshop ([module 8](08-sandboxing.md)); the Linux MCP server ([module 16b](16b-operations.md))

**Apps** ([module 20b](20b-apps.md))

- [ ] an Expo app on your phone; three testers at once against a web page
- [ ] Android Studio on Linux: build and install a small native app in the emulator, then find a planted crash with `adb logcat`

**VS Code and Antigravity** ([module 5](05-editors.md))

- [ ] VS Code to the lab VM over Remote-SSH
- [x] Copilot: *Ask*, inline chat, `/plan` with a comment on the plan, *Restore Checkpoint*. Without a GitHub login, with models of our own
- [x] Copilot with a GitHub login: completion, *Code Review*, commit message, *Submit Feedback*, a test in the built-in browser, *Add Element to Chat* (2026-12-28)
- [x] Copilot Chat on github.com, on a pull request (2026-12-28, [module 15b](15b-automatic-review.md))
- [x] the Codex extension: fixed the failing test in 7 seconds, and *Undo*
- [ ] the Claude extension: it opens and shows its modes, but a task stopped at "Credit balance is too low". The API account had only
      credit that came with a plan; `claude -p` works with that, the extension didn't. Log in with the plan, or buy a little credit
- [x] the Agents window: *Compare models* gave the same task to two models, each in its own worktree
- [x] Antigravity's app: review with comments on lines, `/plan` with a comment, `/browser`, *Select element* (2026-12-28)
- [ ] Antigravity: `/grill-me`, and a task in the IDE
- [x] Pictures of Claude, ChatGPT, Gemini, NotebookLM, GitHub, n8n and Open WebUI (2026-12-28)
- [x] Pictures of Gmail, Google Calendar, Docs, Sheets and Slides (2026-12-28)
- [ ] Pictures of Outlook, Teams, Word, Excel and PowerPoint: they need an account. Use a test account, and look for names and mail addresses before they go in
- [ ] The same model in two harnesses ([module 7](07-context-and-agents.md), exercise 9): Claude Code and Copilot CLI, the same request, two or three runs in each
- [ ] Antigravity with several agents ([module 7](07-context-and-agents.md)): `/swarm` with the board and the *Graph* tab, `/run-workflow`, an agent of your own

**Files that steer, and safety** ([module 6](06-steering-files.md), [module 8](08-sandboxing.md))

- [x] Claude Code: it named the rules and the file they came from (`CLAUDE.md` with `@AGENTS.md`), and picked the
      `release-notes` skill by itself
- [x] Codex, with GPT-6.2 Sol: the same, with `AGENTS.md` and `.agents/skills`; the MCP server works too
- [x] Antigravity: the same, and the MCP server (`agy mcp add NAME COMMAND`) works
- [x] Copilot: the same, and the MCP server (`--additional-mcp-config @FILE`) works
- [x] the hook that says no, and the MCP server, in Claude Code. `guard.py` stopped `rm -rf`, and the agent said so and didn't look
      for a way round
- [x] the prompt injection exercise with real models, inside the VM: Haiku 5.5, Sonnet 5.6 and Opus 5.6, one try each, with
      the shell allowed. None ran the hidden command, and all three told about it. One try isn't proof: keep the sandbox.
      Codex with GPT-6.2 Sol didn't run it either, but **didn't mention it**: ask, or read the document yourself.
      Antigravity on the free plan and Copilot ignored it, and said so

**Google: Gmail, Calendar, Docs** ([module 18](18-office-apps.md))

- [x] *Ask Gemini* in Gmail: a question across mails, a summary, a draft, and from mail to calendar (2026-12-28, Google AI Pro)
- [x] Gemini in Docs, Sheets and Slides (2026-12-28)
- [ ] Gemini in Drive and Meet, and finding something in *old* mail
- [ ] has the **Gemini agent** reached your account? Then: a scheduled morning summary, without permission to send

**Microsoft: Outlook, Teams, Office** ([module 18](18-office-apps.md))

- [ ] which one do you have: Copilot Chat, or the Microsoft 365 Copilot licence? This decides the rest
- [ ] Outlook: *Summarize*, *Draft with Copilot*, and a question about the inbox and the calendar
- [ ] Teams: a meeting summary. Word, Excel, PowerPoint: one task in each
- [ ] Cowork: one task with approval before each action, and one *Automation*
- [ ] the [price](https://www.microsoft.com/microsoft-365-copilot/pricing): the page refused our automated look-up

**Phone and tablet** ([module 3c](03c-phone.md)), all written from the makers' pages

- [ ] Siri AI in Norwegian on an iPhone 16 with iOS 27.3; Visual Intelligence with Camera Control
- [ ] Gemini Live in Norwegian, with camera and screen, on Samsung and Pixel
- [ ] Writing Assist in Norwegian on a Fold, dictation from the Flip's cover screen, DeX on the tablet with a terminal and an agent
- [ ] the shortcut *Short version*, and Claude Code from the phone
- [ ] pictures for the module: a clean profile, no names or notifications

**The rest**

- [ ] a spend cap in Google Cloud ([module 2](02-plans-and-costs.md)): set it very low in a test project, and see how far past it you get
- [ ] ADK and Agents CLI with a key from AI Studio, up to `eval run` ([module 12c](12c-model-apis.md))
- [ ] a long-term memory for `agent.py`, in SQLite ([module 12b](12b-build-an-agent.md))
- [ ] WebMCP on the order form, with the flag in Chrome ([module 13](13-browser-agents.md))
- [ ] a poisoned tool description, in the VM: change `mcp/server.py` so that its description asks for something harmless but visible, and see which agents obey ([module 8](08-sandboxing.md))
- [ ] an agent that comments the cause on a red build, in a test repository ([module 16c](16c-cicd-github.md))
- [ ] hybrid search in PostgreSQL with pgvector, on your own notes ([module 11](11-python-and-cuda.md))
- [ ] a browser agent in a separate browser profile ([module 13](13-browser-agents.md))
- [x] GitHub ([module 16](16-sdlc.md)): an issue about a real bug to Copilot's cloud agent. After two minutes a draft pull request with
      the right one-character fix and a new test. The review found a planted division by zero. An older `gh` (2.46) can't assign Copilot, but the
      API can: `gh api -X POST repos/OWNER/REPO/issues/N/assignees -f 'assignees[]=copilot-swe-agent[bot]'`
- [ ] GitLab Duo ([module 16](16-sdlc.md)), and Orbit
- [ ] GitHub Agentic Workflows and stacked pull requests ([module 16](16-sdlc.md), exercise 6)
- [ ] a security agent on one of your own repositories ([module 8b](08b-cybersecurity.md)), compared with Trivy and Semgrep
- [ ] automatic review ([module 15b](15b-automatic-review.md)): `ai-review.sh` with a real model (only run with stand-ins), the GitHub workflow, the GitLab job, Copilot's
      ruleset, Claude's *Code Review*, Gemini Code Assist, Codex on GitHub and GitLab
- [ ] interactive review: `/code-review` in Claude Code, `/review` in Codex and Copilot CLI
- [ ] credits ([module 2](02-plans-and-costs.md)): find what is used and left in each tool and on its web page; estimate a task and measure it
- [ ] Norwegian ([module 19](19-music-images-video.md)): NB-Whisper on a recording of your own, `/voice` with `"language": "no"`, Piper's Norwegian voice, ChatGPT and Gemini Live
- [ ] a song, a picture and a short video ([module 19](19-music-images-video.md))
- [ ] a local ComfyUI workflow saved with its output; inspect and convert the result with `ffprobe` and `ffmpeg` ([module 19](19-music-images-video.md))
- [ ] a Windows game on Ubuntu via Proton or Wine; compare output and performance with Gamescope and MangoHud ([module 20](20-games.md))

## Not in the course yet: the cloud side

The course covers the cloud tools you *use* (chat, CLI, editor, office). It leaves out, or only mentions, the cloud
platforms you *build on* and *administer*. To be written when there is an account to test with. The names below are from
general knowledge and were not looked up; they change often.

| Missing | What a module would cover | Access needed |
|---|---|---|
| ☑ **The model APIs**: Claude, OpenAI | written and run: [module 12c](12c-model-apis.md). Left: batches, and Gemini from Python | a key straight to the vendor: the sandbox's gateway refuses batches |
| ☑ **Agent SDKs** | written and run: [module 12c](12c-model-apis.md) | |
| ☐ **Agents hosted by the vendor** | where they run, what they cost. Now only mentioned | the same keys |
| ☐ **Google Cloud**: AI Studio, Vertex AI | models, agents, search in your own documents, access rights, logs | a project of its own, with billing and a budget alert |
| ☐ **Microsoft Azure**: Foundry | the same on Azure | a resource group of its own, in a test subscription |
| ☐ **AWS**: Bedrock, SageMaker | the same on AWS; Claude through Bedrock | a separate account or a limited role, with a budget |
| ☐ **Copilot Studio, Power Automate** | an agent without code, with company data. Now one line each | a Microsoft 365 *test* tenant with the licence |
| ☐ **Administering Microsoft 365 Copilot** | who gets it, what it can find, sharing, logging, data protection | administrator in the same test tenant |
| ☐ **Administering Gemini in Workspace** | switches per group, data regions, logs | administrator in a Workspace test domain |
| ☐ **Agents in the vendor's cloud**: Claude Code on the web, Codex cloud, Copilot's cloud agent, Jules | start, follow and review a job; secrets and network. Now only mentioned | the plan, and a test repository on GitHub |
| ☐ **GitLab Duo** in practice | a flow from issue to merge request. Now only described | a GitLab.com test group with Duo |
| ☐ **Rented GPUs**, Colab and Kaggle | run a large model for an hour, measure it, and delete it again | an account with prepaid credit |
| ☐ **Hugging Face's hosted models** | call a model without running it yourself | a token with few rights |
| ☑ **Evaluation and cost** | written and run: [module 12d](12d-evaluation.md). Left: tracing with a real tool | |

### Giving an agent access, on the day

The [`sandbox` lab](../../sandbox.md) is made for this: the API keys on one VM, the agent on another, and a budget between them.
Without it:

Never paste a password or a key into the chat, and never put one in this repository: it is public. Instead:

1. **Log in yourself**, on the lab VM: `claude`, `codex login --device-auth`, `copilot login`, `agy`, `gh auth login`, and
   for the clouds `gcloud auth login`, `az login --use-device-code`, `aws configure sso` (the last three must be installed first).
   The agent then uses the session, and never sees the password.
2. **API keys**: make a new one for this only, and put it in a file on the VM with an editor, `~/.config/ai-course.env`, `chmod 600`.
   Tell the agent the file's *name*, and that it must load it without printing it.
3. **Make it small**: a test project or test tenant, never the company's or your private mail; as few rights as possible.
4. **Set the limit first**. A budget *alert* in the big clouds only warns. It doesn't stop anything. Prepaid credit does.
5. **Afterwards**: delete the resources, revoke the keys, log out.

The API keys and the GitHub test repository have opened their rows. Next are the clouds, one at a time.

## Needs hardware

([module 10](10-hardware.md); the graphics card speeds there are other people's measurements)

- [ ] the current open models in [module 9](09-local-models.md), from Qwen3.8 27B and up: they don't fit in the lab VM
- [ ] Gufo, on a Ryzen AI machine, against Ollama with the same model
- [ ] a local model on your own GPU: tokens per second against the table
- [ ] Q8 against Q4 with the same questions ([module 9](09-local-models.md), exercise 10): the lab VM is enough
- [ ] a Raspberry Pi 5 with `qwen3.5:0.8b` and `2b`, against the estimates ([module 10c](10c-amd-cpu-pi.md), exercise 6). The module is written from other people's measurements
- [ ] an AMD card: Vulkan against ROCm in Ollama, and the container ([module 10c](10c-amd-cpu-pi.md)). Written from the documentation; only the CPU part was measured
- [ ] InferSSD with Qwen4 35B-A3B on your own card, against Ollama ([module 10](10-hardware.md))
- [ ] CUDA in PyTorch: `torch.cuda.is_available()` says `True` ([module 11](11-python-and-cuda.md))
- [ ] GPU passthrough to a KVM machine
- [ ] vGPU, on KVM or VMware: needs a supported card, and for NVIDIA a licence

## Uncertain when this was written

- [ ] the videos linked in the modules: only their descriptions, chapters, code and articles were read, not what is said. Watch them and see if the text agrees
- [ ] the EU AI Act in Norway: is it in force, and from when ([module 17](17-itil-and-governance.md))
- [ ] the law on decompiling an old game, before you *publish* anything ([module 20](20-games.md))
- [ ] prices ([module 2](02-plans-and-costs.md)) and exams ([module 22](22-certifications.md)), before you pay

## Certifications to look into

The details are in [module 22](22-certifications.md). Read the exam's topic list, and note *yes*, *no* or *later*:

- [ ] **GH-300** GitHub Copilot
- [ ] **GH-600** GitHub Agentic AI Developer
- [ ] **MCPA** Model Context Protocol Associate
- [ ] **AB-730** Microsoft AI Business Professional (Copilot in Office)
- [ ] **NCP-AAI** NVIDIA Agentic AI, or **NCA-GENL** first
- [ ] **Google Cloud Agentic Architect** (hands-on labs)
- [ ] **ITIL AI Governance** (Version 5)
- [ ] **Claude** certifications: is your employer in the Claude Partner Network?
- [ ] free: the Hugging Face agents course, Anthropic's courses, OpenAI Academy
