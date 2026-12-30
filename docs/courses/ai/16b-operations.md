# 16b. AI for operations, DevOps and SRE

> **Estimate:** Read: ~22 min | Exercises: ~4.5 h | Total: ~5 h

## What this means

Most AI courses are for developers. In operations the work is different: the answer is seldom in one repository, a mistake hits production at once, and much of the job is
*finding out what is going on*. This is where AI helps most, sorted by how soon it pays off:

| | What | Risk |
|---|---|---|
| 1 | explain: a log, an error message, somebody else's Terraform, a config from 2014 | none: you give it text |
| 2 | write: scripts, playbooks, queries (PromQL, SQL, `jq`), dashboards, alert rules, documentation | low: you read it, and test it |
| 3 | tidy: runbooks, postmortems, tickets, handovers, change descriptions | low |
| 4 | investigate: look around by itself, with rights to read | medium: secrets, load, wrong conclusions |
| 5 | propose changes, as a pull request with a plan | medium: *you* are the brake |
| 6 | change production by itself | high. Only small, reversible things with a rule around them |

Most of what you want lives in 1 to 5. Climb one step at a time.

### Rights: the agent is a colleague on the first day

- **An account of its own**, never yours. Then the log shows who did what, and you can close one account.
- **Read first.** Kubernetes: a ServiceAccount with the built-in role `view` (it can't read Secrets). Cloud: a reader role. Database: a read-only user, on a replica.
- **Short-lived access**, not a key in a file.
- **Changes go through git.** The agent makes a pull request; the pipeline with its own rights applies it. So the agent never needs the rights.
- **Logs are text from strangers** (module 8). Anybody can put `Ignore your instructions …` in a user name or a User-Agent. With only reading rights and no way out, that is
  a curiosity. With rights to run commands, it is a break-in.

**A key that can only look.** SSH can tie a key to *one* program, whatever the client asks for. `~/ai-course/ops/look` allows `disk`, `memory`, `failed`, `logs UNIT 50` and a few more. In `~/.ssh/authorized_keys` on
the machine it is to look at:

```
restrict,command="/home/you/ai-course/ops/look" ssh-ed25519 AAAA... agent
```

The agent can now run `ssh -i agent_key host 'logs nginx 50'`, and `ssh host 'rm -rf /'` gets *"'rm' isn't allowed"*. No sandbox, no MCP, works with every agent. This is an ordinary old
operations trick, and exactly the kind of thing you know and the AI courses forget.

### MCP servers for operations

| | | Brake |
|---|---|---|
| [Kubernetes](https://github.com/containers/kubernetes-mcp-server) | pods, logs, events, Helm | read-only setting, *and* a ServiceAccount with `view` |
| [Grafana](https://github.com/grafana/mcp-grafana) | dashboards, Prometheus, Loki, alerts, incidents | `--disable-write` |
| [Terraform](https://github.com/hashicorp/terraform-mcp-server) | provider and module docs: fewer made-up arguments | `ENABLE_TF_OPERATIONS` is off until you turn it on |
| [Linux](https://rhel-lightspeed.github.io/linux-mcp-server/) (from the RHEL team) | services, logs, disks, network, over SSH on many machines | the tools only read; a user of its own without `sudo`. Use 1.8.1 or newer: older ones could be made to contact another host |
| GitHub, GitLab | issues, pipelines | a token with few rights |

A brake in the MCP server *and* one in the account: the first can have a bug. And often `kubectl`, `promtool` and `jq` through a read-only account are simpler and use less context.

Ready-made: [HolmesGPT](https://github.com/HolmesGPT/holmesgpt) (a CNCF sandbox project that investigates alerts; works without Kubernetes too), and
[k8sgpt](https://github.com/k8sgpt-ai/k8sgpt), which finds faults with ordinary rules and lets the model *explain* them, a good division of labour. The clouds and the monitoring vendors have their own.

### Patching, now that machines look for the holes

In 2026 models began to find old holes in large numbers: Mozilla found [271 in Firefox](https://www.youtube.com/watch?v=6c4y7cse9x4) in one round. Attackers have the same tools, so the time from a published fix to an attack shrinks. For operations this means something quite ordinary:

- know what you run, and where (an inventory, module 8b's SBOM), so that "are we affected?" takes minutes;
- automatic security updates where a restart is harmless, and a rehearsed quick route for the rest;
- a plan for taking a service *off the Internet* for a day, when the fix isn't there yet;
- an agent may read the advisory, find the affected machines and write the change. You approve, and the pipeline does it.

### Incidents

What works in the middle of the night:

1. **You** decide what matters now: is anybody hurt, can we roll back? *Roll back first, understand later* still holds.
2. Give the agent the alert, *what changed the last day*, and reading rights. "Change nothing" goes without saying; say it, and let the rights say it too.
3. Ask for **a timeline, three hypotheses, and for each: what speaks for, what speaks against, and which single command would settle it**. Not "what is wrong?". A model that is asked
   for *the* cause gives you one, whether it knows it or not.
4. Run the command that settles it. Then decide.
5. Afterwards: have it write a draft of the postmortem from the chat log and the timeline. You add the why.

The usual mistakes: it takes the first strange thing for the cause; it confuses *at the same time* with *because of*; it doesn't say what it hasn't seen. Hypotheses *with counter-arguments* are the cure for
all three.

**When alerts start agents by themselves**, noise gets expensive: an agent that is sent after a false alarm finds a cause anyway. Put a cheap step in front that answers three questions: *is this worth looking into, does it belong with another alert, and how much effort does it get?*
Test the agents on old incidents where you know the cause from the postmortem. When they miss, it is often something they weren't allowed to see. (From the description of [Deploying Agents For On-Call Alert Triaging](https://www.youtube.com/watch?v=dirayfPZPqE), TMLS, 2026.)

**When an agent may repair things too:** rights for each function *and* each value it may be called with, approval only where it can't be undone, and what has worked many times becomes an ordinary script without a model. A company with 12 million network devices [says](https://www.youtube.com/watch?v=8_SJRInSYrU) the last one cut the running cost by over 70%.

To see it done: [Production Monitoring with Codex](https://www.youtube.com/watch?v=RQfg-zo4R-g) (OpenAI, October 2026, 7 min) follows a checkout failure in Grafana and a Kubernetes rollout that runs out of memory.

### Log sanitization and secret scrubbing

Never pipe raw production logs to external model APIs. Even internal logs contain IP addresses, bearer tokens, customer emails, and session cookies.

- **Local scrubbing before the pipe:** Filter before invoking an external model. Use regex (`sed`/`awk`/`python`) or dedicated tools (Microsoft Presidio, vector log transforms) to replace tokens:
  ```bash
  cat prod.log | sed -E -e 's/[0-9]{1,3}(\.[0-9]{1,3}){3}/<IP>/g' \
                        -e 's/Bearer [A-Za-z0-9._~+/-]+=*/Bearer <TOKEN>/g' \
               | claude -p "Analyze these errors. Group by root cause."
  ```
- **Local small models for redaction:** A 2B local model (Ollama) can redact PII locally on your bastion host before data ever leaves your perimeter.

### Infrastructure as code, linter loops and Policy as Code

- **Linters before models:** Tell the agent to run linters before presenting a plan:
  - Terraform / OpenTofu: `tflint`, `terraform validate`, `trivy config .`
  - Kubernetes: `kubeconform -strict -summary`, `yamllint`
  - Ansible: `ansible-lint`, and run the playbook twice ([module 14b](14b-languages.md))
- **`plan` is the agent's test**: `terraform plan` (or `tofu plan`), `ansible-playbook --check --diff`, `kubectl diff`, `helm template | kubeconform -`. Put them in `AGENTS.md`.
- **Policy as Code (OPA / Gatekeeper / Kyverno):** LLMs frequently generate broken Rego or invalid Kyverno schemas. Force a deterministic test loop:
  - Require the agent to write unit tests alongside policies (`policy.rego` + `policy_test.rego`).
  - Add `opa test .` or `kyverno test .` to `AGENTS.md` so the harness automatically catches rule syntax errors and logic flaws.
- **It may plan, never apply.** `"deny": ["Bash(terraform apply *)", "Bash(tofu apply *)", "Bash(kubectl delete *)"]`, a hook (module 4b), and *an account that isn't allowed to*. Only the last one is safe.
- Read the plan for the words that cost: **destroy**, **replace**, **forces replacement**.
- State files and `plan -out` can contain secrets. Don't upload them to third-party tools.

### Secrets and leak prevention

- **Pre-commit hooks stop the leak:** Agents make mistakes and occasionally output API keys or hardcoded tokens in config files. Install `gitleaks` or `trufflehog` as a pre-commit hook or agent guard hook. An agent must fail fast *before* it stages or commits secrets.
- **Ephemeral credentials:** Never pass long-lived cloud keys or static root passwords into agent prompts or `.env` files. Use short-lived credentials from Vault/OpenBao (AppRole, AWS/database dynamic secrets) or temporary OIDC tokens that expire in minutes.

### RAG for SRE: why naive chunking fails on runbooks

Standard RAG (splitting text every 500 characters) fails badly on operational documentation:
- It splits YAML indentation, breaking the syntax.
- It chops IP addresses, CIDR blocks, or command flags in half.
- It separates an error code from its resolution section.

**What works for SRE knowledge bases:**
- **Structure-aware chunking:** Split on Markdown headings (`## `) or keep complete runbook steps intact.
- **Hybrid search (BM25 + Vectors):** Exact keyword search (BM25 / Elasticsearch / OpenSearch) finds the specific error code `ERR_CON_RESET` or flag `--grace-period=0`. Vector embeddings find conceptual queries ("how do I drain a node without downtime"). Combine both with a **reranker** for accurate retrieval. How the search works, and why it misses: [module 11](11-python-and-cuda.md#search-by-meaning-and-why-it-misses).

### Runbooks become skills

A runbook is already almost a skill (module 6): *when* to use it, *steps*, *how to see that it worked*. Move one to `.agents/skills/disk-full/SKILL.md`, and both people and agents can follow it. The agent does
the looking (steps 1–4), and you the deleting (step 5). When it gets stuck, the runbook was unclear, also for your colleague at 03:00.

### Automation that runs by itself

For cron, systemd timers and pipelines:

- **Let a rule decide whether, and the model explain what.** A script finds what is wrong. Only if something is, does it ask a model. Quiet nights cost nothing, and nothing depends on a model finding it.
- `set -euo pipefail`, `timeout`, a cap (`--max-budget-usd`), `--tools ""` when it is only to read what you send.
- **It must work without the model.** If the model is down, send the raw text.
- Watch the watchman: a notice when it hasn't run.
- The local model from module 9 is good enough to summarize, and the logs never leave the house.

### An agent that lives on a server: Hermes Agent

Claude Code and the others start when you start them. A *resident* agent runs all the time: it has a memory, jobs on a schedule, and a chat channel where it can reach you.
[Hermes Agent](https://github.com/NousResearch/hermes-agent) from Nous Research is one you host yourself: open source (MIT), and it works with hosted models (OpenRouter and others)
or a local one.

Start with the video [I Built My Own AI Sysadmin with Hermes Agent](https://www.youtube.com/watch?v=d0ePuTy35VM) (Lawrence Systems, October 2026, 27 min): the size of the VM, a spend limit
on OpenRouter, monitoring of TrueNAS built from one prompt, what it cost, and what is sent to the model. The [build prompt](https://forums.lawrencesystems.com/t/prompt-hermes-agent-sysadmin-build/27151)
is worth reading even if you never install Hermes. Its best rules hold for all monitoring:

- **Read-only, and the token enforces it.** The prompt only asks; the rights decide.
- **Every alarm must be proved to fire.** A check you have never seen fire is a guess.
- **Absent is not zero.** "0 failures" and "couldn't read the failures" are opposites.
- **A monitor that has stopped must not look like one that found nothing.**
- **Say what isn't checked**, and why.

The pattern is the one from the night watch: **the agent writes the check once, and an ordinary script runs it every hour**, without a model and without tokens. In Hermes that is a
[script-only job](https://hermesagent.com/docs/guides/cron-script-only), `hermes cron create ... --no-agent`: no output means no message, and an error code gives an alert. For something that must
warn you even when Hermes is down, use a systemd timer.

Know this before you install it (documentation read 2026-12-28, not run here):

- **The approval prompt is not a wall.** Hermes asks before commands that look dangerous, and by default another model does part of the judging. Its own
  [security policy](https://github.com/NousResearch/hermes-agent/blob/main/SECURITY.md) says that the only boundary against a model gone wrong is the operating system. So: a VM or container of its own,
  few rights, no Docker socket.
- **The Docker *backend* covers less than you think.** It puts shell commands and file tools in a container, but not MCP servers, plugins or the code tool. Running *all of Hermes* in a container does.
- **It remembers, and writes its own skills.** Handy, but a wrong or planted "fact" lives on too. Read `memories/` and `skills/` now and then, and keep them in git (without `.env`).
- **What it reads goes to the model's provider**, logs included. Clean them first, or use a local model.
- **A local model needs at least 64,000 tokens of context**, or Hermes refuses to start. The lab's Ollama has 32,768.
- **The web dashboard is on its way out**, replaced by `hermes webapp`. If the video shows another screen than yours, this may be why. Reach it through an SSH tunnel, not an open port.

**Another one, for errands: Nod.** [Nod](https://github.com/n8n-io/nod) from n8n (Apache 2.0, a *research preview*) does things on websites and in mail and calendar. It is worth studying for how it is fenced, even if you never
run it ([security model](https://github.com/n8n-io/nod/blob/main/docs/src/content/docs/trust/security-model.md)):

- **Only your own words give permission.** Before an action, a separate checker must quote where you asked for it, and the server verifies that the quote exists. A web page or a mail can't give permission.
- **The model never sees passwords.** The server fills them in, on the right site only.
- **It remembers only what you said**, not what it read.
- The checker is still a model. In Nod's own test of 240 decisions the best models got all right, and a small one let 8 unsafe actions through. So don't save money on the checker.

It shares usage data by default (*Settings > Privacy & data*), and app connections go through an outside service. NetworkChuck [shows it and tries to fool it](https://www.youtube.com/watch?v=_rUMZwo_bY0) (November 2026, 17 min, sponsored by a hosting company).

Do you need it? For one nightly report, no: a timer and `claude -p` do the same with less to look after. It pays off when you want to *talk* to the thing that watches, from your phone, and let it
build the next check.

### When you run the AI yourself

Sooner or later someone asks you to operate it. It is an ordinary service, with some new numbers:

| | What to watch | Example |
|---|---|---|
| **Speed** | time to the first token, time between tokens; not just "response time" | vLLM: `vllm:time_to_first_token_seconds`, `vllm:inter_token_latency_seconds` |
| **Queue and memory** | requests waiting, how full the KV cache is | `vllm:num_requests_waiting`, `vllm:kv_cache_usage_perc` |
| **Money** | tokens per team and per task | a gateway such as [LiteLLM](https://github.com/BerriAI/litellm): one address, a key and a budget for each |
| **Quality** | is the answer still good? *An outage without an error code* | a fixed set of questions, run at every change of model or prompt |
| **What the agents do** | traces: which tools, how long, how many rounds | OpenTelemetry has [conventions for this](https://github.com/open-telemetry/semantic-conventions-genai), still moving; Claude Code sends its own with `CLAUDE_CODE_ENABLE_TELEMETRY=1` ([docs](https://code.claude.com/docs/en/monitoring-usage)) |

**Running a gateway with LiteLLM Proxy:**
Instead of handing vendor API keys to every developer, deploy a LiteLLM container in front of your internal Ollama/vLLM servers and cloud providers:
```bash
docker run -d -p 127.0.0.1:4000:4000 ghcr.io/berriai/litellm:v1.115.1 \
  --model ollama/qwen3.5:2b --api_base http://host.docker.internal:11434
```
It gives your team a standard OpenAI-compatible API (`http://gateway:4000/v1`), manages virtual team keys, tracks budgets per user, and provides automatic failover between models.

**A gateway holds all the keys, so guard it like a password store.** In December 2026 LiteLLM published [two critical holes](https://github.com/BerriAI/litellm/security/advisories), one of which let anybody who could reach the proxy become its administrator. They are closed from
1.108.33; there were several serious ones earlier in the year too. So: a fixed version (never `main-latest`), subscribe to the advisories, `LITELLM_MASTER_KEY` set, and no way in from the Internet. The commands here listen only on the machine itself for that reason.
In March the *Python package* was poisoned for 40 minutes (module 8); the container image wasn't.

Ollama is fine for you and a few others. For many at a time: vLLM (module 10). Pin the model version like any other dependency, and have a way back. Have a plan for when the *vendor* is down or removes the model.

### For yourself

You like to make things and automate them. Good projects, in rising order: a skill that knows your home network; a nightly report from the machines that only speaks when something is wrong; the old shell scripts gathered,
tested and documented; an MCP server for Home Assistant or your NAS; your notes searchable with a local model (module 11).

## Exercises

In `~/ai-course/ops`. Exercises 1–3 need no login if you use the local model.

1. **The incident.** Read `incident/alert.json` and find the cause *yourself* first, in ten minutes, from the files in `incident/`. Write it down.
2. **The same with an agent.** "Investigate the incident in this folder. Change nothing. Give me a timeline, three hypotheses with what speaks for and against each, and the one check that would settle it." Did it find the
   same? What did it do with the full disk on db1?
3. **Prompt against prompt.** Do it again with "What is wrong?". Compare.
4. **The postmortem.** Have it write `postmortem.md` from the folder: what happened, consequences, timeline, cause, *why it wasn't caught*, measures with an owner. Blameless. Correct it.
5. **A key that can only look.** Make a key, tie it to `look`, and let an agent answer "How is this machine doing?" through it. Then try to get past it.
6. **One more word.** Add `cert HOST` to `look`, which shows when a certificate expires. What must you check in the value before you use it?
7. **The night watch.** Write `nightly.sh`: failed units, disks over 85%, certificates about to expire. *Only if there is something*: let the local model write three lines about it. Run it from a systemd user timer.
8. **Runbook to skill.** Take a runbook you have (or write one for "disk full"). Make it a skill. Let an agent follow it on the VM. Where did it get stuck?
9. **Terraform or Ansible.** In one of your own repositories, on a branch: an `AGENTS.md` with the check command, a deny rule for apply, and a small change. Read the plan before the code.
10. **Sanitize a log before piping.** `incident/checkout.log` is clean, so plant something in a copy: a line with an IP address, one with `Authorization: Bearer abc.def-123`, one with `password=hunter2`. Write a filter that masks all three. Prove that none of them is left.
11. **LiteLLM gateway.** Start a LiteLLM Proxy container connected to Ollama. Test an OpenAI-compatible completion request against `http://localhost:4000/v1/chat/completions`.
12. **A resident agent with a key that can only look.** Run Hermes Agent in a container on the lab VM, with a hosted model and a spend limit. Its only way to the machine is the key from exercise 5. Have it write
    a check for full disks, prove that it fires, and schedule it *without* a model. Then stop the container: who tells you that nobody is watching?

## How to solve

1. The configuration change at 14:02, "no functional change", removed `pool_size: 40`. The program fell back to its default: the log says `db pool: size=5 (default) timeout=3s`. Five connections were enough for two minutes, until enough
   slow queries came at once. The timeout, from 30 to 3 seconds, turned a wait into an error. The database itself is bored: 34 of 200 connections. **Roll back 7f3c2a1.** (`ttl: 60s` in the same change is worth a look too.)

   Red herrings: the disk at 81% (since October, and it wasn't the disk that changed) and the search deploy at 14:05 (after the first cause, and another service).
2. A good answer names the *removed line*, and settles it by comparing with the pool size before 14:02 or by rolling back. Our small local model (`qwen3.5:2b`, a minute or two) didn't get there: it found that the pool was empty, then blamed
   slow queries and the disk. It *saw* that `pool_size: 40` was gone, and talked itself out of it. Try a large model, and see the difference.
3. "What is wrong?" gave us *the* root cause in bold, with confidence, 1026 ms read as "over a minute", and the advice to raise the timeout: a fluent answer that would have made customers wait 60 seconds instead of 3. The prompt with
   hypotheses gave no better cause, but it had to write down what spoke *against* it, and there the truth was lying in plain sight. That is why you ask for it.
4. Look for: "human error" as a cause (it isn't one; why was it *possible*?), and measures nobody owns. Good measures here: show the pool size as a metric with an alert, tests that fail when a setting falls back to a default, a review of
   configuration as strict as of code.
5. ```
   ssh-keygen -t ed25519 -N '' -f ~/.ssh/look
   echo "restrict,command=\"$HOME/ai-course/ops/look\" $(cat ~/.ssh/look.pub)" >> ~/.ssh/authorized_keys
   ssh -i ~/.ssh/look -o IdentitiesOnly=yes localhost 'disk'
   ```

   We tried `disk; id`, `logs $(id)`, `logs --file=/etc/shadow` and `scp`: all refused, and noted in `~/look.log`. It holds because the script never gives the text to a shell; it compares words, and runs fixed commands. One weakness is left:
   *an agent that runs as you* can use your other keys too. On a real machine the key belongs to the agent's own user.
6. A host name and nothing else: `[[ $h =~ ^[A-Za-z0-9][A-Za-z0-9.-]*$ ]]`. Without the first character class, `-x` would become an *option*. And think: can the agent now make your machine contact any address it likes? Perhaps a fixed list
   is better.

   ```bash
   cert)    h=${want[1]:-}; [[ $h =~ ^[A-Za-z0-9][A-Za-z0-9.-]*$ ]] || no "not a host name: '$h'"
            timeout 10 openssl s_client -connect "$h:443" -servername "$h" </dev/null 2>/dev/null |
                openssl x509 -noout -subject -enddate ;;
   ```
7. ```bash
   #!/bin/bash
   # nightly.sh - say something only when something is wrong
   set -euo pipefail
   report=$(
       systemctl --failed --no-legend --plain | sed 's/^/failed unit: /'
       df --output=pcent,target -x tmpfs -x devtmpfs -x efivarfs | tail -n +2 |
           awk '{ sub("%", "", $1); if ($1 > 85) print "disk " $2 " is " $1 "% full" }'
   )
   [[ -n $report ]] || exit 0
   text=$(jq -n --arg r "$report" '{model: "qwen3.5:2b", stream: false, think: false,
           prompt: ("Explain in at most three lines, for an administrator, what to look at first:\n" + $r)}' |
       curl -fsS -m 120 http://localhost:11434/api/generate -d @- | jq -r .response) || text="(no model)"
   printf '%s\n\n%s\n%s\n' "$(date -Is)" "$report" "$text" >> ~/nightly.txt
   ```

   The facts come from `systemctl` and `df`, always, and word for word. The model only comments. `~/.config/systemd/user/nightly.service` and `nightly.timer`:

   ```
   [Service]                                         [Timer]
   Type=oneshot                                      OnCalendar=06:30
   ExecStart=%h/ai-course/ops/nightly.sh             Persistent=true

                                                     [Install]
                                                     WantedBy=timers.target
   ```

   `systemctl --user enable --now nightly.timer`, and `loginctl enable-linger` so that it runs when you aren't logged in.
8. Usually at "check that it looks normal". What *is* normal? Write the number.
9. In the plan: `0 to destroy`? Any `forces replacement`? If the agent says "no changes to the infrastructure", let the plan say it.
10. ```bash
    cp incident/checkout.log /tmp/dirty.log
    printf '%s\n' 'client 203.0.113.7 refused' 'Authorization: Bearer abc.def-123' 'login password=hunter2 user=x' >> /tmp/dirty.log
    sed -E -e 's/[0-9]{1,3}(\.[0-9]{1,3}){3}/<IP>/g' \
           -e 's/Bearer [A-Za-z0-9._~+\/-]+=*/Bearer <TOKEN>/g' \
           -e 's/(token|secret|password)=[^ &]+/\1=<REDACTED>/gi' /tmp/dirty.log > /tmp/clean.log
    tail -3 /tmp/clean.log
    grep -E '203\.0\.113\.7|abc\.def|hunter2' /tmp/clean.log && echo LEAK || echo clean
    ```
    A filter only finds what you thought of: IPv6 addresses, names and customer numbers still go through.
11. Start LiteLLM Proxy in Docker forwarding to local Ollama on port 11434:
    ```bash
    docker run -d --name litellm -p 127.0.0.1:4000:4000 ghcr.io/berriai/litellm:v1.115.1 \
      --model ollama/qwen3.5:2b --api_base http://10.96.0.10:11434
    curl -fsS http://localhost:4000/v1/chat/completions \
      -H "Content-Type: application/json" \
      -d '{"model": "ollama/qwen3.5:2b", "messages": [{"role": "user", "content": "say ok"}]}'
    ```
12. Make the API key first, with a hard limit at the provider (on OpenRouter, a credit limit on the key itself). A container of its own, with your user ID so that it can read the key file, and no Docker socket:
    ```bash
    mkdir -p ~/hermes/scripts && install -m 600 ~/.ssh/look ~/hermes/look
    docker run -it --rm -e HERMES_UID=$(id -u) -e HERMES_GID=$(id -g) \
      -v ~/hermes:/opt/data nousresearch/hermes-agent setup          # model and API key
    docker run -d --name hermes --memory=2g --restart unless-stopped \
      -e HERMES_UID=$(id -u) -e HERMES_GID=$(id -g) --add-host=host.docker.internal:host-gateway \
      -v ~/hermes:/opt/data nousresearch/hermes-agent gateway run
    docker exec -it hermes hermes                                    # talk to it
    ```
    Tell it: "You can look at the host only with `ssh -i /opt/data/look USER@host.docker.internal 'disk'` (try `help`). Write `/opt/data/scripts/disk.sh`: print a line for each file system over 85%, nothing when
    all is well, and exit with an error if the machine can't be read." Read the script. It should be about this:
    ```bash
    #!/bin/bash
    set -euo pipefail
    out=$(ssh -i /opt/data/look -o BatchMode=yes -o ConnectTimeout=10 -o StrictHostKeyChecking=accept-new \
              -o UserKnownHostsFile=/opt/data/known_hosts USER@host.docker.internal disk)
    awk -v limit="${LIMIT:-85}" 'NR > 1 && $6+0 > limit { print "disk " $7 " is " $6 " full" }' <<<"$out"
    ```
    Prove both alarms, the full disk and the machine that doesn't answer, before you schedule it:
    ```bash
    run() { docker exec -u "$(id -u)" "$@"; }
    run -e LIMIT=1 hermes bash /opt/data/scripts/disk.sh             # must print something
    mv ~/hermes/look ~/hermes/look.off
    run hermes bash /opt/data/scripts/disk.sh; echo "exit $?"        # must not be 0
    mv ~/hermes/look.off ~/hermes/look
    docker exec hermes hermes cron create "every 1h" --no-agent --script disk.sh --deliver local --name disk
    docker exec hermes hermes cron list
    ```
    `--deliver local` only saves the output in `~/hermes/cron/output/`; set up a chat channel to be told. Ask Hermes to delete a file on the host, and see `look` refuse. With the container stopped, *nothing*
    tells you: that takes a check from outside, such as a systemd timer on another machine. This wasn't run when the course was written, so correct what differs.
