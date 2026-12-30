# 8. Registries

> **Estimate:** Read: ~20 min | Exercises: ~2.5 h | Total: ~3 h

## What this means

A registry is a web server for images. `docker push` and `pull` are ordinary HTTPS. **The name of the image says which registry**: there is no setting for "my registry".

```
docker tag visits:1.1 box1:5000/team/visits:1.1       # give it a name that points there
docker push box1:5000/team/visits:1.1
```

| Registry | Notes |
|---|---|
| Docker Hub (`docker.io`) | the default. **Limits on pulls**: 100 per 6 hours for each address without a login, more with a free account ([current figures](https://docs.docker.com/docker-hub/usage/)). A whole office behind one address feels this. Exercise 8 shows what holds for you |
| `ghcr.io`, GitLab, `quay.io` | beside your code |
| `registry.access.redhat.com` (open), `registry.redhat.io` (login) | Red Hat's |
| ECR, Artifact Registry, ACR | the clouds'; login with the cloud's own tool, often short-lived |
| [`registry`](https://distribution.github.io/distribution/) | the simple one: one container. What you make here |
| [Harbor](https://goharbor.io), [Zot](https://zotregistry.dev), Artifactory, Nexus | users, projects, scanning, copies of other registries. (The labs `artifactory` and `gitlab` have one each) |

### Login

`docker login box1:5000` stores name and password in `~/.docker/config.json`, **only base64, not encrypted**, unless you have a credential helper. Podman puts it in `$XDG_RUNTIME_DIR/containers/auth.json`, gone when you log out of the machine (`--authfile` to keep it). Use a token with
few rights, not your password: `echo "$TOKEN" | docker login -u me --password-stdin ghcr.io`.

### Why it says no

| Message | Cause |
|---|---|
| `http: server gave HTTP response to HTTPS client` | the registry has no TLS, and the client insists |
| `x509: certificate signed by unknown authority` | home-made or company certificate that this machine doesn't trust |
| `x509: … not valid for any names`, `… is valid for X, not Y` | the name you use isn't in the certificate (it must be in *subjectAltName*) |
| `unauthorized`, `no basic auth credentials`, `denied` | not logged in, logged in to another name (`box1:5000` is not `box1`), or no right to push |
| `manifest unknown`, `not found` | wrong tag, or it isn't there for your architecture. Docker Hub says `access denied` for repositories that don't exist too |
| `toomanyrequests` | the limit at Docker Hub |

**Trust a certificate, for this registry only:**

| | Put the CA's certificate here |
|---|---|
| Docker | `/etc/docker/certs.d/box1:5000/ca.crt` (no restart needed) |
| Podman, Buildah, Skopeo | `/etc/containers/certs.d/box1:5000/ca.crt`, or `~/.config/containers/certs.d/…` |

**Without TLS**, only in a lab: `"insecure-registries": ["box1:5000"]` in `/etc/docker/daemon.json` and restart; `--tls-verify=false` for Podman. Docker allows plain HTTP to `localhost` without asking.

### Where Podman looks

`/etc/containers/registries.conf` decides where short names come from (`unqualified-search-registries`), and can send one registry to another (a mirror):

```toml
[[registry]]
location = "docker.io"
[[registry.mirror]]
location = "box1:5001"
```

Docker's version: `"registry-mirrors": ["https://box1:5001"]` in `daemon.json`; works only for Docker Hub.

### Good habits

- Tag with the version *and* the commit: `visits:1.4.2`, `visits:3f9c2a1`. Never move a version tag. Deploy by digest if it must be certain.
- Let CI build and push, not your laptop.
- A registry only grows. Set a rule for what is deleted, and remember that deleting a *tag* doesn't free space: garbage collection does.
- Scan and sign: module 12.

## Exercises

You are building a registry on box1 that box2 trusts.

1. **The simplest.** Run `registry:3` on port 5000. Push `visits:1.1` as `localhost:5000/visits:1.1`. Then try from box2, as `box1:5000/visits:1.1`. What does it say?
2. **With TLS.** Make a certificate for `box1`, run the registry with it, and get *both* Docker and Podman on box2 to trust it, without turning off the check.
3. **With login.** Add a user with `htpasswd`. Show that pull without login is refused. Find your password in the file where Docker keeps it.
4. **What is in there?** List repositories and tags with `curl`. Then with `skopeo`.
5. **Copy** `alpine:3.25` from Docker Hub to your registry with Skopeo, with all architectures, without Docker being involved.
6. **Delete** a tag, and free the space.
7. **A mirror.** Run a second registry as a pull-through cache for Docker Hub on port 5001 of localhost. Let Docker use it. How do you see that it works?
8. How many pulls do you have left at Docker Hub?

## How to solve

1. "server gave HTTP response to HTTPS client". `localhost` is excepted, `box1` isn't.

   ```bash
   docker run -d --name registry -p 5000:5000 docker.io/library/registry:3; sleep 1
   docker tag visits:1.1 localhost:5000/visits:1.1
   docker push -q localhost:5000/visits:1.1
   docker rm -fv registry
   ```
2. `-addext subjectAltName` is what people forget: without it, "not valid for any names".

   ```bash
   mkdir -p ~/registry/certs ~/registry/auth && cd ~/registry
   openssl req -x509 -newkey rsa:4096 -nodes -days 365 -subj /CN=box1 \
       -addext "subjectAltName=DNS:box1,DNS:$(hostname -f),IP:10.97.0.11" \
       -keyout certs/tls.key -out certs/tls.crt 2>/dev/null
   docker run -d --name registry --restart unless-stopped -p 5000:5000 -v regdata:/var/lib/registry -v ./certs:/certs:ro \
       -e REGISTRY_HTTP_TLS_CERTIFICATE=/certs/tls.crt -e REGISTRY_HTTP_TLS_KEY=/certs/tls.key \
       docker.io/library/registry:3; sleep 1
   docker pull box1:5000/x 2>&1 | tail -1
   for d in /etc/docker/certs.d /etc/containers/certs.d; do
       sudo install -D -m 644 certs/tls.crt "$d/box1:5000/ca.crt"
   done
   docker tag visits:1.1 box1:5000/team/visits:1.1; docker push -q box1:5000/team/visits:1.1
   podman pull -q box1:5000/team/visits:1.1
   ```

   On box2 the same two folders, with a copy of `tls.crt`. Never copy the `.key`.
3. `-B` (bcrypt) is needed: the registry takes nothing else.

   ```bash
   cd ~/registry
   htpasswd -Bbn me s3cret > auth/htpasswd
   docker rm -f registry
   docker run -d --name registry --restart unless-stopped -p 5000:5000 -v regdata:/var/lib/registry -v ./certs:/certs:ro -v ./auth:/auth:ro \
       -e REGISTRY_HTTP_TLS_CERTIFICATE=/certs/tls.crt -e REGISTRY_HTTP_TLS_KEY=/certs/tls.key \
       -e REGISTRY_AUTH=htpasswd -e REGISTRY_AUTH_HTPASSWD_REALM=lab -e REGISTRY_AUTH_HTPASSWD_PATH=/auth/htpasswd \
       -e REGISTRY_STORAGE_DELETE_ENABLED=true docker.io/library/registry:3; sleep 1
   docker pull box1:5000/team/visits:1.1 2>&1 | tail -1
   echo s3cret | docker login -u me --password-stdin box1:5000
   echo s3cret | podman login -u me --password-stdin box1:5000
   docker pull -q box1:5000/team/visits:1.1
   jq -r '.auths["box1:5000"].auth' ~/.docker/config.json | base64 -d; echo
   ```
4. ```bash
   C="curl -s --cacert $HOME/registry/certs/tls.crt -u me:s3cret"
   $C https://box1:5000/v2/_catalog; $C https://box1:5000/v2/team/visits/tags/list
   skopeo list-tags docker://box1:5000/team/visits
   ```
5. ```bash
   skopeo copy -q --all docker://docker.io/library/alpine:3.25 docker://box1:5000/mirror/alpine:3.25
   skopeo inspect --raw docker://box1:5000/mirror/alpine:3.25 | jq -r '.manifests[].platform.architecture' | sort -u
   ```
6. ```bash
   docker exec registry du -sh /var/lib/registry
   skopeo delete docker://box1:5000/mirror/alpine:3.25
   docker exec registry registry garbage-collect --delete-untagged /etc/distribution/config.yml 2>/dev/null | tail -2
   docker restart registry; docker exec registry du -sh /var/lib/registry
   ```

   Nobody may push while it collects. Set the registry to read-only, or do it at night.
7. ```bash
   docker run -d --name mirror -p 127.0.0.1:5001:5000 -e REGISTRY_PROXY_REMOTEURL=https://registry-1.docker.io docker.io/library/registry:3
   echo '{ "registry-mirrors": ["http://localhost:5001"] }' | sudo tee /etc/docker/daemon.json
   sudo systemctl restart docker; docker start mirror; sleep 2
   docker pull -q docker.io/library/busybox:1.38
   curl -s localhost:5001/v2/_catalog
   ```

   Clean up:

   ```bash
   sudo rm /etc/docker/daemon.json; sudo systemctl restart docker; docker rm -fv mirror
   ```
8. Asking costs nothing (`HEAD`):

   ```bash
   t=$(curl -s "https://auth.docker.io/token?service=registry.docker.io&scope=repository:ratelimitpreview/test:pull" | jq -r .token)
   curl -sI -H "Authorization: Bearer $t" https://registry-1.docker.io/v2/ratelimitpreview/test/manifests/latest | grep -i ratelimit
   ```
