#!/bin/bash
# verify.sh - read-only checker for the containers course (docs/courses/containers/). Starts nothing
# and changes nothing. An exercise you haven't done, or have cleaned up again, is a FAIL.
#   mklab ssh containers box1 'bash -s' < docs/courses/containers/verify.sh
pass=0 fail=0
ok() { # LABEL SHELL-COMMAND
    if bash -c "$2" >/dev/null 2>&1; then printf 'PASS  %s\n' "$1"; pass=$((pass + 1))
    else printf 'FAIL  %s\n' "$1"; fail=$((fail + 1)); fi
}
head_() { printf '\n%s\n' "$1"; }
cd "$HOME/containers" 2>/dev/null || { echo "no ~/containers: run this on box1, as your own user"; exit 1; }
export CRT=$HOME/registry/certs/tls.crt
img() { echo "docker inspect -f '$2' $1"; }

head_ "The lab"
ok "docker answers"                         "docker version"
ok "podman runs without root"               "podman info -f '{{.Host.Security.Rootless}}' | grep -q true"
ok "box2 can be reached"                    "ping -c1 -W1 box2"

head_ "3-4. Images"
ok "visits:1.1 is built"                    "docker inspect visits:1.1"
ok "  runs as a number that isn't root"     "$(img visits:1.1 '{{.Config.User}}') | grep -qE '^[1-9][0-9]*'"
ok "  has a health check"                   "$(img visits:1.1 '{{.Config.Healthcheck.Test}}') | grep -q ."
ok "  handles SIGTERM"                      "grep -q SIGTERM visits/app.py"
ok "  packages before code (cache)"         "awk '/requirements/{r=NR} /COPY.*app.py|COPY \. /{a=NR} END{exit !(r && a && r<a)}' visits/Containerfile"
ok "visits has a .dockerignore"             "test -s visits/.dockerignore"
ok "tiny:1.0 is under 15 MB"                "docker save tiny:1.0 | wc -c | awk '{exit !(\$1 < 15000000)}'"
ok "podman has visits:1.1 too"              "podman image exists localhost/visits:1.1"
ok "hog is built"                           "docker inspect hog"

head_ "8. Registry"
ok "TLS, with the name box1 in it"          "openssl x509 -in \$CRT -noout -ext subjectAltName | grep -q DNS:box1"
ok "answers with a trusted certificate"     "curl -s --cacert \$CRT -o /dev/null https://box1:5000/v2/"
ok "refuses without a login"                "test \$(curl -s --cacert \$CRT -o /dev/null -w '%{http_code}' https://box1:5000/v2/_catalog) = 401"
ok "docker trusts it"                       "test -s /etc/docker/certs.d/box1:5000/ca.crt"
ok "podman trusts it"                       "test -s /etc/containers/certs.d/box1:5000/ca.crt || test -s ~/.config/containers/certs.d/box1:5000/ca.crt"
ok "visits has been pushed"                 "docker inspect -f '{{.RepoDigests}}' box1:5000/team/visits:1.1 | grep -q box1:5000"

head_ "10. Compose (stack)"
ok "the file is valid"                      "cd stack && docker compose config -q"
ok "  only the proxy has a port"            "cd stack && test \$(docker compose config --format json | jq '[.services[] | select(.ports)] | length') = 1"
ok "  everything has a memory limit"        "cd stack && docker compose config --format json | jq -e 'all(.services[]; .mem_limit or .deploy.resources.limits.memory)'"
ok "  waits until the database is healthy"  "cd stack && docker compose config --format json | jq -e '[.services[].depends_on[]?.condition] | index(\"service_healthy\")'"
ok "  proxy and database share no network"  "cd stack && docker compose config --format json | jq -e '(.services.proxy.networks | keys) - (.services.db.networks | keys) == (.services.proxy.networks | keys)'"
ok "  no password in the file"              "cd stack && test -f compose.yaml && ! grep -qiE 'passw(or)?d: *[^/ ]' compose.yaml"

head_ "11. Podman and systemd"
ok "a Quadlet file for visits"              "grep -qs '^Image=' ~/.config/containers/systemd/visits.container"
ok "  the service runs"                     "systemctl --user is-active visits"
ok "  and comes up after a boot"            "grep -qs WantedBy ~/.config/containers/systemd/visits.container && loginctl show-user \$(id -un) -p Linger | grep -q yes"

head_ "14. Running it for real"
ok "logs have a limit"                      "jq -e '.\"log-opts\".\"max-size\"' /etc/docker/daemon.json"
ok "no container without a limit on its log" "docker ps -q | xargs -r docker inspect -f '{{.HostConfig.LogConfig.Type}} {{index .HostConfig.LogConfig.Config \"max-size\"}}' | awk '\$1==\"json-file\" && NF<2 {bad=1} END{exit bad}'"

head_ "14b. Swarm in depth (while the swarm is up)"
ok "this is a manager"                      "docker node ls"
ok "a host has a label"                     "docker node ls -q | xargs docker node inspect -f '{{.Spec.Labels}}' | grep -q disk:"
ok "a stack is running"                     "docker stack ls --format '{{.Name}}' | grep -q ."
ok "  with a secret and a config"           "docker service ls -q | xargs docker service inspect | jq -e '([.[].Spec.TaskTemplate.ContainerSpec.Secrets[]?] | length > 0) and ([.[].Spec.TaskTemplate.ContainerSpec.Configs[]?] | length > 0)'"
ok "  and every copy is up"                 "docker service ls --format '{{.Replicas}}' | awk -F'[/ ]' '\$1!=\$2{bad=1} END{exit bad || !NR}'"

head_ "15. The big one (prod)"
ok "a compose file or a Quadlet"            "test -s prod/compose.yaml || ls ~/.config/containers/systemd/prod*"
ok "visits:2.0 is in your registry"         "docker inspect box1:5000/team/visits:2.0 || podman image exists box1:5000/team/visits:2.0"
ok "RUNBOOK.md"                             "find prod -name RUNBOOK.md -size +300c | grep -q ."

printf '\n%d PASS, %d FAIL\n' "$pass" "$fail"
