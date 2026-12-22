# oracle-free.sh - Oracle AI Database Free (26ai) on RHEL 8/9: the preinstall RPM from
# yum.oracle.com, the database RPM from oracle.com (checked against its published
# SHA-256), then the configure script (CDB FREE with PDB FREEPDB1). Also JDK 21.
#   ORACLE_RPM ORACLE_RPM_SHA256  the database RPM's file name and checksum
#   ORACLE_PREINSTALL             the preinstall RPM's file name (yum.oracle.com, OLx appstream)
#   ORACLE_PASSWORD               SYS, SYSTEM and PDBADMIN password
major=$(os_major)
if ! rpm -q oracle-ai-database-preinstall-26ai &>/dev/null; then
    log "preinstall RPM"
    rpm --import "https://yum.oracle.com/RPM-GPG-KEY-oracle-ol$major"
    fetch "https://yum.oracle.com/repo/OracleLinux/OL$major/appstream/x86_64/getPackage/$ORACLE_PREINSTALL" "/root/$ORACLE_PREINSTALL"
    rpm -K "/root/$ORACLE_PREINSTALL" | grep -qi 'digests signatures ok' || fail "bad signature on $ORACLE_PREINSTALL"
    dnf -q install -y "/root/$ORACLE_PREINSTALL" && rm -f "/root/$ORACLE_PREINSTALL"
fi
if ! rpm -qa 'oracle-ai-database-free*' | grep -q .; then
    log "database RPM (1.5 GB)"
    d=/var/tmp/oracle-rpm; mkdir -p $d
    if ! echo "$ORACLE_RPM_SHA256  $d/$ORACLE_RPM" | sha256sum -c --status 2>/dev/null; then
        fetch "https://download.oracle.com/otn-pub/otn_software/db-free/$ORACLE_RPM" "$d/$ORACLE_RPM"
        echo "$ORACLE_RPM_SHA256  $d/$ORACLE_RPM" | sha256sum -c --status || fail "checksum mismatch for $ORACLE_RPM"
    fi
    dnf -q install -y "$d/$ORACLE_RPM" && rm -rf $d
fi
init=$(ls /etc/init.d/oracle-free-* 2>/dev/null | head -1)
[[ -n $init ]] || fail "no /etc/init.d/oracle-free-* after installing the RPM"
# The init script runs '$SU -s /bin/bash oracle -c $1' with $1 unquoted: util-linux su
# then takes the command's options (mkdir -p, netca /silent...) as its own. It honours
# $SU, so give it one that passes the whole command to -c.
cat > /usr/local/sbin/oracle-su <<'X'
#!/bin/bash
# oracle-su -s SHELL USER -c WORDS...: su with the words joined into one command
[[ $1 == -s && $4 == -c ]] || exec /bin/su "$@"
sh=$2 user=$3; shift 4
exec /bin/su -s "$sh" "$user" -c "$*"
X
chmod 755 /usr/local/sbin/oracle-su
export SU=/usr/local/sbin/oracle-su
svc=$(basename "$init")
if [[ ! -f /etc/systemd/system/$svc.service ]]; then
    cat > /etc/systemd/system/$svc.service <<X
[Unit]
Description=Oracle AI Database Free (listener and database FREE)
After=network-online.target
Wants=network-online.target
[Service]
Type=oneshot
RemainAfterExit=yes
Environment=SU=/usr/local/sbin/oracle-su
ExecStart=$init start
ExecStop=$init stop
TimeoutStartSec=600
[Install]
WantedBy=multi-user.target
X
    systemctl daemon-reload
fi
if [[ ! -d /opt/oracle/oradata/FREE ]]; then
    log "creating the database (FREE, PDB FREEPDB1; 10+ minutes)"
    printf '%s\n%s\n' "$ORACLE_PASSWORD" "$ORACLE_PASSWORD" | $init configure >/root/oracle-configure.log 2>&1 \
        || { tail -20 /root/oracle-configure.log; fail "database configuration failed"; }
fi
systemctl enable -q "$svc"
systemctl is-active -q "$svc" || systemctl start "$svc"

home=$(ls -d /opt/oracle/product/*/dbhomeFree | head -1)
cat > /etc/profile.d/oracle.sh <<X
export ORACLE_HOME=$home
export ORACLE_SID=FREE
export ORACLE_BASE=/opt/oracle
export PATH=\$PATH:\$ORACLE_HOME/bin
X
rpm -q java-21-openjdk-devel &>/dev/null || dnf -q install -y java-21-openjdk-devel
# Firewall: the listener and EM Express
if systemctl is-active -q firewalld; then
    firewall-cmd -q --permanent --add-port=1521/tcp --add-port=5500/tcp && firewall-cmd -q --reload
fi
wait_for 120 "the listener to serve FREEPDB1" bash -c "su - oracle -c 'lsnrctl status' | grep -qi '\"freepdb1\"'"
log "Oracle Database Free: $(hostname -f):1521/FREEPDB1"
