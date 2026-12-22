# ipa-server.sh - the first IdM (FreeIPA) server: integrated DNS and CA.
#   IPA_PASSWORD  admin and Directory Manager password
#   IPA_DOMAIN, IPA_REALM
#   IPA_FORWARDER DNS for everything else (the network's gateway)
if [[ -f /etc/ipa/default.conf ]] && ipactl status &>/dev/null; then log "IdM runs already"; exit 0; fi
major=$(os_major)
ip=$(ip -4 route get 1.1.1.1 | awk '{for(i=1;i<NF;i++) if ($i=="src") print $(i+1)}')
grep -q "^$ip " /etc/hosts || echo "$ip $(hostname -f) $(hostname -s)" >> /etc/hosts
static_ip "$IPA_FORWARDER"
log "installing the IdM packages"
[[ $major == 8 ]] && dnf -y -q module enable idm:DL1
dnf -y -q install ipa-server ipa-server-dns
firewall-cmd -q --permanent --add-service={freeipa-4,dns,ntp}
firewall-cmd -q --reload
log "ipa-server-install (10-20 minutes)"
ipa-server-install -U \
    --realm "$IPA_REALM" --domain "$IPA_DOMAIN" \
    --ds-password "$IPA_PASSWORD" --admin-password "$IPA_PASSWORD" \
    --setup-dns --forwarder "$IPA_FORWARDER" --auto-reverse --allow-zone-overlap \
    --mkhomedir --no-host-dns
log "IdM is up: https://$(hostname -f)/"
