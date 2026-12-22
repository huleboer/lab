# prometheus.sh - a Prometheus playground on Ubuntu, from Ubuntu's packages (and
# Grafana from its official apt repo).
#   ROLE     server: Prometheus, Alertmanager, Pushgateway, blackbox and node exporters,
#            Grafana; target: node exporter only
#   TARGETS  server: other hosts with a node exporter (host names)
export DEBIAN_FRONTEND=noninteractive
retry 3 apt-get -qq update
if [[ $ROLE == target ]]; then
    retry 3 apt-get -qq install -y prometheus-node-exporter
    log "node exporter on :9100"; exit 0
fi

retry 3 apt-get -qq install -y prometheus prometheus-alertmanager prometheus-node-exporter \
    prometheus-pushgateway prometheus-blackbox-exporter curl gpg jq

c=/etc/prometheus/prometheus.yml
if ! grep -q '^# mklab' $c; then        # still the package's: replace it once
    log "Prometheus config and rules"
    nodes="'localhost:9100'"
    for t in $TARGETS; do nodes+=", '$t:9100'"; done
    cat > $c <<X
# mklab: written once by the pca lab; yours to change ('promtool check config $c',
# then 'systemctl reload prometheus')
global:
  scrape_interval: 15s
  evaluation_interval: 15s
alerting:
  alertmanagers:
    - static_configs:
        - targets: ['localhost:9093']
rule_files:
  - /etc/prometheus/rules/*.yml
scrape_configs:
  - job_name: prometheus
    static_configs:
      - targets: ['localhost:9090']
  - job_name: node
    static_configs:
      - targets: [$nodes]
  - job_name: alertmanager
    static_configs:
      - targets: ['localhost:9093']
  - job_name: pushgateway
    honor_labels: true
    static_configs:
      - targets: ['localhost:9091']
  - job_name: blackbox-http
    metrics_path: /probe
    params: {module: [http_2xx]}
    static_configs:
      - targets: ['http://localhost:9090/-/healthy', 'http://localhost:3000/api/health']
    relabel_configs:
      - {source_labels: [__address__], target_label: __param_target}
      - {source_labels: [__param_target], target_label: instance}
      - {target_label: __address__, replacement: 'localhost:9115'}
X
    mkdir -p /etc/prometheus/rules
    cat > /etc/prometheus/rules/lab.yml <<'X'
groups:
  - name: lab
    rules:
      - record: instance:node_cpu_utilisation:rate5m
        expr: 1 - avg without (cpu, mode) (rate(node_cpu_seconds_total{mode="idle"}[5m]))
      - alert: InstanceDown
        expr: up == 0
        for: 1m
        labels: {severity: critical}
        annotations:
          summary: "{{ $labels.instance }} ({{ $labels.job }}) is down"
X
    promtool check config $c >/dev/null || fail "promtool doesn't like $c"
    systemctl restart prometheus
fi
systemctl enable -q --now prometheus prometheus-alertmanager prometheus-node-exporter \
    prometheus-pushgateway prometheus-blackbox-exporter

if ! dpkg -s grafana &>/dev/null; then
    log "Grafana (apt.grafana.com)"
    retry 3 curl -fsSL https://apt.grafana.com/gpg.key | gpg --batch --yes --dearmor -o /usr/share/keyrings/grafana.gpg
    echo "deb [signed-by=/usr/share/keyrings/grafana.gpg] https://apt.grafana.com stable main" > /etc/apt/sources.list.d/grafana.list
    retry 3 apt-get -qq update && retry 3 apt-get -qq install -y grafana
    cat > /etc/grafana/provisioning/datasources/prometheus.yaml <<'X'
apiVersion: 1
datasources:
  - name: Prometheus
    type: prometheus
    url: http://localhost:9090
    isDefault: true
X
fi
systemctl enable -q --now grafana-server
wait_for 120 "Prometheus" curl -sf http://localhost:9090/-/ready
wait_for 120 "Grafana" curl -sf http://localhost:3000/api/health
log "Prometheus :9090, Alertmanager :9093, Pushgateway :9091, blackbox :9115, Grafana :3000"
