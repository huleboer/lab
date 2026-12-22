# k8s-node.sh - a kubeadm node on Ubuntu, from the official packages: containerd from
# Ubuntu, kubeadm/kubelet/kubectl from pkgs.k8s.io (as on the Linux Foundation exams).
#   K8S_VERSION  minor version, e.g. 1.37
export DEBIAN_FRONTEND=noninteractive
if dpkg -s kubeadm &>/dev/null && [[ $(kubeadm version -o short) == v$K8S_VERSION.* ]]; then
    log "kubeadm $(kubeadm version -o short) is installed already"; exit 0
fi

swapoff -a
sed -i '/\sswap\s/s/^[^#]/#&/' /etc/fstab
printf 'overlay\nbr_netfilter\n' > /etc/modules-load.d/k8s.conf
modprobe overlay; modprobe br_netfilter
cat > /etc/sysctl.d/k8s.conf <<'X'
net.bridge.bridge-nf-call-iptables  = 1
net.bridge.bridge-nf-call-ip6tables = 1
net.ipv4.ip_forward                 = 1
X
sysctl -q --system

log "containerd (Ubuntu)"
retry 3 apt-get -qq update
retry 3 apt-get -qq install -y containerd apt-transport-https ca-certificates curl gpg bash-completion jq
mkdir -p /etc/containerd
containerd config default > /etc/containerd/config.toml
sed -i 's/SystemdCgroup = false/SystemdCgroup = true/' /etc/containerd/config.toml
grep -q 'SystemdCgroup = true' /etc/containerd/config.toml || fail "couldn't set SystemdCgroup in containerd's config"
systemctl restart containerd

log "kubeadm, kubelet, kubectl $K8S_VERSION (pkgs.k8s.io)"
install -d -m 755 /etc/apt/keyrings
retry 3 curl -fsSL "https://pkgs.k8s.io/core:/stable:/v$K8S_VERSION/deb/Release.key" \
    | gpg --batch --yes --dearmor -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg
echo "deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/v$K8S_VERSION/deb/ /" \
    > /etc/apt/sources.list.d/kubernetes.list
retry 3 apt-get -qq update
apt-mark unhold kubelet kubeadm kubectl &>/dev/null || true
retry 3 apt-get -qq install -y kubelet kubeadm kubectl
apt-mark hold kubelet kubeadm kubectl >/dev/null
systemctl enable -q kubelet
crictl config --set runtime-endpoint=unix:///run/containerd/containerd.sock 2>/dev/null || true

# As on the exam: completion and 'k'
kubectl completion bash > /etc/bash_completion.d/kubectl
cat > /etc/profile.d/k8s.sh <<'X'
alias k=kubectl
complete -o default -F __start_kubectl k
X
log "node ready for kubeadm"
