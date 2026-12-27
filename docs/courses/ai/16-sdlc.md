# 16. AI in the software development lifecycle

> **Estimate:** Read: ~12 min | Exercises: ~2.5 h | Total: ~3 h

## What this means

So far: one person and an agent. In a team, AI goes into every step from idea to operations, and the
bottleneck moves. Writing code becomes cheap. **Deciding what to build, reviewing and testing become the
expensive part.**

DORA's report on AI-assisted development (2025, the latest one) puts it in one sentence: AI is an
*amplifier*. Teams with good tests, small changes and fast pipelines get better; teams without them get
more of their problems, faster. <https://dora.dev/research/2025/dora-report/>. So the foundation comes first.

| Phase | AI can | A person must |
|---|---|---|
| Need, requirements | interview, summarize feedback, find gaps and contradictions | decide what is worth doing |
| Design | compare options, draft the decision record, attack a proposal | choose, and own the consequences |
| Build | write code and tests, migrate, refactor | set limits, read the diff |
| Review | first pass: bugs, security, missing tests | approve |
| Test | write cases, find edge cases, repair flaky tests | say what "right" is |
| Security | scan, sort false alarms, propose fixes | judge risk |
| Release | notes, checklist, pipeline | press the button, or define the gate that does |
| Operations | correlate alerts, draft the incident report, propose a runbook | take the action with consequences |

### Three levels

1. **Assisted**: completion and chat. You drive.
2. **Agentic**: you hand over an issue, and get a pull request.
3. **Automated**: agents start on events (new issue, red pipeline, vulnerable dependency), and people see
   what needs judgement.

Most teams should become good at 2 before 3.

### Specification first

When an agent builds, the specification is what you actually write. **Spec-driven development** makes it
the source, in the repository: *what and why* → *how* → *tasks* → code, with a person's approval between each.
GitHub's open-source **Spec Kit** does it with any agent (<https://github.com/github/spec-kit>):

```
uv tool install specify-cli
specify init my-project --integration copilot      # or claude, codex, …
# in the agent:  /speckit-constitution  /speckit-specify  /speckit-plan  /speckit-tasks  /speckit-implement
```

AWS has a method with the same thinking, AI-DLC. You can also do it with a `SPEC.md` and plan mode (module
14). Useful for features of days, too heavy for a bug of minutes. The danger is the old one: pages nobody
reads.

### GitHub

- **Copilot's cloud agent**: assign an issue to Copilot, or `/delegate` from the CLI. It works in a
  temporary environment on GitHub, and opens a pull request on its own branch.
- **Code review**: request Copilot as reviewer, or have it automatic. Steer it with
  `.github/copilot-instructions.md`. Claude, Gemini and Codex can do it too: [module 15b](15b-automatic-review.md).
- **Agents in Actions**: Claude Code, Codex and Copilot run in workflows, for issue sorting, review or
  repairing a red build. Every vendor has an official action.
- The **issue is the prompt**: goal, context, limits, done means. A bad issue gives a bad pull request.

### GitLab Duo Agent Platform

GitLab builds the agents into the platform itself. General availability came with 18.8 in January 2026.
<https://docs.gitlab.com/user/duo_agent_platform/>

- **Agentic Chat** in the web UI and the editors, with ready-made *agents* (Planner, Security Analyst, CI Expert,
  Data Analyst), and your own from the **AI Catalog**. *External agents* let Claude and others work in GitLab.
- **Flows**: several steps, run on a **runner** in CI/CD. *Developer* turns an issue into a merge request;
  *Fix CI/CD Pipeline* repairs red jobs; *Code Review*; *Resolve SAST Vulnerability* (Ultimate). Custom flows
  are GA since 19.2.
- **Duo CLI**: `glab duo cli`, or `duo` by itself; interactive with *plan* and *build*, or headless in scripts. GA in 19.2.
- **Steering**: the same `AGENTS.md` and `SKILL.md` as elsewhere, but reviews read only
  `.gitlab/duo/mr-review-instructions.yaml` ([module 15b](15b-automatic-review.md)).
