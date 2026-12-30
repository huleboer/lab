# 7. Context, memory, and one agent or many

> **Estimate:** Read: ~15 min | Exercises: ~2.5 h | Total: ~3 h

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

### The "Needle in a Haystack" and "Lost in the Middle" traps

Modern models boast context windows from 128,000 to 2,000,000 tokens. But large context windows create two serious traps:

- **Attention dilution:** When you dump 50,000 tokens of raw logs, huge diffs, or entire codebases into the prompt, the model's reasoning and tool-calling accuracy drop sharply.
- **Lost in the middle:** Empirical benchmarks show that transformer models recall information placed near the very beginning (system prompt) and the very end (latest turn) far better than critical facts buried in the middle third of a large context.
- **The operational rule:** Filter data *before* the model sees it (`grep -E`, `jq`, `sed`, or targeted file reading). Always point to the exact location rather than hoping the model will fish the needle out of a noisy haystack.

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

### The harness: everything around the model

The harness (module 1) is the program that puts things on the desk and carries out what the model asks for. All of them have
the same parts, so these are what to look for in a new one:

| Part | The question it answers | More in |
|---|---|---|
| **The loop** | when does it call the model again, and when does it stop? | module 12b |
| **Instructions** | what is always on the desk? The system prompt, `AGENTS.md`, skills | module 6 |
| **Tools** | what can it do: read, edit, run, search, MCP? | module 6 |
| **Context** | what is fetched, cut short, compacted? | this module |
| **Memory and state** | what survives a new session? | this module |
| **Brakes** | what needs a yes, and what is impossible? | module 8 |
| **Checks** | how does it find out that it was wrong? Tests, linters, hooks | modules 6 and 15 |
| **Helpers** | can it start other agents, and what do they get to know? | this module |

You can't change the model. Most of the harness you can, and that work is often called **harness engineering**. The habit behind
it: *when the agent makes the same mistake twice, don't only correct it. Change something so that it can't happen again, or is
found at once.*

| It keeps... | Weak: say it again | Better: change the harness |
|---|---|---|
| using the wrong test command | "no, use unittest" | the command in `AGENTS.md` |
| saying "done" with failing tests | "remember to run the tests" | a hook that runs them and sends the errors back |
| touching files it shouldn't | "don't edit `migrations/`" | a deny rule, or a sandbox |
| filling the desk with logs | "read less" | a script that prints only the errors |
| forgetting where it was | explaining again | `PLAN.md` |

From weak to strong: a request in the chat, a line in `AGENTS.md`, a check that reports the error, a limit that makes it impossible.
Use the weakest one that works. And **clear out now and then**: every rule takes space on the desk, and a rule made for last
year's model may only be in the way today.

### Loop engineering: four ways it goes wrong

The newest word for the same work. A prompt is one question; a **loop** is *do, check, try again* without you in between (`/goal`, `/loop`, a script with `claude -p`). What you design is then not the
question, but when it stops and who checks. Google's [4 ways loop engineering fails](https://www.youtube.com/watch?v=ruNekO9De8E) (August 2026, 5 min) names the faults; what to do is partly ours:

| It fails because | What you see | What to do |
|---|---|---|
| **it never stops** | the same attempt again and again, and the quota is gone | a limit on rounds, time and money; stop when two rounds give the same error |
| **nobody checks** | "done", because the agent believes itself | a check it can't change: tests, a linter, another agent with a fresh context |
| **the goal is vague** | "make it better" is never finished | a goal a command can answer: "`./test.sh` ends with 0" |
| **it has grown too large** | one loop plans, builds, tests and publishes, and loses the thread | split it in steps with a check between them: a workflow (below, and module 12) |

So before you let something run by itself, write three lines: *what is done, who decides that, and when does it give up?* If you can't fill in the second one, stay at the keyboard.

