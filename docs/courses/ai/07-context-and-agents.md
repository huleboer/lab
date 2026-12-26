# 7. Context, memory, and one agent or many

## What this means

### The context is the agent's desk

Everything lies on it: instructions, tool descriptions, files read, command output, the whole
conversation. When it fills up, three things happen: each turn costs more, the model misses
things in the pile, and at some point the program must **compact**: replace the conversation
with a summary, and details are lost.

So keep the desk clean:

- **New task, new session** (`/clear`). The best habit in this course.
- **Look** at `/context` now and then.
- **Compact on purpose**, between two steps, and say what matters: `/compact keep the decisions
  about the file format`.
- **Point, don't dump**: "the error is in `deploy.log`, look for the first ERROR", not 5,000
  pasted lines.
- **Put what must survive in a file.** A `PLAN.md` that the agent updates survives any
  compaction, any new session, and any change of tool.
- **Two failed attempts: start again** with a better request that says what didn't work.

### Memory

The model remembers nothing (module 1). What is called memory is files that get put back:

| | Written by | Good for |
|---|---|---|
| `AGENTS.md`, `CLAUDE.md` | you | rules, commands; shared with the team in git |
| Automatic memory (Claude Code `MEMORY.md`, Codex memories, Copilot Memory, Antigravity `/learn`) | the agent | your corrections and preferences |
| `PLAN.md`, `NOTES.md` in the project | the agent, when you ask | the state of a large task |
| Chat memory (web apps) | the app | facts about you |

Read what it has saved about you now and then (`/memory` in Claude Code, settings in the
apps), and delete what is wrong. A wrong memory is repeated in every session. Requirements
belong in `AGENTS.md`, not in memory.

### Several agents: is it because of memory?

**Yes, mostly**, if by memory you mean the context window. A **subagent** gets an empty desk of
its own. It can read forty files and come back with ten lines, and the main agent's desk only
gets the ten lines. That is the most important reason. (It is not about RAM: the models run at
the vendor. Locally it is the opposite, each parallel request needs *more* video memory.)

The other reasons:

- **Fresh eyes.** The one who wrote the code defends it. A reviewer that hasn't seen the
  conversation finds more.
- **Parallel work.** Independent things at the same time.
- **Different rights and models.** A reader that can't write; a cheap model for bulk work.

And what it costs:

- **Tokens.** Each agent reads for itself. A team easily costs several times as much as one agent.
- **Lost information.** The subagent knows only what it was told, and the main agent only what
  it reported. "Why did you do that?" often has no answer.
- **Collisions.** Two agents in the same file overwrite each other.

| Situation | Use |
|---|---|
| Ordinary task, steps that build on each other | **one agent** |
| "Find where X is used in this large codebase" | one, with a subagent for the search |
| Review of what was just made | a subagent, or a new session |
| Three independent features | three sessions, **each in its own worktree** |
| Four theories about a bug | parallel subagents, one per theory |
| Large job where the parts must talk to each other | a team (Claude Code agent teams, `/fleet` in Copilot, `/swarm` in Antigravity); try one agent first |

Rule of thumb: *one agent until you can say exactly what the second should do without asking
the first*.

### Worktrees

A git worktree is another folder with another branch of the same repository. Files don't
collide; everything else (ports, databases, the machine) is still shared.

```
claude --worktree tags              # makes .claude/worktrees/tags and works there
git worktree add ../tasks-export -b export && cd ../tasks-export && codex
git worktree list; git worktree remove ../tasks-export
```

VS Code's Agents window, Codex (`/worktree`) and Antigravity do it for you.

## Exercises

In `~/ai-course/tasks`.

1. **See the desk fill up.** In Claude Code: `/context`. Then "read every file in this project
   and /usr/share/doc/git/RelNotes/2.4*". `/context` again. `/clear`, and once more.
2. **The same with a subagent.** "Use a subagent to find out which git version introduced
   `git switch`, by reading the release notes in /usr/share/doc/git. Tell me only the version."
   Compare `/context`.
3. **Survive a restart.** Ask for a plan for a "recurring tasks" feature, written to `PLAN.md` as a
   list of steps with checkboxes. Have it do *one* step and tick it off. Close the program. New
   session: "Continue with PLAN.md, the next step only."
4. **Two at a time.** Two worktrees: one agent adds `export` to CSV, the other adds colours to
   `list`. Merge both. Was there a conflict? Who should solve it?
5. **Fresh eyes.** Ask the agent that wrote the code whether it is good. Then ask a new session:
   "Find bugs in `git diff main~2`". Compare.
6. **Count the cost.** Do one task with one agent, then `git stash` and do it with "a team of
   three: one implements, one writes tests, one reviews". Compare `/usage`, time and result.

## How to solve

1. Reading fills the desk with whole files, and they stay there. (If the documentation isn't
   installed, any large folder does the job.)
2. The answer is 2.23. The files went on the subagent's desk, not yours.
3. `PLAN.md` was the memory. This works between different tools too: plan in Claude, build in Codex.
4. Probably one in `main()`, since both touch the argument handling. Let an agent solve it, with
   both branches' purpose explained, and run the tests afterwards.
5. The new session usually finds something the first one "considered fine".
6. For a task this small the team is almost always slower and dearer, and no better. That is
   the point of the exercise.
