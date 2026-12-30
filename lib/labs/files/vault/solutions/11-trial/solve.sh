#!/bin/bash
# solve.sh - one way through the practical trial exam. Read it; it is run only to test the tasks. From the folder 11-trial, after make.sh.
set -euo pipefail
sol=$(cd "$(dirname "$0")" && pwd)
source ./common.sh

echo "== A: cluster_addr was missing, the folder didn't exist, and neither certificate nor tls_disable"
A=http://127.0.0.1:8400
(
    cd a-server; mkdir -p data; cp "$sol/server.hcl" server.hcl
    [[ $bin == bao ]] && printf 'audit "file" "file" {\n  options = { file_path = "%s/audit.log" }\n}\n' "$PWD" >> server.hcl
    nohup $bin server -config=server.hcl > server.log 2>&1 &
)
sleep 3
$bin operator init -address=$A -key-shares=3 -key-threshold=2 -format=json > a-server/init.json
for i in 0 1; do $bin operator unseal -address=$A "$(jq -r ".unseal_keys_b64[$i]" a-server/init.json)" >/dev/null; done
sleep 3
[[ $bin == bao ]] || as "$(jq -r .root_token a-server/init.json)" audit enable -address=$A file file_path="$PWD/a-server/audit.log"

echo "== B: read, one exception, and a group"
v policy write shop-read - <<'P'
path "shop/data/app/*"       { capabilities = ["read"] }
path "shop/data/app/payroll" { capabilities = ["deny"] }
P
accessor=$(v auth list -format=json | jq -r '."userpass/".accessor')
id=$(v write -field=id identity/entity name=nina)
v write identity/entity-alias name=nina canonical_id="$id" mount_accessor="$accessor" >/dev/null
v write identity/group name=shop policies=shop-read member_entity_ids="$id" >/dev/null

echo "== C: the role, and the agent"
v auth list -format=json | jq -e '."approle/"' >/dev/null || v auth enable approle
v write auth/approle/role/robot token_policies=shop-read token_type=batch token_ttl=10m
v read -field=role_id auth/approle/role/robot/role-id > c-agent/role_id
(umask 077; v write -f -field=secret_id auth/approle/role/robot/secret-id > c-agent/secret_id)
(cd c-agent; cp "$sol/agent.hcl" agent.hcl; nohup $bin agent -config=agent.hcl > agent.log 2>&1 &)
sleep 3; v kv put shop/app/web color=green >/dev/null; sleep 8

echo "== D: snapshot, root token, autopilot"
v operator raft snapshot save d.snap
v operator generate-root -init -format=json > d.json
n=$(jq -r .nonce d.json) otp=$(jq -r .otp d.json) need=$(jq -r .required d.json)
for ((i = 0; i < need; i++)); do v operator generate-root -nonce="$n" -format=json "$(jq -r ".recovery_keys_b64[$i]" "$INIT")" > d.json; done
(umask 077; v operator generate-root -decode="$(jq -r .encoded_token d.json)" -otp="$otp" > d-root.token)
rm d.json
v operator raft autopilot set-config -cleanup-dead-servers=true -dead-server-last-contact-threshold=24h -min-quorum=3

echo "== E: rotate, rewrap, and only then the lowest version"
v write -f trial-transit/keys/orders/rotate >/dev/null
v write -field=ciphertext trial-transit/rewrap/orders ciphertext="$(<e-old.txt)" > e-new.txt
v write trial-transit/keys/orders/config min_decryption_version=2 >/dev/null
