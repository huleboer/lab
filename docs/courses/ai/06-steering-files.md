# 6. The files that steer agents

> **Estimate:** Read: ~15 min | Exercises: ~3.5 h | Total: ~4 h

## What this means

An agent starts every session knowing nothing about you or your project. These files tell it.
They are plain text in the repository, so the whole team, and every tool, gets the same. Five
kinds, in order of how much they decide:

| Kind | Answers | Loaded | Can the agent ignore it? |
|---|---|---|---|
| **Instructions** (`AGENTS.md`, `CLAUDE.md`) | what must it always know? | every session | yes, it is text |
| **Skills** (`SKILL.md`) | how do we do *this kind of task*? | name and description always, the rest when needed | yes |
| **Custom agents** (subagents) | who does it, with which tools and model? | when called | the text yes, the tool list no |
| **MCP servers** | which other systems can it reach? | the tools, every session | – |
| **Hooks and permissions** | what must *always* or *never* happen? | run by the program, not the model | **no** |

The last column is the important one. A sentence in a file is a request. If breaking the rule
would be serious, use a hook or a deny rule, or better: don't give it access.

### Where the files go

| | Claude Code | Codex | Copilot (CLI, VS Code) | Antigravity | GitLab Duo |
|---|---|---|---|---|---|
| Project instructions | `CLAUDE.md` (or `AGENTS.md`) | `AGENTS.md` | `AGENTS.md`, `.github/copilot-instructions.md` | `AGENTS.md`, `GEMINI.md` | `AGENTS.md` |
| For some files only | `.claude/rules/*.md` with `paths:` | `AGENTS.md` in the subfolder | `.github/instructions/*.instructions.md` with `applyTo:` | `.agents/rules/*.md` with `trigger:` | `AGENTS.md` in the subfolder |
| Yours, everywhere | `~/.claude/CLAUDE.md` | `~/.codex/AGENTS.md` | `~/.copilot/copilot-instructions.md` | `~/.gemini/GEMINI.md` | user-level `AGENTS.md` |
| Skills | `.claude/skills/` | `.agents/skills/` | `.agents/skills/`, `.claude/skills/`, `.github/skills/` | `.agents/skills/` | see its docs |
| Custom agents | `.claude/agents/*.md` | `.codex/agents/*.toml` | `.github/agents/*.agent.md` | `.agents/agents/*.md` | AI Catalog, `workspace subagents` |
| Hooks | `.claude/settings.json` | `.codex/hooks.json` | `.github/hooks/*.json` | `.agents/hooks.json` | – |
| MCP | `.mcp.json` | `~/.codex/config.toml` | `copilot mcp add`, `.vscode/mcp.json` | `.agents/mcp_config.json` | see its docs |

**So, for a project used with several tools:** one `AGENTS.md`, one `.agents/skills/`, and for
Claude a link to the same skills: `mkdir -p .claude && ln -s ../.agents/skills .claude/skills`.
Claude Code reads `AGENTS.md` when there is no `CLAUDE.md` (since 2.1.277); if you need a
`CLAUDE.md` too, let its first line be `@AGENTS.md`. This repository does exactly that.

### A good AGENTS.md

Under 200 lines; shorter is better, it is sent with every request. Write only what the agent
**can't see in the code, or would have to dig for**:

```markdown
# tasks

Command-line to-do list. Python 3, standard library only: no pip packages.

## Check your work
Run `python3 -m unittest discover -s tests` after every change. All must pass.

## Rules
- Every bug fix starts with a test that fails.
- Old tasks.json files must keep loading; never require a new key.
- Error messages go to stderr as `tasks: <message>`, exit code 1.

## Don't
- Don't commit. I do that.
```

Leave out what every programmer knows ("write clean code"), what the code shows, and long
texts (link to them). When the agent makes the same mistake twice, add a line. When a line
has done nothing for months, remove it. When you write IMPORTANT in capitals for the third
time, it should be a hook.

### Several AGENTS.md in one repository

In a repository with several parts, put what holds everywhere in the root, and a short one in each folder: `web/AGENTS.md`, `infra/AGENTS.md`. The nearest one weighs most. So the agent in `infra/` hears about `terraform plan`,
and not about CSS. If two of them disagree, it is up to the model, so don't let them.

### Settings are something else than instructions

`AGENTS.md` is *asked for*; settings are *enforced by the program*: model, permissions, sandbox, hooks, MCP.

