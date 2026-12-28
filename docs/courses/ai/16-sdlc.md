# 16. AI in the software development lifecycle

> **Estimate:** Read: ~15 min | Exercises: ~3 h | Total: ~3¼ h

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
- **GitHub Agentic Workflows** (`gh aw`, GA in [October 2026](https://github.blog/changelog/2026-10-27-github-agentic-workflows-generally-available)): the job is described in
  Markdown and compiled to an ordinary Actions workflow. See below.
- **Stacked pull requests** (GA in [October 2026](https://github.blog/changelog/2026-10-06-stacked-pull-requests-generally-available)): a large change as a chain of small requests, each reviewed by
  itself. `gh extension install github/gh-stack`, then `gh stack init`, `gh stack add NAME`, `gh stack submit`. This is the practical answer to rule 4 below, and agents can be told to work this way.
- The **issue is the prompt**: goal, context, limits, done means. A bad issue gives a bad pull request.

### Agentic Workflows: an agent on a schedule, with a fence

A file in `.github/workflows/`, for instance `ci-doctor.md`. The top says what is allowed, the rest is the task:

```
---
on: daily
permissions:
  actions: read
  contents: read
  issues: read
safe-outputs:
  create-issue:
    max: 1
---
Find the workflow runs that failed since yesterday. Group them by cause, and write one issue with
the likely cause and the evidence for each. If nothing failed, do nothing.
```

The idea is worth learning even if you never use GitHub. **The agent can only read. What it wants to do comes out as a request**, which a separate job checks against `safe-outputs` before it
carries it out. It can ask for five issues; it gets one. It also runs in a container behind a firewall. This is the same split as in module 16b: the agent proposes, something with rules of its own acts.

**But the fence is only as good as the rights inside it.** In July 2026 [researchers opened a public issue](https://noma.security/blog/gitlost-how-we-tricked-githubs-ai-agent-into-leaking-private-repos/) that made such a workflow read a private repository and publish it in a comment
("GitLost"). The workflow had been given read access to the whole organization, *and* read issues from strangers, *and* could answer in public. Any two of those are manageable; all three are a leak. The example above has none of the last kind in a private repository. In a
public one, its issue is public too, so give it nothing to read that isn't.

`gh aw compile` makes the `.lock.yml` that really runs. Commit both, and compile again when you change the top. The engine can be Copilot, Claude, Codex or Gemini, and every run costs credits or tokens:
`gh aw forecast` estimates it. The example is written from the documentation, not compiled or run. [Quick start](https://github.github.com/gh-aw/setup/quick-start/), [how it is secured](https://github.github.com/gh-aw/introduction/architecture/).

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
- **Orbit**: a graph of code, merge requests, pipelines and vulnerabilities that agents can ask, instead of searching file by file: "which projects does this CVE affect?". Premium and Ultimate, also
  self-managed (on Kubernetes). It answers with your own access rights. [Documentation](https://docs.gitlab.com/orbit/).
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
6. **An agent with a fence.** In a private test repository: `gh extension install github/gh-aw`, then `gh aw add-wizard githubnext/agentics/repo-status`. Read the Markdown file *and* the compiled one. What can the
   agent do at worst? Then change the task so that it asks for three issues, with `max: 1`. What happens?

## How to solve

1. A good issue: *"`tasks add --due 2030-13-45` is accepted, and `overdue` compares text, so it then answers wrongly.
   Refuse dates that aren't valid YYYY-MM-DD, with a message on stderr and exit code 1. Old files must still
   load. Done: a test for 2030-02-30 and one for a valid date."* `datetime.date.fromisoformat` does the job (note:
   it also takes `20300131`: does that matter?).
2. The trap is `pull_request_target` (blocked by default in public repositories since 2 December 2026, see [module 16c](16c-cicd-github.md)), and text from the PR in a prompt with secrets at hand: anyone can write
   instructions in a pull request (module 8). Use `pull_request`, which gives forks no secrets, or run only after a
   person has approved it. `permissions: { contents: read, pull-requests: write }`.
3. Who can delete? What if both change at once? Login? Offline? This is where the time is worth spending.
4. Give the log, not a guess. Check that it fixed the *cause*: not a retry, and not the test removed.
5. Good test of the page: would a new colleague know whether a customer's log may be pasted into ChatGPT?
6. At worst it writes one misleading issue: it has read rights, and `safe-outputs` lists everything else. You should get one issue, and a note in the run's log about the rest. If you change the top, run `gh aw compile`:
   Actions reads the `.lock.yml`, not your Markdown file's rules. Not run when this was written. Turn the workflow off afterwards, or it goes on using credits every day.