- **MCP server**: Claude Code, Cursor and others can work on GitLab's issues and merge requests. In the Free
  tier since 19.2.
- **Sandbox**: flows on runners are wrapped in Anthropic's sandbox-runtime, the same `srt` as in module 8, *when
  the image has it and the runner allows namespaces*. Otherwise it runs without, unless you require it.
- **Self-hosted models**: for those who can't send code out, with an AI gateway of your own.

**Price**: *GitLab Credits*, at $1 each at list price. Premium includes 8 and Ultimate 16 per user per month
(promotional, "for a limited time", per the pricing page on 2026-12-26; it was 12 and 24 before). Free can buy
credits. Included credits don't carry over. <https://about.gitlab.com/pricing/>,
<https://docs.gitlab.com/subscriptions/gitlab_credits/>. The older add-ons Duo Pro and Enterprise are per seat and
don't use credits.

**In this repo's `gitlab` lab** (`mklab up gitlab`) you get GitLab EE with a runner. The AI parts need a licence
or trial and credits; see [docs/certs/gitlab.md](../../certs/gitlab.md).

GitHub or GitLab? The one your code is in. The ideas are the same.

### The rules a team needs

1. **The person who merges owns it**, no matter who wrote it.
2. **Agents work on branches**; the main branch is protected and needs a person's approval.
3. **An agent can't approve its own work**, nor work of the same kind of agent only.
4. **Small pull requests.** Nobody reviews 3,000 lines, and AI makes 3,000 lines in a minute.
5. **Agents have accounts of their own**, with few rights and short-lived tokens.
6. **The pipeline decides**, not the agent's word: tests, scanning, licences, secrets.
7. **Say where AI is used**, and which data may go where.

### Does it help? Measure

Not lines of code, nor how many use the tool. Look at what you cared about before: lead time, how often you
deploy, how many changes fail, time to recover, and time spent waiting for review. Expect review to be the new
queue.

## Exercises

1. **From issue to pull request.** In a private GitHub repository with `tasks` in it: write an issue for "due dates
   must be valid dates". Assign it to Copilot, or let a local agent do `gh issue view 1` and open a PR. Review
   it as if by a stranger.
2. **Automatic review.** Ask an agent to make a workflow that reviews each pull request with `claude -p`,
   `codex exec` or `copilot -p` (or use the one in module 15b). Demand: read-only token, comments only, a cost cap. *Read* the workflow: what
   can someone do who sends a PR from a fork?
3. **Spec.** Use Spec Kit, or `SPEC.md` by hand, for "share a task list between two people". Stop before code. What
   did you have to decide that you hadn't thought of?
4. **Red pipeline.** Break a test, push, and let an agent find the cause *from the log alone*
   (`gh run view --log-failed`, or GitLab's Fix Pipeline flow).
5. **Policy.** Write one page: rules for AI in your team. Use the seven above, and change what doesn't fit.

## How to solve

1. A good issue: *"`tasks add --due 2030-13-45` is accepted, and `overdue` compares text, so it then answers wrongly.
   Refuse dates that aren't valid YYYY-MM-DD, with a message on stderr and exit code 1. Old files must still
   load. Done: a test for 2030-02-30 and one for a valid date."* `datetime.date.fromisoformat` does the job (note:
   it also takes `20300131`: does that matter?).
2. The trap is `pull_request_target`, and text from the PR in a prompt with secrets at hand: anyone can write
   instructions in a pull request (module 8). Use `pull_request`, which gives forks no secrets, or run only after a
   person has approved it. `permissions: { contents: read, pull-requests: write }`.
3. Who can delete? What if both change at once? Login? Offline? This is where the time is worth spending.
4. Give the log, not a guess. Check that it fixed the *cause*: not a retry, and not the test removed.
5. Good test of the page: would a new colleague know whether a customer's log may be pasted into ChatGPT?
