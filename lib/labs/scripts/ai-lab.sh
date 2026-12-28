# ai-lab.sh - a local LLM (the pentest lab's target, the ai lab's model server): Ollama
# with small models and Open WebUI, in containers (Ubuntu's docker.io). CPU only.
#   OLLAMA_IMAGE OPENWEBUI_IMAGE  pinned images;  OLLAMA_MODELS  models to pull
#   PGVECTOR_IMAGE EMBED_MODEL    optional: a small database and the model that let Open WebUI
#                                 answer from uploaded files (its slim image has neither)
#   OLLAMA_CONTEXT_LENGTH         tokens of context (default 4096, Ollama's own on a CPU)
export DEBIAN_FRONTEND=noninteractive
retry 3 apt-get -qq update
retry 3 apt-get -qq install -y docker.io docker-compose-v2 jq

install -d /opt/ai-lab
webui_env="" db_service="" db_volume=""
if [ -n "${PGVECTOR_IMAGE:-}" ]; then
    webui_env="
      VECTOR_DB: pgvector
      PGVECTOR_DB_URL: postgresql://webui@vectors/webui
      RAG_EMBEDDING_ENGINE: ollama
      RAG_EMBEDDING_MODEL: $EMBED_MODEL
      RAG_OLLAMA_BASE_URL: http://ollama:11434
      # start with a model that can chat, not the embedding model
      DEFAULT_MODELS: ${OLLAMA_MODELS%% *}
      # on a CPU each extra call costs minutes: no thinking, titles or search words by the model
      DEFAULT_MODEL_PARAMS: '{\"think\": false}'
      ENABLE_RETRIEVAL_QUERY_GENERATION: \"false\"
      ENABLE_TITLE_GENERATION: \"false\"
      ENABLE_TAGS_GENERATION: \"false\"
      ENABLE_FOLLOW_UP_GENERATION: \"false\""
    # no password: the port isn't published, only this compose network reaches it
    db_service="
  vectors:
    image: $PGVECTOR_IMAGE
    environment: {POSTGRES_USER: webui, POSTGRES_HOST_AUTH_METHOD: trust}
    volumes: [vectors:/var/lib/postgresql]
    restart: unless-stopped"
    db_volume="
  vectors:"
fi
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
      OLLAMA_BASE_URL: http://ollama:11434$webui_env
    ports: ["3000:8080"]
    volumes: [open-webui:/app/backend/data]
    depends_on: [ollama${PGVECTOR_IMAGE:+, vectors}]
    restart: unless-stopped$db_service
volumes:
  ollama:
  open-webui:$db_volume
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
