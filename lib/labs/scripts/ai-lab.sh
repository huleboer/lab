# ai-lab.sh - a local LLM (the pentest lab's target, the ai lab's model server): Ollama
# with small models and Open WebUI, in containers (Ubuntu's docker.io). CPU only.
#   OLLAMA_IMAGE OPENWEBUI_IMAGE  pinned images;  OLLAMA_MODELS  models to pull
#   OLLAMA_CONTEXT_LENGTH         tokens of context (default 4096, Ollama's own on a CPU)
export DEBIAN_FRONTEND=noninteractive
retry 3 apt-get -qq update
retry 3 apt-get -qq install -y docker.io docker-compose-v2 jq

install -d /opt/ai-lab
cat > /opt/ai-lab/compose.yaml <<X
# mklab: a local LLM ('docker compose -f /opt/ai-lab/compose.yaml ps')
services:
  ollama:
    image: $OLLAMA_IMAGE
    ports: ["11434:11434"]          # the Ollama API, open to the lab on purpose
    environment:
      OLLAMA_CONTEXT_LENGTH: "${OLLAMA_CONTEXT_LENGTH:-4096}"
    volumes: [ollama:/root/.ollama]
    restart: unless-stopped
  open-webui:
    image: $OPENWEBUI_IMAGE
    environment:
      OLLAMA_BASE_URL: http://ollama:11434
    ports: ["3000:8080"]
    volumes: [open-webui:/app/backend/data]
    depends_on: [ollama]
    restart: unless-stopped
volumes:
  ollama:
  open-webui:
X
log "Ollama and Open WebUI (docker compose)"
retry 3 docker compose -f /opt/ai-lab/compose.yaml pull -q
docker compose -f /opt/ai-lab/compose.yaml up -d --quiet-pull 2>&1 | grep -v -e Running -e Started || true
wait_for 120 "the Ollama API" curl -fsS http://localhost:11434/api/version
for m in $OLLAMA_MODELS; do
    if ! curl -fsS http://localhost:11434/api/tags | jq -e --arg m "$m" '.models[] | select(.name == $m)' >/dev/null; then
        log "model $m"
        retry 3 docker compose -f /opt/ai-lab/compose.yaml exec -T ollama ollama pull "$m" >/dev/null
    fi
done
wait_for 300 "Open WebUI" curl -fsS -o /dev/null http://localhost:3000/health
log "Open WebUI :3000 (the first account made becomes its admin), Ollama API :11434"
