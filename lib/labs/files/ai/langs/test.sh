#!/bin/bash
# test.sh PROGRAM [ARG...] - run a diskalert program on every case in cases/, in any language
#   ./test.sh python3 python/diskalert.py
set -uo pipefail
cases=$(dirname "$(readlink -f "$0")")/cases
(($#)) || { sed -n '2,3s/^# //p' "$0"; exit 2; }
fail=0
for in in "$cases"/*.in; do
    c=${in%.in}
    out=$(timeout 10 "$@" "$(<"$c.limit")" <"$in" 2>/dev/null; echo "exit $?")
    want=$(cat "$c.out"; echo "exit $(<"$c.exit")")
    if [[ $out == "$want" ]]; then echo "ok    ${c##*/}"
    else echo "FAIL  ${c##*/}"; diff <(echo "$want") <(echo "$out") | sed -n 's/^</      want:/p; s/^>/      got: /p'; fail=1; fi
done
exit $fail
