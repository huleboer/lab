# artifactory.sh - JFrog Artifactory from JFrog's apt repos (releases.jfrog.io): OSS
# without a licence, Pro with one; the JFrog CLI (jf) from the jfrog-debs repo.
#   ROLE      db: PostgreSQL (postgresql.org's apt repo; Artifactory 7.1xx refuses its
#             old built-in Derby), and with NODES (HA) an NFS export for the shared
#             filestore and an nginx load balancer in front of them; node: Artifactory
#   EDITION   oss | pro;  VERSION  Artifactory version;  PG_MAJOR  PostgreSQL major
#   DB_HOST   node: the PostgreSQL server (default: this VM)
#   HA=1      node: cluster member, NFS filestore from DB_HOST, MASTER_KEY/JOIN_KEY
#             shared by all nodes
#   DB_PASSWORD  database password;  LICENSES=1: the licence file(s) copied to /root/jfrog.lic
#   APT_SUITE JFrog's suite (their repos lag behind new Ubuntu releases)
export DEBIAN_FRONTEND=noninteractive
fqdn=$(hostname -f)

jfrog_repo() {   # jfrog_repo REPO SUITE COMPONENT
    [[ -f /etc/apt/sources.list.d/$1.list ]] && return 0
    retry 3 curl -fsSL "https://releases.jfrog.io/artifactory/api/v2/repositories/$1/keyPairs/primary/public" \
        | gpg --batch --yes --dearmor -o "/usr/share/keyrings/$1.gpg"
    echo "deb [signed-by=/usr/share/keyrings/$1.gpg] https://releases.jfrog.io/artifactory/$1 $2 $3" \
        > "/etc/apt/sources.list.d/$1.list"
    retry 3 apt-get -qq update
}
retry 3 apt-get -qq update
retry 3 apt-get -qq install -y curl gpg jq

if [[ $ROLE == db ]]; then
    if ! dpkg -s "postgresql-$PG_MAJOR" &>/dev/null; then
        log "PostgreSQL $PG_MAJOR, NFS server, nginx"
        retry 3 curl -fsSL https://www.postgresql.org/media/keys/ACCC4CF8.asc | gpg --batch --yes --dearmor -o /usr/share/keyrings/pgdg.gpg
        VERSION_CODENAME=$(. /etc/os-release; echo "$VERSION_CODENAME")
        echo "deb [signed-by=/usr/share/keyrings/pgdg.gpg] https://apt.postgresql.org/pub/repos/apt $VERSION_CODENAME-pgdg main" \
            > /etc/apt/sources.list.d/pgdg.list
        retry 3 apt-get -qq update
        retry 3 apt-get -qq install -y "postgresql-$PG_MAJOR"
    fi
    conf=/etc/postgresql/$PG_MAJOR/main
    if ! grep -q '^# mklab' $conf/pg_hba.conf; then
        sed -i "s/^#\?listen_addresses.*/listen_addresses = '*'/" $conf/postgresql.conf
        printf '# mklab\nhost artifactory artifactory 0.0.0.0/0 scram-sha-256\n' >> $conf/pg_hba.conf
        systemctl restart postgresql
    fi
    if ! su - postgres -c "psql -tAc \"select 1 from pg_roles where rolname = 'artifactory'\"" | grep -q 1; then
        log "database artifactory"
        su - postgres -c "psql -q -c \"create user artifactory with password '$DB_PASSWORD'\""
        su - postgres -c "psql -q -c \"create database artifactory with owner = artifactory encoding = 'UTF8' lc_collate = 'C.UTF-8' lc_ctype = 'C.UTF-8' template = template0\""
    fi
    if [[ -z ${NODES:-} ]]; then log "PostgreSQL ready"; exit 0; fi
    dpkg -s nginx nfs-kernel-server &>/dev/null || retry 3 apt-get -qq install -y nfs-kernel-server nginx
    install -d -m 777 /srv/filestore
    grep -q '^/srv/filestore' /etc/exports || { echo '/srv/filestore *(rw,sync,no_subtree_check,no_root_squash)' >> /etc/exports; exportfs -ra; }
    up=""; for n in $NODES; do up+="    server $n:8082;"$'\n'; done
    cat > /etc/nginx/sites-available/artifactory <<X
