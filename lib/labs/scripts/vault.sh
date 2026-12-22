# vault.sh - HashiCorp Vault (apt.releases.hashicorp.com) or OpenBao (its release .deb)
# with TLS from a lab CA, Raft storage and transit auto-unseal.
#   PRODUCT    vault | vault-enterprise | openbao
#   ROLE       ca: make the lab CA (/etc/lab-ca); unseal: a one-node server that
#              unseals the others (transit), unsealing itself from a key kept on it;
#              node: a member of a Raft cluster
#   CA_CRT CA_KEY  the lab CA (PEM), to sign this node's certificate
#   CLUSTER    node: cluster name; LEADERS: the cluster's nodes (FQDNs) for retry_join
#   INIT=1     node: initialize the cluster here (recovery keys and root token in
#              /root/<bin>-init.json)
#   UNSEAL_ADDR UNSEAL_TOKEN  node: the unseal server and a token for its transit key
#   TRANSIT_KEYS  unseal: transit keys to make, a token each in /root/transit-<key>.token
#   VERSION    package version (vault) or release (openbao); LICENSE: Vault Enterprise
export DEBIAN_FRONTEND=noninteractive
fqdn=$(hostname -f) short=$(hostname -s)

if [[ $ROLE == ca ]]; then
    install -d -m 700 /etc/lab-ca
    if [[ ! -f /etc/lab-ca/ca.crt ]]; then
        log "lab CA"
        openssl req -x509 -newkey rsa:3072 -nodes -days 3650 -subj "/CN=Lab CA $(hostname -d)" \
            -keyout /etc/lab-ca/ca.key -out /etc/lab-ca/ca.crt 2>/dev/null
        chmod 600 /etc/lab-ca/ca.key
    fi
    exit 0
fi

case $PRODUCT in
    openbao) bin=bao svc=openbao etc=/etc/openbao cfg=/etc/openbao/openbao.hcl env=/etc/openbao/openbao.env
             opt=/opt/openbao user=openbao ep=BAO ;;
    *)       bin=vault svc=vault etc=/etc/vault.d cfg=/etc/vault.d/vault.hcl env=/etc/vault.d/vault.env
             opt=/opt/vault user=vault ep=VAULT ;;
esac

# ---- Package ------------------------------------------------------------------
if ! command -v $bin >/dev/null; then
    retry 3 apt-get -qq update
    retry 3 apt-get -qq install -y curl gpg jq
    if [[ $PRODUCT == openbao ]]; then
        log "OpenBao $VERSION (release .deb)"
        d=$(mktemp -d)
        fetch "https://github.com/openbao/openbao/releases/download/v$VERSION/openbao_${VERSION}_linux_amd64.deb" \
            "$d/openbao_${VERSION}_linux_amd64.deb" \
            "https://github.com/openbao/openbao/releases/download/v$VERSION/checksums.txt"
        retry 3 apt-get -qq install -y "$d/openbao_${VERSION}_linux_amd64.deb"
        rm -rf "$d"
    else
        log "$PRODUCT $VERSION (HashiCorp apt repo)"
        retry 3 curl -fsSL https://apt.releases.hashicorp.com/gpg | gpg --batch --yes --dearmor -o /usr/share/keyrings/hashicorp.gpg
        VERSION_CODENAME=$(. /etc/os-release; echo "$VERSION_CODENAME")
        echo "deb [signed-by=/usr/share/keyrings/hashicorp.gpg] https://apt.releases.hashicorp.com $VERSION_CODENAME main" \
            > /etc/apt/sources.list.d/hashicorp.list
        retry 3 apt-get -qq update
        v=$(apt-cache madison "$PRODUCT" | awk -v v="$VERSION" '$3 ~ "^"v && !f {print $3; f = 1}')
        [[ -n $v ]] || fail "no $PRODUCT $VERSION in the HashiCorp repo"
        retry 3 apt-get -qq install -y "$PRODUCT=$v"
        apt-mark hold "$PRODUCT" >/dev/null
    fi
    systemctl stop $svc 2>/dev/null || true
fi

