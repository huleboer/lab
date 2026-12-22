# gitlab.sh - GitLab EE (Omnibus, packages.gitlab.com; without a licence it is the Free
# tier) and GitLab Runner with the Docker executor.
#   ROLE      server: GitLab; the root password in /root/gitlab-root-password, a runner
#             authentication token for an instance runner in /root/runner.token;
#             runner: gitlab-runner registered with TOKEN at URL
#   VERSION   gitlab-ee version (e.g. 19.6.3); RUNNER_VERSION: gitlab-runner version
#   LICENSE=1 server: activate the licence copied to /root/gitlab.gitlab-license
export DEBIAN_FRONTEND=noninteractive
fqdn=$(hostname -f)

repo() {   # repo NAME: GitLab's apt repo for gitlab-ee or gitlab-runner
    [[ -f /etc/apt/sources.list.d/$1.list ]] && return 0
    retry 3 apt-get -qq update
    retry 3 apt-get -qq install -y curl gpg jq ca-certificates
    retry 3 curl -fsSL "https://packages.gitlab.com/${2:-gitlab}/$1/gpgkey" | gpg --batch --yes --dearmor -o "/usr/share/keyrings/$1.gpg"
    VERSION_CODENAME=$(. /etc/os-release; echo "$VERSION_CODENAME")
    echo "deb [signed-by=/usr/share/keyrings/$1.gpg] https://packages.gitlab.com/${2:-gitlab}/$1/ubuntu/ $VERSION_CODENAME main" \
        > "/etc/apt/sources.list.d/$1.list"
    retry 3 apt-get -qq update
}

if [[ $ROLE == runner ]]; then
    if ! dpkg -s gitlab-runner &>/dev/null; then
        log "gitlab-runner $RUNNER_VERSION and Docker"
        repo gitlab-runner runner
        retry 3 apt-get -qq install -y docker.io "gitlab-runner=$RUNNER_VERSION" "gitlab-runner-helper-images=$RUNNER_VERSION"
        apt-mark hold gitlab-runner gitlab-runner-helper-images >/dev/null
    fi
    if ! grep -q '^\[\[runners\]\]' /etc/gitlab-runner/config.toml 2>/dev/null; then
        log "registering with $URL"
        retry 3 gitlab-runner register --non-interactive --url "$URL" --token "$TOKEN" \
            --executor docker --docker-image alpine:latest --description "$(hostname -s)" >/dev/null
    fi
    systemctl enable -q --now gitlab-runner
    log "runner registered (docker executor)"
    exit 0
fi

# ---- Server -------------------------------------------------------------------
if ! dpkg -s gitlab-ee &>/dev/null; then
    repo gitlab-ee
    [[ -s /root/gitlab-root-password ]] || { openssl rand -base64 18 | tr -d '/+=' > /root/gitlab-root-password; chmod 600 /root/gitlab-root-password; }
    log "gitlab-ee $VERSION (takes a while)"
    GITLAB_ROOT_PASSWORD=$(cat /root/gitlab-root-password) EXTERNAL_URL="http://$fqdn" \
        retry 2 apt-get -qq install -y "gitlab-ee=$VERSION-ee.0" >/dev/null
    apt-mark hold gitlab-ee >/dev/null
fi
gitlab-ctl status &>/dev/null || gitlab-ctl reconfigure >/dev/null
wait_for 600 "GitLab" curl -fsS -o /dev/null "http://localhost/users/sign_in"

if [[ ${LICENSE:-} == 1 && -f /root/gitlab.gitlab-license ]]; then
    gitlab-rails runner '
        f = "/root/gitlab.gitlab-license"
        unless License.current&.data == File.read(f).strip
          License.create!(data: File.read(f).strip)
          puts "licence activated"
        end' | sed "s/^/[$(hostname -s)] /"
fi

if [[ ! -s /root/runner.token ]]; then
    log "instance runner token"
    gitlab-rails runner '
        r = Ci::Runners::CreateRunnerService.new(user: User.find_by_username("root"),
              params: { runner_type: "instance_type", description: "lab runner", run_untagged: true }).execute
        raise r.message unless r.success?
        print r.payload[:runner].token' > /root/runner.token
    chmod 600 /root/runner.token
fi
log "GitLab: http://$fqdn/ (root)"
