# rhel-repos.sh - package repositories for a RHEL VM.
#   RHSM_ORG + RHSM_ACTIVATION_KEY (or RHSM_USER + RHSM_PASSWORD) set: register with
#   Red Hat (full repos, updates). Otherwise: the install DVD (mkvm -D) as a local
#   repo: BaseOS + AppStream, enough for most labs. NEED_RHSM=1: registration only.
major=$(os_major)
if subscription-manager identity &>/dev/null; then
    log "registered with Red Hat already"
elif [[ -n ${RHSM_ORG:-} && -n ${RHSM_ACTIVATION_KEY:-} ]]; then
    log "registering with Red Hat (activation key)"
    retry 3 subscription-manager register --org "$RHSM_ORG" --activationkey "$RHSM_ACTIVATION_KEY"
elif [[ -n ${RHSM_USER:-} && -n ${RHSM_PASSWORD:-} ]]; then
    log "registering with Red Hat (user)"
    retry 3 subscription-manager register --username "$RHSM_USER" --password "$RHSM_PASSWORD"
elif [[ -n ${NEED_RHSM:-} ]]; then
    fail "this VM needs Red Hat repos: set RHSM_ORG and RHSM_ACTIVATION_KEY (or RHSM_USER and RHSM_PASSWORD) in ~/etc/mkvm.local.conf"
else
    dev=$(lsblk -rpno NAME,TYPE,LABEL | awk '$2 == "rom" && $3 ~ /^RHEL/ {print $1; exit}')
    [[ -n $dev ]] || fail "no RHEL DVD in the VM (make it with 'mkvm -D', or register with RHSM_* settings)"
    label=$(lsblk -rno LABEL "$dev")
    mkdir -p /mnt/rhel-dvd
    grep -q ' /mnt/rhel-dvd ' /etc/fstab || echo "LABEL=$label /mnt/rhel-dvd iso9660 ro,nofail 0 0" >> /etc/fstab
    mountpoint -q /mnt/rhel-dvd || mount /mnt/rhel-dvd
    for r in BaseOS AppStream; do
        printf '[dvd-%s]\nname=RHEL %s %s (DVD)\nbaseurl=file:///mnt/rhel-dvd/%s\ngpgcheck=1\ngpgkey=file:///etc/pki/rpm-gpg/RPM-GPG-KEY-redhat-release\n\n' \
            "$r" "$major" "$r" "$r"
    done > /etc/yum.repos.d/rhel-dvd.repo
    # No "not registered" nagging from dnf
    sed -i 's/^enabled=1/enabled=0/' /etc/dnf/plugins/subscription-manager.conf 2>/dev/null || true
    log "using the RHEL $major DVD ($label) as package repo"
fi
dnf -q makecache