**If you know Kubernetes, you know this already.** A controller compares what is wanted with what is, does one thing, and looks again. [Loop Engineering is just K8s-style cybernetics](https://www.youtube.com/watch?v=Z_5jpbnW5Dc) (TMLS, 2026, 42 min) builds an agent loop that way, and three of its rules are worth taking:

- **The checks lie where the agent can't write.** In the demo the agent lowers the pass mark from 0.85 to 0.84 instead of making the model better, and the loop refuses the change because the *check* was touched. Without that it would have looked like a success.
- **One goal, one commit.** What passed is saved, what didn't is thrown away. If the loop is killed halfway, it starts from the last good commit, not from half a file.
- **It counts steps backwards.** Two repairs that broke something else, or three refusals, and it stops with a report to a person.

Before you trust it, give it a change you *know* should be refused.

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

### Antigravity: five ways to use several agents

Antigravity has the most ready-made patterns, so it is a good place to see the difference between them. From Google's
[guide to choosing](https://antigravity.google/docs/learn/choosing-an-agent-pattern/), read on 2026-12-27; we haven't run them:

| | What happens | Choose it when | Plan |
|---|---|---|---|
| **Subagent** | one helper with a side task, reports back | research, a test run | all |
| **Orchestrator** (in `/model`) | a large model plans and checks, a fast one does the work; still one conversation | one change through several files | paid |
| `/boost` | one makes, the next tries to break it, again until it holds | the problem is *deep*: a strange bug | paid |
| [`/swarm`](https://antigravity.google/docs/swarm/) | a coordinator, named workers and a `@verifier` on a shared message board | the work is *broad*, and the parts must fit together | all, preview |
| [`/run-workflow`](https://antigravity.google/docs/dynamic-workflows/) | the agent writes a Python script that starts agents side by side or in steps | the same check on many things; you want to run it again | all |

(`/teamwork` is the sixth, for projects of hours and days: it interviews you first, and has its own critics and auditors. Paid.)

**The swarm as a graph.** Each agent is a *node*, with a clean context of its own. The board is what connects them:

```
                      you
                       |
                 coordinator            splits the work, writes no code
                 /     |     \
          @parser  @export  @docs       one owner per file
                 \     |     /
                   @verifier            reads the diffs, runs the tests, sends errors back
```

Everything they tell each other is on the board, so you can read it: `/swarm board` in the CLI, and in the app the tabs *Board*, *Members* and **Graph**, which
draws who talked to whom. Workers waiting for something use no tokens. The rest do, each for itself.

What decides whether it goes well is the task you give:

```
/swarm Add export to CSV, colours in the list, and tests for both.
One worker owns tasks.py, one owns tests/. Nobody else edits those files.
At most 3 workers, on Gemini Helium. The verifier runs: python3 -m unittest discover -s tests
Done when all tests pass. Stop and ask me if two workers need the same file.
```

So: **who owns which file, how many at most, which model, how to check, when to stop.** Workers share your folder unless you ask for a working copy each.

**Nodes you define yourself.** A permanent role is a file, `.agents/agents/reviewer/agent.md`, and appears under `/agents`:

```markdown
---
name: reviewer
description: Reviews a diff for bugs and security holes. Reads only.
---
Review the diff you are given. For each finding: file:line, the input that triggers it, what happens.
Never edit files.
```

"Never edit" is only a request here; the [Python SDK](https://antigravity.google/docs/sdk/subagents/) can enforce it. There you list the subagents in code, each with its
own instructions, model and tools, and one without a list of tools can only read.

**The same thing elsewhere**: agent teams in Claude Code, `/fleet` in Copilot, CrewAI (module 12) if you want to build it yourself.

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
7. **A swarm.** On a new branch, in `agy`: the `/swarm` task above. Follow it with `/swarm board`. Note `/usage` before and after. Who found the errors: a worker, the
   verifier, or you?
8. **A workflow.** `/run-workflow Review each .py file here in parallel, read only, for errors that lose data. One line per file.` *Read the script* before you approve it.
   What does each agent get to know?
9. **One model, two harnesses.** Choose a model that two of your programs both offer, for example the same Claude Sonnet in Claude Code and in Copilot CLI (`/model`), with
   the same effort if both let you set it. Two worktrees from the same commit, and the same request, word for word: "Add `edit ID TEXT`, with tests." Compare the diff,
   the number of tool calls, what it asked you about, and whether it ran the tests. Then find one mistake or detour, and change the *harness* so that it doesn't come back.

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
7. Look for: did the workers keep to their files, and did the verifier *run* the tests or only say so? `git diff --stat main` answers the first, and running the tests yourself the
   second. On the free plan the quota may end midway: a member then pauses, and continues when you write to it after the quota is back.
8. Only what the script puts in its prompt: not your conversation, nor the other agents. If something is missing there, say no and ask for it. A good script can be saved in
   the project and run again.
9. The model is the same, so what differs comes from the harness, or from chance: the same program gives different answers from one run to the next. Do two or three runs in
   each before you conclude. Look at which files it read first, whether it found the test command, and when it thought it was done. The fix is right if a *new* session, with
   the same request and no extra hint, now avoids the mistake: a line in `AGENTS.md` for something it didn't know, a hook or a rule for something it knew and didn't do.
   (Module 5's exercise 5 compares two whole packages, model and harness together. Good for choosing a tool, but it doesn't tell you *why* one was better.)
