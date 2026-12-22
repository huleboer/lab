# splunk.sh - Splunk Enterprise or the Universal Forwarder, from Splunk's release .deb
# (checked against its .sha512). Splunk Enterprise starts with its 60-day trial licence.
#   ROLE     server: Splunk Enterprise (indexer, search head, deployment server),
#            receiving on :9997, index "linux", a deployment app for the forwarders;
#            forwarder: Universal Forwarder, a deployment client of SERVER
#   VERSION BUILD  the release (e.g. 10.4.0 f798d4d49089)
#   SERVER   forwarder: the Splunk server's name
#   BOTS=1   server: also the Boss of the SOC v3 dataset (index botsv3)
# The admin password is in /root/splunk-admin-password. Apps (.tgz/.spl) put in
# /root/splunk-apps/ are installed on the server.
export DEBIAN_FRONTEND=noninteractive
if [[ $ROLE == server ]]; then
    home=/opt/splunk pkgname=splunk url=products/splunk/releases svc=Splunkd user=splunk
else
    home=/opt/splunkforwarder pkgname=splunkforwarder url=products/universalforwarder/releases svc=SplunkForwarder user=splunkfwd
fi
deb=$pkgname-$VERSION-$BUILD-linux-amd64.deb
pwfile=/root/splunk-admin-password

if ! dpkg -s $pkgname &>/dev/null; then
    log "$pkgname $VERSION"
    retry 3 apt-get -qq update
    retry 3 apt-get -qq install -y curl jq
    d=$(mktemp -d)
    fetch "https://download.splunk.com/$url/$VERSION/linux/$deb" "$d/$deb"
    want=$(curl -fsSL "https://download.splunk.com/$url/$VERSION/linux/$deb.sha512" | awk '{print $NF}')
    [[ -n $want && $(sha512sum "$d/$deb" | cut -d' ' -f1) == "$want" ]] || fail "checksum mismatch for $deb"
    retry 3 apt-get -qq install -y "$d/$deb"
    rm -rf "$d"
fi

if [[ ! -f $home/etc/passwd ]]; then
    [[ -s $pwfile ]] || { openssl rand -base64 15 | tr -d '/+=' > $pwfile; chmod 600 $pwfile; }
    printf '[user_info]\nUSERNAME = admin\nPASSWORD = %s\n' "$(cat $pwfile)" > $home/etc/system/local/user-seed.conf
    chown $user: $home/etc/system/local/user-seed.conf
fi
if [[ $ROLE == forwarder ]]; then
    ldir=$home/etc/system/local
    printf '[deployment-client]\n\n[target-broker:deploymentServer]\ntargetUri = %s:8089\n' "$SERVER" > $ldir/deploymentclient.conf
    printf '[tcpout]\ndefaultGroup = lab\n\n[tcpout:lab]\nserver = %s:9997\n' "$SERVER" > $ldir/outputs.conf
    chown $user: $ldir/*.conf
    usermod -aG adm $user        # to read /var/log/syslog and auth.log
fi
if [[ ! -f /etc/systemd/system/$svc.service ]]; then
    $home/bin/splunk enable boot-start -systemd-managed 1 -user $user \
        --accept-license --answer-yes --no-prompt >/dev/null
fi
systemctl enable -q $svc
systemctl is-active -q $svc || systemctl start $svc

if [[ $ROLE == forwarder ]]; then      # (no management port on a forwarder by default)
    wait_for 300 "the forwarder to connect to $SERVER" grep -q "Connected to idx=" $home/var/log/splunk/splunkd.log
    log "Universal Forwarder -> $SERVER (deployment client, :9997)"; exit 0
fi

wait_for 300 "splunkd" curl -fsSk -o /dev/null https://localhost:8089/services/server/info -u "admin:$(cat $pwfile)"

# ---- Server: receiving, index, deployment server --------------------------------
ldir=$home/etc/system/local
changed=""
if ! grep -q 'splunktcp://9997' $ldir/inputs.conf 2>/dev/null; then
    printf '\n[splunktcp://9997]\ndisabled = 0\n' >> $ldir/inputs.conf; changed=1
fi
if ! grep -q '^\[linux\]' $ldir/indexes.conf 2>/dev/null; then
    printf '[linux]\nhomePath = $SPLUNK_DB/linux/db\ncoldPath = $SPLUNK_DB/linux/colddb\nthawedPath = $SPLUNK_DB/linux/thaweddb\n' \
        >> $ldir/indexes.conf; changed=1
fi
app=$home/etc/deployment-apps/lab_linux_inputs/local
if [[ ! -f $app/inputs.conf ]]; then
    mkdir -p $app
    cat > $app/inputs.conf <<'X'
# mklab: sent to the forwarders by the deployment server (serverclass "linux")
[monitor:///var/log/syslog]
index = linux
sourcetype = syslog
[monitor:///var/log/auth.log]
index = linux
sourcetype = linux_secure
X
    cat > $ldir/serverclass.conf <<'X'
[serverClass:linux]
whitelist.0 = *
[serverClass:linux:app:lab_linux_inputs]
restartSplunkd = true
stateOnClient = enabled
X
    chown -R $user: $home/etc/deployment-apps $ldir; changed=1
fi
if [[ ${BOTS:-} == 1 && ! -d $home/etc/apps/botsv3_data_set ]]; then
    log "Boss of the SOC v3 dataset (335 MB)"
    fetch https://botsdataset.s3.amazonaws.com/botsv3/botsv3_data_set.tgz /root/botsv3_data_set.tgz
    tar -xzf /root/botsv3_data_set.tgz -C $home/etc/apps && rm -f /root/botsv3_data_set.tgz
    chown -R $user: $home/etc/apps/botsv3_data_set; changed=1
fi
for f in /root/splunk-apps/*.tgz /root/splunk-apps/*.tar.gz /root/splunk-apps/*.spl; do
    [[ -f $f ]] || continue
    name=$(tar -tzf "$f" | awk -F/ 'NR == 1 {print $1}')
    [[ -d $home/etc/apps/$name ]] && continue
    log "app $name ($(basename "$f"))"
    $home/bin/splunk install app "$f" -auth "admin:$(cat $pwfile)" >/dev/null; changed=1
done
if [[ -n $changed ]]; then
    systemctl restart $svc
    wait_for 300 "splunkd" curl -fsSk -o /dev/null https://localhost:8089/services/server/info -u "admin:$(cat $pwfile)"
fi
wait_for 120 "Splunk Web" curl -fsS -o /dev/null http://localhost:8000/en-US/account/login
log "Splunk Enterprise: http://$(hostname -f):8000/ (admin), receiving on :9997"