# ---- TLS: this node's certificate from the lab CA -------------------------------
install -d -o $user -g $user -m 750 $opt/tls $opt/data
printf '%s\n' "$CA_CRT" > $opt/tls/ca.crt
if [[ ! -f /usr/local/share/ca-certificates/lab-ca.crt ]] || ! cmp -s $opt/tls/ca.crt /usr/local/share/ca-certificates/lab-ca.crt; then
    cp $opt/tls/ca.crt /usr/local/share/ca-certificates/lab-ca.crt
    update-ca-certificates >/dev/null
fi
if ! openssl verify -CAfile $opt/tls/ca.crt $opt/tls/tls.crt &>/dev/null \
   || ! openssl x509 -in $opt/tls/tls.crt -noout -ext subjectAltName | grep -q "DNS:$fqdn"; then
    log "TLS certificate for $fqdn"
    d=$(mktemp -d)
    printf '%s\n' "$CA_KEY" > "$d/ca.key"
    ip=$(ip -4 route get 1.1.1.1 | awk '{for (i = 1; i < NF; i++) if ($i == "src") print $(i + 1)}')
    openssl req -newkey rsa:2048 -nodes -subj "/CN=$fqdn" -keyout $opt/tls/tls.key -out "$d/req.csr" 2>/dev/null
    printf 'subjectAltName=DNS:%s,DNS:%s,DNS:localhost,IP:%s,IP:127.0.0.1\nextendedKeyUsage=serverAuth,clientAuth\n' \
        "$fqdn" "$short" "$ip" > "$d/ext"
    openssl x509 -req -in "$d/req.csr" -CA $opt/tls/ca.crt -CAkey "$d/ca.key" -CAcreateserial \
        -days 825 -extfile "$d/ext" -out $opt/tls/tls.crt 2>/dev/null
    rm -rf "$d"
    chown $user:$user $opt/tls/tls.crt $opt/tls/tls.key; chmod 640 $opt/tls/tls.key
    systemctl is-active -q $svc && systemctl restart $svc
fi

# The CLI on this machine talks to the local server
cat > /etc/profile.d/lab-$bin.sh <<X
export ${ep}_ADDR=https://$fqdn:8200
export ${ep}_CACERT=$opt/tls/ca.crt
X
export ${ep}_ADDR=https://$fqdn:8200 ${ep}_CACERT=$opt/tls/ca.crt

if [[ -n ${LICENSE:-} && $PRODUCT == vault-enterprise ]]; then
    grep -q '^VAULT_LICENSE=' $env 2>/dev/null || { echo "VAULT_LICENSE=$LICENSE" >> $env; chmod 640 $env; }
fi

status() { $bin status -format=json 2>/dev/null; }    # exits 2 when sealed

# ---- Config -------------------------------------------------------------------
if ! grep -q '^# mklab' $cfg 2>/dev/null; then
    log "config $cfg ($ROLE)"
    {
        echo "# mklab: written once by the lab; yours to change (then: systemctl restart $svc)"
        echo 'ui            = true'
        echo "cluster_name  = \"${CLUSTER:-unseal}\""
        echo "api_addr      = \"https://$fqdn:8200\""
        echo "cluster_addr  = \"https://$fqdn:8201\""
        echo 'disable_mlock = true     # Raft storage: recommended'
        echo
        echo 'storage "raft" {'
        echo "  path    = \"$opt/data\""
        echo "  node_id = \"$short\""
        for l in ${LEADERS:-}; do
            [[ $l == "$fqdn" ]] && continue
            printf '  retry_join {\n    leader_api_addr     = "https://%s:8200"\n    leader_ca_cert_file = "%s/tls/ca.crt"\n  }\n' "$l" "$opt"
        done
        echo '}'
        echo
        echo 'listener "tcp" {'
        echo '  address         = "0.0.0.0:8200"'
        echo '  cluster_address = "0.0.0.0:8201"'
        echo "  tls_cert_file   = \"$opt/tls/tls.crt\""
        echo "  tls_key_file    = \"$opt/tls/tls.key\""
        echo '  telemetry { unauthenticated_metrics_access = true }'
        echo '}'
        if [[ $ROLE == node ]]; then
            echo
            echo 'seal "transit" {'
            echo "  address     = \"$UNSEAL_ADDR\""
            echo "  token       = \"$UNSEAL_TOKEN\""
            echo "  key_name    = \"autounseal-$CLUSTER\""
            echo '  mount_path  = "transit/"'
            echo "  tls_ca_cert = \"$opt/tls/ca.crt\""
            echo '}'
        fi
        echo
        echo 'telemetry {'
        echo '  prometheus_retention_time = "30s"'
        echo '  disable_hostname          = true'
        echo '}'
    } > $cfg
    chown $user:$user $cfg; chmod 640 $cfg