# mklab: load balancer for the Artifactory cluster
upstream artifactory {
$up}
server {
    listen 80 default_server;
    client_max_body_size 0;
    location / {
        proxy_pass http://artifactory;
        proxy_set_header Host \$host;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_read_timeout 900;
    }
}
X
    ln -sf /etc/nginx/sites-available/artifactory /etc/nginx/sites-enabled/artifactory
    rm -f /etc/nginx/sites-enabled/default
    systemctl reload nginx
    log "database, filestore and load balancer ready"
    exit 0
fi

# ---- Artifactory node -------------------------------------------------------------
pkg=jfrog-artifactory-$EDITION
if ! dpkg -s "$pkg" &>/dev/null; then
    log "$pkg $VERSION"
    if [[ $EDITION == pro ]]; then jfrog_repo artifactory-pro-debs "$APT_SUITE" main
    else jfrog_repo artifactory-debs "$APT_SUITE" main; fi
    retry 3 apt-get -qq install -y "$pkg=$VERSION" >/dev/null
    apt-mark hold "$pkg" >/dev/null
fi
if ! command -v jf >/dev/null; then
    log "JFrog CLI"
    jfrog_repo jfrog-debs xenial contrib
    retry 3 apt-get -qq install -y jfrog-cli-v2-jf >/dev/null
fi

var=/opt/jfrog/artifactory/var
etc=$var/etc
if [[ ${HA:-} == 1 ]]; then
    dpkg -s nfs-common &>/dev/null || retry 3 apt-get -qq install -y nfs-common
    mkdir -p /mnt/filestore
    grep -q ' /mnt/filestore ' /etc/fstab || echo "$DB_HOST:/srv/filestore /mnt/filestore nfs defaults,_netdev 0 0" >> /etc/fstab
    mountpoint -q /mnt/filestore || mount /mnt/filestore
    cat > $etc/artifactory/binarystore.xml <<'X'
<!-- mklab: the cluster's filestore on NFS (shared by all nodes) -->
<config version="2">
    <chain template="file-system"/>
    <provider id="file-system" type="file-system">
        <fileStoreDir>/mnt/filestore</fileStoreDir>
    </provider>
</config>
X
fi
# The security keys (Artifactory doesn't make them itself); HA nodes share theirs
install -d -o artifactory -g artifactory $etc/security $etc/artifactory
if [[ ! -s $etc/security/master.key ]]; then
    echo "${MASTER_KEY:-$(openssl rand -hex 32)}" > $etc/security/master.key
    echo "${JOIN_KEY:-$(openssl rand -hex 32)}" > $etc/security/join.key
    chmod 600 $etc/security/master.key $etc/security/join.key
    systemctl is-active -q artifactory && systemctl stop artifactory
fi
if ! grep -q '^# mklab' $etc/system.yaml 2>/dev/null; then
    ip=$(ip -4 route get 1.1.1.1 | awk '{for (i = 1; i < NF; i++) if ($i == "src") print $(i + 1)}')
    {
        echo "# mklab: written once by the lab; yours to change (then: systemctl restart artifactory)"
        echo 'configVersion: 1'
        echo 'shared:'
        echo '  node:'
        echo "    id: $(hostname -s)"
        echo "    ip: $ip"
        [[ ${HA:-} == 1 ]] && echo '    haEnabled: true'
        echo '  database:'
        echo '    type: postgresql'
        echo '    driver: org.postgresql.Driver'
        echo "    url: jdbc:postgresql://${DB_HOST:-localhost}:5432/artifactory"
        echo '    username: artifactory'
        echo "    password: $DB_PASSWORD"
    } > $etc/system.yaml
    chown artifactory:artifactory $etc/system.yaml; chmod 640 $etc/system.yaml
fi
if [[ ${LICENSES:-} == 1 && -f /root/jfrog.lic ]]; then
    f=$etc/artifactory/artifactory.lic
    [[ ${HA:-} == 1 ]] && f=$etc/artifactory/artifactory.cluster.license
    cmp -s /root/jfrog.lic "$f" || { install -o artifactory -g artifactory -m 640 /root/jfrog.lic "$f"; log "licence(s) in $(basename "$f")"; }
fi
chown -R artifactory:artifactory $etc
systemctl enable -q artifactory
systemctl is-active -q artifactory || systemctl start artifactory
wait_for 900 "Artifactory" curl -fsS http://localhost:8082/artifactory/api/system/ping
log "Artifactory $EDITION: http://$fqdn:8082/ (admin/password at first login)"
