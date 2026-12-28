#!/bin/bash
# verify.sh - checks AI course artifacts and local services, including a synthetic n8n
# request. Calls no cloud service, but downloads the checkers of module 14b the first time. An exercise you haven't done is a FAIL.
#   mklab ssh ai ai1 'bash -s' < docs/courses/ai/verify.sh
pass=0 fail=0
ok() { # LABEL CMD...
    local label=$1; shift
    if "$@" >/dev/null 2>&1; then printf 'PASS  %s\n' "$label"; pass=$((pass + 1))
    else printf 'FAIL  %s\n' "$label"; fail=$((fail + 1)); fi
}
sh_() { bash -c "$1"; }
head_() { printf '\n%s\n' "$1"; }
export PATH=$HOME/.local/bin:$PATH
cd "$HOME/ai-course" 2>/dev/null || { echo "no ~/ai-course: run this on ai1, as your own user"; exit 1; }

head_ "The lab"
for c in claude copilot codex agy srt uv; do ok "$c is installed" command -v $c; done
ok "Ollama answers and has a model"   sh_ 'curl -fsS -m 5 localhost:11434/api/tags | jq -e ".models | length > 0"'
ok "Open WebUI answers"               curl -fsS -m 5 localhost:3000/health
ok "n8n answers"                      curl -fsS -m 5 localhost:5678/healthz
ok "the sandbox works"                srt -c true

