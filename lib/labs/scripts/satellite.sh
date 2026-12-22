# satellite.sh - Red Hat Satellite on a registered RHEL 8 or 9 (rhel-repos.sh with NEED_RHSM).
#   SAT_VERSION   e.g. 6.18 (RHEL 9) or 6.16 (the last for RHEL 8)
#   SAT_ORG, SAT_LOCATION, SAT_PASSWORD (admin)
#   SAT_TUNING    installer size profile: development (default), default, medium, ...
if systemctl is-active -q foreman 2>/dev/null; then log "Satellite runs already"; exit 0; fi
major=$(os_major)
log "Satellite $SAT_VERSION repos for RHEL $major"
subscription-manager repos --disable '*' >/dev/null
subscription-manager repos \
    --enable "rhel-$major-for-x86_64-baseos-rpms" \
    --enable "rhel-$major-for-x86_64-appstream-rpms" \
    --enable "satellite-$SAT_VERSION-for-rhel-$major-x86_64-rpms" \
    --enable "satellite-maintenance-$SAT_VERSION-for-rhel-$major-x86_64-rpms" \
    || fail "can't enable the Satellite $SAT_VERSION repos: does the account have a Satellite subscription, and does $SAT_VERSION run on RHEL $major?"
[[ $major == 8 ]] && dnf -y -q module enable satellite:el8
log "updating and installing satellite"
retry 3 dnf -y -q upgrade
retry 3 dnf -y -q install satellite chrony
systemctl enable -q --now chronyd
firewall-cmd -q --permanent --add-service=RH-Satellite-6
firewall-cmd -q --reload
# SAT_TUNING: the installer's size profile. 'development' wants 1 core and 6 GB RAM and
# sizes the services down; 'default' wants 4 cores and 20 GB (it checks for 90%).
tuning=${SAT_TUNING:-development}
log "satellite-installer --tuning $tuning (20-40 minutes)"
satellite-installer --scenario satellite --tuning "$tuning" \
    --foreman-initial-organization "$SAT_ORG" \
    --foreman-initial-location "$SAT_LOCATION" \
    --foreman-initial-admin-username admin \
    --foreman-initial-admin-password "$SAT_PASSWORD"
log "Satellite is up: https://$(hostname -f)/"
