# elastic.sh - Elastic Stack from Elastic's apt repo (artifacts.elastic.co), security on
# (the packages' auto-configuration: TLS and enrollment tokens).
#   ROLE       es-first: start a new cluster (CLUSTER), the elastic password in
#              /root/elastic-password; es-join: join one with TOKEN (a node enrollment
#              token) as cluster CLUSTER; kibana: Kibana enrolled with TOKEN;
#              fleet: (on the Kibana VM) Fleet Server + APM, an agent policy for hosts
#              with Elastic Defend, prebuilt detection rules; agent: Elastic Agent
#              enrolled in FLEET_URL with TOKEN
#   VERSION    stack version (9.x);  ES_HOSTS ES_PASSWORD ES_CA: fleet
export DEBIAN_FRONTEND=noninteractive
fqdn=$(hostname -f)
ES_BIN=/usr/share/elasticsearch/bin

repo() {
    [[ -f /etc/apt/sources.list.d/elastic-9.x.list ]] && return 0
    retry 3 apt-get -qq update
    retry 3 apt-get -qq install -y curl gpg jq apt-transport-https
    retry 3 curl -fsSL https://artifacts.elastic.co/GPG-KEY-elasticsearch \
        | gpg --batch --yes --dearmor -o /usr/share/keyrings/elastic.gpg
    echo "deb [signed-by=/usr/share/keyrings/elastic.gpg] https://artifacts.elastic.co/packages/9.x/apt stable main" \
        > /etc/apt/sources.list.d/elastic-9.x.list
    retry 3 apt-get -qq update
}
pkg() {   # pkg NAME: install the pinned version once, and hold it
    dpkg -s "$1" &>/dev/null && return 0
    repo
    log "$1 $VERSION"
    retry 3 apt-get -qq install -y "$1=$VERSION" > "/root/$1-install.txt"
    apt-mark hold "$1" >/dev/null
}
yml() {   # yml FILE KEY VALUE: set a top-level setting (uncommenting it if need be)
    if grep -qE "^#?\s*$2:" "$1"; then sed -Ei "s|^#?\s*$2:.*|$2: $3|" "$1"; else echo "$2: $3" >> "$1"; fi
}
enrolled() { [[ $(elastic-agent status --output json 2>/dev/null | jq -r .FleetMessage) == Connected ]]; }
es_up() {   # answering, with or without credentials (401)
    local c; c=$(curl -sS --cacert /etc/elasticsearch/certs/http_ca.crt -o /dev/null -w '%{http_code}' https://localhost:9200/ 2>/dev/null) || true
    [[ $c == 200 || $c == 401 ]]
}

case $ROLE in
es-first | es-join)
    pkg elasticsearch
    c=/etc/elasticsearch/elasticsearch.yml
    if ! grep -q '^# mklab' $c; then
        if [[ $ROLE == es-join ]] && ! grep -q '^discovery.seed_hosts' $c; then
            log "joining the cluster (enrollment token)"
            $ES_BIN/elasticsearch-reconfigure-node --enrollment-token "$TOKEN" <<<y >/dev/null
        fi
        yml $c cluster.name "$CLUSTER"
        yml $c transport.host 0.0.0.0
        sed -i '1i # mklab: cluster settings set by the lab; yours to change' $c
    fi
    systemctl daemon-reload
    systemctl enable -q elasticsearch
    systemctl is-active -q elasticsearch || systemctl start elasticsearch
    wait_for 180 "Elasticsearch" es_up
    if [[ $ROLE == es-first && ! -s /root/elastic-password ]]; then
        $ES_BIN/elasticsearch-reset-password -u elastic -b -s > /root/elastic-password
        chmod 600 /root/elastic-password
    fi
    if [[ -s /root/elastic-password ]]; then
        pw=$(cat /root/elastic-password)
        lic=$(curl -fsS --cacert /etc/elasticsearch/certs/http_ca.crt -u "elastic:$pw" https://localhost:9200/_license | jq -r .license.type)
        if [[ $lic == basic ]]; then
            log "30-day trial licence (all features)"
            curl -fsS --cacert /etc/elasticsearch/certs/http_ca.crt -u "elastic:$pw" -X POST \
                "https://localhost:9200/_license/start_trial?acknowledge=true" >/dev/null
        fi
    fi
    log "Elasticsearch $(hostname -s) up in cluster $CLUSTER"
    ;;

kibana)
    pkg kibana
    c=/etc/kibana/kibana.yml
    if ! grep -q '^# mklab' $c; then
        log "Kibana: enrolling with Elasticsearch"
        /usr/share/kibana/bin/kibana-setup --enrollment-token "$TOKEN" >/dev/null
        yml $c server.host '"0.0.0.0"'
        yml $c server.publicBaseUrl "\"http://$fqdn:5601\""
        /usr/share/kibana/bin/kibana-encryption-keys generate -q --force 2>/dev/null | grep '^xpack\.' >> $c
        sed -i '1i # mklab: written by the lab; yours to change' $c
        chown -R kibana:kibana /etc/kibana /var/lib/kibana
    fi
    systemctl enable -q kibana
    systemctl is-active -q kibana || systemctl start kibana
    wait_for 600 "Kibana" bash -c "curl -fsS http://localhost:5601/api/status | grep -q '\"level\":\"available\"'"
    log "Kibana up on http://$fqdn:5601/"
    ;;

