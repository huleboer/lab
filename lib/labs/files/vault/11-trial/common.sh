# shellcheck shell=bash
# Used by make.sh and check.sh: finds the program, and logs in with the root token of the cluster.
bin=vault; command -v vault >/dev/null || bin=bao
INIT=${INIT:-/root/$bin-init.json}
root_token=$(jq -r .root_token "$INIT") || exit 1
as() { VAULT_TOKEN=$1 BAO_TOKEN=$1 $bin "${@:2}"; } # as TOKEN command...
v() { as "$root_token" "$@"; }
