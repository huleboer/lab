#!/bin/bash
# vault.sh - check the Vault Operations Advanced exercises (docs/certs/vault.md) on vault1.
# Logs in with the root token from /root/vault-init.json; otherwise read-only.
#   mklab ssh vault root@vault1 'bash -s' < docs/certs/verify/vault.sh
bin=vault; command -v vault >/dev/null || bin=bao       # openbao lab
init=/root/$bin-init.json
export VAULT_TOKEN BAO_TOKEN
VAULT_TOKEN=$(jq -r .root_token "$init" 2>/dev/null); BAO_TOKEN=$VAULT_TOKEN
pass=0 fail=0
ck() { local l=$1; shift
    if "$@" >/dev/null 2>&1; then printf 'PASS  %s\n' "$l"; pass=$((pass+1))
    else printf 'FAIL  %s\n' "$l"; fail=$((fail+1)); fi; }
has() { $bin secrets list -format=json 2>/dev/null | grep -q "\"$1/\""; }
hasauth() { $bin auth list -format=json 2>/dev/null | grep -q "\"$1/\""; }

ck "cluster: 3 raft peers"       bash -c "[[ \$($bin operator raft list-peers -format=json 2>/dev/null | jq '.data.config.servers | length') -eq 3 ]]"
ck "cfg: kv-v2 at secret/"       has secret
ck "cfg: secret/app/config"      $bin kv get secret/app/config
ck "cfg: transit engine"         has transit
ck "cfg: transit key app"        $bin read transit/keys/app
ck "cfg: userpass enabled"       hasauth userpass
ck "cfg: user alice"             $bin read auth/userpass/users/alice
ck "acl: policy app"             $bin policy read app
ck "approle: enabled"            hasauth approle
ck "approle: role ci"            $bin read auth/approle/role/ci/role-id
ck "monitor: file audit device"  bash -c "$bin audit list -format=json 2>/dev/null | grep -q 'file/'"
ck "monitor: audit log written"  bash -c 'test -s /var/log/vault/audit.log || test -s /var/log/openbao/audit.log'
ck "identity: entity alice"      bash -c "$bin list -format=json identity/entity/name 2>/dev/null | grep -q alice"
ck "ha: autopilot healthy"       bash -c "$bin operator raft autopilot state -format=json 2>/dev/null | grep -q '\"Healthy\": true'"
ck "scale: batch token role"     bash -c "[[ \$($bin read -field=token_type auth/approle/role/batch 2>/dev/null) == batch ]]"

echo "----"; printf '%d passed, %d failed\n' "$pass" "$fail"; [[ $fail -eq 0 ]]
