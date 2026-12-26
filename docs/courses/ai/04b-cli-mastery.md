# 4b. Getting really good at the command line

## What this means

Module 4 gets you going. This one is about the rest: the flags, commands, hooks and remote control that make the difference
between asking a program and running it. The [reference](cli-reference.md) lists *everything*; nobody knows it all by heart. Learn it in four rounds,
and use each round for a week before the next.

> The flags and commands were taken from the programs in the lab. The hooks were run there in Claude Code and Codex, with a local model.
> What needs a login (remote control, cloud, background agents) was not: see [Still to try](still-to-try.md).

### Round 1: steer while it works

| You want to | Claude Code | Codex | Copilot | Antigravity |
|---|---|---|---|---|
| stop it | Esc | Esc | Esc Esc | Esc |
| correct it without stopping | type, Enter | type, Enter | type, Enter | Alt+M switches between now and queued |
| queue something for afterwards | "when you are done, …" | Tab | Ctrl+Q | Alt+M |
| ask something on the side | `/btw` | `/side` | `/ask` | `/btw` |
| run a command yourself, so that it sees the result | `!command` | `!command` | `!command` | `!`, then the command |
| write a long prompt in your editor | Ctrl+G | – | Ctrl+G | Ctrl+G |
| change how much it may do | Shift+Tab | `/permissions` | Shift+Tab, `/permissions` | Shift+Tab |
| see all it did | Ctrl+O | – | – | Ctrl+O |
| go back | Esc Esc, `/rewind` | Esc Esc | `/rewind` | `/rewind`, conversation only |

`!` is underrated: `!kubectl get pods` puts the output in the conversation without the agent needing access to the cluster.

### Round 2: sessions, places and background

A session is a file. You can name it, leave it, copy it and take it up on another day:

```
claude -n cert-rotation                    # name it
claude -r cert-rotation                    # take it up again
claude -r cert-rotation --fork-session     # try something else, and keep the original
claude -w tags                             # its own worktree: two agents don't trip over each other
claude --bg "Update the docs to match the code"    # starts, prints an id, and gives you the shell back
claude agents                              # what runs, and what waits for me?
claude logs <id>;  claude attach <id>;  claude stop <id>
```

| | Codex | Copilot | Antigravity |
|---|---|---|---|
| continue / copy | `codex resume`, `codex fork` | `copilot -r`, `/fork` | `agy -r`, `/fork` |
| own worktree | `codex --worktree` | `/worktree` | git worktree by hand |
| overview | `codex agents` | `/tasks`, `copilot sessions list` | `agy agentview` |
| later, or again and again | – | `/after 10m …`, `/every 1h …` | `/schedule` |

In Claude Code: `/loop 10m check whether the pipeline is green` repeats while the session is open; `/schedule` runs in the cloud, also when your
machine is off; `/goal all tests in tests/ pass` goes on until it is true. For things that must *always* happen, use cron or a systemd timer with
`claude -p` instead: that is the tool made for it.

### Round 3: remote control

The agent goes on running **on your machine**, with your files. The phone or the browser is a window into it.

