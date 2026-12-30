#!/bin/bash
# check.sh - check the practical trial exam. It logs in as nina and reads; it changes no settings.
cd "$(dirname "$0")" || exit 1
source ./common.sh
pass=0 fail=0
ok() { # LABEL COMMAND...
    local l=$1; shift
    if "$@" >/dev/null 2>&1; then printf 'PASS  %s\n' "$l"; pass=$((pass + 1)); else printf 'FAIL  %s\n' "$l"; fail=$((fail + 1)); fi
}
A=http://127.0.0.1:8400
a_status() { $bin status -address=$A -format=json | jq -e "$1"; }
a_audit() { as "$(jq -r .root_token a-server/init.json)" audit list -address=$A | grep -q file; }
ok "a: the server runs and is unsealed"     a_status '.sealed == false'
ok "a: three keys, two needed"              a_status '.n == 3 and .t == 2'
ok "a: with a file audit device"            a_audit

nina=$(v write -field=token auth/userpass/login/nina password=trial 2>/dev/null)
can() { [[ $(as "$nina" token capabilities "$1") == "$2" ]]; }
in_group() { v read -format=json identity/group/name/shop | jq -e '(.data.policies | index("shop-read")) and (.data.member_entity_ids | length >= 1)'; }
only_group() { in_group && v read -format=json auth/userpass/users/nina | jq -e '(.data.token_policies // []) - ["default"] | length == 0'; }
payroll() { can shop/data/app/web read && can shop/data/app/payroll deny; }
ok "b: nina can read shop/app/web"          can shop/data/app/web read
ok "b: but not payroll"                     payroll
ok "b: the policy comes from the group"     only_group
ok "b: group shop, with a member"           in_group

role() { v read -format=json auth/approle/role/robot | jq -e "$1"; }
fresh() { [[ -s c-agent/out.env && $(<c-agent/out.env) == "color=$(v kv get -field=color shop/app/web)" ]]; }
closed() { [[ $(stat -c %a c-agent/out.env) == 600 ]]; }
ok "c: robot gets batch tokens, 10 minutes" role '.data.token_type == "batch" and .data.token_ttl == 600'
ok "c: out.env has today's colour"          fresh
ok "c: and only you can read it"            closed

snap() { tar tzf d.snap | grep -q SHA256SUMS; }
new_root() { local t; t=$(<d-root.token); [[ $t != "$root_token" ]] && as "$t" token lookup -format=json | jq -e '.data.policies == ["root"]'; }
auto() { v operator raft autopilot get-config -format=json | jq -e '(.CleanupDeadServers // .cleanup_dead_servers) == true and (.MinQuorum // .min_quorum) == 3'; }
ok "d: a snapshot"                          snap
ok "d: a new root token"                    new_root
ok "d: autopilot cleans up, never under 3"  auto

plain() { [[ $(v write -field=plaintext trial-transit/decrypt/orders ciphertext="$(<e-new.txt)" | base64 -d) == "order 1138" ]]; }
v2() { [[ $(<e-new.txt) == vault:v2:* ]]; }
old_gone() { [[ -s e-old.txt ]] && v read trial-transit/keys/orders && ! v write trial-transit/decrypt/orders ciphertext="$(<e-old.txt)"; }
ok "e: the order, with the new key"         v2
ok "e: still readable"                      plain
ok "e: the old text no longer opens"        old_gone
echo "$pass PASS, $fail FAIL"
[[ $fail == 0 ]]
