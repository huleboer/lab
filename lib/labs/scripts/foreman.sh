# foreman.sh - Foreman with Katello (the upstream of Red Hat Satellite) on RHEL 9, from
# the project's official repos (yum.theforeman.org, OpenVox from yum.voxpupuli.org).
# RHEL's own packages come from the DVD (rhel-repos.sh) or Red Hat; no EPEL.
#   FOREMAN_VERSION  e.g. 5.0 (Foreman and Katello share the version)
#   OPENVOX_MAJOR    e.g. 8
#   SAT_ORG, SAT_LOCATION, SAT_PASSWORD (admin)
#   SAT_TUNING       installer size profile: development (default), default, medium, ...
if systemctl is-active -q foreman 2>/dev/null; then log "Foreman runs already"; exit 0; fi
major=$(os_major)
[[ $major == 9 ]] || fail "Foreman $FOREMAN_VERSION with Katello runs on EL9 only (this is RHEL $major)"
dnf repolist enabled 2>/dev/null | grep -qi epel && fail "EPEL is enabled: Foreman doesn't support that"

base=https://yum.theforeman.org
if ! rpm -q foreman-release katello-repos openvox8-release &>/dev/null; then
    log "Foreman $FOREMAN_VERSION, Katello and OpenVox $OPENVOX_MAJOR repos"
    retry 3 dnf -y -q install \
        "$base/releases/$FOREMAN_VERSION/el$major/x86_64/foreman-release.rpm" \
        "$base/katello/$FOREMAN_VERSION/katello/el$major/x86_64/katello-repos-latest.rpm" \
        "https://yum.voxpupuli.org/openvox$OPENVOX_MAJOR-release-el-$major.noarch.rpm"
fi
log "installing foreman-installer-katello"
retry 3 dnf -y -q upgrade
retry 3 dnf -y -q install foreman-installer-katello chrony
systemctl enable -q --now chronyd

if systemctl is-active -q firewalld; then
    firewall-cmd -q --add-port=8000/tcp --add-port=9090/tcp
    firewall-cmd -q --add-service={dns,dhcp,tftp,puppetmaster,http,https}
    firewall-cmd -q --runtime-to-permanent
fi

# SAT_TUNING: the installer's size profile. 'development' wants 1 core and 6 GB RAM and
# sizes the services down; 'default' wants 4 cores and 20 GB (it checks for 90%).
tuning=${SAT_TUNING:-development}
log "foreman-installer --scenario katello --tuning $tuning (20-40 minutes)"
foreman-installer --scenario katello --tuning "$tuning" \
    --foreman-initial-organization "$SAT_ORG" \
    --foreman-initial-location "$SAT_LOCATION" \
    --foreman-initial-admin-username admin \
    --foreman-initial-admin-password "$SAT_PASSWORD"
log "Foreman is up: https://$(hostname -f)/"
