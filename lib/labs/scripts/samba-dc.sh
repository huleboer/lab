# samba-dc.sh - a Samba Active Directory domain controller (Ubuntu packages) with
# deliberately weak accounts for practice: password spraying, AS-REP roasting,
# Kerberoasting, passwords in descriptions, a readable share. FOR AN ISOLATED LAB ONLY.
#   AD_DOMAIN  DNS name of the domain (realm: the same in capitals)
#   AD_NETBIOS NetBIOS name; DNS_FORWARDER: where other names go
# The accounts and their passwords are in /root/corp-accounts.txt (spoilers).
export DEBIAN_FRONTEND=noninteractive
realm=${AD_DOMAIN^^}
accounts=/root/corp-accounts.txt

if ! systemctl is-active -q samba-ad-dc; then
    retry 3 apt-get -qq update
    echo "krb5-config krb5-config/default_realm string $realm" | debconf-set-selections
    retry 3 apt-get -qq install -y samba-ad-dc krb5-user smbclient ldb-tools winbind dnsutils

    # Samba's DNS answers on :53 instead of systemd-resolved's stub
    mkdir -p /etc/systemd/resolved.conf.d
    printf '[Resolve]\nDNSStubListener=no\n' > /etc/systemd/resolved.conf.d/samba-ad-dc.conf
    systemctl restart systemd-resolved

    if [[ ! -f /var/lib/samba/private/sam.ldb ]]; then
        log "provisioning $realm"
        systemctl disable -q --now smbd nmbd winbind 2>/dev/null || true
        rm -f /etc/samba/smb.conf
        admin_pw="Adm1n-$(openssl rand -hex 6)"
        samba-tool domain provision --realm="$realm" --domain="$AD_NETBIOS" --server-role=dc \
            --dns-backend=SAMBA_INTERNAL --adminpass="$admin_pw" \
            --option="dns forwarder = $DNS_FORWARDER" >/dev/null
        printf 'Domain %s (%s), DC %s\nAdministrator  %s\n' "$realm" "$AD_NETBIOS" "$(hostname -f)" "$admin_pw" > $accounts
        chmod 600 $accounts
        cp /var/lib/samba/private/krb5.conf /etc/krb5.conf
    fi
    systemctl unmask samba-ad-dc
    systemctl enable -q --now samba-ad-dc
    rm -f /etc/resolv.conf
    printf 'nameserver 127.0.0.1\nsearch %s\n' "$AD_DOMAIN" > /etc/resolv.conf
fi
wait_for 120 "the DC's LDAP" samba-tool user list

# ---- Weak on purpose ------------------------------------------------------------
samba-tool domain passwordsettings set --complexity=off --min-pwd-length=1 --history-length=0 \
    --min-pwd-age=0 --max-pwd-age=0 >/dev/null

# user password description
users=(
    "j.smith|princess1|"
    "t.lee|Welcome1|"
    "k.white|Welcome1|"
    "m.jones|Spring2026!|New starter: initial password Spring2026!"
    "a.brown|sunshine1|"
    "svc_sql|password123|SQL Server service account"
    "svc_backup|Backup2026|Backup jobs"
    "helpdesk|qwerty123|"
)
for u in "${users[@]}"; do
    IFS='|' read -r name pw desc <<<"$u"
    samba-tool user show "$name" &>/dev/null && continue
    log "user $name"
    samba-tool user create "$name" "$pw" ${desc:+--description="$desc"} >/dev/null
    printf '%-12s %s\n' "$name" "$pw" >> $accounts
done

# AS-REP roasting: a.brown needs no Kerberos pre-authentication
dn=$(ldbsearch -H /var/lib/samba/private/sam.ldb "(sAMAccountName=a.brown)" dn | awk '/^dn: /{print substr($0, 5)}')
uac=$(ldbsearch -H /var/lib/samba/private/sam.ldb "(sAMAccountName=a.brown)" userAccountControl | awk '/^userAccountControl:/{print $2}')
if (( (uac & 4194304) == 0 )); then
    printf 'dn: %s\nchangetype: modify\nreplace: userAccountControl\nuserAccountControl: %d\n' "$dn" $((uac | 4194304)) \
        | ldbmodify -H /var/lib/samba/private/sam.ldb >/dev/null
fi
# Kerberoasting: a service account with an SPN
samba-tool spn list svc_sql 2>/dev/null | grep -q MSSQLSvc \
    || samba-tool spn add "MSSQLSvc/sql1.$AD_DOMAIN:1433" svc_sql >/dev/null
# Privileges worth stealing
samba-tool group listmembers "Backup Operators" | grep -qx svc_backup \
    || samba-tool group addmembers "Backup Operators" svc_backup >/dev/null
samba-tool group listmembers "Account Operators" | grep -qx helpdesk \
    || samba-tool group addmembers "Account Operators" helpdesk >/dev/null

# A share any domain user can read, with something in it
if ! grep -q '^\[Public\]' /etc/samba/smb.conf; then
    mkdir -p /srv/public/IT
    printf 'Backup job runs as svc_backup / Backup2026 - change after migration!\n' > /srv/public/IT/backup-notes.txt
    chmod -R a+rX /srv/public
    printf '\n[Public]\n\tpath = /srv/public\n\tread only = yes\n\tguest ok = no\n' >> /etc/samba/smb.conf
    smbcontrol all reload-config 2>/dev/null || systemctl restart samba-ad-dc
fi
log "$realm ready; accounts in $accounts"
