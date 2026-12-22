# otel.sh - an OpenTelemetry playground on Ubuntu:
#   - otelcol-contrib from the project's official .deb (service left off: run it
#     yourself with your own config, the demo has its own collector on 4317/4318)
#   - the OpenTelemetry Demo (docker compose: services, collector, Jaeger,
#     Prometheus, Grafana, OpenSearch), with Docker from Ubuntu's packages
#   OTELCOL_VERSION  e.g. 0.166.0
#   OTEL_DEMO_VERSION  release tag of the demo, e.g. 3.2.0
#   OTEL_DEMO        1 = start the demo (needs ~6 GB RAM and pulls ~5 GB of images)
#   LAB_USER         gets the docker group and ~/otel-demo
export DEBIAN_FRONTEND=noninteractive
retry 3 apt-get -qq update
retry 3 apt-get -qq install -y docker.io git curl jq make
dpkg -s docker-compose-v2 &>/dev/null || retry 3 apt-get -qq install -y docker-compose-v2 \
    || retry 3 apt-get -qq install -y docker-compose
systemctl enable -q --now docker
[[ -n ${LAB_USER:-} ]] && usermod -aG docker "$LAB_USER"

if ! dpkg -s otelcol-contrib &>/dev/null; then
    log "otelcol-contrib $OTELCOL_VERSION (.deb from opentelemetry-collector-releases)"
    retry 3 curl -fsSL -o /tmp/otelcol-contrib.deb \
        "https://github.com/open-telemetry/opentelemetry-collector-releases/releases/download/v$OTELCOL_VERSION/otelcol-contrib_${OTELCOL_VERSION}_linux_amd64.deb"
    apt-get -qq install -y /tmp/otelcol-contrib.deb
    systemctl disable -q --now otelcol-contrib
fi

if [[ ${OTEL_DEMO:-1} == 1 ]]; then
    home=$(getent passwd "${LAB_USER:-root}" | cut -d: -f6)
    d=$home/otel-demo
    if [[ ! -d $d ]]; then
        log "cloning the OpenTelemetry Demo $OTEL_DEMO_VERSION"
        retry 3 git clone -q --depth 1 --branch "$OTEL_DEMO_VERSION" \
            https://github.com/open-telemetry/opentelemetry-demo.git "$d"
        chown -R "${LAB_USER:-root}:" "$d"
    fi
    log "starting the demo (pulls images, 5-15 minutes)"
    cd "$d"
    # The demo is split into compose files (core, full, observability, extras);
    # take the list 'make start' uses from its Makefile, but without --force-recreate,
    # so running this again leaves running containers alone.
    # shellcheck disable=SC2016
    read -ra files <<< "$(make -s --eval 'lab-files: ; @echo $(DOCKER_COMPOSE_FILES)' lab-files)"
    envs=(--env-file .env); [[ -f .env.override ]] && envs+=(--env-file .env.override)
    retry 3 docker compose "${envs[@]}" "${files[@]}" up -d --quiet-pull --no-build >/dev/null
    wait_for 900 "the demo's front end" curl -sf http://localhost:8080/
    wait_for 300 "Jaeger" curl -sf http://localhost:8080/jaeger/ui/
    log "demo is up: http://$(hostname -f):8080/  (Jaeger /jaeger/ui/, Grafana /grafana/)"
fi
