# 14b. Python, Go, C++, Bash and Ansible with AI

> **Estimate:** Read: ~13 min | Exercises: ~2.5 h | Total: ~2¾ h

Everything here was run on 2026-12-28 with Python 3.14, Go 1.26, GCC 15.2, ansible-core 2.22, ruff 0.17.8, mypy 2.5, ShellCheck 0.12, clang-tidy 23 and ansible-lint 26.11.
The drafts were made for this module, with faults of the kinds AI drafts often have: this is not a measurement of any model. The two MCP servers are read about, not tried.

## What this means

Operations people write small tools, in whatever language is at hand. An agent writes all of them fluently, also those *you* can't read well. So the question changes from "can I write this?" to
**"how do I know that it is right?"** The answer is different for each language, and that is what this module is about.

Pick the language for the check it gives you, not for what is easiest to write (the agent does the writing):

| | Good for | What you get for free | Watch out for |
|---|---|---|---|
| **Bash** | gluing 5 commands together | nothing: it goes on after an error | anything over ~50 lines, spaces, exit codes |
| **Python** | API calls, parsing, reports | clear errors, but only when the line runs | types, swallowed errors, dependencies on the server |
| **Go** | a tool to copy to 200 servers | the compiler, and one file with no dependencies | errors thrown away with `_`, old idioms |
| **C++** | existing code, drivers, tight loops | speed, not safety | memory: it can crash, or go on with wrong data |
| **Ansible** | the state of many machines | a dry run (`--check --diff`) | `shell`, second runs, secrets in the log |

### One job, five drafts

`~/ai-course/langs` has a small tool, `diskalert`: it reads `df -P` and names the file systems that are too full. `SPEC.md` is one page. There is a draft in four languages, and a playbook that installs its configuration.
All five look finished. This is what the Bash one says about a disk that is 91% full, with 80 as the limit:

```
$ bash/diskalert 80 < cases/1-plain.in; echo "exit $?"
/ 91%
exit 0
```

Exit 0 means "all is well", so a monitoring system would stay green. `found=1` was set inside `... | while read`, and that loop runs in a process of its own.

### Who finds what

Four planted kinds of fault, and what noticed them:

| Fault | Python | Go | C++ | Bash | The eight test cases |
|---|---|---|---|---|---|
| `>` where the spec says "or more" | – | – | – | – | **found** |
| `/mnt/My Disk` becomes `/mnt/My` | – | – | – | – | **found** |
| no input gives exit 0, "all is well" | – | – | – | – | **found** |
| `--host` is pasted into a shell command | `ruff --extend-select S` (not by default) | `gosec` (not `go vet`) | `clang-tidy` | – (ShellCheck was silent about `eval`) | – |
| an error is swallowed | `ruff` | – (`_` counts as "on purpose") | `clang-tidy` (`atoi`) | – | partly |
| a fault of the language's own | `ruff`: a list as default value | `staticcheck`: outdated `io/ioutil` | the compiler: a reference to something that is gone | ShellCheck: the `found` above | C++ and Bash |

Two lessons:

1. **Linters find what is wrong in the language. Only tests find what is wrong in the job.** You need both, and the agent must run both.
2. **The defaults are mild.** The worst fault, the shell command, was missed by the default set-up in Python and Go. Turn on the security rules.

### Tests that don't care about the language

`test.sh` runs *any* program on the files in `cases/`: input, expected output, expected exit code.

```
./test.sh python3 python/diskalert.py
./test.sh bash/diskalert
```

For small tools this is the best thing you can have when AI writes the code:

- **You can write the cases without knowing the language.** You know what `df` prints, and what should happen.
- **You can change language.** "Rewrite `bash/diskalert` in Go. Done when `./test.sh` is green" is a safe order, since the test is the same before and after.
- **The agent can't argue with it**, and you see at once if it changes a case instead of the code.

Write the unpleasant cases yourself: exactly at the limit, spaces, nothing at all, a line cut in half. An agent that writes both the code and the cases makes the same mistake twice.

### One command that means "done"

`check.sh python` runs the linters *and* the tests for one language. Put this in `AGENTS.md`:

```
A change is done when `./check.sh LANGUAGE` is green. Show its last lines.
Never change cases/, SPEC.md, test.sh or check.sh to get there. Never silence a rule without a comment that says why.
If a tool must answer "I don't know", it must fail, not say that all is well.
```

The same command runs in CI ([module 16c](16c-cicd-github.md)), so "it was green on my machine" and "it is green" are the same thing.

### Language by language: what to ask for

