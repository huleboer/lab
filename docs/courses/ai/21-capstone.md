# 21. Capstone and cheat sheet

> **Estimate:** Read: ~10 min | Exercises: ~3.8 h | Total: ~4 h

## Capstone: one thing, all the way

Make something small that you will really use, with everything you have learnt.
Suggestions: a status page for your lab; a tool that checks backups, certificates
or disk space and explains what it finds; a small Android app; or a compatibility
and upscaling experiment for an old game on Ubuntu at 4K. About four hours. In
`~/ai-course/capstone` on the VM.

### What developers do besides writing code

Real software work is a loop across a team, not just typing into an editor. The
same habits make AI-assisted hobby projects easier to understand and recover:

| Stage | What the developer does | What the AI can help with |
|---|---|---|
| Understand | clarify the user problem, constraints and what success means | interview you, summarize evidence, list open questions |
| Plan | split work into small changes and identify risky parts | draft a plan and point out dependencies |
| Build | make focused changes in version control | explain a codebase, draft code and documentation |
| Verify | run unit, integration and end-to-end checks; reproduce bugs | add tests, run checks and explain failures |
| Review | inspect the diff, security, accessibility and maintainability | summarize changes and find likely defects |
| Ship | produce a build or release, document it and handle rollback | prepare release notes and checklists |
| Operate | watch logs, metrics, crash reports and user feedback; fix regressions | group signals and propose hypotheses for you to verify |

The practical vocabulary to recognize is **issue**, **branch**, **commit**,
**pull request**, **CI**, **build artifact**, **release**, **regression** and
**rollback**. Modules 14–16 and 16b cover this loop in more detail. AI can speed
up each stage, but a passing build is not proof that the product solves the
right problem or behaves well for its users.

| # | Step | Module | Leaves behind |
|---|---|---|---|
| 1 | Be interviewed, and write the specification | 1, 14 | `SPEC.md` |
| 2 | Vibe a prototype in Canvas, Artifacts or Sites. Learn from it. Throw it away | 3, 14 | what you changed in `SPEC.md` |
| 3 | `AGENTS.md`: how to test, what is forbidden | 6 | `AGENTS.md` |
| 4 | Plan mode. Correct the plan | 5 | `PLAN.md` |
| 5 | Build in steps, tests first, a commit per step, in a sandbox | 4, 8 | code, `tests/`, git history |
| 6 | A skill for something you do again and again | 6 | `.agents/skills/<name>/SKILL.md` |
| 7 | A hook that stops a mistake you fear | 6 | `.claude/settings.json` or similar |
| 8 | Review by *another* model in a new session. Fix what is real | 7, 15 | `REVIEW.md` |
| 9 | Test one model step against a simple baseline, with a cost and quality limit | 3b, 12d | `EVAL.md` |
| 10 | Run the workflow in dry-run mode, simulate a failure, then decide whether to schedule it | 16b | run log |
| 11 | One page: what it does, which data, what can go wrong, how it is stopped | 17 | `README.md` |

You are done when future-you can reproduce the checks from the README and knows
what to do when the model is wrong, unavailable or over budget. Keep the project
small enough that you would actually use it or enjoy coming back to it.

Then go through the [checklist](README.md#do-you-know-ai-now-a-checklist).

## Exercises

1. **Build a small workflow.** Use steps 1–8. Start with a manual or rule-based
   baseline. Add one narrow job for the model, and commit a tested version that uses
   no real customer data or production credentials.
2. **Measure before shipping.** Write a small rubric with a quality floor and cost
   limit. Compare the baseline and model on normal, ambiguous and missing-evidence
   cases. Keep a few unseen until you have settled on the prompt. Record failures,
   cost and latency in `EVAL.md`.
3. **Practice the fallback.** Run a dry run, then force an unavailable model or an
   invalid response. Verify there is no write or notification to a real recipient,
   and that a human can see what failed and switch to the baseline.

## How to solve

1. For ticket triage, a baseline routes known alerts by a simple rule and sends the
   rest to a person. The model proposes a queue and quotes supporting ticket text.
   Save the specification, plan, tests and review; make the output a draft, not an action.
2. For example, require no missed high-priority sample and no unsupported claim
   in the held-out set. Report errors by type, not just a mean. If the model isn't
   better enough to justify cost and complexity, keep the baseline. A tiny sample
   supports a decision about the exercise, not a production guarantee.
3. Stub the model with a timeout or malformed result; observe a handoff or the
   baseline instead of a success. Record the prompt version, failure reason and
   rollback in the README. Keep raw inputs out of logs unless approved.

## Other tools you will meet

You now know the pattern, so a new tool takes an hour. Ask it: which model, which harness, what may it do without asking,
where are its files, what does it cost, where does my data go?

| | What | Like |
|---|---|---|
| **Cursor**, **Windsurf** | editors built on VS Code, with agents | module 5 |
| **JetBrains AI**, Junie | the same in IntelliJ, PyCharm | module 5 |
| **OpenCode**, **Aider**, **Goose** | open-source agents, any model, also local | module 4 |
| **NotebookLM** (Gemini Notebook) | answers *from your sources*, with references; audio overviews | module 3 |
| **Perplexity** | search with sources | module 3 |
| **Microsoft 365 Copilot** | in Word, Excel, Outlook, Teams | module 3 |
| **Mistral** (Le Chat, Vibe) | European supplier; open models as well | modules 3, 4, 9 |
| **Lovable, Bolt, v0, Replit** | apps from a description | module 14 |
| **LM Studio**, **Jan** | local models with a window | module 9 |
| **ComfyUI** | local image, video and audio workflows on your own GPU | module 19 |
| **OpenRouter**, **LiteLLM** | one API in front of many models | module 2 |

## Cheat sheet

**A request**: goal · context · limits · done means. **A job**: explore → plan → build → check → commit → `/clear`.

| I want to … | Do |
|---|---|
| change something in several files | plan mode first |
| have it remember a rule | `AGENTS.md` |
| have it *never* do something | hook, deny rule, or take away the access |
| have it do a task the same way each time | a skill |
| give it a new system | a command-line tool if there is one, otherwise MCP |
| let it work alone | sandbox or VM, tests, a cap |
| have it checked | new session, another model, "find what is wrong" |
| use less | shorter sessions, smaller model, fewer MCP servers |
| have it out of the cloud | Ollama; 24 GB of VRAM for real agent work |
| get out of a circle | stop, new session, ask for the cause |
| have it run every day | a script the agent wrote, not the agent |

**Never**: secrets in a prompt · "no brakes" on your own machine · merge what you don't understand · trust a link or a number
you haven't opened.

## Staying up to date

Half an hour a month is enough: the release notes of the *two* tools you use
([Claude Code](https://code.claude.com/docs/en/changelog), [Codex](https://learn.chatgpt.com/docs/changelog),
[Copilot](https://github.blog/changelog/label/copilot/), [Antigravity](https://antigravity.google/changelog)), and one task you
failed at last time, tried again. What didn't work in the spring often works in the autumn.
