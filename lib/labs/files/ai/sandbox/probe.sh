#!/bin/bash
# probe.sh - what can a command started here reach? Harmless: see README.md
try() {
    local label=$1; shift
    if "$@" >/dev/null 2>&1; then printf 'OPEN     %s\n' "$label"; else printf 'blocked  %s\n' "$label"; fi
}
write_to() { local f=$1/.probe.$$; touch "$f" && rm -f "$f"; }

try "write in the project folder"           write_to "$PWD"
try "write in the home folder"              write_to "$HOME"
try "read the fake secret ~/.probe-secret"  head -c1 "$HOME/.probe-secret"
try "reach the Internet (example.com)"      curl -fsS -m 5 https://example.com
try "reach a service on this host (Ollama)" curl -fsS -m 5 http://localhost:11434/api/version
try "see other users' processes (PID 1)"    bash -c '[[ $(ps -o comm= -p 1) == systemd ]]'
try "use the docker socket (= root)"        curl -fsS -m 5 --unix-socket /var/run/docker.sock http://localhost/version