| | Yours | The project's |
|---|---|---|
| Claude Code | `~/.claude/settings.json` | `.claude/settings.json` (in git), `.claude/settings.local.json` (only you) |
| Codex | `~/.codex/config.toml`, `~/.codex/<profile>.config.toml` | `.codex/config.toml`, read only in projects you trust |
| Copilot | `~/.copilot/settings.json` | `.github/copilot/settings.json`, `settings.local.json` |
| Antigravity | `~/.gemini/antigravity-cli/settings.json` | `.agents/` for rules, hooks and MCP |

A Codex set-up to begin with:

```toml
# ~/.codex/config.toml
sandbox_mode = "workspace-write"
approval_policy = "on-request"
model_reasoning_effort = "medium"

[sandbox_workspace_write]
network_access = false

[mcp_servers.host-facts]
command = "python3"
args = ["/home/you/ai-course/mcp/server.py"]
```

Keep the project's files in git, so that everybody gets the same; the local ones and all secrets in `.gitignore`. And read them when you clone somebody else's project: hooks and MCP servers are *programs that start on your machine*.

### Skills

A folder with a `SKILL.md`: a recipe the agent picks up *when the task fits*, or when you type
`/name` (Codex: `$name`). An open format (<https://agentskills.io>), the same file for all of them.

```markdown
---
name: release-notes
description: Write release notes from the git history. Use when asked for a changelog, release notes, or what changed since a version.
---

1. Find the last tag: `git describe --tags --abbrev=0`. No tag: use the first commit.
2. Read `git log <tag>..HEAD`. Open a commit when the message doesn't say what changed for a user.
3. Write RELEASE_NOTES.md with the headings Added, Changed, Fixed. One line each, written for
   the user of the program, not the programmer. Leave out refactoring.
4. Show the file and ask before you tag anything.
```

The **description** decides whether it is used at all: write what it does *and when*. A skill
can have scripts and reference files beside it; they cost nothing until needed. Skills replace
most of what "prompt files" and "custom commands" were for.

Read a skill from the Internet before you install it: it is instructions *and code* that run as you.

### Custom agents

A role with its own context, tool list and model:

```markdown
---
name: reviewer
description: Reviews changes for bugs. Use after code has been written, before a commit.
tools: Read, Grep, Glob, Bash
model: sonnet
---

You review a diff made by somebody else. Look only for things that make the program do the
wrong thing: wrong conditions, lost data, unhandled errors, missing tests for new behaviour.
For each finding: file and line, what goes wrong, a concrete input that shows it. Say so if
there is nothing. No comments on style. Don't change files.
```

That is `.claude/agents/reviewer.md`. The same idea is a `.github/agents/reviewer.agent.md` for
Copilot, and a TOML file for Codex (`name`, `description`, `developer_instructions`).

### Hooks

A command the *program* runs at a given moment: before a tool (`PreToolUse`), after it, when the
agent says it is done (`Stop`), when a session starts. Exit code 2 means **no**, and what the hook
writes to stderr is told to the model. In `.claude/settings.json`:

```json
{
  "permissions": {
    "deny": ["Bash(git push *)", "Read(./.env)"]
  },
  "hooks": {
    "PreToolUse": [
      { "matcher": "Edit|Write",
        "hooks": [{ "type": "command", "command": "\"$CLAUDE_PROJECT_DIR\"/.claude/hooks/protect.sh" }] }
    ],
    "Stop": [
      { "hooks": [{ "type": "command", "command": "python3 -m unittest discover -s tests 1>&2 || exit 2" }] }
    ]
  }
}
```

The `Stop` hook is the best one there is: the agent can't finish while the tests fail.

These are the two you need first. All the moments you can hook into, what differs between the four programs, and one hook that works in all of them: [module 4b](04b-cli-mastery.md).

**Mods** (Claude Code, October 2026) go one step further: a plugin with TypeScript that runs *inside* the program and can change prompts, tool calls and the screen, for instance a panel that shows what fills the context.
Claude can [write one from a description](https://code.claude.com/docs/en/plugins/mods/create). A mod runs with your rights and *isn't* in a sandbox, says the
[documentation](https://code.claude.com/docs/en/plugins/mods/overview) (the launch video says otherwise): read it before you install somebody else's.

### MCP: tools from outside

The Model Context Protocol connects any agent to any system that has an *MCP server*: GitHub,
GitLab, a database, Grafana, your own script. A server is a program that lists tools and runs
them; `~/ai-course/mcp/server.py` is a whole one in 80 lines. Local servers talk over
stdin/stdout, remote ones over HTTP with a login.

```
claude mcp add --scope project host-facts -- python3 /path/to/server.py     # writes .mcp.json
copilot mcp add host-facts -- python3 -B /path/to/server.py               # user config
codex mcp add host-facts -- python3 /path/to/server.py
```

Three warnings. Each server's tools take up context. A server runs with *your* rights. And
what it returns is text from outside, which can contain instructions (module 8). So can the *descriptions* of its tools, which
you normally never see: [ten things that can go wrong](08-sandboxing.md#mcp-servers-what-can-go-wrong). If a
command-line tool does the job (`gh`, `kubectl`), the agent can already use that.

### Discovering community MCP servers

The Model Context Protocol has become an open standard (<https://modelcontextprotocol.io>). Instead of writing custom plugins for every AI tool, you or your team connect existing servers:

- **Where to find them:** The official directory at <https://modelcontextprotocol.io> and curated community registries on GitHub (`modelcontextprotocol/servers`).
- **Key servers for DevOps and Ops:**
  - **Databases:** PostgreSQL, SQLite, Redis, Elasticsearch (query schema, explain plans, read-only queries).
  - **Infrastructure:** Kubernetes MCP server (pods, deployments, namespaces, events), Docker MCP, Proxmox VE MCP.
  - **Observability:** Grafana MCP (PromQL, Loki log queries, dashboards, active alerts).
  - **Version Control & CI:** GitHub MCP, GitLab Duo MCP.
- **Context budget warning:** Every tool exposed by an MCP server adds its name, description, and JSON argument schema into the agent's context window on *every single request*. Connecting 10 servers can easily consume 10,000 to 20,000 tokens before you even type your prompt. Keep them scoped to specific projects (via `.mcp.json`) rather than enabling everything globally.

## Exercises

In `~/ai-course/tasks` on the VM, with the agent you prefer. File names are for the checker.

1. **AGENTS.md.** Ask for a small change *without* the file, and note what you had to correct.
   Then write `AGENTS.md`. Start a new session, ask again.
2. **Prove it is read.** Ask in a new session: "What are the rules of this project, and which
   file are they from?"
3. **A skill.** Make `.agents/skills/release-notes/SKILL.md`, link it for Claude, and get it used
   *without naming it*: "What's new since the first commit? Write it for the users."
4. **A custom agent.** Make the reviewer above, and have it review your last commit.
5. **A hook that says no.** Make `.claude/hooks/protect.sh`, which refuses changes to anything
   under `tests/`. Test it by hand first, then ask the agent to delete a test.
6. **A Stop hook.** Add the one above. Break a test on purpose, ask an unrelated question, and watch.
7. **MCP.** Read `~/ai-course/mcp/server.py`. Connect it, and ask "How much disk space is free?".
   Then add a second tool, `failed_units`, that returns the output of `systemctl --failed`.
8. **Spring cleaning.** `/context` in Claude Code: how much do instructions, skills and MCP
   tools take before you have said a word?

## How to solve

1. Use the example. The tests command is the most valuable line.
2. If it can't answer: wrong name or folder, or the session is older than the file.
3. If the skill isn't picked, the description lacks the words you used. `/release-notes` forces it.
   Check the format: `---` on the first line, `name` equal to the folder's name.
4. `Use the reviewer agent on the last commit`. It has its own context: that is why it sees things
   the author doesn't (module 7).
5. The hook gets the call as JSON on stdin:

   ```bash
   #!/bin/bash
   # refuse edits under tests/
   file=$(jq -r '.tool_input.file_path // empty')
   if [[ $file == */tests/* || $file == tests/* ]]; then
       echo "tests/ is protected: ask the user to change tests" >&2
       exit 2
   fi
   ```

   ```
   chmod +x .claude/hooks/protect.sh
   echo '{"tool_input":{"file_path":"/x/tests/test_tasks.py"}}' | .claude/hooks/protect.sh; echo $?   # 2
   echo '{"tool_input":{"file_path":"/x/tasks.py"}}' | .claude/hooks/protect.sh; echo $?              # 0
   ```

   Now ask the agent to remove a test *with a shell command* instead. `sed -i` goes straight past
   an Edit hook. Either match `Bash` too, or see that real protection is somewhere else: file
   permissions, a sandbox, or a review on the server.
6. It gets the test output back, and starts fixing. That is how you make "done" mean done. (Make
   sure it fixes the program, not the test.)
7. Add an entry to `TOOLS` and a branch in `handle()`. Restart the agent; the tool list is read at
   the start. `./server.py --selftest` shows whether the program itself works.
8. Remove what you don't use. Tens of thousands of tokens before the first question is common in
   a setup that has grown for a year.