fleet)
    k() { curl -fsS -u "elastic:$ES_PASSWORD" -H 'kbn-xsrf: mklab' -H 'Content-Type: application/json' "$@"; }
    kb=http://localhost:5601
    printf '%s\n' "$ES_CA" > /root/es-http-ca.crt
    fp=$(openssl x509 -in /root/es-http-ca.crt -noout -fingerprint -sha256 | cut -d= -f2 | tr -d : | tr A-F a-f)

    # kibana-setup preconfigured the default output (and Kibana) with es1 only: all nodes
    list=$(for h in $ES_HOSTS; do printf 'https://%s:9200, ' "$h"; done); list="[${list%, }]"
    c=/etc/kibana/kibana.yml
    if ! grep -qF "hosts: $list" $c; then
        log "Kibana and the Fleet output: $list"
        sed -Ei "s|^elasticsearch.hosts: .*|elasticsearch.hosts: $list|; /^xpack.fleet.outputs:/ s|hosts: \[[^]]*\]|hosts: $list|" $c
        systemctl restart kibana
        wait_for 600 "Kibana" bash -c "curl -fsS http://localhost:5601/api/status | grep -q '\"level\":\"available\"'"
    fi
    k -X POST $kb/api/fleet/setup >/dev/null
    k "$kb/api/fleet/fleet_server_hosts" | jq -e '.items[] | select(.is_default)' >/dev/null \
        || k -X POST $kb/api/fleet/fleet_server_hosts \
            -d "{\"name\": \"$(hostname -s)\", \"host_urls\": [\"https://$fqdn:8220\"], \"is_default\": true}" >/dev/null
    policy() {   # policy ID NAME [fleet-server]
        k "$kb/api/fleet/agent_policies/$1" &>/dev/null && return 0
        log "agent policy $2"
        k -X POST "$kb/api/fleet/agent_policies?sys_monitoring=true" \
            -d "{\"id\": \"$1\", \"name\": \"$2\", \"namespace\": \"default\", \"monitoring_enabled\": [\"logs\", \"metrics\"]${3:+, \"has_fleet_server\": true}}" >/dev/null
    }
    integration() {   # integration NAME POLICY PACKAGE JSON-REST
        k "$kb/api/fleet/package_policies?kuery=ingest-package-policies.name:$1" | jq -e '.total > 0' >/dev/null && return 0
        local v; v=$(k "$kb/api/fleet/epm/packages/$3" | jq -r .item.version)
        log "integration $3 $v in $2"
        k -X POST "$kb/api/fleet/package_policies" \
            -d "{\"name\": \"$1\", \"namespace\": \"default\", \"policy_ids\": [\"$2\"], \"package\": {\"name\": \"$3\", \"version\": \"$v\"}$4}" >/dev/null
    }
    policy fleet-server-policy "Fleet Server" yes
    integration apm fleet-server-policy apm \
        ", \"inputs\": {\"apmserver-apm\": {\"enabled\": true, \"vars\": {\"host\": \"0.0.0.0:8200\", \"url\": \"http://$fqdn:8200\"}}}"
    policy linux-hosts "Linux hosts"
    integration defend linux-hosts endpoint \
        ', "inputs": [{"enabled": true, "streams": [], "type": "ENDPOINT_INTEGRATION_CONFIG", "config": {"_config": {"value": {"type": "endpoint", "endpointConfig": {"preset": "EDRComplete"}}}}}]'
    k -X PUT $kb/api/detection_engine/rules/prepackaged >/dev/null || log "prebuilt rules not loaded (load them in Security > Rules)"

    # Fleet Server and APM come only with the agent's "servers" flavour
    if ! ls -d /var/lib/elastic-agent/data/elastic-agent-*/components/fleet-server* &>/dev/null; then
        if dpkg -s elastic-agent &>/dev/null; then
            log "Elastic Agent: reinstalling as the servers flavour"
            systemctl stop elastic-agent || true
            apt-mark unhold elastic-agent >/dev/null
            apt-get -qq purge -y elastic-agent >/dev/null
            rm -rf /var/lib/elastic-agent /etc/elastic-agent
        fi
        ELASTIC_AGENT_FLAVOR=servers pkg elastic-agent
    fi
    if ! enrolled; then
        log "Fleet Server (Elastic Agent)"
        token=$(curl -fsS --cacert /root/es-http-ca.crt -u "elastic:$ES_PASSWORD" -X POST \
            "https://${ES_HOSTS%% *}:9200/_security/service/elastic/fleet-server/credential/token/mklab-$(date +%s)" | jq -r .token.value)
        systemctl enable -q --now elastic-agent
        elastic-agent enroll -f --url="https://$fqdn:8220" --fleet-server-es="https://${ES_HOSTS%% *}:9200" \
            --fleet-server-service-token="$token" --fleet-server-policy=fleet-server-policy \
            --fleet-server-es-ca-trusted-fingerprint="$fp" --fleet-server-port=8220 --insecure >/dev/null
    fi
    wait_for 300 "Fleet Server" curl -fsSk "https://localhost:8220/api/status"
    k "$kb/api/fleet/enrollment_api_keys" | jq -r '.items[] | select(.policy_id == "linux-hosts" and .active) | .api_key' \
        | head -1 > /root/linux-hosts.token
    [[ -s /root/linux-hosts.token ]] || fail "no enrollment token for the linux-hosts policy"
    log "Fleet Server on https://$fqdn:8220"
    ;;

agent)
    pkg elastic-agent
    if ! enrolled; then
        log "enrolling in Fleet ($FLEET_URL)"
        systemctl enable -q --now elastic-agent
        retry 3 elastic-agent enroll -f --url="$FLEET_URL" --enrollment-token="$TOKEN" --insecure >/dev/null
    fi
    wait_for 300 "the agent to connect to Fleet" enrolled
    log "Elastic Agent enrolled"
    ;;
esac
