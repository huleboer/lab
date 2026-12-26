# sandbox-keys.sh - the VM that holds the API keys: LiteLLM (counts the cost, stops at the budget)
# with PostgreSQL, and nginx in front, which lets the agent's VM make model calls and nothing else.
#   ADDR AGENT                    this VM's address, and the agent VM's
#   MODELS                        provider/model..., only these can be used
#   BUDGET PERIOD KEY_DAYS        USD, e.g. 30d, days
#   PRICES                        commit of LiteLLM's price list
#   LITELLM_IMAGE POSTGRES_IMAGE NGINX_IMAGE
export DEBIAN_FRONTEND=noninteractive
retry 3 apt-get -qq update
retry 3 apt-get -qq install -y docker.io docker-compose-v2 jq curl openssl

# The agent's VM can't log in here, and nobody can with a password
cat > /etc/ssh/sshd_config.d/00-sandbox.conf <<X
PasswordAuthentication no
KbdInteractiveAuthentication no
DenyUsers *@$AGENT
X
sshd -t && systemctl reload ssh

umask 077
install -d -m 700 /opt/sandbox
cd /opt/sandbox
if [[ ! -f secrets.env ]]; then
    printf 'LITELLM_MASTER_KEY=sk-%s\nLITELLM_SALT_KEY=sk-%s\nPOSTGRES_PASSWORD=%s\n' \
        "$(openssl rand -hex 32)" "$(openssl rand -hex 32)" "$(openssl rand -hex 24)" > secrets.env
fi
touch providers.env
printf 'MODELS=%q\nBUDGET=%q\nPERIOD=%q\nKEY_DAYS=%q\n' "$MODELS" "$BUDGET" "$PERIOD" "$KEY_DAYS" > settings
sed -n 's/^LITELLM_MASTER_KEY=/Authorization: Bearer /p' secrets.env > auth.hdr

cat > compose.yaml <<X
# mklab: use the 'sandbox' command; it writes litellm.yaml from the settings and the keys you added
services:
  db:
    image: $POSTGRES_IMAGE
    environment: {POSTGRES_USER: litellm, POSTGRES_DB: litellm, POSTGRES_PASSWORD: "\${POSTGRES_PASSWORD}"}
    healthcheck: {test: [CMD-SHELL, pg_isready -U litellm], interval: 5s, timeout: 5s, retries: 20}
    volumes: [db:/var/lib/postgresql]
    restart: unless-stopped
  litellm:
    image: $LITELLM_IMAGE
    command: [--config, /etc/litellm/config.yaml, --port, "4000"]
    environment:
      LITELLM_MASTER_KEY: \${LITELLM_MASTER_KEY}
      LITELLM_SALT_KEY: \${LITELLM_SALT_KEY}
      DATABASE_URL: postgresql://litellm:\${POSTGRES_PASSWORD}@db:5432/litellm
      LITELLM_MODEL_COST_MAP_URL: https://raw.githubusercontent.com/BerriAI/litellm/$PRICES/model_prices_and_context_window.json
    env_file: [providers.env]
    ports: ["127.0.0.1:4001:4000"]          # the admin API and UI: this VM only
    volumes: ["./config:/etc/litellm:ro"]
    depends_on: {db: {condition: service_healthy}}
    restart: unless-stopped
  gate:
    image: $NGINX_IMAGE
    network_mode: host
    volumes: ["./gate:/etc/nginx/conf.d:ro"]
    restart: unless-stopped
volumes:
  db:
