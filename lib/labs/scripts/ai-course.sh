# ai-course.sh - the course's exercise files, unpacked by the lab in /root/ai-course, into
# ~/ai-course (each project a git repo). What is there already is never overwritten.
#   LAB_USER  owns them
#   ANTHROPIC_VERSION OPENAI_VERSION CLAUDE_AGENT_VERSION OPENAI_AGENTS_VERSION  for the project 'api'
#   CREWAI_VERSION TORCH_VERSION ST_VERSION PLAYWRIGHT_VERSION  for the others; without CREWAI_VERSION: only 'api'
home=$(getent passwd "$LAB_USER" | cut -d: -f6)
as_user() { sudo -iu "$LAB_USER" bash -c "$*"; }
install -d -o "$LAB_USER" -g "$(id -gn "$LAB_USER")" "$home/ai-course"
for d in /root/ai-course/*/; do
    n=$(basename "$d")
    [[ -e $home/ai-course/$n ]] && continue
    log "~/ai-course/$n"
    cp -r "$d" "$home/ai-course/$n"
    chown -R "$LAB_USER:" "$home/ai-course/$n"
    as_user "cd ~/ai-course/$n && git init -q -b main && git add -A && \
        git -c user.name=lab -c user.email=lab@localhost commit -qm 'Course start'"
done
# venv PROJECT CHECK UV-PIP-ARGS...: a virtualenv with its own Python 3.13 (not all these
# packages support Ubuntu's newer one); CHECK is an import that must work
venv() {
    local d=$home/ai-course/$1 check=$2; shift 2
    as_user "cd $d && .venv/bin/python -c 'import $check'" 2>/dev/null && return
    log "~/ai-course/${d##*/}: Python packages"
    as_user "cd $d && uv venv -q --clear --python 3.13 && uv pip install -q --no-cache $*" \
        || fail "the packages for ${d##*/} didn't install"
}
venv api agents,claude_agent_sdk "anthropic==$ANTHROPIC_VERSION" "openai==$OPENAI_VERSION" \
    "claude-agent-sdk==$CLAUDE_AGENT_VERSION" "openai-agents==$OPENAI_AGENTS_VERSION"
[[ -n ${CREWAI_VERSION:-} ]] || exit 0
venv crew crewai "'crewai[litellm]==$CREWAI_VERSION'"
# the +cpu build of PyTorch: without it pip brings gigabytes of CUDA libraries
venv ml sentence_transformers --torch-backend cpu "torch==$TORCH_VERSION" \
    "sentence-transformers==$ST_VERSION" scikit-learn
venv browser playwright "playwright==$PLAYWRIGHT_VERSION"

if ! compgen -G "$home/.cache/ms-playwright/chromium_headless_shell-*" >/dev/null; then
    log "headless Chromium for Playwright"
    "$home/ai-course/browser/.venv/bin/python" -m playwright install-deps chromium >/dev/null
    as_user "cd ~/ai-course/browser && .venv/bin/python -m playwright install --only-shell chromium >/dev/null"
fi
