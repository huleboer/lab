# Still to try: what nobody has tested here yet

The lab parts of this course were run for real (sandboxes, local models, n8n, CrewAI, PyTorch, Playwright). The parts
below were **not**: they need your login, your money or hardware the lab doesn't have. They are written from the
vendors' own pages, read on 2026-12-26. So menus, names and limits may differ from the text.

Tick them off as you go. When something is different, correct the module: that is what the list is for.

## Needs a login

**Browser** ([module 3](03-web-apps.md))

- [ ] Claude: a Project with files, an Artifact that you publish and take down again
- [ ] ChatGPT: a Project, and *Sites*
- [ ] Gemini: a notebook, and an app in **Canvas** that you change by selecting a part
- [ ] Deep Research in one of them, with five of the sources opened

**Terminal** ([module 4](04-cli-agents.md))

- [ ] `claude`: log in, plan mode, change the permission mode, `/context` ([module 7](07-context-and-agents.md)).
      Only run here with a local model
- [ ] `codex`: log in. Only run here with a local model
- [ ] `copilot`: log in
- [ ] `agy`: log in

**VS Code and Antigravity** ([module 5](05-editors.md))

- [ ] VS Code to the lab VM over Remote-SSH
- [ ] Copilot: completion, inline chat, `/plan` with comments in the plan, *Restore Checkpoint*
- [ ] the Claude and Codex extensions
- [ ] the Agents window: the same task to two agents, each in its own worktree
- [ ] Antigravity: `/grill-me`, comments on an artifact, `/browser`

**Files that steer, and safety** ([module 6](06-steering-files.md), [module 8](08-sandboxing.md))

- [ ] ask each tool which of your `.md` files it has read, and whether it uses your skill by itself
- [ ] the hook that says no, and the MCP server, in the tool you chose
- [ ] the prompt injection exercise with a real model, inside the VM

**Google: Gmail, Calendar, Docs** ([module 18](18-office-apps.md))

- [ ] do you have *Ask Gemini* in Gmail? If not: Settings > *Smart features*, then the plan
- [ ] summarize a thread, find something in old mail, make a draft
- [ ] from mail to calendar: "Schedule 1 hour of focus time this week"
- [ ] Gemini in Docs, Sheets and Drive
- [ ] has the **Gemini agent** reached your account? Then: a scheduled morning summary, without permission to send

**Microsoft: Outlook, Teams, Office** ([module 18](18-office-apps.md))

- [ ] which one do you have: Copilot Chat, or the Microsoft 365 Copilot licence? This decides the rest
- [ ] Outlook: *Summarize*, *Draft with Copilot*, and a question about the inbox and the calendar
- [ ] Teams: a meeting summary. Word, Excel, PowerPoint: one task in each
- [ ] Cowork: one task with approval before each action, and one *Automation*
- [ ] the [price](https://www.microsoft.com/microsoft-365-copilot/pricing): the page refused our automated look-up

**The rest**

- [ ] a browser agent in a separate browser profile ([module 13](13-browser-agents.md))
- [ ] GitHub: an issue to Copilot's cloud agent, and the automatic review; GitLab Duo ([module 16](16-sdlc.md))
- [ ] a song, a picture and a short video ([module 19](19-music-images-video.md))

## Needs hardware

([module 10](10-hardware.md); the graphics card speeds there are other people's measurements)

- [ ] a local model on your own GPU: tokens per second against the table
- [ ] CUDA in PyTorch: `torch.cuda.is_available()` says `True` ([module 11](11-python-and-cuda.md))
- [ ] GPU passthrough to a KVM machine
- [ ] vGPU, on KVM or VMware: needs a supported card, and for NVIDIA a licence

## Uncertain when this was written

- [ ] the videos linked in the modules: only their descriptions were read, so watch them and see if the text agrees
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
