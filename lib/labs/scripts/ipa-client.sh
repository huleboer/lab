# ipa-client.sh - prepare a host for IdM, and enrol it unless ENROL=0.
#   IPA_SERVER    first server's FQDN; IPA_SERVER_IP its address (the DNS to use)
#   IPA_DOMAIN, IPA_REALM, IPA_PASSWORD
#   REPLICA=1     also install the server packages (to promote it to a replica later)
#   ENROL         1 = ipa-client-install, 0 = leave that as an exercise
major=$(os_major)
static_ip "$IPA_SERVER_IP"
[[ $major == 8 && ${REPLICA:-0} == 1 ]] && dnf -y -q module enable idm:DL1
if [[ ${REPLICA:-0} == 1 ]]; then
    dnf -y -q install ipa-server ipa-server-dns
    firewall-cmd -q --permanent --add-service={freeipa-4,dns,ntp}
    firewall-cmd -q --reload
else
    dnf -y -q install ipa-client
fi
if [[ ${ENROL:-1} == 1 && ! -f /etc/ipa/default.conf ]]; then
    log "enrolling in $IPA_REALM"
    ipa-client-install -U --domain "$IPA_DOMAIN" --realm "$IPA_REALM" --server "$IPA_SERVER" \
        --principal admin --password "$IPA_PASSWORD" --mkhomedir
fi
log "IdM client ready (enrolled: $([[ -f /etc/ipa/default.conf ]] && echo yes || echo no))"