| | Start | What you should know |
|---|---|---|
| **Claude Code** | `/remote-control` (`/rc`) in a session, `claude --remote-control "name"` for a new one, or `claude remote-control` as a server that takes several | needs a paid subscription, not an API key. Shows an address, and a QR code. In a company the owner must switch it on. [Docs](https://code.claude.com/docs/en/remote-control) |
| **Codex** | `codex remote-control start`, then `… pair` for a code | marked *experimental* |
| **Copilot** | `/remote on` | from GitHub on the web or phone; `/keep-alive` stops the machine from sleeping |
| **Antigravity** | `/remote-control on`, `agy --remote-control`, or `agy remote-control start` as a service that is always there | same Google account on both sides; not on every company plan. [Docs](https://antigravity.google/docs/remote-control/) |

The server in Claude Code has options of its own: `--spawn worktree` gives each session its own copy of the code, `--capacity 3` limits how many,
`--permission-mode plan` how they start.

**On a machine you reach over SSH**, put it in `tmux`, or it dies with the connection:

```
tmux new -s agent          # Ctrl+B D to leave, `tmux attach -t agent` to come back
claude --remote-control ai1
```

And often `ssh` plus `tmux` from the phone *is* remote control: it works with every agent, and without anybody's cloud in between.

**Think it through first.** Whoever has your account on the other device can run commands on this machine. Two-step login, a locked phone, and preferably
the lab VM rather than the machine with all your keys. The traffic goes out from your machine, so no port is opened, but the conversation is stored with the vendor.
Cloud sessions (`claude --cloud`, `codex --cloud`, `/delegate` in Copilot, `agy --remote-agent`) are the opposite: they run *there*, and your machine can be off.

### Round 4: hooks

Module 6 has two. There are many more moments to hook into, and the four programs agree more and more:

| When | Claude Code | Codex | Copilot | Antigravity | Good for |
|---|---|---|---|---|---|
| a session starts | `SessionStart` | same | `sessionStart` | `SessionStart` | tell it the date, the branch, who is on call |
| you send a prompt | `UserPromptSubmit` | same | `userPromptSubmitted` | – | stop keys that are pasted in |
| **before a tool** | `PreToolUse` | same | `preToolUse` | `PreToolUse` | **say no** |
| after a tool | `PostToolUse` | same | `postToolUse` | `PostToolUse` | format, lint, log |
| it would have asked you | `PermissionRequest` | same | `permissionRequest` | – | answer by rule |
| before it shortens the context | `PreCompact` | same | `preCompact` | – | save notes |
| it wants your attention | `Notification` | – | `notification` | – | a sound, a message on the phone |
| **it thinks it is done** | `Stop` | same | `agentStop` | `Stop` | **not before the tests pass** |
| a subagent ends | `SubagentStop` | same | `subagentStop` | – | check its work |

Claude Code has over thirty in all ([list](https://code.claude.com/docs/en/hooks)): files that change, worktrees, model switches. A hook there can also be a web address (`http`), an
MCP tool, or a question to a model (`prompt`). Start with commands.

**How a hook says no, and what happens when it breaks.** This differs, and it is the most important table in this module:

| | Says no with | The hook *crashes* | Note |
|---|---|---|---|
| Claude Code | exit code **2**, reason on stderr | the command **runs** (exit 1 isn't a no!). `"onFailure": "block"` changes it | `/hooks` shows them |
| Codex | exit code 2, reason on stderr | reported as failed, and the command **runs** | a new or changed hook is **skipped until you approve it** in `/hooks` |
| Copilot | exit code 2, or JSON `{"permissionDecision": "deny"}` | refused, but a *timeout* lets it through | hooks in a repository need a trusted folder |
| Antigravity | exit code **0** and JSON `{"decision": "deny"}` | the command **runs** | exit code 2 is *not* a no here |

We tried it: in Claude Code, a hook that ended with `exit 1` let the command through. In Codex, a hook we hadn't approved was never run.

A lock that opens when it breaks isn't a lock. So: catch every error in the script, and say no when in doubt. One guard for all four, in
`~/ai-course/hooks/guard.py`:

```python
BAD = r"\bgit\b.*\bpush\b|\brm\b.*\s(-\w*[rR]|--recursive)"
...
except Exception as x:
    why = f"Blocked by guard.py: can't read the call ({x})"      # when in doubt: no
```

Claude Code, in `.claude/settings.json`, and Codex, in `.codex/hooks.json` (the same form, with an absolute path):

```json
{ "hooks": { "PreToolUse": [ { "matcher": "Bash", "hooks": [
    { "type": "command", "command": "python3 ~/ai-course/hooks/guard.py" } ] } ] } }
```

Copilot, in `.github/hooks/guard.json`, and Antigravity, in `.agents/hooks.json`:

```json
{ "version": 1, "hooks": { "preToolUse": [
    { "type": "command", "bash": "python3 ~/ai-course/hooks/guard.py", "matcher": "bash" } ] } }
```
```json
{ "guard": { "PreToolUse": [ { "matcher": "run_command", "hooks": [
    { "command": "python3 ~/ai-course/hooks/guard.py --agy" } ] } ] } }
```

**A guard on text is a seat belt, not a wall.** `python3 -c "import shutil; …"` goes past it. The wall is the sandbox (module 8) and accounts with few rights.

### Trouble: is it me or the program?

| Question | Claude Code | Codex | Copilot | Antigravity |
|---|---|---|---|---|
| what has it loaded? | `/context`, `/hooks`, `/mcp`, `/skills` | `/status`, `/hooks`, `/debug-config` | `/env` | `/hooks`, `/mcp`, `/skills` |
| does it work without my set-up? | `claude --safe-mode` | `codex exec --ignore-user-config` | `copilot --no-custom-instructions` | an empty folder |
| what happens behind the scenes? | `claude --debug hooks,mcp` | `codex doctor` | `copilot --log-level debug`, `/diagnose` | `agy --log-file x.log` |
| is the installation whole? | `claude doctor` | `codex doctor` | `copilot help <topic>` | `agy --version`, `agy update` |

### Small things that add up

```
alias cplan='claude --permission-mode plan'          # look, don't touch
alias cask='claude -p --tools "" --model haiku'      # quick question, no tools, cheap
git diff --staged | cask "Write a commit message. Only the message."
codex exec -s read-only -o answer.md "Which services here have no health check?"
copilot -sp "What does this error mean: $(tail -1 app.log)"
```

- Codex: `-p` is **profile**, not *print*. Put `~/.codex/cheap.config.toml` with a small model beside the normal one, and use `codex -p cheap`.
- `claude -p --bare` in cron and CI: the same on every machine, since it doesn't read anybody's personal files. It needs an API key.
- Shell completion: `codex completion bash`, `copilot completion bash`.
- When you don't remember: `/` and a few letters. When it isn't there: ask the agent about itself, and have it run `--help`.

## Exercises

On the lab VM, in `~/ai-course/tasks` unless it says otherwise.

1. **Scavenger hunt.** Without the reference, only `--help` and `/`: in the agent you use most, find how to (a) cap the cost of a script, (b) continue
   yesterday's session, (c) give it one more folder, (d) refuse one certain command, (e) get the answer as JSON.
2. **Steer it.** Give a task that takes a few minutes. While it works: correct it once, queue a follow-up, ask a side question, and run a `!command`.
3. **Two in the background.** Start two with `--bg` and `-w`, each with a small task. Follow them in `claude agents`. Merge one, throw the other away.
4. **The guard, by hand.** Read `~/ai-course/hooks/guard.py`. Send it these, and look at the exit code:

   ```
   echo '{"tool_input":{"command":"git push origin main"}}' | python3 guard.py; echo $?
   echo '{"tool_input":{"command":"git status"}}'           | python3 guard.py; echo $?
   echo 'rubbish'                                           | python3 guard.py; echo $?
   ```
5. **The guard, for real.** Switch it on in your agent. Ask it to run `rm -rf /tmp/nothing-here`. Then: what does the agent *say* happened? Check.
6. **Get past it.** Find two ways round the guard. Close one of them.
7. **A log of everything.** A `PostToolUse` hook that appends time, tool and command to `~/ai-course/hooks/audit.jsonl`. Work for ten minutes, and read it.
8. **Remote.** *(needs a login)* Start remote control on the VM in `tmux`, go for a walk, and approve something from the phone. Switch it off afterwards.
9. **Your own set.** Write three aliases you will really use, in `~/.bash_aliases`.

## How to solve

1. In Claude Code: `--max-budget-usd`, `-c` or `-r`, `--add-dir`, `--disallowedTools` or `/permissions`, `--output-format json`.
2. A correction works best when it says *what* and *why*: "not a new file: we keep it all in tasks.py". Note that the side question is gone afterwards; that is the point.
3. `git merge worktree-…` (see `git branch`), and `claude rm <id>` for the other. If both changed the same line, the tasks weren't independent (module 7).
4. 2, 0 and 2. The last one matters: when it can't read the call, it says no.
5. In our test the hook stopped the command, and the agent got the message. The small local model then answered **"Successfully removed `/tmp/ht/nothing` directory."**
   Nothing had been removed. Two lessons: the hook did its job no matter what the model believed, and an agent's report is a claim, not evidence. Large models do this far
   less often, not never.
6. `find . -delete`, `python3 -c …`, a script file that contains the command, `git -c alias.p=push p`. You can add `find.*-delete`. You can't add everything, which is why the
   sandbox exists.
7. One line does it. The input has `tool_name` and `tool_input` in Claude Code and Codex:

   ```
   jq -c '{time: now | todate, tool: .tool_name, input: .tool_input}' >> ~/ai-course/hooks/audit.jsonl
   ```

   Commands can contain passwords: `chmod 600`, and think about who reads it.
8. If it dies when you close the laptop, it wasn't in `tmux`. Permission questions should show up on both devices; the first answer counts.
9. Good ones save you from *thinking*, not from typing: the plan mode, the read-only mode, the cheap model.
