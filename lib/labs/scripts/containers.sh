# containers.sh - Docker Engine (Docker's own apt repo) and Podman (Ubuntu's) side by side, with tools.
#   LAB_USER   may use docker, and may run rootless containers that outlive the login
#   HOSTS      "address name" of the lab's machines, one per line: short names for /etc/hosts
#   HADOLINT_VERSION TRIVY_VERSION COSIGN_VERSION
export DEBIAN_FRONTEND=noninteractive
if [[ ! -s /etc/apt/sources.list.d/docker.sources ]]; then
    log "Docker's apt repo"
    install -d -m 755 /etc/apt/keyrings
    retry 3 curl -fsSL -o /etc/apt/keyrings/docker.asc https://download.docker.com/linux/ubuntu/gpg
    chmod a+r /etc/apt/keyrings/docker.asc
    cat > /etc/apt/sources.list.d/docker.sources <<X
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: $(. /etc/os-release; echo "$VERSION_CODENAME")
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
X
fi
log "Docker Engine, Podman, Buildah, Skopeo, network tools"
retry 3 apt-get -qq update
NEEDRESTART_SUSPEND=1 retry 3 apt-get -qq install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin \
    podman buildah skopeo podman-compose passt aardvark-dns netavark uidmap slirp4netns \
    libcap2-bin jq make git tmux apache2-utils bind9-dnsutils netcat-openbsd tcpdump net-tools >/dev/null
# Ubuntu 26.04's AppArmor profile for pasta (rootless networking) refuses podman's signals, so removing
# the last container of a network fails: "rootless netns: kill network process: permission denied"
if [[ -f /etc/apparmor.d/usr.bin.pasta ]] && ! grep -q 'peer=podman' /etc/apparmor.d/usr.bin.pasta; then
    sed -i '/include <abstractions\/pasta>/a\  signal (receive) peer=podman,		# mklab' /etc/apparmor.d/usr.bin.pasta
    apparmor_parser -r /etc/apparmor.d/usr.bin.pasta
fi
while read -r ip name; do
    [[ -z $name ]] || grep -q "[[:space:]]$name\$" /etc/hosts || echo "$ip $name" >> /etc/hosts
done <<<"$HOSTS"
usermod -aG docker "$LAB_USER"           # = root on this VM: module 12 explains why
loginctl enable-linger "$LAB_USER"       # rootless containers go on running after logout

case $(uname -m) in x86_64) h=x86_64 t=64bit c=amd64 ;; aarch64) h=arm64 t=ARM64 c=arm64 ;; *) fail "no tools for $(uname -m)" ;; esac
have() { "$1" "$2" 2>&1 | grep -qF "$3"; }
r=https://github.com/hadolint/hadolint/releases/download/v$HADOLINT_VERSION
have hadolint --version "$HADOLINT_VERSION" || { log "hadolint $HADOLINT_VERSION"; install_bin hadolint "$r/hadolint-linux-$h" "$r/checksums.sha256"; }
r=https://github.com/aquasecurity/trivy/releases/download/v$TRIVY_VERSION
have trivy --version "$TRIVY_VERSION" || { log "trivy $TRIVY_VERSION"
    install_bin trivy "$r/trivy_${TRIVY_VERSION}_Linux-$t.tar.gz" "$r/trivy_${TRIVY_VERSION}_checksums.txt"; }
r=https://github.com/sigstore/cosign/releases/download/v$COSIGN_VERSION
have cosign version "$COSIGN_VERSION" || { log "cosign $COSIGN_VERSION"; install_bin cosign "$r/cosign-linux-$c" "$r/cosign_checksums.txt"; }
docker version --format 'docker {{.Server.Version}}' ; podman --version
