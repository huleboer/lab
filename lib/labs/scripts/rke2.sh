# rke2.sh - RKE2 from the official RPMs (rpm.rancher.io) on RHEL, with SELinux.
#   RKE2_ROLE    server | agent
#   RKE2_MINOR   Kubernetes minor, e.g. 36 (RKE2 v1.36)
#   RKE2_SERVER  https://<first server>:9345, empty on the first server
#   RKE2_TOKEN   cluster secret
#   RKE2_SAN     extra names for the API certificate (servers), space separated
#   RKE2_TAINT   1: keep workloads off the servers (CriticalAddonsOnly)
#   LAB_USER     (servers) gets ~/.kube/config, as root does
major=$(os_major)
svc=rke2-$RKE2_ROLE
if systemctl is-active -q "$svc"; then
    log "$svc runs already"
    if [[ $RKE2_ROLE == server ]]; then user_kubeconfig /etc/rancher/rke2/rke2.yaml; fi
    exit 0
fi

# As the RKE2 docs say for RHEL: no firewalld, NetworkManager hands off the CNI interfaces, no swap
systemctl disable --now firewalld 2>/dev/null || true
cat > /etc/NetworkManager/conf.d/rke2-canal.conf <<'X'
[keyfile]
unmanaged-devices=interface-name:flannel*;interface-name:cali*;interface-name:tunl*;interface-name:vxlan.calico;interface-name:vxlan-v6.calico;interface-name:wireguard.cali;interface-name:wg-v6.cali
X
systemctl reload NetworkManager
swapoff -a
sed -i '/\sswap\s/s/^[^#]/#&/' /etc/fstab

cat > "/etc/yum.repos.d/rancher-rke2-1-$RKE2_MINOR-latest.repo" <<X
[rancher-rke2-common-latest]
name=Rancher RKE2 Common Latest
baseurl=https://rpm.rancher.io/rke2/latest/common/centos/$major/noarch
enabled=1
gpgcheck=1
repo_gpgcheck=1
gpgkey=https://rpm.rancher.io/public.key

[rancher-rke2-1-$RKE2_MINOR-latest]
name=Rancher RKE2 1.$RKE2_MINOR Latest
baseurl=https://rpm.rancher.io/rke2/latest/1.$RKE2_MINOR/centos/$major/x86_64
enabled=1
gpgcheck=1
repo_gpgcheck=1
gpgkey=https://rpm.rancher.io/public.key
X
log "installing $svc 1.$RKE2_MINOR (rpm.rancher.io)"
retry 3 dnf -y -q install "$svc"

mkdir -p /etc/rancher/rke2
{
    echo "token: $RKE2_TOKEN"
    if [[ -n ${RKE2_SERVER:-} ]]; then echo "server: $RKE2_SERVER"; fi
    echo "selinux: true"
    echo "node-name: $(hostname -s)"
    if [[ $RKE2_ROLE == server ]]; then
        echo "write-kubeconfig-mode: \"0600\""
        echo "tls-san:"
        for n in $(hostname -f) ${RKE2_SAN:-}; do echo "  - $n"; done
        if [[ ${RKE2_TAINT:-} == 1 ]]; then printf 'node-taint:\n  - "CriticalAddonsOnly=true:NoExecute"\n'; fi
    fi
} > /etc/rancher/rke2/config.yaml
chmod 600 /etc/rancher/rke2/config.yaml

log "starting $svc (a server can take several minutes)"
systemctl enable --now "$svc"
if [[ $RKE2_ROLE == server ]]; then
    cat > /etc/profile.d/rke2.sh <<'X'
PATH=$PATH:/var/lib/rancher/rke2/bin
alias k=kubectl
X
    export PATH=$PATH:/var/lib/rancher/rke2/bin KUBECONFIG=/etc/rancher/rke2/rke2.yaml
    wait_for 900 "node $(hostname -s) Ready" sh -c "kubectl get node $(hostname -s) | grep -qw Ready"
    user_kubeconfig /etc/rancher/rke2/rke2.yaml
fi
log "$svc is up"
