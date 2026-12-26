# ai-tools.sh - the AI coding agents and what they need: Claude Code (Anthropic's apt
# repo), GitHub Copilot CLI and OpenAI's Codex CLI (npm), Antigravity CLI (Google's release manifest), Node.js,
# uv, and the sandboxing tools (bubblewrap, socat, sandbox-runtime). Nobody is logged in.
#   NODE_MAJOR UV_VERSION COPILOT_VERSION CODEX_VERSION SRT_VERSION PLAYWRIGHT_MCP_VERSION
#   CLAUDE_CHANNEL   stable or latest (Anthropic's apt channel)
#   LAB_USER         gets agy in ~/.local/bin (it updates itself there)
export DEBIAN_FRONTEND=noninteractive
retry 3 apt-get -qq update
retry 3 apt-get -qq install -y git gh curl gpg jq ripgrep tree build-essential python3 python3-venv \
    bubblewrap socat slirp4netns iptables shellcheck tmux

if [[ ! -f /etc/apt/sources.list.d/nodesource.list ]]; then
    log "Node.js $NODE_MAJOR (deb.nodesource.com)"
    retry 3 curl -fsSL https://deb.nodesource.com/gpgkey/nodesource-repo.gpg.key \
        | gpg --batch --yes --dearmor -o /usr/share/keyrings/nodesource.gpg
    echo "deb [signed-by=/usr/share/keyrings/nodesource.gpg] https://deb.nodesource.com/node_$NODE_MAJOR.x nodistro main" \
        > /etc/apt/sources.list.d/nodesource.list
    printf 'Package: nodejs\nPin: origin deb.nodesource.com\nPin-Priority: 600\n' > /etc/apt/preferences.d/nodesource
fi
if [[ ! -f /etc/apt/sources.list.d/claude-code.list ]]; then
    log "Claude Code ($CLAUDE_CHANNEL channel, downloads.claude.ai)"
    install -d -m 755 /etc/apt/keyrings
    key=/etc/apt/keyrings/claude-code.asc
    retry 3 curl -fsSL -o $key https://downloads.claude.ai/keys/claude-code.asc
    # the fingerprint published in code.claude.com/docs/en/setup
    gpg --show-keys --with-colons $key | grep -q '^fpr:.*:31DDDE24DDFAB679F42D7BD2BAA929FF1A7ECACE:' \
        || { rm -f $key; fail "unexpected signing key for Claude Code"; }
    echo "deb [signed-by=$key] https://downloads.claude.ai/claude-code/apt/$CLAUDE_CHANNEL $CLAUDE_CHANNEL main" \
        > /etc/apt/sources.list.d/claude-code.list
fi
retry 3 apt-get -qq update
retry 3 apt-get -qq install -y nodejs claude-code

npm_has() { [[ $(npm ls -g --json 2>/dev/null | jq -r --arg p "$1" '.dependencies[$p].version // ""') == "$2" ]]; }
for p in "@github/copilot@$COPILOT_VERSION" "@openai/codex@$CODEX_VERSION" "@anthropic-ai/sandbox-runtime@$SRT_VERSION" \
    "@playwright/mcp@$PLAYWRIGHT_MCP_VERSION"; do
    npm_has "${p%@*}" "${p##*@}" && continue
    log "$p (npm)"
    retry 3 npm install -g --silent "$p"
done
[[ $(uv --version 2>/dev/null) == "uv $UV_VERSION"* ]] || {
    log "uv $UV_VERSION"
    u=https://github.com/astral-sh/uv/releases/download/$UV_VERSION/uv-x86_64-unknown-linux-gnu.tar.gz
    install_bin uv "$u" "$u.sha256"
}

# Antigravity CLI: Google publishes only an install script; it reads this manifest and
# checks the same SHA-512
home=$(getent passwd "$LAB_USER" | cut -d: -f6)
if [[ ! -x $home/.local/bin/agy ]]; then
    m=$(retry 3 curl -fsSL https://antigravity-cli-auto-updater-974169037036.us-central1.run.app/manifests/linux_amd64.json)
    log "Antigravity CLI $(jq -r .version <<<"$m")"
    d=$(mktemp -d)
    retry 3 curl -fsSL -o "$d/agy.tar.gz" "$(jq -r .url <<<"$m")"
    echo "$(jq -r .sha512 <<<"$m")  $d/agy.tar.gz" | sha512sum -c --quiet || fail "checksum mismatch for agy"
    tar -xzf "$d/agy.tar.gz" -C "$d"
    install -d -o "$LAB_USER" -g "$(id -gn "$LAB_USER")" "$home/.local" "$home/.local/bin"
    install -o "$LAB_USER" -g "$(id -gn "$LAB_USER")" -m 755 "$d/antigravity" "$home/.local/bin/agy"
    rm -rf "$d"
fi

# Claude Code's sandbox (= srt) needs user namespaces inside bubblewrap, which Ubuntu's own
# AppArmor profile for bwrap refuses. This is the profile from code.claude.com/docs/en/sandbox-setup;
# it lets any program use bwrap to get such a namespace, which is fine in a lab VM.
sandboxes() { sudo -u "$LAB_USER" -H srt -c true >/dev/null 2>&1; }
if ! sandboxes; then
    log "AppArmor profile for bubblewrap"
    cat > /etc/apparmor.d/bwrap <<'X'
abi <abi/4.0>,
include <tunables/global>
profile bwrap /usr/bin/bwrap flags=(unconfined) {
  userns,
  include if exists <local/bwrap>
}
X
    stock=/etc/apparmor.d/bwrap-userns-restrict
    if [[ -f $stock ]]; then
        ln -sf $stock /etc/apparmor.d/disable/
        apparmor_parser -R $stock 2>/dev/null || true
    fi
    apparmor_parser -r /etc/apparmor.d/bwrap
    sandboxes || fail "the sandbox (srt, bubblewrap) doesn't work"
fi
log "claude $(claude --version | cut -d' ' -f1), copilot $COPILOT_VERSION, codex $CODEX_VERSION, agy, uv $UV_VERSION, node $(node -v)"