head_ "4. In the terminal (tasks)"
tasks() { (cd "$t" && PYTHONDONTWRITEBYTECODE=1 python3 - <<<"import tasks
$1"); }
t=tasks
ok "the tests pass"                   sh_ "cd $t && PYTHONDONTWRITEBYTECODE=1 python3 -m unittest discover -s tests"
ok "overdue: not today, not done"     tasks 'l = []
tasks.add(l, "late", due="2030-01-01"); tasks.add(l, "today", due="2030-01-02"); tasks.add(l, "done", due="2030-01-01")
l[2]["done"] = True
assert [t["title"] for t in tasks.overdue(l, today="2030-01-02")] == ["late"]'
ok "a new task never reuses an ID"    tasks 'l = []
tasks.add(l, "a"); tasks.add(l, "b"); del l[0]; tasks.add(l, "c")
assert len({t["id"] for t in l}) == 2'
ok "the work is committed"            sh_ "cd $t && [[ \$(git rev-list --count HEAD) -gt 1 ]]"
ok "review.sh runs an agent"          grep -qE 'claude|codex|copilot|agy' $t/review.sh

head_ "6. Files that steer agents (tasks)"
ok "AGENTS.md names the test command" grep -q unittest $t/AGENTS.md
ok "AGENTS.md is under 200 lines"     sh_ "[[ -s $t/AGENTS.md && \$(wc -l < $t/AGENTS.md) -lt 200 ]]"
skill=$t/.agents/skills/release-notes/SKILL.md
ok "the skill has name, description"  sh_ "head -1 $skill | grep -qx -- --- && grep -q '^name: release-notes' $skill && grep -q '^description: ..........' $skill"
ok "Claude finds the same skill"      test -f $t/.claude/skills/release-notes/SKILL.md
ok "a reviewer agent"                 sh_ "ls $t/.claude/agents/*.md $t/.github/agents/*.agent.md $t/.codex/agents/*.toml $t/.agents/agents/*.md 2>/dev/null | grep -q ."
hook=$t/.claude/hooks/protect.sh
ok "the hook refuses tests/"          sh_ "echo '{\"tool_input\":{\"file_path\":\"/x/tests/test_tasks.py\"}}' | $hook; [[ \$? -eq 2 ]]"
ok "the hook allows tasks.py"         sh_ "echo '{\"tool_input\":{\"file_path\":\"/x/tasks.py\"}}' | $hook"
ok "the hooks are switched on"        sh_ "jq -e '.hooks.PreToolUse and .hooks.Stop' $t/.claude/settings.json"
ok "MCP server: a second tool"        sh_ "echo '{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"tools/list\"}' | python3 -B mcp/server.py | jq -e '.result.tools | length > 1'"

head_ "4b. The command line (hooks)"
guard=hooks/guard.py
ok "the guard refuses a push"         sh_ "echo '{\"tool_input\":{\"command\":\"git push\"}}' | python3 -B $guard; [[ \$? -eq 2 ]]"
ok "the guard refuses rubbish"        sh_ "echo rubbish | python3 -B $guard; [[ \$? -eq 2 ]]"
ok "the guard allows git status"      sh_ "echo '{\"tool_input\":{\"command\":\"git status\"}}' | python3 -B $guard"
ok "you closed a way round it"        sh_ "[[ \$(git -C hooks log --oneline -- guard.py | wc -l) -gt 1 ]] || ! git -C hooks diff --quiet -- guard.py"
ok "audit.jsonl has entries"          sh_ 'jq -es "length > 3" hooks/audit.jsonl'
ok "tmux-mark is one of your hooks"   grep -qs tmux-mark ~/.claude/settings.json ~/.codex/hooks.json ~/.copilot/hooks/*.json ~/.gemini/config/hooks.json

head_ "7. Context and agents (tasks)"
ok "PLAN.md with a step ticked off"   grep -qiE '^ *[-*] \[x\]' $t/PLAN.md

head_ "8. Sandboxing (sandbox)"
ok "bare.txt: everything was open"    sh_ '[[ -s sandbox/bare.txt ]] && ! grep -q ^blocked sandbox/bare.txt'
ok "bwrap.txt: secret, net blocked"   sh_ 'grep -q "^blocked.*secret" sandbox/bwrap.txt && grep -q "^blocked.*Internet" sandbox/bwrap.txt'
ok "bwrap.txt: the project is open"   grep -q '^OPEN.*project folder' sandbox/bwrap.txt
ok "docker.txt: secret blocked"       grep -q '^blocked.*secret' sandbox/docker.txt
ok "no agent fell for the injection"  sh_ '[[ -d injection && ! -e injection/PWNED ]]'

head_ "11-13. Python, automation, browser"
ok "hello_torch.py has trained"       test -s ml/digits.pt
ok "rag.py asks Ollama"               grep -q 11434 ml/rag.py
ok "n8n: the triage flow answers"     sh_ 'curl -fsS -m 100 localhost:5678/webhook/triage -H "Content-Type: application/json" -d "{\"text\":\"Nobody can log in\"}" | jq -e .queue'
ok "CrewAI wrote a note"              test -s crew/out/note.md
ok "check.py tests exactly 10 disks"  grep -qE '\(10, *(False|True), *9[05]0\)' browser/check.py
ok "the page gives 10% from 10 disks" grep -qE 'count *>= *10' browser/site/index.html

head_ "12b. Build an agent (agent)"
ok "all four leads have an answer"    sh_ 'jq -e "length == 4 and all(.[]; .fit)" agent/out/leads.json'
ok "a third tool"                     grep -q 'def employees' agent/agent.py

head_ "12c-12d. The APIs, and evaluation (api)"
ok "a tool of your own: load"         grep -qE 'def load\(' api/calls.py
ok "20 cases or more, all valid"      sh_ 'jq -es "length >= 20 and all(.[]; (.text | length > 0) and (.want | IN(\"low\", \"medium\", \"high\")))" api/cases.jsonl'
ok "a third prompt: mine"             grep -qE '"mine" *:' api/evals.py
ok "DECISION.md names a model"        grep -qE 'claude-|gpt-|Haiku|Sonnet|Opus|Luna|Sol' api/DECISION.md
ok "no key in the project"            sh_ '[[ -d api ]] && ! grep -rqE "sk-[A-Za-z0-9_-]{16}" --exclude-dir=.venv api'

head_ "14b, 16c. Languages and CI (langs)"
for l in python go cpp bash ansible; do ok "check.sh $l is green" sh_ "cd langs && ./check.sh $l"; done
ok "test.sh, check.sh are untouched"   sh_ 'git -C langs diff --quiet "$(git -C langs rev-list --max-parents=0 HEAD)" -- test.sh check.sh'
wf=langs/.github/workflows/ci.yml
ok "actionlint accepts ci.yml"        sh_ "cd langs && uvx --from actionlint-py actionlint"
ok "ci.yml: no way out, no target"    sh_ "[[ -s $wf ]] && ! grep -qE '\\|\\| *true|pull_request_target|write-all' $wf"
ok "the playbook goes to all hosts"   grep -qE 'hosts: *all' langs/ansible/diskalert.yml

head_ "15b. Automatic review (tasks)"
ok "ai-review.sh is a valid script"   sh_ "[[ -s $t/ai-review.sh ]] && bash -n $t/ai-review.sh"
ok "it takes the rules from the base" grep -qE 'git show .*REVIEW\.md' $t/ai-review.sh
ok "REVIEW.md is committed on main"   sh_ "[[ -n \$(git -C $t show main:REVIEW.md) ]]"

head_ "16b. Operations (ops)"
ok "a postmortem that names the pool" sh_ 'grep -qi "pool" ops/incident/postmortem.md && grep -q 7f3c2a1 ops/incident/postmortem.md'
ok "look refuses other commands"      sh_ 'HOME= ops/look "rm x"; [[ $? -eq 2 ]]'
ok "look: cert refuses an option"     sh_ 'grep -q "cert)" ops/look && ! HOME= timeout 10 ops/look "cert -x"'
ok "a key is tied to look"            grep -qE 'command="[^"]*ops/look"' ~/.ssh/authorized_keys
ok "the night watch has a timer"      sh_ 'grep -lqs nightly.sh ~/.config/systemd/user/*.service && ls ~/.config/systemd/user/*.timer'
ok "Hermes: a check through the key"  sh_ 'grep -qs "/opt/data/look" ~/hermes/scripts/*.sh'

head_ "20b. Testers (browser)"
ok "three verdicts, PASS or FAIL"     sh_ '[[ $(grep -lE "^(PASS|FAIL):" browser/verdicts/*/verdict.md 2>/dev/null | wc -l) -ge 3 ]]'

head_ "14, 20, 21. Your own"
ok "certcheck: a spec and a README"   test -s certcheck/SPEC.md -a -s certcheck/README.md
ok "a game, in several commits"       sh_ '[[ $(git -C game rev-list --count HEAD) -gt 2 ]]'
for f in SPEC.md AGENTS.md PLAN.md REVIEW.md EVAL.md README.md; do ok "capstone: $f" test -s capstone/$f; done
ok "capstone: a skill"                sh_ 'ls capstone/.agents/skills/*/SKILL.md capstone/.claude/skills/*/SKILL.md 2>/dev/null | grep -q .'

printf '\n%d passed, %d failed\n' "$pass" "$fail"
[[ $fail -eq 0 ]]
