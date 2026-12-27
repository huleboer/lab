# 5. In the editor: VS Code and Antigravity

> **Estimate:** Read: ~15 min | Exercises: ~2.5 h | Total: ~3 h

> Tried on 2026-12-26 in VS Code, with models through the [sandbox](../../sandbox.md): Copilot (*Ask*, inline chat, plan with a comment,
> checkpoint, *Compare models*) and the Codex extension. **Not** tried: completion, a task in Claude's extension, Remote-SSH
> and Antigravity's app. Those parts are from the vendors' pages: see [Still to try](still-to-try.md).

## What this means

In the editor you see the code while the agent works, and approve changes line by line. Three
different kinds of help, from small to large:

1. **Completion**: grey text while you type. Tab accepts, Esc rejects.
2. **Inline chat** (Ctrl+I): select code, say what to change.
3. **An agent** in the chat panel or a window of its own: a task over many files.

### Who is running? Harness, model, place

VS Code can hold several agents at once, so know what you are talking to:

- **Harness** ("Session Target" in the chat box): **Copilot**, **Claude**, **Codex**, or **Cloud**
  (Copilot on GitHub's machines). *Local* is the old built-in one, removed by February 2027.
- **Model**: chosen separately. A Claude model in a Copilot session is still Copilot: its tools,
  its files, its bill.
- **Place**: your folder, a new git worktree, a dev container, a remote machine, the cloud.

| Way in | You need | Install |
|---|---|---|
| Copilot in VS Code | GitHub account, Free or up, **or** a model of your own (below) | built in; sign in |
| Claude Code extension | Claude plan or API key | "Claude Code" by Anthropic |
| Codex extension | ChatGPT plan or API key | "Codex" by OpenAI |
| Antigravity extension | Google account | "Google Antigravity" by Google |
| Local model | Ollama | the Ollama extension, or "Chat: Manage Language Models" |

Start with one. Docs: <https://code.visualstudio.com/docs/agents/overview>.

**Copilot without a GitHub login.** "Chat: Manage Language Models" > *Add Models* takes a key from Anthropic, OpenAI, Google and
others, or a *Custom Endpoint* with a supported API. For the Copilot harness, enable
`chat.agentHost.byokModels.enabled`. Supported BYOK models can work in Chat and the
desktop Agents window without GitHub sign-in. The browser Agents window, inline
code suggestions and some search features still require GitHub. See
[model providers](https://code.visualstudio.com/docs/agent-customization/model-providers)
and [Agents window accounts](https://code.visualstudio.com/docs/agents/run/agents-window-configuration#_manage-ai-providers-and-accounts).
With a custom endpoint, a file opens where you fill in the model's name and address. If the list shows an empty name
afterwards, run "Developer: Reload Window".

The **Agents window** is for several sessions at a time: a list of what is running, on which
branch, and what waits for you. The **Chat view** is for one task beside your code.

New there in late 2026, partly in preview (a [short video](https://www.youtube.com/watch?v=gH06PX1Hqy8) from the
VS Code team shows all five):

| | What for |
|---|---|
| [Connectors](https://code.visualstudio.com/docs/agent-customization/copilot-connectors) | Slack, Notion and others as context, without setting up an MCP server; tied to your GitHub account |
| [Canvases](https://code.visualstudio.com/docs/agents/run/canvases) | a surface you and the agent share: a board, a diagram |
| [Compare models](https://code.visualstudio.com/docs/agents/run/compare-models) | the same task to several, each in its own worktree; keep the best |
| Inbox mode | which sessions wait for *you* |
| [Automations](https://code.visualstudio.com/docs/agents/run/automations) | a saved prompt on a schedule, on your machine or in GitHub's cloud |

### Plan mode, the most useful habit

`/plan` makes the agent read and think without touching anything. You get a document with
steps, files and tests. In Copilot a **Review Plan** card appears: *Open Full Plan*, write
comments in it, *Submit Feedback*, and only then approve. Claude's extension opens the plan as a
Markdown file, with comments in the same way.

Wrong direction costs a minute in a plan, and an hour in a diff. Plan when the change touches
several files, when there is more than one sensible way, or when you don't know the code. Skip
it when you could describe the diff in one sentence.

What to look for in a plan:

- Has it understood the goal? (Read the first paragraph as if you were the customer.)
- Which files? Any that surprise you?
- What does it *assume*? Ask: "List your assumptions and the decisions you made for me."
- How will it be tested, and does that prove the goal?
- What is missing: errors, old data, documentation, rollback?

### Give it context

`#` (Copilot) or `@` (Claude, Codex) attaches files, symbols, the problems list or terminal
output. Selected text usually goes along by itself. Drag in a screenshot for UI work. Precise
beats much.

### Approve, review, undo

- Permission levels in Copilot: **Manual**, **Assisted** (a model judges what you need to see),
  **Allow all**. Separately, a **Sandbox** toggle for commands (module 8), and **Autopilot**,
  a mode where it continues until done.
- Changed files show as diffs: *Keep* or *Undo*, per change.
- **Restore Checkpoint** (Copilot) and **Rewind code to here** (Claude) take the files back to an
  earlier message. Neither undoes what a *command* did. Git does the rest: commit before
  you start.

We tried that last point. An agent changed `tasks.py` with its editing tool and made a new file with a shell command. After
*Restore Checkpoint* in Copilot, and after *Undo* in Codex, `tasks.py` was back, but the new file was still there. In Copilot
the message about it was gone from the chat too, so nothing told you. `git status` did.

### Working on the lab VM from your own VS Code

Install the *Remote - SSH* extension, then "Remote-SSH: Connect to Host". `mklab ssh-config`
prints entries for `~/.ssh/config`. The files, the terminal and the agent's commands are then
on the VM; only the window is on your machine. This is the safe way to do these exercises.

### Google Antigravity

The same idea built around the agents instead of the editor. It exists as an app, a CLI
(`agy`), an IDE and a VS Code extension: <https://antigravity.google/docs>. Worth knowing:

- You work with **artifacts**: the plan, the task list, a walkthrough, screenshots or recordings
  from its browser. You comment on them, and the agent takes it from there.
- `/grill-me` interviews *you* until the task is clear. `/goal` works until a condition is met.
  `/browser` tests a web page in a real browser. `/swarm` and four other ways use several agents:
  see [module 7](07-context-and-agents.md).
- Presets: **Request Review**, **Auto**, **Turbo**. In the app the terminal sandbox is on by default, hides
  things like `~/.ssh`, and blocks the network. *Turbo turns the sandbox off.* In the CLI it is
  off until you use `--sandbox` or auto mode.

Install the app on Ubuntu from Google's apt repository
(<https://antigravity.google/download/linux>), and sign in with a Google account.

## Exercises

In VS Code, over Remote-SSH, in `~/ai-course/tasks`.

1. **Completion.** Write a comment `# return the tasks with priority 1` in `tasks.py` and let it
   complete. Accept word by word (Ctrl+→).
2. **Inline.** Select `show()`, Ctrl+I: "add the number of days left, or 'overdue'". Undo it.
3. **Ask.** Choose *Ask*: "How would I add tags to tasks? Compare two ways." It can't change files.
4. **Plan, with resistance.** `/plan Add tags: "add --tag work", "list --tag work". Old
   tasks.json files must still load.` Find at least one thing to change in the plan, comment on
   it, and only then approve. Commit the result.
5. **Two harnesses.** Give the same small task to Copilot and to Claude or Codex, each in its own
   worktree (or with *Compare models* in the Agents window). Compare the diffs, keep one.
6. **Antigravity.** Open the same folder. `/grill-me I want to share my task list with my
   family`. Answer five questions. Stop there: was the idea clearer?
7. **Undo.** Let an agent make a mess ("rename every variable to a colour"), and get back, once
   with the checkpoint and once with git.

## How to solve

1. If nothing appears: are you signed in, and is completion on for Python (the Copilot icon in the
   status bar)?
2. *Reject* in the inline chat, or Ctrl+Z.
3. Typical: a list of strings in each task, or `#tags` in the title. Good answers mention old files.
   We asked *Ask* to add a line to a file as well: it answered that it was in read-only mode, and the file was unchanged.
4. Old tasks have no `tags` key: the code must use `t.get("tags", [])`, and there must be a test
   with an old file. That is the thing to look for in the plan. When we tried, Copilot with Sonnet 5.6 first asked two
   questions (one tag or several? does case matter?). Our comment, "Ignore case when filtering. Do not change README.md", gave a
   new plan with exactly that, and the result followed it: 28 seconds of work, 6 tests passed. Look at the commands it asks to
   run, too: it changed its own plan file with a small Python script.
5. Worktree: choose *New Worktree* in the Agents window, or `git worktree add ../tasks-b -b b`.
   Keep one with `git merge`, remove the other with `git worktree remove`.
   *Compare models* is the scales icon in the model list, in the Agents window only. The project needs a commit and a git
   remote; a bare clone on the same disk is enough. Our task was "Add a command: remove ID. It deletes one task and must not make
   later IDs collide." GPT-6.2 Sol (23 s) and Sonnet 5.6 (14 s) found the same solution, highest ID plus one. Both therefore
   reuse the number if you remove the *last* task. Only Sonnet said so. The diffs were equally good; the difference was in what
   they told you.
6. Usually yes, and often the answer is "a different, smaller thing".
7. `git restore .` for changed files, `git clean -n` (then `-f`) for new ones. The checkpoint asks twice before it does anything:
   *Discard Edits*, and then a dialog.
