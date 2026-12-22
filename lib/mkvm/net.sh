# shellcheck shell=bash
# net.sh - fixed IPs on libvirt networks, shared by mkvm, mkvcsa and rmvm.
#
# A reservation is a DHCP host entry (MAC -> IP, named after the VM) plus a DNS
# entry (FQDN and short name -> IP) in the libvirt network, so the guest always
# gets the same address and the host names resolve through the network's
# dnsmasq (the guests' DNS server). Changes are made live and persistent.
#
# Needs: virsh with access to the network (LIBVIRT_DEFAULT_URI), die().

# Network spec ("network=default,...") -> libvirt network name, or empty
net_name() {
    [[ $1 =~ ^network=([^,]+) ]] && echo "${BASH_REMATCH[1]}"
    return 0
}

# Values of an XPath attribute, one per line: net_attr <net> <xpath-to-attribute>
net_attr() {
    virsh net-dumpxml "$1" --xpath "$2" 2>/dev/null | sed -nE 's/^[[:space:]]*[a-z]+="([^"]*)".*/\1/p'
}

ip2int() { local IFS=.; set -- $1; echo $(( ($1 << 24) + ($2 << 16) + ($3 << 8) + $4 )); }
int2ip() { echo "$(( $1 >> 24 & 255 )).$(( $1 >> 16 & 255 )).$(( $1 >> 8 & 255 )).$(( $1 & 255 ))"; }

# Gateway and prefix length of the network's IPv4 subnet: net_gateway <net>, net_prefix <net>
net_gateway() { net_attr "$1" '//ip[not(@family) or @family="ipv4"]/@address' | head -1; }
net_prefix() {
    local p m bits=0 o
    p=$(net_attr "$1" '//ip[not(@family) or @family="ipv4"]/@prefix' | head -1)
    if [[ -z $p ]]; then
        m=$(net_attr "$1" '//ip[not(@family) or @family="ipv4"]/@netmask' | head -1)
        local IFS=.
        for o in $m; do while ((o & 128)); do bits=$((bits + 1)); o=$(((o << 1) & 255)); done; done
        p=$bits
    fi
    echo "$p"
}

# IP reserved for a name, if any: net_lookup <net> <name>
net_lookup() { net_attr "$1" "//ip/dhcp/host[@name='$2']/@ip" | head -1; }

# A random locally administered MAC in the QEMU range
net_random_mac() { printf '52:54:00:%02x:%02x:%02x\n' $((RANDOM % 256)) $((RANDOM % 256)) $((RANDOM % 256)); }

# net_name_mac VM NET: the same MAC every time for this VM in this network, so a VM
# made again (rmvm, mkvm) gets its DHCP lease and fixed address back at once; with a
# new MAC, the network's DHCP server keeps the address for the old lease (an hour)
net_name_mac() { sha256sum <<<"$1/$2" | sed -E 's/^(..)(..)(..).*/52:54:00:\1:\2:\3/'; }

# A free IP from the top of the DHCP range: not reserved, not leased, no ping reply
net_pick_ip() {
    local net=$1 start end used i ip
    start=$(net_attr "$net" '//ip/dhcp/range/@start' | head -1)
    end=$(net_attr "$net" '//ip/dhcp/range/@end' | head -1)
    [[ -n $start && -n $end ]] || die "network '$net' has no IPv4 DHCP range to pick an address from"
    used=$( { net_attr "$net" '//ip/dhcp/host/@ip'; net_attr "$net" '//dns/host/@ip'
              virsh net-dhcp-leases "$net" 2>/dev/null | grep -oE '([0-9]+\.){3}[0-9]+'; } | sort -u)
    for ((i = $(ip2int "$end"); i >= $(ip2int "$start"); i--)); do
        ip=$(int2ip "$i")
        grep -qxF "$ip" <<<"$used" && continue
        ping -c1 -W1 "$ip" &>/dev/null && continue
        echo "$ip"; return 0
    done
    die "no free address left in the DHCP range of network '$net'"
}

# net_reserve <net> <name> <fqdn> <mac> <ip>
net_reserve() {
    local net=$1 name=$2 fqdn=$3 mac=$4 ip=$5 names
    [[ -n $(net_lookup "$net" "$name") ]] && die "network '$net' already has a reservation for '$name' (remove it with: rmvm $name)"
    virsh -q net-update "$net" add-last ip-dhcp-host \
        "<host mac='$mac' name='$name' ip='$ip'/>" --live --config >/dev/null
    # FQDN first (the PTR answer), then the short host name and the VM name
    names="<hostname>$fqdn</hostname>"
    [[ ${fqdn%%.*} != "$fqdn" ]] && names+="<hostname>${fqdn%%.*}</hostname>"
    [[ $name != "$fqdn" && $name != "${fqdn%%.*}" ]] && names+="<hostname>$name</hostname>"
    virsh -q net-update "$net" add-last dns-host "<host ip='$ip'>$names</host>" --live --config >/dev/null
}

# Remove the reservation of a name (no-op if there is none): net_unreserve <net> <name>
net_unreserve() {
    local net=$1 name=$2 ip mac
    ip=$(net_lookup "$net" "$name")
    [[ -n $ip ]] || return 0
    mac=$(net_attr "$net" "//ip/dhcp/host[@name='$name']/@mac" | head -1)
    virsh -q net-update "$net" delete ip-dhcp-host \
        "<host mac='$mac' name='$name' ip='$ip'/>" --live --config >/dev/null
    if [[ -n $(net_attr "$net" "//dns/host[@ip='$ip']/@ip") ]]; then
        virsh -q net-update "$net" delete dns-host "<host ip='$ip'/>" --live --config >/dev/null
    fi
    echo "$ip"
}
