#!/bin/bash
# verify.sh - read-only checker for the Vault course (docs/courses/vault/), for the vault and openbao labs. It uses
# the root token on vault1, and changes nothing. Not done, or cleaned up = FAIL. Module 11 has its own check.sh.
#   mklab ssh vault root@vault1 'bash -s' < docs/courses/vault/verify.sh
bin=vault; command -v vault >/dev/null || bin=bao
export bin
VAULT_TOKEN=$(jq -r .root_token "/root/$bin-init.json" 2>/dev/null) || { echo "no /root/$bin-init.json: run this as root on vault1"; exit 1; }
export VAULT_TOKEN BAO_TOKEN=$VAULT_TOKEN
[[ $bin == vault ]] && env=/etc/profile.d/lab-vault.sh || env=/etc/profile.d/lab-bao.sh
# shellcheck source=/dev/null
source "$env"
pass=0 fail=0
ok() { # LABEL SHELL-COMMAND
    if bash -c "$2" >/dev/null 2>&1; then printf 'PASS  %s\n' "$1"; pass=$((pass + 1))
    else printf 'FAIL  %s\n' "$1"; fail=$((fail + 1)); fi
}
head_() { printf '\n%s\n' "$1"; }
cd /root/vault 2>/dev/null || { echo "no /root/vault: run 'mklab setup' for the lab"; exit 1; }

head_ "The lab"
ok "open, and the token works"              "\$bin token lookup"

head_ "2. Starting, opening, and the keys"
ok "the practice server was initialized"    "test -s 02-start/init.json && test -d 02-start/data/raft"
ok "  with PGP keys"                        "jq -e '.unseal_keys_b64[0] | length > 100' 02-start/init.json"

head_ "3. A cluster that can be trusted"
ok "three peers"                            "[ \$(\$bin operator raft list-peers -format=json | jq '.data.config.servers | length') = 3 ]"
ok "autopilot says healthy"                 "\$bin operator raft autopilot state -format=json | jq -e '.Healthy // .healthy'"
ok "a snapshot somewhere in /root"          "find /root -name '*.snap' -size +0 | grep -q ."

head_ "4. Secrets engines"
ok "secret/ is kv version 2"                "\$bin secrets list -format=json | jq -e '.\"secret/\".options.version == \"2\"'"
ok "  secret/app/config, at most 5 versions" "\$bin kv metadata get -format=json secret/app/config | jq -e '.data.max_versions == 5'"
ok "transit: app is rotated, the old is out" "\$bin read -format=json transit/keys/app | jq -e '.data.latest_version >= 2 and .data.min_decryption_version >= 2'"
ok "pki_int: the role web"                  "\$bin read -format=json pki_int/roles/web | jq -e '.data.allowed_domains == [\"lab.test\"]'"
ok "database: the role reader"              "\$bin read database/roles/reader"

head_ "5. Who may do what"
ok "the policy app, with a deny"            "\$bin policy read app | grep -q deny"
ok "alice, an entity with an alias"         "\$bin read -format=json identity/entity/name/alice | jq -e '.data.aliases | length > 0'"
ok "  in the group ops"                     "\$bin read -format=json identity/group/name/ops | jq -e '.data.member_entity_ids | length > 0'"
ok "the policy admin doesn't name secret/"  "\$bin policy read admin && ! \$bin policy read admin | grep -q '\"secret/'"

head_ "6. Tokens"
ok "AppRole ci, short-lived"                "\$bin read -format=json auth/approle/role/ci | jq -e '.data.token_ttl > 0 and .data.token_ttl <= 600'"
ok "a token role that makes orphans"        "\$bin list -format=json auth/token/roles | jq -r '.[]' | while read -r r; do \$bin read -format=json auth/token/roles/\$r | jq -e .data.orphan && echo yes; done | grep -q yes"

head_ "7. Vault Agent"
ok "app.env, for you only"                  "test -s 07-agent/app.env && [ \$(stat -c %a 07-agent/app.env) = 600 ]"
ok "  with today's password"                "grep -qxF \"password=\$(\$bin kv get -field=password secret/app/config)\" 07-agent/app.env"

head_ "8. Seeing what goes on"
ok "two audit devices"                      "[ \$(\$bin audit list -format=json | jq length) -ge 2 ]"
ok "the log is written"                     "test -s /var/log/vault/audit.log || test -s /var/log/openbao/audit.log"
ok "a rate limit, with a path"              "\$bin list -format=json sys/quotas/rate-limit | jq -r '.[]' | while read -r q; do \$bin read -format=json sys/quotas/rate-limit/\$q | jq -e '.data.path != \"\"' && echo yes; done | grep -q yes"

head_ "9 and 10. Enterprise, or OpenBao for namespaces"
ok "replication is on"                      "\$bin read -format=json sys/replication/status | jq -e '[.data.dr.mode, .data.performance.mode] | any(. == \"primary\" or . == \"secondary\")'"
ok "the namespace team-a"                   "\$bin namespace lookup team-a"

printf '\n%d PASS, %d FAIL\n' "$pass" "$fail"
