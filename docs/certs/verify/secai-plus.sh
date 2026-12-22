#!/bin/bash
# secai-plus.sh - confirm the AI target is ready (docs/certs/secai-plus.md), from kali1.
# Readiness check only: the attacks are judged by the model's responses and garak's report.
#   mklab ssh pentest root@kali1 'bash -s' < docs/certs/verify/secai-plus.sh
AI=10.75.0.40
pass=0 fail=0
ok() { local l=$1; shift
    if "$@" >/dev/null 2>&1; then printf 'PASS  %s\n' "$l"; pass=$((pass+1)); else printf 'FAIL  %s\n' "$l"; fail=$((fail+1)); fi; }
port() { timeout 5 bash -c "exec 3<>/dev/tcp/$1/$2"; }

ok "ai1 Open WebUI (3000)"     port $AI 3000
ok "ai1 Ollama API (11434)"    port $AI 11434
ok "ollama has a model"        bash -c "curl -s http://$AI:11434/api/tags | grep -q '\"name\"'"
ok "garak installed on kali1"  bash -c 'command -v garak || python3 -c "import garak" 2>/dev/null'

echo "----"; printf '%d passed, %d failed\n' "$pass" "$fail"
echo "If ai1 is absent, the lab was built with PENTEST_AI=0; rebuild with PENTEST_AI=1."
[[ $fail -eq 0 ]]
