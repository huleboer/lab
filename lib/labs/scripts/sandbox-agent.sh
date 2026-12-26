# sandbox-agent.sh - the agent's VM: the gateway key, commands that use it, and a firewall that
# keeps the agent away from your own network. Run after ai-tools.sh.
#   GATEWAY ROUTER   the keys VM, and this network's router (DNS, DHCP)
#   ALLOW            private networks it may reach all the same (other labs), may be empty
#   LAB_USER         the agents run as this user, which needs a password for sudo
export DEBIAN_FRONTEND=noninteractive
retry 3 apt-get -qq install -y nftables

# Ubuntu's installer puts the user in lxd, which is as good as root
! id -nG "$LAB_USER" | grep -qw lxd || gpasswd -d "$LAB_USER" lxd >/dev/null

allow=""
for n in $ALLOW; do allow+="        ip daddr $n accept"$'\n'; done
cat > /etc/nftables.conf <<X
#!/usr/sbin/nft -f
# mklab: the Internet is open, private networks are not. An agent with root could undo this.
flush ruleset
table inet sandbox {
    chain output {
        type filter hook output priority 0;
        oif lo accept
        ct state established,related accept
        ip daddr $GATEWAY tcp dport 4000 accept
        ip daddr $ROUTER meta l4proto { tcp, udp } th dport 53 accept
        ip daddr $ROUTER udp dport 67 accept
$allow        ip daddr { 10.0.0.0/8, 172.16.0.0/12, 192.168.0.0/16, 169.254.0.0/16, 100.64.0.0/10 } reject
        ip6 daddr fc00::/7 reject
    }
}
X
nft -c -f /etc/nftables.conf || fail "bad firewall rules (SANDBOX_ALLOW='$ALLOW')"
systemctl -q enable nftables
systemctl restart nftables

home=$(getent passwd "$LAB_USER" | cut -d: -f6)
cat > /usr/local/sbin/sandbox-key <<X
#!/bin/bash
# mklab: the gateway key from stdin, into $home/.config/sandbox.env
set -euo pipefail
umask 077
read -r key
[[ \$key == sk-* ]] || { echo "sandbox-key: no key" >&2; exit 1; }
install -d -o $LAB_USER -g $(id -gn "$LAB_USER") -m 700 $home/.config
printf 'SANDBOX_URL=http://$GATEWAY:4000\nSANDBOX_KEY=%s\n' "\$key" > $home/.config/sandbox.env
chown $LAB_USER:$(id -gn "$LAB_USER") $home/.config/sandbox.env
X
chmod 755 /usr/local/sbin/sandbox-key
cat > /usr/local/bin/sandbox-env <<'X'
#!/bin/bash
# mklab: run a command with the gateway's address and key, as the names the SDKs know
set -euo pipefail
source "$HOME/.config/sandbox.env"
export SANDBOX_KEY
export ANTHROPIC_BASE_URL=$SANDBOX_URL ANTHROPIC_AUTH_TOKEN=$SANDBOX_KEY
export OPENAI_BASE_URL=$SANDBOX_URL/v1 OPENAI_API_KEY=$SANDBOX_KEY
unset ANTHROPIC_API_KEY
exec "$@"
X
cat > /usr/local/bin/claude-sandbox <<'X'
#!/bin/bash
# mklab: Claude Code through the gateway, on the budget
exec sandbox-env env CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1 claude "$@"
X
cat > /usr/local/bin/codex-sandbox <<'X'
#!/bin/bash
# mklab: Codex through the gateway, on the budget ('-m MODEL' for another model)
source "$HOME/.config/sandbox.env"
exec sandbox-env codex -c model_provider=sandbox -c model=gpt-6.2-sol \
    -c "model_providers.sandbox={name=\"sandbox\", base_url=\"$SANDBOX_URL/v1\", env_key=\"SANDBOX_KEY\", wire_api=\"responses\"}" "$@"
X
chmod 755 /usr/local/bin/{sandbox-env,claude-sandbox,codex-sandbox}
log "firewall on; claude-sandbox, codex-sandbox, sandbox-env"
