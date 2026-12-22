# lib.sh - put in front of every lab script by mklab (lab_script). The scripts run as
# root on the VM with 'bash -s', so they must be safe to run again: check, then change.

log() { echo "[$(hostname -s)] $*"; }
fail() { echo "[$(hostname -s)] ERROR: $*" >&2; exit 1; }

# retry <tries> <command...>: for network hiccups
retry() {
    local n=$1 i; shift
    for ((i = 1; i <= n; i++)); do "$@" && return 0; sleep 10; done
    return 1
}

# wait_for <seconds> <what> <command...>
wait_for() {
    local end=$((SECONDS + $1)) what=$2; shift 2
    until "$@" &>/dev/null; do
        ((SECONDS < end)) || fail "timed out waiting for $what"
        sleep 5
    done
}

# os_major: 8, 9, 24, 26 ...
os_major() { . /etc/os-release; echo "${VERSION_ID%%.*}"; }

# Make the current DHCP address static (same address, gateway; DNS as given):
# servers like IdM want that. static_ip [dns...]
static_ip() {
    local con dev addr gw
    dev=$(ip -4 route show default | awk '{print $5; exit}')
    con=$(nmcli -g GENERAL.CONNECTION device show "$dev")
    addr=$(ip -4 -o addr show "$dev" | awk '{print $4; exit}')
    gw=$(ip -4 route show default | awk '{print $3; exit}')
    nmcli con mod "$con" ipv4.method manual ipv4.addresses "$addr" ipv4.gateway "$gw" \
        ipv4.dns "${*:-$gw}" ipv4.ignore-auto-dns yes
    nmcli con up "$con" >/dev/null
}

# Give the lab user (LAB_USER) a copy of a kubeconfig: user_kubeconfig <file>
user_kubeconfig() {
    local home
    install -d -m 700 /root/.kube
    install -m 600 "$1" /root/.kube/config
    [[ -n ${LAB_USER:-} ]] && id "$LAB_USER" &>/dev/null || return 0
    home=$(getent passwd "$LAB_USER" | cut -d: -f6)
    install -d -o "$LAB_USER" -g "$(id -gn "$LAB_USER")" -m 700 "$home/.kube"
    install -o "$LAB_USER" -g "$(id -gn "$LAB_USER")" -m 600 "$1" "$home/.kube/config"
}

# fetch <url> <file> [checksums-url]: download, and check the sha256 against the
# release's checksum file (the line with the file's name, or a lone hash)
fetch() {
    local url=$1 out=$2 sums=${3:-} want got
    retry 3 curl -fsSL -o "$out" "$url" || fail "download failed: $url"
    [[ -n $sums ]] || return 0
    want=$(retry 3 curl -fsSL "$sums" | awk -v f="${url##*/}" '!w && (NF == 1 || $2 == f || $2 == "*" f) {print $1; w = 1}')
    got=$(sha256sum "$out" | cut -d' ' -f1)
    [[ -n $want && $want == "$got" ]] || fail "checksum mismatch for ${url##*/}"
}

# install_bin NAME URL [checksums-url]: a CLI that its project ships only as a release
# binary (in a .tar.gz, gzipped, or bare), checked, into /usr/local/bin
install_bin() {
    local name=$1 url=$2 sums=${3:-} d
    d=$(mktemp -d)
    fetch "$url" "$d/download" "$sums"
    case $url in
        *.tar.gz | *.tgz) tar -xzf "$d/download" -C "$d"
                          install -m 755 "$(find "$d" -type f -name "$name" | head -1)" "/usr/local/bin/$name" ;;
        *.gz) gunzip -c "$d/download" > "$d/$name"; install -m 755 "$d/$name" "/usr/local/bin/$name" ;;
        *) install -m 755 "$d/download" "/usr/local/bin/$name" ;;
    esac
    rm -rf "$d"
}

# helm_up RELEASE CHART NAMESPACE [helm args...]: install a chart once (a deployed
# release is left alone: 'helm upgrade' it yourself; a failed or stuck one is made again)
helm_up() {
    local rel=$1 chart=$2 ns=$3 st; shift 3
    st=$(helm status -n "$ns" "$rel" -o json 2>/dev/null | jq -r .info.status) || st=""
    [[ $st == deployed ]] && return 0
    [[ -n $st ]] && { log "helm: $rel is '$st', installing it again"; helm uninstall -n "$ns" "$rel" --wait >/dev/null || true; }
    log "helm: $rel ($chart)"
    retry 3 helm upgrade --install "$rel" "$chart" -n "$ns" --create-namespace --wait --timeout 15m "$@" >/dev/null
}

# helm_repo NAME URL
helm_repo() { helm repo list 2>/dev/null | grep -q "^$1\s" || retry 3 helm repo add "$1" "$2" >/dev/null; retry 3 helm repo update "$1" >/dev/null; }

# lb_service NAMESPACE SERVICE IP: make a Service a LoadBalancer with a fixed address
# (MetalLB or Cilium LB IPAM)
lb_service() {
    kubectl -n "$1" annotate --overwrite svc "$2" metallb.io/loadBalancerIPs="$3" lbipam.cilium.io/ips="$3" >/dev/null
    kubectl -n "$1" patch svc "$2" -p '{"spec":{"type":"LoadBalancer"}}' >/dev/null
}

# install_helm: helm from its official apt repo
install_helm() {
    command -v helm >/dev/null && return 0
    log "helm (official apt repo)"
    retry 3 curl -fsSL https://packages.buildkite.com/helm-linux/helm-debian/gpgkey \
        | gpg --batch --yes --dearmor -o /usr/share/keyrings/helm.gpg
    echo "deb [signed-by=/usr/share/keyrings/helm.gpg] https://packages.buildkite.com/helm-linux/helm-debian/any/ any main" \
        > /etc/apt/sources.list.d/helm-stable-debian.list
    retry 3 apt-get -qq update && DEBIAN_FRONTEND=noninteractive retry 3 apt-get -qq install -y helm
}

# gateway_api_crds VERSION: the Gateway API's standard channel CRDs
gateway_api_crds() {
    kubectl get crd httproutes.gateway.networking.k8s.io &>/dev/null && return 0
    log "Gateway API $1 CRDs (standard channel)"
    retry 3 kubectl apply --server-side -f "https://github.com/kubernetes-sigs/gateway-api/releases/download/$1/standard-install.yaml" >/dev/null
}
