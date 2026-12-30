# 14. Working well, and vibe coding

> **Estimate:** Read: ~20 min | Exercises: ~3 h | Total: ~3.5 h

## What this means

The difference between people who get much out of AI and those who don't is seldom the tool. It is how
they divide the work: *you* decide what and why, and whether it is good; *it* does the how.

### The loop

**Explore → plan → build → check → commit.** For anything that takes more than a few minutes:

1. **Explore**: "Read how backups work here. Don't change anything. Tell me what you find odd."
2. **Plan**: plan mode. Change it until you would dare to sign it.
3. **Build**: in small steps, each of which can be tested.
4. **Check**: it runs the tests; *you* read the diff and try the result.
5. **Commit**, and clear the context.

**Before step 2: let it question you.** Most bad results come from a task that was unclear, not from bad code. "Ask me one question at a time until you understand what I want, and suggest an answer to each." Antigravity has this
built in as `/grill-me`; Matt Pocock's [skills](https://github.com/mattpocock/skills) (MIT) give it to the others, with a variant that also writes down the words and decisions of the project. In
[How to Actually Code with AI](https://www.youtube.com/watch?v=mU8WKII1gpk) (NetworkChuck, November 2026, 2 hours) he shows his whole way of working: question, specification, small tasks, separate worktrees, review, look back. His division of labour is a good
one: *the AI is good at the next step, and you own the direction.*

### From an idea to small tasks

For something larger than one session: divide it, so that each part gets a fresh context. Matt Pocock's workshop [Full Walkthrough: Workflow for AI Coding](https://www.youtube.com/watch?v=-QFHIoCo-Ko) (AI Engineer, April 2026, 1 h 36 min)
goes the whole way on a real project. The gist, which isn't about any one tool:

1. **Interview** until you both mean the same thing, as above.
2. **Where are we going?** One page: the problem, what a user can do afterwards, *what is not included*, and how you see that it is done.
3. **The way there:** small tasks, one file or issue each. Each says which others must be finished first. Those that wait for nothing can be done at the same time, each in its own worktree (module 7).
4. **Mark each one:** can the agent do it alone, or must a person be there? Planning and trying it out need you. Building seldom does.
5. **Build**, one task in each session, with a test that fails first.
6. **Review in a new session**, and then *you* try it. What you find becomes new tasks in the list.

**Cut lengthwise, not in layers.** Left to itself, an agent makes the whole database first, then the whole API, then the page, and nothing can be tried until the end. Ask for thin slices that go through everything: "The first task
must end with something I can see." For a playbook: *one* service on *one* machine, all the way to a working check, before the next. This is the advice in the talk to try first. In his demonstration the agent cut in layers even though the
instructions said not to, and he had to send it back.

**How much fits?** He keeps each session under about 100,000 tokens, also when the model can take a million: the rest is good for *finding* things, less so for writing code. It is a rule of thumb from one experienced person in April 2026, not a measurement. Watch the
number in the status line, and see where yours begins to slip.

**Rules: when they are fetched, and when they are given.** The one who writes the code can look up the project's rules when needed (a skill). The one who *reviews* must have them in the request, together with the diff. A strong model is worth most in the review.

**Code that is easy to work in.** An agent does poor work in a poor codebase, just as people do. Best are few, large parts with a *small* way in: "give me a host, get the days left". You decide the way in and test it from there; what is
inside you can leave to the agent more easily. Fifty tiny files that call each other are the opposite. It holds for roles and modules in Ansible and OpenTofu too.

**Old plans go bad.** When the job is done, close the issue or delete the file. Otherwise an agent finds it in half a year and believes it.

He says two things I would be careful with. He doesn't read the finished specification, since he has already agreed on it in the interview. That takes practice: read yours, above all *what is not included*. And he lets agents
work through the list alone at night, but in a container ([module 8](08-sandboxing.md)), and only after watching the same request work many times.

### Give it a way to know that it is right

The most valuable thing you can do. Without a check, the agent stops when it *looks* finished, and you
are the test. With a check, it corrects itself:

- tests, a compiler, a linter, `terraform plan`, `bash -n`, `kubectl --dry-run=server`;
- expected output to compare with; a screenshot beside the sketch;
- ask for *evidence*: "show me the command and its output", not "are you sure?".

**What you check by hand every time, write down once.** If you always open the page, click and look at the console, that is a check the agent can do. In Claude Code, `/verify` starts the program, tries the change
and can save the steps as a skill, which you then extend ([video](https://www.youtube.com/watch?v=mQZB0l-rhxE), September 2026, 3 min). The more measurable, the better: "no layout shift", "answers within 200 ms".

**And check the checker.** "All tests passed" is also true when the agent has weakened a test, skipped it or turned off the linter. So look at the diff of the *tests* first, let new tests fail before the code is
written, and run the last check where the agent can't change it: in CI. Google's [How to trust your AI coding agents](https://www.youtube.com/watch?v=_u-5XEu8fiU) (December 2026, 6 min) goes through this.

### Tests before the agent changes old code

freeCodeCamp's and Scrimba's course [Learn Agentic Coding](https://www.youtube.com/watch?v=ajfQWhGQGLE) spends much of its time on this, and rightly. Two kinds:

- **Characterization tests**, for code that exists: write down what it does *today*, right or wrong, *before* anything is changed. "Write tests that describe what `report.sh` does now. Don't
  fix anything. List what looks wrong, separately." Then the agent can tidy up, and you see at once if something else changed. This is the way into every old script nobody dares to touch.
- **Test first (TDD)**, for something new: the test, *see it fail*, commit it, then the code. A test that has never failed proves nothing.

Traps when the agent writes the tests: it tests its own misunderstanding; it replaces so much with stand-ins (*mocks*) that nothing real is tested; it checks *how* the code does it instead of *what* comes out; it
loosens the test when it doesn't pass. Two questions reveal most of it: "Which error in the code would this test *not* catch?", and "Break the code on purpose: which test fails?"

### Notes in the code instead of long prompts

For a small change in one certain place, write the order *there*, as a comment, and ask the agent to carry them out:

```python
# AGENT: accept dates like "tomorrow" and "+3d" too. Same error message as today.
def parse_due(text):
```

"Do what the `AGENT:` comments say, and remove them." Exact, and several places at once. Search for leftovers before you commit: `grep -rn "AGENT:" .`

### Git, as a habit

A clean tree before you start; one branch per task; commit after every step that works, so there is always somewhere to go back to; and read `git diff --staged` before each. Agents are good at commit messages, and
bad at noticing that a key or a 40 MB log came along.

### Working on systems, not just code

Agents are at least as useful for administration. Safest and best that way:

- Let it write a **script or playbook** you can read and run again, not type commands into a server.
- Give it **output**, not access: `kubectl get … | claude -p …`. Need access? A read-only account.
- Ask for a check and a way back *before* the change: "How do I see that it worked? How do I undo it?"

There is a whole module about this: [16b](16b-operations.md).

### Vibe coding

Describing what you want and running the result *without reading the code*. The expression is from 2025, and
it works surprisingly well for the right things:

| Fine | Not fine |
|---|---|
| a prototype, to find out what you want | anything with other people's data |
| a tool only you use | logins, payment, access control |
| a one-off report, a visualization | what others must maintain |
| something you throw away | what runs as root, or in production |

The rule: **vibe code as much as you like, as long as nobody else is hurt when it is wrong.** The
moment it is to last, treat it as what it is, code by an unknown author: have it explained, get tests,
review it, or build it again properly with the prototype as the specification. That second time is
quick, since you now know what you want.

Tools made for it, in the browser: Gemini Canvas, Claude Artifacts, ChatGPT Sites (module 3), and
services such as Lovable, Bolt, Replit and v0. They publish quickly. Ask who can see the data.

### When it goes wrong

| Sign | Do |
|---|---|
| Circling: fix A breaks B, fix B breaks A | stop. New session: "Here is the error, and what has been tried. Find the *cause* first" |
| It changed the test to make it pass | say which files are locked; better, a hook (module 6) |
| "Should work now", without having run it | ask for the output |
| 600 lines when you expected 60 | "Simplest thing that solves it. What can go?" |
| It invents an option or a package | paste in the documentation, or ask it to run `--help` |
| It agrees with everything | ask for the opposite: "Argue against this" |
| You don't understand the diff | don't merge. "Explain it line by line" |

And keep your own skills: when you are learning, try first and ask afterwards, or ask for hints instead of
the solution. You can only judge what you understand. A useful line to draw is between *handing off* and *giving up*: hand off what you already master, and use the time for something harder. If you couldn't have checked the answer, you have given up the thinking as well.

## Exercises

1. **Vibe.** In 20 minutes, without reading the code: a web page that shows your lab's machines as a map, or
   something you have wished for. Use any tool. Then find: three things that are wrong or unsafe in it.
2. **The same, properly.** Take one feature of it through explore, plan, build, check, commit, with tests.
   What took more time, and what did you get for it?
3. **The interview.** "I want a script that tells me when a certificate is about to expire. Interview me, one
   question at a time, until you can write a specification. Then write it to SPEC.md. No code." Then a *new*
   session: "Build SPEC.md." Put it in `~/ai-course/certcheck`, with a test and a `README.md`.
4. **A real one.** A dull task you have at work every week. Get a *script* for it, not an answer.
5. **Find the error.** Ask an agent: "Write a short, plausible Bash backup script with three subtle bugs. Don't
   tell me what they are." Find them. Then let another model look.
6. **Old code.** Take a script you have that nobody dares to touch. Characterization tests first, commit, then let the agent tidy up. Did a test catch anything?
7. **Comments as orders.** Put three `AGENT:` comments in `~/ai-course/tasks/tasks.py`, and have all of them done at once.
8. **Cut it lengthwise.** You don't have to write any code here. Take `SPEC.md` from exercise 3, and say: "certcheck shall also read the hosts from a file, send a mail, and run every night. Split this into tasks in `tasks/`, one file each, with what each waits for, and whether
   you can do it alone. Don't build anything." Look at the first one: can you *see* something when it is done? Send it back until you can. Then do that one only, in a new session, and review it in a third.

## How to solve

1. Typical: text from the user goes straight into the page (`innerHTML`), keys lie in the JavaScript, empty
   input isn't handled, everything disappears on reload.
2. More time on the plan and the review. What you get: you dare to change it next month.
3. Good questions it should ask: which hosts, how many days, where does the warning go, what about
   unreachable hosts, how does it run? Core of the check:

   ```
   echo | openssl s_client -connect "$host:443" -servername "$host" 2>/dev/null |
       openssl x509 -noout -checkend $((days * 86400)) || echo "$host expires within $days days"
   ```

   For the test: make a certificate that lasts one day with `openssl req -x509 -days 1 …`. Notice what the
   lines above do when the host is *down*. Did your agent handle that?
4. The script is worth more than the answer: it is the same next week, and costs nothing to run.
5. Usual suspects: unquoted variables, `cd` that fails before an `rm`, a pipe that hides the error, no check
   that the disk is mounted. If you found two of three, your review is worth something.
6. For a shell script: run it on a few made-up inputs, save the output, and compare with `diff` afterwards. That is a characterization test, and it takes ten minutes. If a test failed: was it an error, or an old
   error that got fixed? *You* decide, not the agent.
7. Look at the diff: did it do *only* that? And `grep -rn "AGENT:" .` must find nothing.
8. In layers it looks like this: "1 read the file, 2 make the mail function, 3 make the timer", and nothing works before 3. Lengthwise: "1 one host from a file, checked every night, and the result in the log; 2 several hosts; 3 mail". After the
   first you have something that runs. The timer needs `sudo`, so that task needs *you*. In the third session, give it the diff, the task and your rules, and ask what is missing.
