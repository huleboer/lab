# ai-services.sh - n8n and llama.cpp's server, in containers, next to Ollama (ai-lab.sh).
#   N8N_IMAGE LLAMACPP_IMAGE       pinned images
#   GGUF_URL GGUF_SHA256           the model llama.cpp serves
#   N8N_URL                        how a browser reaches n8n, e.g. http://10.96.0.10:5678/
#   LAB_USER                       may use docker
usermod -aG docker "$LAB_USER"       # = root on this VM; fine in a throw-away lab
cat > /usr/local/bin/ollama <<'X'
#!/bin/bash
# mklab: the ollama command, in its container
[[ -t 0 && -t 1 ]] && t=-it || t=-i
exec docker exec $t ai-lab-ollama-1 ollama "$@"
X
chmod 755 /usr/local/bin/ollama
install -d /opt/ai-services/models
gguf=/opt/ai-services/models/${GGUF_URL##*/}
if ! echo "$GGUF_SHA256  $gguf" | sha256sum -c --status 2>/dev/null; then
    log "model ${gguf##*/} for llama.cpp"
    retry 3 curl -fsSL -o "$gguf" "$GGUF_URL"
    echo "$GGUF_SHA256  $gguf" | sha256sum -c --status || fail "checksum mismatch for ${gguf##*/}"
fi
cat > /opt/ai-services/compose.yaml <<X
# mklab: 'docker compose -f /opt/ai-services/compose.yaml ps'
services:
  n8n:
    image: $N8N_IMAGE
    environment:
      N8N_EDITOR_BASE_URL: $N8N_URL
      WEBHOOK_URL: $N8N_URL
      N8N_SECURE_COOKIE: "false"            # plain http in the lab
      N8N_DIAGNOSTICS_ENABLED: "false"
    ports: ["5678:5678"]
    extra_hosts: ["host.docker.internal:host-gateway"]
    volumes: [n8n:/home/node/.n8n]
    restart: unless-stopped
  llamacpp:                                 # off by default, it holds its RAM:
    image: $LLAMACPP_IMAGE                  # docker compose --profile llamacpp up -d
    profiles: [llamacpp]
    command: ["-m", "/models/${gguf##*/}", "--host", "0.0.0.0", "--port", "8080", "-c", "8192", "--jinja"]
    ports: ["8080:8080"]
    volumes: ["/opt/ai-services/models:/models:ro"]
volumes:
  n8n:
X
log "n8n (docker compose)"
retry 3 docker compose -f /opt/ai-services/compose.yaml --profile llamacpp pull -q
docker compose -f /opt/ai-services/compose.yaml up -d --quiet-pull 2>&1 | grep -v -e Running -e Started || true
wait_for 300 "n8n" curl -fsS -o /dev/null http://localhost:5678/healthz
log "n8n :5678 (the first account made becomes its owner)"
