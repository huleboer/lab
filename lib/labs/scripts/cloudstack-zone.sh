# cloudstack-zone.sh - an advanced zone in CloudStack, with cmk on the management server: what the
# wizard in the UI does, step by step. Everything goes over one bridge, cloudbr0, on each KVM host.
#   KVM_IPS                  the hosts to add
#   GATEWAY                  of the lab network; also its DNS server
#   STORAGE_IP               the NFS server (/export/primary, /export/secondary)
#   POD_RANGE PUBLIC_RANGE   FROM-TO, for system VMs and for public addresses
export HOME=/root

# get JQ-FILTER cmk-arguments...: one value from the answer, empty if there is none
get() { local f=$1; shift; cmk "$@" | jq -r "($f) // empty" 2>/dev/null || true; }
# must WHAT cmk-arguments...: fail with CloudStack's own words
must() { local what=$1 out; shift; log "$what"; out=$(cmk "$@" 2>&1) || fail "$what: $out"; }

zone=$(get '.zone[0].id' list zones name=zone1)
if [[ -z $zone ]]; then
    must "zone1" create zone name=zone1 networktype=Advanced dns1="$GATEWAY" internaldns1="$GATEWAY" guestcidraddress=10.1.1.0/24
    zone=$(get '.zone[0].id' list zones name=zone1)
    [[ -n $zone ]] || fail "zone1 isn't there after 'create zone'"
fi

net=$(get '.physicalnetwork[0].id' list physicalnetworks zoneid="$zone")
if [[ -z $net ]]; then
    must "physical network" create physicalnetwork zoneid="$zone" name=physnet1 isolationmethods=VLAN
    net=$(get '.physicalnetwork[0].id' list physicalnetworks zoneid="$zone")
fi
for t in Management Public Guest; do
    [[ -n $(get ".traffictype[] | select(.traffictype == \"$t\") | .id" list traffictypes physicalnetworkid="$net") ]] \
        || must "traffic: $t on cloudbr0" add traffictype physicalnetworkid="$net" traffictype="$t" kvmnetworklabel=cloudbr0
done
if [[ $(get '.physicalnetwork[0].state' list physicalnetworks id="$net") != Enabled ]]; then
    must "guest VLANs 100-199" update physicalnetwork id="$net" vlan=100-199 state=Enabled
fi
for p in VirtualRouter VpcVirtualRouter; do
    nsp=$(get '.networkserviceprovider[0].id' list networkserviceproviders physicalnetworkid="$net" name="$p")
    [[ -n $nsp ]] || fail "no network service provider $p"
    [[ $(get '.networkserviceprovider[0].state' list networkserviceproviders physicalnetworkid="$net" name="$p") == Enabled ]] && continue
    el=$(get '.virtualrouterelement[0].id' list virtualrouterelements nspid="$nsp")
    must "$p element" configure virtualrouterelement id="$el" enabled=true
    must "$p" update networkserviceprovider id="$nsp" state=Enabled
done

pod=$(get '.pod[0].id' list pods zoneid="$zone" name=pod1)
if [[ -z $pod ]]; then
    must "pod1, system VMs on $POD_RANGE" create pod zoneid="$zone" name=pod1 gateway="$GATEWAY" netmask=255.255.255.0 \
        startip="${POD_RANGE%-*}" endip="${POD_RANGE#*-}"
    pod=$(get '.pod[0].id' list pods zoneid="$zone" name=pod1)
fi
if [[ -z $(get '.vlaniprange[0].id' list vlanipranges zoneid="$zone" forvirtualnetwork=true) ]]; then
    must "public addresses $PUBLIC_RANGE" create vlaniprange zoneid="$zone" vlan=untagged gateway="$GATEWAY" netmask=255.255.255.0 \
        startip="${PUBLIC_RANGE%-*}" endip="${PUBLIC_RANGE#*-}" forvirtualnetwork=true
fi

cluster=$(get '.cluster[0].id' list clusters zoneid="$zone" name=cluster1)
if [[ -z $cluster ]]; then
    must "cluster1" add cluster zoneid="$zone" podid="$pod" clustername=cluster1 hypervisor=KVM clustertype=CloudManaged
    cluster=$(get '.cluster[0].id' list clusters zoneid="$zone" name=cluster1)
fi
# Small hosts: promise twice the memory they have, or there is no room beside the system VMs and a router.
# And give each instance all it asked for: by default CloudStack would then start it with half.
cluster_set() { # NAME VALUE
    [[ $(get ".configuration[] | select(.name == \"$1\") | .value" list configurations name="$1" clusterid="$cluster") == "$2" ]] \
        || must "$1=$2" update configuration name="$1" clusterid="$cluster" value="$2"
}
cluster_set mem.overprovisioning.factor 2.0
cluster_set vm.min.memory.equals.memory.divided.by.mem.overprovisioning.factor false
for ip in $KVM_IPS; do
    [[ -n $(get ".host[] | select(.ipaddress == \"$ip\") | .id" list hosts type=Routing zoneid="$zone") ]] && continue
    # An empty password: CloudStack logs in with its own SSH key. Without the word, 4.23 can't save the host's details
    must "host $ip" add host zoneid="$zone" podid="$pod" clusterid="$cluster" hypervisor=KVM username=root password= url="http://$ip"
done

[[ -n $(get '.storagepool[0].id' list storagepools zoneid="$zone" name=primary1) ]] \
    || must "primary storage" create storagepool zoneid="$zone" podid="$pod" clusterid="$cluster" name=primary1 scope=cluster \
        url="nfs://$STORAGE_IP/export/primary"
[[ -n $(get '.imagestore[0].id' list imagestores zoneid="$zone" name=secondary1) ]] \
    || must "secondary storage (copies the system VM template)" add imagestore zoneid="$zone" name=secondary1 provider=NFS \
        url="nfs://$STORAGE_IP/export/secondary"
[[ $(get '.zone[0].allocationstate' list zones id="$zone") == Enabled ]] \
    || must "enable zone1" update zone id="$zone" allocationstate=Enabled

system_vms() { [[ $(get '[.systemvm[] | select(.state == "Running" and .agentstate == "Up")] | length' list systemvms zoneid="$zone") -ge 2 ]]; }
log "waiting for the system VMs (secondary storage and console proxy)"
wait_for 1500 "the two system VMs ('cmk list systemvms', /var/log/cloudstack/management/management-server.log)" system_vms
log "zone1 is ready"
