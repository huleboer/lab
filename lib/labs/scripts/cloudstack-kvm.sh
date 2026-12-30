# cloudstack-kvm.sh - a KVM host for Apache CloudStack: agent, libvirt settings and the bridge cloudbr0.
# The host is added to a zone later (cloudstack-zone.sh, or the UI). The bridge is there after a reboot.
#   CLOUDSTACK_VERSION   the repo, e.g. 4.23
export DEBIAN_FRONTEND=noninteractive NEEDRESTART_SUSPEND=1
grep -qE '\b(vmx|svm)\b' /proc/cpuinfo || fail "no VT-x/AMD-V in this VM: turn on nested virtualization on the hypervisor"

if [[ ! -s /etc/apt/sources.list.d/cloudstack.sources ]]; then
    log "CloudStack $CLOUDSTACK_VERSION apt repo"
    retry 3 curl -fsSL -o /etc/apt/keyrings/cloudstack.asc https://download.cloudstack.org/release.asc
    cat > /etc/apt/sources.list.d/cloudstack.sources <<X
Types: deb
URIs: https://download.cloudstack.org/ubuntu
Suites: $(. /etc/os-release; echo "$VERSION_CODENAME")
Components: $CLOUDSTACK_VERSION
Signed-By: /etc/apt/keyrings/cloudstack.asc
X
fi
if ! dpkg -s cloudstack-agent 2>/dev/null | grep -q '^Status: install ok installed'; then
    log "cloudstack-agent, libvirt, QEMU"
    retry 3 apt-get -qq update
    retry 3 apt-get -qq install -y chrony cloudstack-agent >/dev/null
fi

# As in the installation guide: libvirtd itself (no socket activation), which CloudStack gives TLS
# certificates when the host is added; no AppArmor profile per instance; consoles from other hosts.
# set_conf FILE KEY VALUE
set_conf() {
    grep -qxF "$2 = $3" "$1" && return 0
    sed -i "/^#\?$2 *=/d" "$1"; echo "$2 = $3" >> "$1"; changed=1
}
# Once the host is in a zone, CloudStack owns these files (it turns TLS on): don't touch them again.
if [[ ! -e /etc/cloudstack/agent/cloud.crt ]]; then
    changed=""
    set_conf /etc/libvirt/libvirtd.conf listen_tls 0
    set_conf /etc/libvirt/libvirtd.conf listen_tcp 0
    set_conf /etc/libvirt/libvirtd.conf tls_port '"16514"'
    set_conf /etc/libvirt/libvirtd.conf tcp_port '"16509"'
    set_conf /etc/libvirt/libvirtd.conf auth_tcp '"none"'
    set_conf /etc/libvirt/libvirtd.conf mdns_adv 0
    set_conf /etc/libvirt/qemu.conf security_driver '"none"'
    set_conf /etc/libvirt/qemu.conf vnc_listen '"0.0.0.0"'
    set_conf /etc/libvirt/libvirt.conf remote_mode '"legacy"'
    grep -qx 'LIBVIRTD_ARGS="--listen"' /etc/default/libvirtd || { echo 'LIBVIRTD_ARGS="--listen"' >> /etc/default/libvirtd; changed=1; }
    if [[ -n $changed ]]; then
        log "libvirt settings"
        systemctl stop libvirtd.service libvirtd{,-ro,-admin,-tls,-tcp}.socket 2>/dev/null || true
        systemctl mask -q libvirtd{,-ro,-admin,-tls,-tcp}.socket
        systemctl enable -q libvirtd.service 2>/dev/null || true
        systemctl restart libvirtd.service
    fi
fi

if [[ ! -e /sys/class/net/cloudbr0 && ! -e /etc/netplan/60-cloudstack.yaml ]]; then
    read -r dev addr < <(ip -4 -o addr show "$(ip -4 route show default | awk '{print $5; exit}')" | awk '{print $2, $4; exit}')
    gw=$(ip -4 route show default | awk '{print $3; exit}')
    log "bridge cloudbr0 on $dev, $addr (from the next boot)"
    install -d /etc/netplan/before-cloudstack
    mv /etc/netplan/*.yaml /etc/netplan/before-cloudstack/
    echo 'network: {config: disabled}' > /etc/cloud/cloud.cfg.d/99-disable-network-config.cfg
    cat > /etc/netplan/60-cloudstack.yaml <<X
# mklab: CloudStack puts system VMs, routers and instances on cloudbr0; guest VLANs go over $dev
network:
  version: 2
  ethernets:
    $dev: {dhcp4: false, dhcp6: false}
  bridges:
    cloudbr0:
      interfaces: [$dev]
      macaddress: $(cat "/sys/class/net/$dev/address")
      addresses: [$addr]
      routes: [{to: default, via: $gw}]
      nameservers: {addresses: [$gw], search: [$(hostname -d)]}
      parameters: {stp: false, forward-delay: 0}
X
    chmod 600 /etc/netplan/60-cloudstack.yaml
    netplan generate
fi
log "$(dpkg-query -W cloudstack-agent | tr '\t' ' ')"
