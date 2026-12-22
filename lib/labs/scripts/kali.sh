# kali.sh - the attacker: Kali metapackages, a desktop over RDP (xrdp), the usual
# wordlists unpacked, and tools for LLM testing.
#   KALI_PACKAGES  metapackages and tools to install
#   AD_DOMAIN AD_DC_IP  the lab's AD domain, for Kerberos tools (/etc/krb5.conf)
#   GARAK_VERSION  NVIDIA garak (LLM vulnerability scanner, from PyPI with pipx); empty: none
export DEBIAN_FRONTEND=noninteractive
# Kali's metapackages need contrib and non-free too
if grep -qE '^deb .*kali-rolling main$' /etc/apt/sources.list; then
    sed -Ei 's/^(deb(-src)? .*kali-rolling) main$/\1 main contrib non-free non-free-firmware/' /etc/apt/sources.list
    retry 3 apt-get -qq update
fi
missing=()
for p in $KALI_PACKAGES; do dpkg -s "$p" &>/dev/null || missing+=("$p"); done
if [[ ${#missing[@]} -gt 0 ]]; then
    log "installing ${missing[*]} (a few GB, takes a while)"
    retry 3 apt-get -qq update
    retry 3 apt-get -qq install -y -o Dpkg::Options::=--force-confdef -o Dpkg::Options::=--force-confold "${missing[@]}" >/dev/null
fi
if dpkg -s xrdp &>/dev/null; then
    systemctl enable -q --now xrdp
    # The desktop session for RDP logins
    grep -q startxfce4 /etc/skel/.xsession 2>/dev/null || echo startxfce4 > /etc/skel/.xsession
    [[ -n ${LAB_USER:-} ]] && h=$(getent passwd "$LAB_USER" | cut -d: -f6) && [[ -n $h && ! -f $h/.xsession ]] \
        && { echo startxfce4 > "$h/.xsession"; chown "$LAB_USER": "$h/.xsession"; }
fi
[[ -f /usr/share/wordlists/rockyou.txt.gz && ! -f /usr/share/wordlists/rockyou.txt ]] \
    && gunzip -k /usr/share/wordlists/rockyou.txt.gz

# Kerberos for the lab domain (impacket, netexec, kinit)
if [[ -n ${AD_DOMAIN:-} ]] && ! grep -q "${AD_DOMAIN^^}" /etc/krb5.conf 2>/dev/null; then
    dpkg -s krb5-user &>/dev/null || retry 3 apt-get -qq install -y krb5-user >/dev/null
    cat > /etc/krb5.conf <<X
[libdefaults]
    default_realm = ${AD_DOMAIN^^}
    dns_lookup_kdc = true
    dns_lookup_realm = false
[realms]
    ${AD_DOMAIN^^} = {
        kdc = $AD_DC_IP
        admin_server = $AD_DC_IP
    }
[domain_realm]
    .$AD_DOMAIN = ${AD_DOMAIN^^}
    $AD_DOMAIN = ${AD_DOMAIN^^}
X
fi

if [[ -n ${GARAK_VERSION:-} ]] && ! [[ -x /opt/pipx/venvs/garak/bin/garak ]]; then
    log "garak $GARAK_VERSION (pipx)"
    dpkg -s pipx &>/dev/null || retry 3 apt-get -qq install -y pipx >/dev/null
    # CPU-only PyTorch (the default wheels bring GBs of CUDA), and pip's temporary
    # files on disk: Kali's /tmp is a small tmpfs
    mkdir -p /var/tmp/pip
    TMPDIR=/var/tmp/pip PIPX_HOME=/opt/pipx PIPX_BIN_DIR=/usr/local/bin retry 3 pipx install --quiet \
        --pip-args "--extra-index-url https://download.pytorch.org/whl/cpu" "garak==$GARAK_VERSION" >/dev/null
    rm -rf /var/tmp/pip
fi
log "Kali ready"