fi
systemctl enable -q $svc
systemctl is-active -q $svc || systemctl start $svc
wait_for 60 "$svc to listen" bash -c "$bin status &>/dev/null; [[ \$? -le 2 ]]"   # 2: sealed

# ---- Unseal server: Shamir with one key share, unsealed from a file at boot -----
if [[ $ROLE == unseal ]]; then
    keys=/root/$bin-init.json
    if [[ $(status | jq -r .initialized) != true ]]; then
        log "initialize (1 key share)"
        $bin operator init -key-shares=1 -key-threshold=1 -format=json > $keys
        chmod 600 $keys
    fi
    cat > /usr/local/sbin/lab-unseal <<X
#!/bin/bash
# Unseal this transit server with the key in $keys (a lab shortcut: in real life
# someone types the key shares in)
export ${ep}_ADDR=https://$fqdn:8200 ${ep}_CACERT=$opt/tls/ca.crt
for i in \$(seq 60); do
    s=\$($bin status -format=json 2>/dev/null); [[ -n \$s ]] && break; sleep 2
done
[[ \$(jq -r .sealed <<<"\$s") == true ]] || exit 0
$bin operator unseal "\$(jq -r '.unseal_keys_b64[0]' $keys)" >/dev/null
X
    chmod 700 /usr/local/sbin/lab-unseal
    cat > /etc/systemd/system/lab-unseal.service <<X
[Unit]
Description=Unseal the lab's transit $bin server
After=$svc.service
Requires=$svc.service
[Service]
Type=oneshot
ExecStart=/usr/local/sbin/lab-unseal
[Install]
WantedBy=multi-user.target
X
    systemctl daemon-reload; systemctl enable -q lab-unseal
    /usr/local/sbin/lab-unseal
    export ${ep}_TOKEN=$(jq -r .root_token $keys)
    $bin secrets list -format=json | jq -e '."transit/"' >/dev/null || $bin secrets enable transit >/dev/null
    for k in $TRANSIT_KEYS; do
        $bin read -format=json transit/keys/autounseal-$k &>/dev/null || $bin write -f transit/keys/autounseal-$k >/dev/null
        printf 'path "transit/encrypt/autounseal-%s" { capabilities = ["update"] }\npath "transit/decrypt/autounseal-%s" { capabilities = ["update"] }\n' "$k" "$k" \
            | $bin policy write autounseal-$k - >/dev/null
        if [[ ! -s /root/transit-$k.token ]]; then
            log "transit key and token for cluster $k"
            $bin token create -orphan -period=24h -policy=autounseal-$k -display-name="autounseal-$k" -format=json \
                | jq -r .auth.client_token > /root/transit-$k.token
            chmod 600 /root/transit-$k.token
        fi
    done
    exit 0
fi

# ---- Cluster node ---------------------------------------------------------------
if [[ ${INIT:-} == 1 && $(status | jq -r .initialized) != true ]]; then
    log "initialize cluster $CLUSTER (5 recovery keys, threshold 3)"
    $bin operator init -recovery-shares=5 -recovery-threshold=3 -format=json > /root/$bin-init.json
    chmod 600 /root/$bin-init.json
fi
wait_for 300 "$short to be unsealed (transit, Raft join)" bash -c "[[ \$($bin status -format=json 2>/dev/null | jq -r .sealed) == false ]]"
log "$CLUSTER: $short unsealed"
