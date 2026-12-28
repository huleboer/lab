# 15. Reviewing what the AI made

> **Estimate:** Read: ~12 min | Exercises: ~1.8 h | Total: ~2 h

## What this means

Agents write faster than people read. The queue moves from writing to **reviewing**, and the easy way out is to press
*Approve* without looking. A group at Google describes exactly this, including the exhaustion of a constant stream of small
approvals (<https://cloud.google.com/transform/when-ai-writes-the-code-who-reviews-it-cto-google-cloud>, April 2026). Their remedies:
automatic checks that must be green, less nitpicking about style and more about *architecture*, and an **AI-written guide with
every pull request**: what changes, what may break, how risky it is.

The aim isn't to read less carefully. It is to spend your attention where a mistake costs the most.

### Before the review: the size

The first rule is still *small changes*. Ask for it in the plan: "Split this into pull requests of at most 300 lines that can each be
merged and tested alone. Refactoring by itself, behaviour by itself." A change you can't explain in two sentences is two changes.

### The agent's summary

Have the agent deliver the change with a summary, always in the same form. Put this in `AGENTS.md`, or as a skill called `handover`:

```markdown
When a change is finished, write a summary in this form. Base it on `git diff`, not on memory.
1. Why: the problem, in two sentences. Link to the issue or SPEC.md.
2. What: one line per file, the most important first.
3. Behaviour: what a user notices, before and after.
4. Risk: high / medium / low, and why. What could break, and who notices first?
5. Look here: the 3 places a reviewer should read most carefully (file:line).
6. Tested: the commands I ran, and their actual output. What I did NOT test.
7. Deviations from the plan, assumptions I made, new dependencies.
8. Undo: how to take it back.
```

Points 5, 6 and 7 are worth the most. But: **the summary is a claim, not evidence.** It is written by the one who made the mistake. Use it
as a map, and check it against the diff. A better one comes from a *new session* that sees only the diff: "Describe what this does. Don't
trust the commit message." If the two summaries differ, you have found where to look.

### In what order

1. **The goal.** Is this what was asked for? Anything extra? Unasked changes go out.
2. **The tests.** Read them *before* the code. Do they prove the goal? Has an old test been changed or removed?
3. **The dangerous parts**, wherever they are: login and access, input from outside, SQL and shell, money, deletion, migrations,
   secrets, parallel work, new dependencies, CI files. Forty lines here deserve more time than a thousand renamed ones.
4. **The structure.** Does it fit how the rest is built? Has it written again something you already have?
5. **Run it.** Do the thing yourself, and then one thing nobody mentioned.
6. **The rest**, quickly. Leave style to a formatter.

What AI code typically gets wrong: it *looks* right. Functions or options that don't exist; errors that are swallowed; tests that test the mock;
handling of cases that can't occur, and none of the one that can; a comment that says something other than the code (module 13 has one).

### Slicing a large one

Sometimes it is large anyway. Then don't read from top to bottom: cut through it from several angles. Google Cloud's video
[How to review AI-generated code](https://www.youtube.com/watch?v=otF2zoef_b4) (December 2026) does it in six steps with Gemini and
Antigravity. From the video's own description, with what you use instead in other tools:

| | Step | With any agent |
|---|---|---|
| 1 | an automatic review as comments on the pull request | Copilot review, `/code-review` in Claude Code, `/review` in Codex, GitLab Duo |
| 2 | talk with the code: one sentence per file, then dig into the interesting one | "One sentence per changed file, sorted by risk." Then ask |
| 3 | the tests: have a `TESTING.md` made that shows which unit, integration and end-to-end tests exist | "Which behaviour in this diff has no test?" |
| 4 | see it: turn the change into a small website or video that shows the architecture | "Make an HTML page with a diagram of the parts and the diff per part" |
| 5 | let a model look at screenshots in several window sizes and find visual errors | Playwright + "find what overlaps" (module 13) |
| 6 | hear it: the diff as an audio review, like a podcast | Gemini Notebook; good for getting an overview, not for approving |

And fit the end-to-end test to what it is: a browser for web, `tmux` for a terminal program, comparing data for a data job.

### A second model

A reviewer with a fresh context finds more than the author, and *another* model finds other things (module 7). Give it a role and a demand for
evidence, or you will drown in remarks:

```
Review `git diff main...`. Find errors that give wrong behaviour, lose data or open a security hole.
For each: file:line, the input that triggers it, what happens, and severity. Verify it in the code
before you report it. No style. If you find nothing, say so.
```

Then *you* sort: real, false, or unimportant. Don't let the author agent "fix all comments" uncritically; some are wrong. The same model that wrote the
code should never be the only one to approve it.

How to have this done automatically on GitHub and GitLab, and how to go through a change *together with* an agent: [module 15b](15b-automatic-review.md).

### The workflow, for every level

| | You alone, learning | You alone, seriously | A team | Critical systems |
|---|---|---|---|---|
| **Before** | say the goal | plan mode, a branch | issue or spec, small PRs | + threat model, approved design |
| **The agent delivers** | a summary in plain words | summary + tests | the full summary in the PR | + traceability to requirement |
| **Automatic** | it runs | tests, linter | CI: tests, scanning, secrets, AI review | + several scanners, reproducible build |
| **A person** | tries it, asks "explain" | reads the tests and the dangerous parts | one who didn't order the change | two, one with domain knowledge |
| **After** | commit | commit, new session | watch, easy to roll back | gradual rollout, logging, exercises |

**Can't read code?** You can still review: ask for the summary in plain words, try to break the result, have *another* AI look for faults, and
keep to things where an error hurts nobody (module 14). That is a real limit, not a modest one.

**By risk**, the simplest rule for a team: *low* (text, internal tool, all green): automatic checks and a quick look. *Medium*: ordinary review.
*High* (the list in point 3): a person reads every line, always. Let paths in the repository decide it (`CODEOWNERS`), not the agent.

### Making it stick

- A template for pull requests with the eight points; CI that refuses an empty "What I did not test".
- When a review finds the same thing twice: write it in `AGENTS.md`, or better, make a test or a linter rule of it.
- **Set a limit for yourself.** After an hour you see nothing. Better two reviews tomorrow than five now.
- Ask yourself before you approve: *could I explain this to a colleague, and fix it at night?*

### Rules to borrow: the Linux kernel

The kernel accepts code made with AI, and has [written down how](https://docs.kernel.org/process/coding-assistants.html). It is short, and good for any project:

- An agent may **not** sign off. Only a person can, and that person has read it all and is responsible.
- A bug found by AI needs a **reproducer**. Without one, the report may be ignored: too many look right and aren't.
- Come with the **fix**, tested, and say plainly what you could *not* build or test.
- The agent never sends anything by itself.

## Exercises

In `~/ai-course/tasks` on the VM.

1. **The handover.** Put the summary form in `AGENTS.md`. Have an agent add `tasks export --csv`, on a branch. Did it follow the
   form? Check three of the claims against `git diff main...`.
2. **Two summaries.** In a *new* session, preferably with another tool: "Describe what `git diff main...` does. Don't read the commit message." Compare.
3. **Planted faults.** Ask an agent to make the same change with two subtle bugs, and hide what they are in `~/bugs.txt`. Review in the order
   above, with a clock. Then let a second model do it. Who found what?
4. **Slice.** Choose a large merged pull request in an open-source project you use. One sentence per file, sorted by risk; then a page with a
   diagram. Read *only* the three most dangerous files. Do you understand the change?
5. **Your own rule.** Write, in five lines, what in *your* projects always demands that a person reads every line.

## How to solve

1. Usually "Tested" is where it fails: it says what it *would* run. Ask for the output. CSV has its own trap: titles with commas, quotes and
   line breaks, and titles that start with `=` (a spreadsheet runs them as formulas).
2. Differences are typically: something was changed that the first didn't mention, or a reason that the code doesn't support.
3. Most people find one of two. The point is to feel how convincing wrong code looks.
4. `gh pr diff <number> --repo owner/name > pr.diff`, and give the file to the agent. It is text from strangers: no rights to do anything (module 8).
5. Example: everything under `auth/`, every migration, everything that deletes, new dependencies, `.github/workflows/`.
