#!/bin/bash
# check.sh [LANGUAGE...] - what must be green before a change is done. The same for you, for the agent and in CI.
# Needs uv, g++ and go. uvx fetches the other checkers the first time.
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
(($#)) || set -- python go cpp bash ansible
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT

play() { uvx --from ansible-core ansible-playbook -i localhost, -c local ansible/diskalert.yml -e dest="$work/out" "$@"; }

for language; do
    echo "== $language"
    case $language in
        python)
            uvx ruff check --extend-select S,B python
            uvx mypy --strict python/diskalert.py
            ./test.sh python3 python/diskalert.py ;;
        go)
            (cd go && go vet ./... && go build -o "$work/go" .)
            ./test.sh "$work/go" ;;
        cpp)
            g++ -std=c++20 -g -O1 -Wall -Wextra -Werror -fsanitize=address,undefined -o "$work/cpp" cpp/main.cpp
            ./test.sh "$work/cpp" ;;
        bash)
            uvx --from shellcheck-py shellcheck bash/diskalert
            ./test.sh bash/diskalert ;;
        ansible)
            uvx ansible-lint --offline -q ansible/diskalert.yml
            play >/dev/null
            play | tee "$work/second" | tail -2
            grep -q 'changed=0 ' "$work/second" || { echo "FAIL  the second run changed something"; exit 1; }
            play -e limit=90 >/dev/null
            [[ $(grep -c ^limit= "$work/out/diskalert.conf") == 1 ]] || { echo "FAIL  a new limit gave two limit= lines"; exit 1; }
            [[ $(stat -c %a "$work/out/token") == 600 ]] || { echo "FAIL  others can read the token"; exit 1; } ;;
        *) echo "unknown: $language" >&2; exit 2 ;;
    esac
done