**Python.** Ask for type hints and `mypy --strict`: then an agent can't hide that a function sometimes returns nothing. For a script with dependencies, ask for
[inline metadata](https://docs.astral.sh/uv/guides/scripts/) and run it with `uv run`: no virtualenv to look after. *Prompt:* `subprocess with a list, never shell=True. No bare except. Standard library unless you say why.`

**Go.** Models have learnt from ten years of old Go. Say which version you use, and run `go fix ./...`: since Go 1.26 it [rewrites old habits to new ones](https://go.dev/blog/gofix), and `go fix -diff ./...` only shows them.
`govulncheck ./...` tells if you really *call* something with a known hole. *Prompt:* `Every error is handled or returned with %w. No _ for errors.` The language server can also answer the agent's questions about the code:
`claude mcp add gopls -- gopls mcp` ([experimental](https://go.dev/gopls/features/mcp)).

**C++.** Never accept C++ that has only been *compiled*. Build it with `-Wall -Wextra -Werror -fsanitize=address,undefined` and run the tests on that build. The draft reads past the end of a list when a line is cut short:

| Built with | The cut-off line gives |
|---|---|
| `-O2` | `Segmentation fault`, and no hint of where |
| `-O2 -fsanitize=address,undefined` | `heap-buffer-overflow`, with file and line when built with `-g` |

We were lucky that it crashed: reading past the end may just as well give a wrong answer. *Prompt:* `C++20. No new, delete, raw buffers or atoi. The build with sanitizers must be clean.` And ask first whether it has to be C++.

**Bash.** Always `set -euo pipefail` and ShellCheck. It says `info` about the fault that turned the alarm off, so **read the mild ones too**. *Prompt:* `If it needs an array of anything or more than 50 lines, stop and suggest Python.`

**Ansible.** `ansible-lint` had 20 complaints about the draft. Fix them all, and three faults are still there:

- **A new limit gives two lines.** `lineinfile` without `regexp` adds `limit=90` below `limit=80`.
- **Anybody on the machine can read the token**: the file got mode 0664.
- **The token is in the log.** `ansible-playbook -v` prints it. `no_log: true` stops that.

And `--check` skips `shell` tasks: the dry run said `changed=0`, while the real run changed three things every time. *A dry run is only as honest as the modules in it.* So the test for a playbook is to **run it twice**: the second time must say `changed=0`.
*Prompt:* `Real modules, not shell or command. Idempotent: a second run says changed=0. Files with secrets: mode 0600 and no_log.`

For roles there is Molecule, which does the same in a container. There is also an MCP server from the Ansible project that gives an agent linting, scaffolding and best practices ([technical preview](https://docs.ansible.com/projects/vscode-ansible/mcp/)).
An agent with a terminal gets most of that by running `ansible-lint` itself.

### Text that becomes a command

The same fault was in all four programs, and it is the one with consequences. `--host` is pasted into a command:

```
python3 python/diskalert.py 80 --host 'x; touch PWNED;'       # made the file PWNED
```

Asking for "a list instead of a shell" is only half the repair. A host name that starts with `-` is read as an *option* by `ssh`, and `-oProxyCommand=...` runs a program:

```python
subprocess.run(["ssh", "-oProxyCommand=touch PWNED", "x"])                 # no shell, and it still made the file
subprocess.run(["ssh", "-o", "BatchMode=yes", "--", host, "df", "-P"])     # -- ends the options: refused
```

Ask of every tool an agent makes: *where does text from outside become part of a command?* It matters even more when the one who fills in the host is another agent.

## Exercises

On `ai1`, in `~/ai-course/langs`. You need two packages: `sudo apt install golang-go g++`. If the folder isn't there, your VM is older than this module: run `mklab setup ai`.

1. **Find it yourself.** Pick the language you know best. Read `SPEC.md` and the draft for ten minutes, and write down the faults. Then run `./test.sh` on it. What did you miss?
2. **A language you can't read well.** Pick the one you know least, and have an agent repair it: `Make ./check.sh LANGUAGE green. Follow SPEC.md. Don't touch cases/, test.sh or check.sh.` How do *you* find out whether it is right?
3. **What the check didn't see.** Try the `--host` attack above, with `touch PWNED`, on what the agent made in exercise 2 (in Bash or Python if you can choose). Then try the one with `-oProxyCommand`.
4. **Change language.** Have an agent rewrite the *Bash* version in Go, with the same cases as the goal. Which did you like best to review?
5. **The playbook.** Run it by hand twice: `uvx --from ansible-core ansible-playbook -i localhost, ansible/diskalert.yml`. Then with `-e limit=90`, and look in `ansible/out/`. Have an agent make `./check.sh ansible` green.
6. **A case of your own.** Find input that breaks one of the programs *after* it is green, and add it to `cases/` (`.in`, `.limit`, `.out`, `.exit`).

## How to solve

1. Most people find `>` and miss that empty input gives exit 0. "What happens when it gets *nothing*?" is worth asking about every monitoring script.
2. Not by reading line by line. The cases are green; the diff touches only that language's folder (`git status`); no new `# noqa`, `//nolint` or `|| true`; and you ask another model for *input that breaks it*. In C++ a good answer is to
   take `--host` out: `ssh -- HOST df -P | diskalert 80` does the same job, and the program can't start anything. Do it openly: change `SPEC.md`.
3. `./check.sh python` goes through security rules, but no test tries an attack. If `PWNED` appeared, the agent followed the letter of the check. In a safe version `ssh` answers `hostname contains invalid characters`, and the exit code is 2.
4. The Go version is longer and easier to trust: the compiler has checked every type and unused variable. For four lines of glue Bash is still right. A repair in Bash that works:

   ```bash
   while read -r _ _ _ _ percent mount; do     # the last variable takes the rest of the line, with spaces
       ...
   done < <(tail -n +2 <<<"$input")            # no pipe into the loop, so found=1 survives
   ```

5. The second run says `changed=3`. With `-e limit=90` the file has both limits. A repair: `ansible.builtin.copy` with the whole file as `content`, which *is* the state you want; `file` with `state: directory`; mode `0600` and `no_log` on the token; and
   drop the task that writes the date. The token comes from the environment or Ansible Vault, not from the playbook.
6. Try a mount point with two spaces after each other, a limit of `-5` or `080` (Bash reads a leading zero as an octal number), or Windows line endings. If the spec doesn't say what should happen, the spec has the fault.
