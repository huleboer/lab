# backstage.sh - a Backstage app to develop in, made with @backstage/create-app, run
# by systemd in dev mode (frontend :3000, backend :7007).
#   BACKSTAGE_CREATE_APP_VERSION  e.g. 0.9.4
#   NODE_MAJOR                    Node.js from NodeSource's apt repo, e.g. 24 (Backstage
#                                 wants an active LTS; Ubuntu's is older)
#   LAB_USER                      owns ~/backstage and runs it
export DEBIAN_FRONTEND=noninteractive
retry 3 apt-get -qq update
retry 3 apt-get -qq install -y git build-essential python3 curl gpg
if [[ ! -f /etc/apt/sources.list.d/nodesource.list ]]; then
    log "Node.js $NODE_MAJOR (deb.nodesource.com)"
    retry 3 curl -fsSL https://deb.nodesource.com/gpgkey/nodesource-repo.gpg.key \
        | gpg --batch --yes --dearmor -o /usr/share/keyrings/nodesource.gpg
    echo "deb [signed-by=/usr/share/keyrings/nodesource.gpg] https://deb.nodesource.com/node_$NODE_MAJOR.x nodistro main" \
        > /etc/apt/sources.list.d/nodesource.list
    printf 'Package: nodejs\nPin: origin deb.nodesource.com\nPin-Priority: 600\n' > /etc/apt/preferences.d/nodesource
    retry 3 apt-get -qq update
fi
retry 3 apt-get -qq install -y nodejs
[[ $(node -p 'process.versions.node.split(".")[0]') == "$NODE_MAJOR" ]] || fail "node is $(node -v), not $NODE_MAJOR"
# yarn comes from corepack (bundled with Node up to 24, a package after that)
command -v corepack >/dev/null || retry 3 npm install -g --silent corepack
for l in /usr/bin/yarn /usr/bin/yarnpkg /usr/bin/pnpm /usr/bin/pnpx; do  # links to an old node
    [[ -L $l && ! -e $l ]] && rm -f "$l"
done
corepack enable

home=$(getent passwd "$LAB_USER" | cut -d: -f6)
app=$home/backstage
as_user() { sudo -iu "$LAB_USER" bash -c "$*"; }
if [[ ! -f $app/package.json ]]; then
    log "create-app $BACKSTAGE_CREATE_APP_VERSION in $app (yarn install: 5-15 minutes)"
    rm -rf "$app"
    as_user "cd ~ && echo backstage | COREPACK_ENABLE_DOWNLOAD_PROMPT=0 npx -y @backstage/create-app@$BACKSTAGE_CREATE_APP_VERSION --path backstage" \
        > /tmp/create-app.log 2>&1 || { tail -30 /tmp/create-app.log; fail "create-app failed (log /tmp/create-app.log)"; }
fi

fqdn=$(hostname -f)
if [[ ! -f $app/app-config.local.yaml ]]; then
    cat > "$app/app-config.local.yaml" <<X
# mklab: reach the dev servers from outside the VM (git-ignored by create-app)
app:
  baseUrl: http://$fqdn:3000
  listen:
    host: 0.0.0.0
backend:
  baseUrl: http://$fqdn:7007
  listen:
    host: 0.0.0.0
  cors:
    origin: http://$fqdn:3000
X
    chown "$LAB_USER:" "$app/app-config.local.yaml"
fi

cat > /etc/systemd/system/backstage.service <<X
[Unit]
Description=Backstage app in $app (yarn start, dev mode)
After=network-online.target
[Service]
User=$LAB_USER
WorkingDirectory=$app
Environment=COREPACK_ENABLE_DOWNLOAD_PROMPT=0 BROWSER=none
ExecStart=/usr/bin/env yarn start
Restart=on-failure
[Install]
WantedBy=multi-user.target
X
systemctl daemon-reload
systemctl enable -q --now backstage
wait_for 900 "the Backstage backend" curl -sf http://localhost:7007/.backstage/health/v1/readiness
wait_for 300 "the Backstage frontend" curl -sf http://localhost:3000/
log "Backstage: http://$fqdn:3000/ (systemctl stop backstage to run 'yarn start' yourself)"
