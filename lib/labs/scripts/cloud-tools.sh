# cloud-tools.sh - OpenTofu, Terraform, the CLIs of AWS, Azure and Google Cloud, Docker, and the Floci emulators.
#   FLOCI_AWS_IMAGE FLOCI_AZURE_IMAGE FLOCI_GCP_IMAGE   the emulators
#   TFLINT_VERSION TRIVY_VERSION CONFTEST_VERSION       checkers for OpenTofu files
#   LAB_USER                                            may use docker
export DEBIAN_FRONTEND=noninteractive NEEDRESTART_SUSPEND=1
arch=$(dpkg --print-architecture)
[[ $arch == amd64 ]] || fail "this lab is for amd64"
codename=$(. /etc/os-release; echo "$VERSION_CODENAME")
k=/etc/apt/keyrings; install -d -m 755 $k
# repo NAME URI SUITE COMPONENT KEYFILE...
repo() {
    printf 'Types: deb\nURIs: %s\nSuites: %s\nComponents: %s\nArchitectures: amd64\nSigned-By: %s\n' "$2" "$3" "$4" "$5" \
        > "/etc/apt/sources.list.d/$1.sources"
}
key() { [[ -s $k/$1 ]] || { retry 3 curl -fsSL "$2" -o "$k/$1"; chmod 644 "$k/$1"; }; }
if [[ ! -s /etc/apt/sources.list.d/opentofu.sources ]]; then
    log "apt repos: OpenTofu, Microsoft, Google, Docker"
    key docker.asc https://download.docker.com/linux/ubuntu/gpg
    key microsoft.asc https://packages.microsoft.com/keys/microsoft.asc
    key google.asc https://packages.cloud.google.com/apt/doc/apt-key.gpg
    key opentofu.gpg https://get.opentofu.org/opentofu.gpg
    key opentofu-repo.asc https://packages.opentofu.org/opentofu/tofu/gpgkey
    repo docker https://download.docker.com/linux/ubuntu "$codename" stable $k/docker.asc
    repo azure-cli https://packages.microsoft.com/repos/azure-cli/ "$codename" main $k/microsoft.asc
    repo google-cloud https://packages.cloud.google.com/apt cloud-sdk main $k/google.asc
    repo opentofu https://packages.opentofu.org/opentofu/tofu/any/ any main $k/opentofu-repo.asc
fi
if [[ ! -s /etc/apt/sources.list.d/hashicorp.sources ]]; then     # for the exams: they ask about terraform, not tofu
    key hashicorp.asc https://apt.releases.hashicorp.com/gpg
    repo hashicorp https://apt.releases.hashicorp.com "$codename" main $k/hashicorp.asc
fi
log "tofu, terraform, aws, az, gcloud, docker"
retry 3 apt-get -qq update
retry 3 apt-get -qq install -y tofu terraform azure-cli google-cloud-cli docker-ce docker-ce-cli containerd.io docker-compose-plugin \
    jq git make unzip tree apache2-utils bash-completion >/dev/null
# AWS's own package: Ubuntu's awscli 2.31 dies with "badly formed help string" on Python 3.14 (list-objects-v2)
if ! snap list aws-cli &>/dev/null; then snap wait system seed.loaded; retry 3 snap install aws-cli --classic >/dev/null; fi
[[ -e /usr/local/bin/aws ]] || ln -s /snap/bin/aws /usr/local/bin/aws       # also where /snap/bin isn't in PATH
usermod -aG docker "$LAB_USER"           # = root on this VM

have() { "$1" "$2" 2>&1 | grep -qF "$3"; }
r=https://github.com/terraform-linters/tflint/releases/download/v$TFLINT_VERSION
have tflint --version "$TFLINT_VERSION" || { log "tflint $TFLINT_VERSION"
    d=$(mktemp -d); fetch "$r/tflint_linux_amd64.zip" "$d/t.zip" "$r/checksums.txt"
    unzip -q "$d/t.zip" -d "$d"; install -m 755 "$d/tflint" /usr/local/bin/tflint; rm -rf "$d"; }
r=https://github.com/aquasecurity/trivy/releases/download/v$TRIVY_VERSION
have trivy --version "$TRIVY_VERSION" || { log "trivy $TRIVY_VERSION"
    install_bin trivy "$r/trivy_${TRIVY_VERSION}_Linux-64bit.tar.gz" "$r/trivy_${TRIVY_VERSION}_checksums.txt"; }
r=https://github.com/open-policy-agent/conftest/releases/download/v$CONFTEST_VERSION
have conftest --version "$CONFTEST_VERSION" || { log "conftest $CONFTEST_VERSION"
    install_bin conftest "$r/conftest_${CONFTEST_VERSION}_Linux_x86_64.tar.gz" "$r/checksums.txt"; }

log "the emulators"
install -d /opt/cloud-lab
cat > /opt/cloud-lab/compose.yaml <<X
# mklab: emulators of AWS, Azure and Google Cloud. No login, and the Docker socket: only for 127.0.0.1.
name: cloud-lab
services:
  aws:
    image: $FLOCI_AWS_IMAGE
    ports: ["127.0.0.1:4566:4566"]
    environment:
      FLOCI_STORAGE_MODE: hybrid
      FLOCI_SERVICES_UI_BIND_ADDRESS: 127.0.0.1
    volumes: ["aws:/app/data", "/var/run/docker.sock:/var/run/docker.sock"]
    restart: unless-stopped
  azure:
    image: $FLOCI_AZURE_IMAGE
    ports: ["127.0.0.1:4577:4577", "127.0.0.1:443:4577"]
    environment:
      FLOCI_AZ_TLS_ENABLED: "true"
      FLOCI_AZ_STORAGE_MODE: hybrid
      FLOCI_AZ_UI_ENABLED: "false"    # it listens on every address, without a login
    volumes: ["azure:/app/data", "/var/run/docker.sock:/var/run/docker.sock"]
    restart: unless-stopped
  gcp:
    image: $FLOCI_GCP_IMAGE
    ports: ["127.0.0.1:4588:4588"]
    environment:
      FLOCI_GCP_BASE_URL: http://localhost:4588
      FLOCI_GCP_STORAGE_MODE: hybrid
    volumes: ["gcp:/app/data", "/var/run/docker.sock:/var/run/docker.sock"]
    restart: unless-stopped
volumes: {aws: {}, azure: {}, gcp: {}}
X
retry 3 docker compose -f /opt/cloud-lab/compose.yaml up -d --quiet-pull
wait_for 120 "the AWS emulator" curl -fs http://127.0.0.1:4566/_floci/health
wait_for 120 "the Azure emulator" curl -fs http://127.0.0.1:4577/_floci/tls-cert
wait_for 120 "the Google Cloud emulator" curl -s http://127.0.0.1:4588/

# The azurerm provider wants HTTPS it can trust; the emulator's own CA may only vouch for its own names
crt=/usr/local/share/ca-certificates/floci-az.crt
curl -fs http://127.0.0.1:4577/_floci/tls-cert -o /tmp/floci-az.crt
cmp -s /tmp/floci-az.crt $crt || { install -m 644 /tmp/floci-az.crt $crt; update-ca-certificates >/dev/null; }
rm -f /tmp/floci-az.crt
log "$(tofu version | head -1), $(terraform version | head -1), $(aws --version | cut -d' ' -f1), az $(dpkg-query -W -f '${Version}' azure-cli), gcloud $(dpkg-query -W -f '${Version}' google-cloud-cli)"
