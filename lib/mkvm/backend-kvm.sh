# shellcheck shell=bash
# backend-kvm.sh - mklab backend for local KVM through libvirt (virsh), priority 1.
#
# Every backend (backend-<hypervisor>.sh) defines the same functions, so lab files
# work on any of them:
#   be_check                          can we talk to the hypervisor?
#   be_net_exists NET                 0 if the network exists
#   be_net_create NET MODE CIDR [option...]
#        MODE nat:      routed to the Internet through the host, which is .1;
#                       options dhcp=FROM-TO, domain=DOMAIN (answered by the
#                       network's DNS), dnsfwd=DOMAIN@IP (send DOMAIN to a DNS
#                       server in the lab, e.g. IdM)
#        MODE isolated: no routing and no DHCP/DNS from the host; host=IP gives
#                       this host an address there
#   be_net_delete NET
#   be_dns_add NET FQDN IP            an extra name in the network's DNS
#   be_vm_exists VM
#   be_vm_state VM                    running, shut off, ...
#   be_vm_ip VM                       its (first) IPv4 address, empty if unknown yet
#   be_vm_create VM VARIANT [mkvm options]   create and install, blocking
#   be_vm_delete VM                   VM, disks and reservations
#   BE_STAGGER                        seconds between starting VMs that install in parallel
# Needs: net.sh (ip2int, int2ip, net_lookup), die, info, MKVM_BIN, RMVM_BIN.

BE_STAGGER=20     # virt-install races when two make libvirt's boot-scratch pool at once

be_check() {
    virsh -q list >/dev/null 2>&1 || die "can't reach libvirt ($LIBVIRT_DEFAULT_URI); are you in the libvirt group?"
}

be_net_exists() { virsh net-info "$1" &>/dev/null; }

be_net_create() {
    local net=$1 mode=$2 cidr=$3 opt hostip="" dhcp="" domain="" fwd="" addr prefix base gw xml
    shift 3
    for opt in "$@"; do
        case $opt in
            host=*) hostip=${opt#host=} ;;
            dhcp=*) dhcp=${opt#dhcp=} ;;
            domain=*) domain=${opt#domain=} ;;
            dnsfwd=*) fwd=${opt#dnsfwd=} ;;
            *) die "network $net: unknown option '$opt'" ;;
        esac
    done
    addr=${cidr%/*} prefix=${cidr#*/}
    base=$(( $(ip2int "$addr") & ~((1 << (32 - prefix)) - 1) ))
    xml="<network><name>$net</name>"
    case $mode in
        nat)
            gw=$(int2ip $((base + 1)))
            xml+="<forward mode='nat'/>"
            if [[ -n $domain ]]; then
                # localOnly: names in the lab domain never go to the real DNS,
                # unless a lab DNS server (dnsfwd) is in charge of it
                if [[ -n $fwd && ${fwd%@*} == "$domain" ]]; then
                    xml+="<domain name='$domain'/>"
                else
                    xml+="<domain name='$domain' localOnly='yes'/>"
                fi
            fi
            [[ -n $fwd ]] && xml+="<dns><forwarder domain='${fwd%@*}' addr='${fwd#*@}'/></dns>"
            xml+="<ip address='$gw' prefix='$prefix'>"
            [[ -n $dhcp ]] && xml+="<dhcp><range start='${dhcp%-*}' end='${dhcp#*-}'/></dhcp>"
            xml+="</ip>"
            ;;
        isolated)
            # No forwarding; no dnsmasq (the lab's own routers serve DHCP and DNS there)
            xml+="<dns enable='no'/>"
            [[ -n $hostip ]] && xml+="<ip address='$hostip' prefix='$prefix'/>"
            ;;
        *) die "network $net: unknown mode '$mode' (nat or isolated)" ;;
    esac
    xml+="</network>"
    virsh -q net-define <(echo "$xml") >/dev/null
    virsh -q net-autostart "$net" >/dev/null
    virsh -q net-start "$net" >/dev/null
}

be_net_delete() {
    virsh -q net-destroy "$1" &>/dev/null || true
    virsh -q net-undefine "$1" >/dev/null
}

be_dns_add() {
    local net=$1 fqdn=$2 ip=$3 names="" n
    virsh net-dumpxml "$net" | grep -q "<hostname>$fqdn</hostname>" && return 0
    # libvirt allows one DNS host record per address: add the name to the record the
    # address has already (a VM's reservation), after its names (the first one is the PTR)
    for n in $(virsh net-dumpxml "$net" --xpath "//dns/host[@ip='$ip']/hostname/text()" 2>/dev/null); do
        names+="<hostname>$n</hostname>"
    done
    if [[ -n $names ]]; then
        virsh -q net-update "$net" delete dns-host "<host ip='$ip'/>" --live --config >/dev/null
    fi
    virsh -q net-update "$net" add-last dns-host \
        "<host ip='$ip'>$names<hostname>$fqdn</hostname></host>" --live --config >/dev/null
}

be_vm_exists() { virsh dominfo "$1" &>/dev/null; }

be_vm_state() { virsh domstate "$1" 2>/dev/null | head -1; }

be_vm_ip() {
    local vm=$1 net ip src
    # A reservation (mkvm) first, then what DHCP or ARP has seen
    for net in $(virsh domiflist "$vm" 2>/dev/null | awk '$2 == "network" {print $3}'); do
        ip=$(net_lookup "$net" "$vm")
        [[ -n $ip ]] && { echo "$ip"; return 0; }
    done
    for src in lease arp; do
        ip=$(virsh domifaddr "$vm" --source "$src" 2>/dev/null | grep -oE '([0-9]+\.){3}[0-9]+' | head -1)
        [[ -n $ip ]] && { echo "$ip"; return 0; }
    done
    return 0
}

be_vm_create() {
    local vm=$1 variant=$2
    shift 2
    "$MKVM_BIN" -a "$@" "$vm" "$variant"
}

be_vm_delete() { "$RMVM_BIN" -f "$1"; }
