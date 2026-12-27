# 4. In the terminal

> **Estimate:** Read: ~15 min | Exercises: ~2.5 h | Total: ~3 h

## What this means

Four agents, one way of working: start it *in the project's folder*, describe the task, let
it read, edit and run commands, and look at the result as a git diff.

| | Claude Code | Codex CLI | Copilot CLI | Antigravity CLI |
|---|---|---|---|---|
| Start | `claude` | `codex` | `copilot` | `agy` |
| Account | Claude Pro or up, or API key | ChatGPT Plus or another eligible plan, or API key | Copilot Free or paid, or your own model provider | Google account or Gemini key |
| One question, no dialogue | `claude -p "…"` | `codex exec "…"` | `copilot -p "…"` | `agy -p "…"` |
| Plan first | `/plan`, or Shift+Tab to *plan* | `/plan` | `/plan`, Shift+Tab, `--plan` | `/plan`, Shift+Tab |
| Continue the last session | `claude -c`, `/resume` | `codex resume --last` | `copilot --continue`, `/resume` | `/resume` |
| What fills the context | `/context` | `/status` | `/context` | `/context` |
| Shorten it / start fresh | `/compact`, `/clear` | `/compact`, `/new` | `/compact`, `/clear` | `/compact`, `/clear` |
| Usage | `/usage` | `/usage` | `/usage` | `/usage` |
| Undo | `/rewind` (Esc Esc) | git | `/rewind` | `/rewind` |
| Review the changes | `/code-review` | `/review` | `/review` | `/diff`, and ask for a review |
| Make an instruction file | `/init` | `/init` | `copilot init` | write it (module 6) |
| Docs | [code.claude.com](https://code.claude.com/docs) | [learn.chatgpt.com](https://learn.chatgpt.com/docs/codex/cli) | [docs.github.com](https://docs.github.com/en/copilot) | [antigravity.google](https://antigravity.google/docs) |

In all of them: `/` lists the commands, `@file` puts a file in the question, `/model` changes
the model, Esc interrupts, and you can type a correction while it works.

(Gemini CLI, `gemini`, works like these, but only with a paid API key or enterprise licence
since June 2026; module 2.)

### Installing the CLI tools

All major AI vendors provide their own terminal agent. Most run on Node.js (via npm) or Python:

| Agent | Vendor | Install command | First-time login / Auth |
|---|---|---|---|
| **Claude Code** | Anthropic | `npm install -g @anthropic-ai/claude-code` | `claude` (OAuth login) or `export ANTHROPIC_API_KEY=...` |
| **Codex CLI** | OpenAI | `npm install -g @openai/codex` | `codex login` or `export OPENAI_API_KEY=...` |
| **Copilot CLI** | GitHub / MS | `npm install -g @github/copilot` (Node.js 22+) | `copilot login` or `/login` inside `copilot` |
| **Antigravity CLI** (`agy`) | Google | `curl -fsSL https://antigravity.google/install.sh \| bash` | `agy login` (Google account) |
| **Gemini CLI** (`gemini`) | Google | `npm install -g @google/gemini-cli` | API key, or an enterprise login |
| **Aider** | Open Source | `pip install -U aider-chat` (or `uv tool install aider-chat`) | `export OPENAI_API_KEY=...` or connects to local Ollama |

Ensure `~/.local/bin` and your global npm prefix bin (e.g. `$(npm config get prefix)/bin`) are in your `$PATH`.

### Permission modes: Auto mode vs. asking every time

One of the most noticeable differences between agents is how often they interrupt you to ask for confirmation.

- **Why Claude Code feels fluid:** Since 2.1.283, **`auto` mode** is the built-in default for interactive terminal sessions, subject to settings and policy. A classifier reviews actions instead of you; it is not a guarantee that every destructive action will prompt. See [Claude permission modes](https://code.claude.com/docs/en/permission-modes).
- **Why Gemini CLI and others prompt constantly by default:** By default, Gemini CLI runs in `default` or `auto_edit` mode. While `auto_edit` automatically approves file modifications (`write_file`, `replace`), it prompts for explicit user confirmation on **every single shell execution** (`run_shell_command`). If an agent runs 10 test or search commands, you have to type `y` 10 times.

#### How to turn off confirmation prompts (YOLO / Auto mode)

Keep manual approval for unfamiliar or sensitive work. Compare the modes below only in a disposable lab without real credentials. Mode, approvals and containment are distinct: an agent can work unattended without being given unrestricted access.

| Agent | One-time command flag | Interactive shortcut | Permanent setting (never ask again) |
|---|---|---|---|
| **Claude Code** | `claude --dangerously-skip-permissions` (or `--permission-mode auto`) | `Shift+Tab` (cycles: plan → manual → acceptEdits → auto) | In `~/.claude/settings.json`:<br>`"defaultMode": "auto"` |
| **Gemini CLI** | `gemini -y`<br>(or `gemini --approval-mode yolo`) | N/A | not possible for yolo, only per start. `"general": {"defaultApprovalMode": "auto_edit"}` in `~/.gemini/settings.json` is the most it takes |
| **Codex CLI** | `codex --yolo`<br>(or `codex -a never`) | `/permissions` | In `~/.codex/config.toml`:<br>`approval_policy = "never"` |
| **Copilot CLI** | `copilot --allow-all-tools` skips tool approval; `--yolo` also allows all paths and URLs | `/permissions` or `/allow-all`; `Shift+Tab` changes agent mode, not approval mode | `defaultPermissionMode` in `~/.copilot/settings.json`, subject to policy |
| **Antigravity CLI** | `agy --dangerously-skip-permissions`; `--mode auto` keeps the sandbox | `Shift+Tab` | In `/permissions` choose "Auto" or "Turbo" |
| **Aider** | `aider --yes-always` | – | In `~/.aider.conf.yml`:<br>`yes-always: true` |

> **Git is not containment.** A clean working tree helps you review tracked edits. It cannot undo a push, a leaked token, a cloud change or edits outside the repository. Use narrow approvals first; use [module 8's sandbox](08-sandboxing.md) to limit the effects of a mistake.

Allow the boring things permanently, and forbid the expensive ones:

```
claude  --allowedTools "Bash(python3 -m unittest *)" --disallowedTools "Bash(git push *)"
copilot --allow-tool='shell(git status)' --deny-tool='shell(git push)'
```

An explicit Copilot deny rule wins over an allow rule, but denying `git push` does
not prevent the same action through another tool. In `copilot -p`, a tool request that
would require manual approval is denied unless separately approved. See
`copilot help permissions` and the [official install guide](https://docs.github.com/en/copilot/how-tos/copilot-cli/install-copilot-cli).

### Open-source alternatives for local models: Aider

While the big four above rely primarily on cloud models, **Aider** (<https://aider.chat>) is the benchmark open-source terminal coding agent for working with **100% local models** (via Ollama or llama.cpp) or custom endpoints without subscription fees or data leaving your machine:

- **Run with local Ollama:**
  ```bash
  pip install aider-chat
  aider --model ollama_chat/qwen3.5:2b      # the lab's model; a larger one is far better (module 9)
  ```
- **Automatic git checkpoints:** Aider commits each successful edit with an explanatory message, and offers `/undo` to cleanly roll back the last prompt and git state.
- **Repository map:** Uses tree-sitter to build a concise index of function signatures across your codebase, giving the local model architectural context without blowing its context window.

Everything the four can do, flag by flag and command by command: [the reference](cli-reference.md). How to get really good at it, with remote control, background agents and hooks:
[module 4b](04b-cli-mastery.md).

### The basic loop

1. `git status` is clean. Git is your undo button.
2. Say the task: goal, context, limits, done means (module 1).
3. For more than a small change: plan first, read the plan, correct it.
4. Let it work, and run the tests itself.
5. **Read the diff.** All of it. What you don't understand, ask about.
6. Commit. New task: `/clear`.

### Without a dialogue: scripts and pipes

`-p` makes an agent a Unix command. This is where it becomes useful to an administrator:

```
journalctl -p err -b --no-pager | tail -200 | claude -p "Group these errors by cause. Which need action?"

claude -p "Summarize the last 10 commits" --output-format json | jq -r '.result, .total_cost_usd'

git diff --staged | codex exec "Review this diff for bugs. One line per finding."
```

In a script: never let it stop to ask, allow exactly what it needs, and cap it:

```
claude -p "Run the tests and fix what fails" --permission-mode dontAsk \
    --allowedTools "Read" "Edit" "Bash(python3 -m unittest *)" --max-budget-usd 1
```

`dontAsk` refuses everything that isn't allowed, instead of waiting for an answer nobody
gives. `codex exec` is read-only until you add `--sandbox workspace-write`. For answers a
program will read, ask for a schema: `claude --json-schema`, `codex exec --output-schema`,
`agy --json-schema`.

## Exercises

On the lab VM, in `~/ai-course/tasks`: a small to-do program with a bug. Use any of the four
agents (or several: `git stash` or `git switch -c` between them).

1. **Understand.** "Explain what this program does and where its data is. Don't change
   anything." Then check one claim yourself.
2. **Fix.** Run `python3 -m unittest discover -s tests`: one test fails. Have the agent fix it.
   Then *you* answer: is `overdue()` right now for a task that is done?
3. **Find what the tests don't.** Delete a task from `tasks.json` by hand, add a new one, and
   list. Ask the agent to find the cause, *write a failing test first*, then fix it. Commit.
4. **Plan.** In plan mode: "Add a command `delete ID`, and `list --all`; `list` alone should
   hide done tasks." Reject something in the plan, or add a requirement. Then build it.
5. **Permissions.** Start in manual mode, and look at what it asks for. Allow only the test
   command for good. Where was that saved?
6. **Pipe.** Send the last errors of the VM's journal to an agent with `-p`.
7. **Script.** Write `~/ai-course/tasks/review.sh`: it sends `git diff` of the last commit to an
   agent, and prints either `OK` or a list of findings. No tools allowed.

## How to solve

1. Everything is in `tasks.py`; the data in `tasks.json`, or where `TASKS_FILE` points.
2. The bug: `t["due"] <= today` should be `<`. The docstring says **open** tasks, but nothing
   looks at `done`: a second bug the tests don't catch. If the agent didn't mention it, that is
   the lesson: it did what the test asked. The full fix:

   ```python
   return [t for t in tasks if not t["done"] and t["due"] and t["due"] < today]
   ```
3. `len(tasks) + 1` gives a number that is already in use after a deletion. Fix:
   `max((t["id"] for t in tasks), default=0) + 1`. A test that fails before the fix:

   ```python
   def test_ids_stay_unique(self):
       tasks.add(self.list, "a"); tasks.add(self.list, "b")
       del self.list[0]
       tasks.add(self.list, "c")
       self.assertEqual(len({t["id"] for t in self.list}), 2)
   ```
4. Good things to ask about in the plan: what if the ID doesn't exist? Is the README updated?
   Are there tests for `list`?
5. Claude Code: `.claude/settings.local.json` in the project, under `permissions.allow`. Codex:
   `~/.codex/rules/default.rules`. In Copilot and Antigravity, see `/permissions`.
6. `sudo journalctl -p err -b --no-pager | tail -100 | claude -p "…"`. The agent never needed
   root; you gave it the text. That is a good pattern.
7. One way:

   ```bash
   #!/bin/bash
   set -euo pipefail
   git show HEAD | claude -p --tools "" \
       "Review this commit for bugs. Reply with only OK, or one line per finding: file:line, problem."
   ```

   `--tools ""` takes away every tool: text in, text out. (`copilot -p` and `codex exec` are
   asked the same way; Codex stays read-only by itself.)
