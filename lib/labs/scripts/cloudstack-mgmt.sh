# cloudstack-mgmt.sh - Apache CloudStack's management server, with MySQL and NFS storage on the same VM.
#   CLOUDSTACK_VERSION       the repo, e.g. 4.23
#   CMK_VERSION CMK_SHA256   CloudMonkey (cmk), the CLI
#   LAB_NET                  may mount the NFS shares, and be a source for templates and ISOs
#   LAB_USER                 gets a cmk that is logged in
export DEBIAN_FRONTEND=noninteractive NEEDRESTART_SUSPEND=1
api=http://localhost:8080/client/api

if [[ ! -s /etc/apt/sources.list.d/cloudstack.sources ]]; then
    log "CloudStack $CLOUDSTACK_VERSION apt repo"
    retry 3 curl -fsSL -o /etc/apt/keyrings/cloudstack.asc https://download.cloudstack.org/release.asc
    cat > /etc/apt/sources.list.d/cloudstack.sources <<X
Types: deb
URIs: https://download.cloudstack.org/ubuntu
Suites: $(. /etc/os-release; echo "$VERSION_CODENAME")
Components: $CLOUDSTACK_VERSION
Signed-By: /etc/apt/keyrings/cloudstack.asc
X
fi
log "MySQL, NFS, chrony"
retry 3 apt-get -qq update
retry 3 apt-get -qq install -y chrony mysql-server nfs-kernel-server jq >/dev/null
if [[ ! -f /etc/mysql/conf.d/cloudstack.cnf ]]; then
    cat > /etc/mysql/conf.d/cloudstack.cnf <<X
[mysqld]
server_id=1
innodb_rollback_on_timeout=1
innodb_lock_wait_timeout=600
max_connections=350
log_bin=mysql-bin
binlog_format=ROW
binlog_expire_logs_seconds=86400
X
    systemctl restart mysql
fi
mkdir -p /export/primary /export/secondary
line="/export  $LAB_NET(rw,async,no_root_squash,no_subtree_check)"
grep -qxF "$line" /etc/exports || { echo "$line" >> /etc/exports; exportfs -ra; }

if ! dpkg -s cloudstack-management 2>/dev/null | grep -q '^Status: install ok installed'; then
    log "cloudstack-management (a download of 1.8 GB)"
    retry 3 apt-get -qq install -y cloudstack-management >/dev/null
    apt-get clean
fi

secret() { [[ -s $1 ]] || (umask 077; openssl rand -hex 12 > "$1"); cat "$1"; }
if ! mysql -N -e 'SELECT 1 FROM cloud.version LIMIT 1' 2>/dev/null | grep -q 1; then
    log "databases"
    db=$(secret /root/cloudstack-db-password)
    # The root user of MySQL logs in through the socket, without a password: make the user and databases here
    mysql <<X
CREATE DATABASE IF NOT EXISTS cloud; CREATE DATABASE IF NOT EXISTS cloud_usage;
CREATE USER IF NOT EXISTS cloud@localhost IDENTIFIED BY '$db';
CREATE USER IF NOT EXISTS cloud@'%' IDENTIFIED BY '$db';
GRANT ALL ON cloud.* TO cloud@localhost; GRANT ALL ON cloud.* TO cloud@'%';
GRANT ALL ON cloud_usage.* TO cloud@localhost; GRANT ALL ON cloud_usage.* TO cloud@'%';
GRANT PROCESS ON *.* TO cloud@localhost; GRANT PROCESS ON *.* TO cloud@'%';
X
    cloudstack-setup-databases "cloud:$db@localhost" --schema-only \
        -m "$(secret /root/cloudstack-management-key)" -k "$(secret /root/cloudstack-database-key)" \
        -i "$(hostname -I | awk '{print $1}')"
fi
# MySQL 8.4 only takes a password over TLS or encrypted with its public key, and CloudStack uses neither by
# default: it then gets in only while MySQL has the password cached, so not after a restart of MySQL
props=/etc/cloudstack/management/db.properties
if ! grep -q '^db.cloud.url.params=.*allowPublicKeyRetrieval' $props; then
    sed -i -E 's/^(db\.(cloud|usage)\.url\.params=)/\1allowPublicKeyRetrieval=true\&/' $props
    if systemctl is-active -q cloudstack-management; then systemctl restart cloudstack-management; fi
fi
if ! systemctl is-active -q cloudstack-management; then
    log "cloudstack-setup-management"
    cloudstack-setup-management
fi
answers() { [[ $(curl -s -o /dev/null -w '%{http_code}' "$api?command=listZones") == 401 ]]; }
log "waiting for the management server (the first start fills the database)"
wait_for 900 "the CloudStack API" answers

if [[ $(cmk version 2>/dev/null) != *"$CMK_VERSION"* ]]; then
    log "cmk $CMK_VERSION"
    [[ $(uname -m) == x86_64 ]] || fail "no cmk checksum for $(uname -m): set CMK_SHA256"
    d=$(mktemp -d)
    fetch "https://github.com/apache/cloudstack-cloudmonkey/releases/download/$CMK_VERSION/cmk.linux.x86-64" "$d/cmk"
    echo "$CMK_SHA256  $d/cmk" | sha256sum -c --quiet || fail "checksum mismatch for cmk"
    install -m 755 "$d/cmk" /usr/local/bin/cmk
    rm -rf "$d"
fi

# A new CloudStack has admin/password: give it a password of its own
login() {
    curl -s -c "$1" "$api" --data-urlencode command=login --data-urlencode username=admin \
        --data-urlencode "password=$2" --data-urlencode domain=/ --data-urlencode response=json \
        | jq -er '.loginresponse.sessionkey' 2>/dev/null
}
password=$(secret /root/cloudstack-admin-password)
jar=$(mktemp)
if ! login "$jar" "$password" >/dev/null; then
    log "admin password"
    key=$(login "$jar" password) || fail "can't log in as admin, neither with /root/cloudstack-admin-password nor the default"
    id=$(curl -s -b "$jar" -G "$api" --data-urlencode "sessionkey=$key" -d command=listUsers -d username=admin -d response=json \
        | jq -er '.listusersresponse.user[0].id') || fail "can't find the admin user"
    curl -s -b "$jar" "$api" --data-urlencode "sessionkey=$key" -d command=updateUser -d "id=$id" -d response=json \
        -d currentpassword=password --data-urlencode "password=$password" | jq -e '.updateuserresponse.user' >/dev/null \
        || fail "couldn't change the admin password"
fi
rm -f "$jar"

cmk_setup() {     # as the user whose ~/.cmk it is
    cmk set url "$api"; cmk set username admin; cmk set password "$1"; cmk set domain /; cmk set output json; cmk sync
}
export -f cmk_setup; export api
cmk_setup "$password" >/dev/null
if id "$LAB_USER" &>/dev/null; then
    runuser -u "$LAB_USER" -- env HOME="$(getent passwd "$LAB_USER" | cut -d: -f6)" bash -c 'cmk_setup "$1"' _ "$password" >/dev/null
fi
# Templates and ISOs may come from a web server in the lab
cmk update configuration name=secstorage.allowed.internal.sites value="$LAB_NET" >/dev/null
[[ -s /var/lib/cloudstack/management/.ssh/id_rsa.pub ]] || fail "the management server has made no SSH key"
log "$(dpkg-query -W cloudstack-management | tr '\t' ' '), http://$(hostname -I | awk '{print $1}'):8080/client/"
