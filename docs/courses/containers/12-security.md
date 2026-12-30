# 12. Security

> **Estimate:** Read: ~15 min | Exercises: ~2 h | Total: ~2.5 h

## What this means

A container is a process with fewer rights, on a kernel it shares with everybody else. Safe enough for your own apps if you do the simple things; not a wall against somebody who *wants* out. Then you need a VM, or gVisor/Kata in between.

**What opens the door, sorted by how often it happens:**

| | Why |
|---|---|
| `-v /var/run/docker.sock:…` | whoever can talk to Docker *is root on the host*. The same goes for membership in the `docker` group |
| `--privileged` | takes away almost everything that protects. "It worked with `--privileged`" = you have found out that *some* right is missing. Find which |
| `-v /:/host` | the whole disk |
| running as root | not a break-in in itself, but the first half of one |
| old images | known holes. Images don't update themselves |
| secrets in images, variables and git | module 4 |
| ports open to all | module 6 |

### The good defaults for your own

```
docker run -d --name visits -p 127.0.0.1:8000:8000 \
    --user 10001 --cap-drop ALL --security-opt no-new-privileges \
    --read-only --tmpfs /tmp \
    -m 128m --pids-limit 100 --cpus 0.5  visits:1.1
```

| | |
|---|---|
| `--cap-drop ALL` | root's rights are split into some 40 pieces (*capabilities*). A container gets about a dozen of them; most apps need none. `--cap-add NET_BIND_SERVICE` gives one back |
| `no-new-privileges` | `sudo` and setuid programs give nothing |
| `--read-only` | nothing can be written, except where you say so |
| seccomp | a list of forbidden system calls. On by default. Leave it on |
| AppArmor (Ubuntu), SELinux (Red Hat) | an outer wall, on by default |

### What is in the image?

- **Scan**: `trivy image visits:1.1`. Look for those that are HIGH/CRITICAL *and have a fix*. The usual cure is not to patch, but to build again on a new base.
- **A list of contents (SBOM)**: `trivy image --format spdx-json`. When the next big hole comes, you can search instead of guessing.
- **Sign**: `cosign sign`, and check before you run. Shows *who* made it, not that it is good.
- **Smaller is safer**: `tiny` has nothing to find.

## Exercises

1. **Become root.** As an ordinary user in the `docker` group, *without* `sudo`: read `/etc/shadow` on box1. Try the same with Podman.
2. Run visits with everything in the box above. Does it work? Take away one at a time and see what each does.
3. Which capabilities does a container have? Compare: normal, `--cap-drop ALL`, `--privileged`.
4. nginx with `--cap-drop ALL`: which does it need back? Or is there another image that needs none?
5. Scan `visits:1.1` and `tiny:1.0`. Then `python:3.15` against `python:3.15-slim`. What is the difference?
6. Make an SBOM of visits, and find the version of `redis` in it.
7. Sign an image in your registry with a key, and check it. Change the image. Does the check still pass?
8. Run Docker itself without root (*rootless mode*). What did you have to do?

## How to solve

1. ```bash
   docker run --rm -v /etc:/e:ro docker.io/library/alpine:3.25 head -c 60 /e/shadow; echo
   podman run --rm -v /etc:/e:ro docker.io/library/alpine:3.25 cat /e/shadow || echo "podman: no"
   ```

   That is all it takes. Give nobody the `docker` group who shouldn't have `sudo`.
2. ```bash
   docker run -d --name visits -p 127.0.0.1:8002:8000 --user 10001 --cap-drop ALL --security-opt no-new-privileges \
       --read-only --tmpfs /tmp -m 128m --pids-limit 100 --cpus 0.5 visits:1.1; sleep 1
   curl -s localhost:8002; docker exec visits touch /x || echo "read-only"; docker rm -f visits
   ```
3. ```bash
   for o in "--init" "--cap-drop ALL" "--privileged"; do
       docker run --rm $o docker.io/library/alpine:3.25 sh -c 'grep CapEff /proc/self/status'
   done
   ```

   `capsh --decode=…` on the host translates the number.
4. ```bash
   N=docker.io/library/nginx:1.30-alpine
   docker run --rm --cap-drop ALL $N 2>&1 | grep -m1 emerg
   docker run -d --name web --cap-drop ALL --cap-add CHOWN --cap-add SETUID --cap-add SETGID --cap-add NET_BIND_SERVICE $N; sleep 1
   docker ps --filter name=web --format '{{.Names}} {{.Status}}'; docker rm -f web
   ```

   `nginxinc/nginx-unprivileged` needs none: it runs as an ordinary user, on port 8080.
5. ```bash
   for i in visits:1.1 tiny:1.0; do echo "$i: $(trivy image -q --severity HIGH,CRITICAL -f json $i | jq '[.Results[]?.Vulnerabilities[]?] | length')"; done
   trivy image -q --severity HIGH,CRITICAL --ignore-unfixed visits:1.1 | tail -5
   ```

   On 2026-12-26: visits 54 (all but a few from the base image, and few with a fix), tiny 0. Full `python:3.15` had 424 and `-slim` 54: compilers and hundreds of packages that you never use.
6. ```bash
   trivy image -q --format spdx-json -o ~/visits.spdx.json visits:1.1
   jq -r '.packages[] | select(.name=="redis") | .name + " " + .versionInfo' ~/visits.spdx.json
   ```
7. Log in to the registry from module 8 first.

   ```bash
   cd ~/registry && export COSIGN_PASSWORD='' SSL_CERT_FILE=$HOME/registry/certs/tls.crt
   [ -e cosign.key ] || cosign generate-key-pair
   d=$(docker inspect -f '{{index .RepoDigests 0}}' box1:5000/team/visits:1.1)
   cosign signing-config create > no-log.json
   cosign sign -y --key cosign.key --signing-config no-log.json "$d"
   cosign verify --key cosign.pub --rekor-threshold=0 "$d" >/dev/null && echo signed
   unset SSL_CERT_FILE
   ```

   The signature belongs to the *digest*. A new image under the same tag has another, and isn't signed. "tlog" is a public log that you would use for open source; not for things in a lab.
8. On box2, so that box1 stays as it is. `--force`, since the ordinary Docker runs too:

   ```
   dockerd-rootless-setuptool.sh install --force
   docker --context rootless run --rm docker.io/library/alpine:3.25 cat /proc/self/uid_map
   docker context use default; dockerd-rootless-setuptool.sh uninstall --force
   ```

   The same numbers as in Podman (module 11), and the same limits.