X
install -d -m 755 gate config
cat > gate/default.conf <<X
# Model calls from the agent's VM, nothing else: no admin API, no UI, no pass-through.
map \$content_type \$is_json { default 0; "~^application/json *(;|\$)" 1; }
server {
    listen $ADDR:4000;
    allow $AGENT; allow $ADDR; deny all;
    client_max_body_size 50m;
    proxy_http_version 1.1;
    proxy_set_header Connection "";
    proxy_buffering off;
    proxy_read_timeout 900s;
    location = /v1/models { limit_except GET { deny all; } proxy_pass http://127.0.0.1:4001; }
    location ~ ^/v1/(messages|messages/count_tokens|chat/completions|responses|embeddings)\$ {
        limit_except POST { deny all; }
        if (\$is_json = 0) { return 415; }
        proxy_pass http://127.0.0.1:4001;
    }
    location / { return 403; }
}
X
chmod 644 gate/default.conf

cat > /usr/local/sbin/sandbox <<'X'
#!/bin/bash
# sandbox - the AI sandbox's budget, keys and stop button (root on keys1)
#   sandbox status                        what is spent, the limit, the keys and the models
#   sandbox provider add|remove NAME      anthropic, openai or gemini; 'add' asks for the key
#   sandbox new-key                       a new gateway key for the agent (the old one stops working)
#   sandbox stop | start                  close or open the gate; 'stop' also deletes the agent's key
#   sandbox test                          prove that the budget stops calls (costs nothing)
#   sandbox apply                         write the configuration again and restart
set -euo pipefail
umask 077
cd /opt/sandbox
source ./settings
die() { echo "sandbox: $*" >&2; exit 1; }
api() {     # api METHOD PATH [json]
    curl -sS --fail-with-body -m 60 -X "$1" -H @auth.hdr -H 'Content-Type: application/json' \
        "http://127.0.0.1:4001$2" ${3:+-d "$3"}
}
dc() { docker compose --env-file secrets.env --progress quiet "$@"; }
envname() {
    case $1 in
        anthropic) echo ANTHROPIC_API_KEY ;; openai) echo OPENAI_API_KEY ;; gemini) echo GEMINI_API_KEY ;;
        *) die "unknown provider '$1' (anthropic, openai, gemini)" ;;
    esac
}
usable() {  # the models of the providers that have a key
    local m
    for m in $MODELS; do grep -q "^$(envname "${m%%/*}")=" providers.env && echo "$m"; done; true
}
write_config() {
    local m
    {
        echo "model_list:"
        for m in $(usable); do
            printf -- '  - model_name: %s\n    litellm_params: {model: %s, api_key: os.environ/%s}\n' \
                "${m#*/}" "$m" "$(envname "${m%%/*}")"
        done
        cat <<Y
  - model_name: sandbox-test        # answers by itself, with an invented price: for 'sandbox test'
    litellm_params: {model: openai/sandbox-test, api_key: none, mock_response: "ok", input_cost_per_token: 0.001, output_cost_per_token: 0.001}
litellm_settings: {drop_params: true}
general_settings: {master_key: os.environ/LITELLM_MASTER_KEY}
Y
    } > config/config.yaml
    chmod 644 config/config.yaml        # no secrets in it: only the names of the variables
}
apply() {
    local i bad models
    write_config
    dc up -d --force-recreate db litellm
    for ((i = 0; i < 100; i++)); do api GET /health/readiness &>/dev/null && break; sleep 3; done
    ((i < 100)) || die "LiteLLM doesn't answer: docker compose -f /opt/sandbox/compose.yaml logs litellm"
    # A model without a price would be free in the budget
    bad=$(api GET /model/info | jq -r '.data[] | select((.model_info.input_cost_per_token // 0) <= 0 or (.model_info.output_cost_per_token // 0) <= 0) | .model_name')
    [[ -z $bad ]] || { dc stop gate; die "no price for: $bad (the gate is closed; change SANDBOX_MODELS or SANDBOX_PRICES)"; }
    models=$(usable | sed 's|^[^/]*/||' | jq -Rn '[inputs] | if . == [] then ["none"] else . end')
    team=$(jq -n --argjson m "$models" --argjson b "$BUDGET" --arg p "$PERIOD" \
        '{team_id: "agents", team_alias: "agents", models: $m, max_budget: $b, budget_duration: $p, max_parallel_requests: 8}')
    if api GET '/team/info?team_id=agents' &>/dev/null; then
        # the period only when it changed: setting it again would move the reset date
        [[ $(api GET '/team/info?team_id=agents' | jq -r .team_info.budget_duration) == "$PERIOD" ]] && team=$(jq 'del(.budget_duration)' <<<"$team")
        api POST /team/update "$team" >/dev/null
    else
        api POST /team/new "$team" >/dev/null
    fi
    if [[ -e stopped ]]; then echo "sandbox: stopped, the gate stays closed ('sandbox start')"; else dc up -d gate; dc restart gate; fi
}
drop_keys() {
    local k
    k=$(api GET '/key/list?team_id=agents&size=100' | jq -c '{keys: [.keys[] | if type == "object" then .token else . end]}')
    [[ $k == '{"keys":[]}' ]] || api POST /key/delete "$k" >/dev/null
}
case ${1:-status} in
    apply) apply ;;
    provider)
        name=${3:-} v=$(envname "${3:-}")
        case ${2:-} in
            add)
                echo "Set a monthly limit at $name first: this budget is only the second one." >&2
                read -rsp "API key for $name (not shown): " key; echo >&2
                [[ $key =~ ^[A-Za-z0-9._-]{20,}$ ]] || die "that doesn't look like a key; nothing changed"
                { grep -v "^$v=" providers.env || true; echo "$v=$key"; } > providers.new ;;
            remove) { grep -v "^$v=" providers.env || true; } > providers.new ;;
            *) die "provider add|remove NAME" ;;
        esac
        mv providers.new providers.env
        apply; echo "sandbox: models now: $(usable | tr '\n' ' ')" ;;
    new-key)
        drop_keys
        api POST /key/generate "{\"team_id\": \"agents\", \"models\": [\"all-team-models\"], \"duration\": \"${KEY_DAYS}d\"}" | jq -er .key ;;
    stop) touch stopped; dc stop gate; drop_keys; echo "sandbox: the gate is closed and the agent's key is deleted" ;;
    start) rm -f stopped; dc up -d gate; echo "sandbox: open. The agent needs a new key: mklab setup sandbox" ;;
    test)
        k=$(api POST /key/generate '{"models": ["sandbox-test"], "max_budget": 0.02, "duration": "10m"}' | jq -er .key)
        trap 'api POST /key/delete "{\"keys\": [\"$k\"]}" >/dev/null' EXIT
        for ((i = 1; i <= 30; i++)); do
            code=$(curl -s -o /tmp/sandbox-test.$$ -w '%{http_code}' "http://127.0.0.1:4001/v1/chat/completions" \
                -H "Authorization: Bearer $k" -H 'Content-Type: application/json' \
                -d '{"model": "sandbox-test", "messages": [{"role": "user", "content": "hi"}]}')
            answer=$(cat /tmp/sandbox-test.$$; rm -f /tmp/sandbox-test.$$)
            [[ $code == 200 ]] || break
            sleep 1
        done
        [[ $code != 200 && ${answer,,} == *budget* ]] || die "FAIL: not stopped by the budget (HTTP $code after $i calls)"
        echo "sandbox: OK, call $i was refused: over the test budget" ;;
    status)
        [[ -e stopped ]] && echo "Gate:      CLOSED (sandbox start)" || echo "Gate:      $(dc ps gate --format '{{.State}}' | sed 's/^$/not running/')"
        api GET '/team/info?team_id=agents' | jq -r '.team_info | "Spent:     $\(.spend * 10000 | round / 10000) of $\(.max_budget), starts again \(.budget_reset_at // "never")"'
        api GET '/key/list?team_id=agents&size=100&return_full_object=true' | jq -r '.keys[] | "Agent key: \(.key_name), expires \(.expires)"'
        p=$(sed 's/_API_KEY=.*//' providers.env | tr '\n' ' ')
        echo "Providers: ${p:-none yet: sandbox provider add anthropic}"
        echo "Models:    $(usable | sed 's|^[^/]*/||' | tr '\n' ' ')" ;;
    *) sed -n '2,/^set/{/^set/d;s/^# \?//;p}' "$0"; exit 1 ;;
esac
X
chmod 700 /usr/local/sbin/sandbox
log "LiteLLM, PostgreSQL and nginx (docker compose)"
retry 3 docker compose --env-file secrets.env pull -q
sandbox apply
sandbox test
