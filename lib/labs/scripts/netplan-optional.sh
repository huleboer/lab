# netplan-optional.sh - NICs without an address (networks with no DHCP) are 'optional'
# in netplan, so boots don't wait two minutes for them (systemd-networkd-wait-online).
# Your own netplan files can still give them an address.
f=/etc/netplan/60-mklab-optional.yaml
[[ -f $f ]] && { log "netplan: done before"; exit 0; }
nics=()
for d in /sys/class/net/*; do
    n=${d##*/}
    [[ -e $d/device && -z $(ip -4 -o addr show dev "$n") ]] && nics+=("$n")
done
((${#nics[@]})) || { log "netplan: every NIC has an address"; exit 0; }
{ echo "# mklab: no DHCP on these networks; don't wait for them at boot"
  echo "network:"; echo "  version: 2"; echo "  ethernets:"
  for n in "${nics[@]}"; do echo "    $n: {optional: true}"; done; } > $f
chmod 600 $f
netplan generate
log "netplan: ${nics[*]} optional"
