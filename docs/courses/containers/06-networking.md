# 6. Networking

> **Estimate:** Read: ~25 min | Exercises: ~2.5 h | Total: ~3 h

## What this means

Each container has its **own** network: its own `localhost`, its own ports, its own routing table. Two things follow, and they explain most of the trouble:

1. `localhost` in a container is *the container*, not your machine and not the container beside it.
2. Nothing outside gets in until you open a way.

```
   box2 ──────► box1 (10.97.0.11)
                  │  -p 8080:80  : port 8080 here is sent to port 80 in there
                  ▼
          docker bridge 172.18.0.1  ── a virtual switch, in the host
             │             │
        web 172.18.0.2   app 172.18.0.3      ← own network each; reach each other as "web" and "app"
```

### The kinds

| `--network` | What | When |
|---|---|---|
| `bridge` (standard) | a shared switch, **no names** | only for quick tries |
| **your own bridge** | a switch of its own, **with DNS**: containers find each other by name | *nearly always* |
| `host` | no wall: uses the host's network directly | very much traffic, many ports, tools that look at the network |
| `none` | nothing | jobs that need no network |
| `container:NAME` | shares another container's network | debugging (module 7); what a pod does |
| `macvlan`, `ipvlan` | the container gets its own address on the LAN | old programs that must be "a machine". Trouble in many clouds and on Wi-Fi |
| `overlay` | one network across several hosts | swarm (module 14) |

**Learn this by heart:** make a network, put those that shall talk to each other on it, use *names* and the *container's own port*:

```
docker network create shop
docker run -d --name db  --network shop docker.io/library/redis:8-alpine
docker run -d --name app --network shop -p 8000:8000 -e REDIS_HOST=db visits:1.1
```

The app reaches the database at `db:6379`. **No `-p` on the database**: that is only for what comes from *outside*.

### Publishing a port

| | Reached from |
|---|---|
| `-p 8080:80` | **everywhere**: all addresses on the host, IPv6 too |
| `-p 127.0.0.1:8080:80` | only this machine. *Use this* when nginx or an SSH tunnel stands in front |
| `-p 10.97.0.11:8080:80` | that address only |
| `-p 80` or `-P` | a random port; `docker port NAME` says which |
| `-p 53:53/udp` | UDP must be said |

**Docker goes past your firewall.** On Ubuntu, `ufw deny 8080` does *not* stop a published port: Docker's rules catch the packets before ufw's ([Docker's explanation](https://docs.docker.com/engine/network/packet-filtering-firewalls/)). Many databases have
ended up on the Internet this way. Do this instead: publish on `127.0.0.1`; or put rules in the `DOCKER-USER` chain, which Docker never touches; or have a firewall outside the machine.

### Addresses that collide

Docker picks networks such as `172.17.0.0/16`, `172.18.0.0/16` … If your company or VPN uses the same, some machines suddenly become unreachable *from this host*, with no error in any log. Choose your own in `/etc/docker/daemon.json`:

```json
{ "default-address-pools": [ { "base": "10.200.0.0/16", "size": 24 } ] }
```

Only new networks get it.

### Rootless Podman is different

There is no root who can make a switch on the host. A program, `pasta`, carries the traffic:

- On the standard network the container seems to have *the host's address*, and you can't reach it on an address of its own. Use `-p`.
- `podman network create` gives names (DNS), just as in Docker.
- **`localhost` can mean IPv6.** `curl localhost:8001` tries `::1` first. Podman passes that on as IPv6, and a program that listens only on `0.0.0.0` answers with `Connection reset by peer`. Use `127.0.0.1:8001`, or publish with
  `-p 127.0.0.1:8001:8000`. (Docker hides this for you.)
- Ports below 1024 are refused. Use 8080, or lower the limit: `sudo sysctl net.ipv4.ip_unprivileged_port_start=80`.
- It follows your firewall: the port is opened by an ordinary program, so ufw applies.

### From the container to the host

`localhost` doesn't work. Use the name `host.docker.internal` (in Docker on Linux: add `--add-host host.docker.internal:host-gateway`) or `host.containers.internal` (Podman). *And* the program on the host must listen on more than `127.0.0.1`.

### Names

In your own networks, a container's DNS server is `127.0.0.11`: Docker answers for container names, and sends the rest on to the host's servers. Podman uses `aardvark-dns` on the network's own gateway. `--network-alias db` gives an extra name; `--dns` another server; `--add-host name:address` a line in `/etc/hosts`.

## Exercises

1. Start two containers without `--network`. Can they ping each other by address? By name? Do the same on a network of your own.
2. The shop above. Then prove that Redis can't be reached from the host's network interface or from box2.
3. Publish nginx on `127.0.0.1:8081` and another on `8082`. Which can box2 fetch?
4. **The firewall.** Turn on `ufw` (*allow ssh first!*) and deny 8082. Try from box2. Then stop it properly in `DOCKER-USER`. Do it also with a Podman container on 8083, and see the difference.
5. From a container: reach a web server that runs on box1 itself (`python3 -m http.server 9000`).
6. Two networks, `front` and `back`. The proxy on front, the database on back, the app on both. Show that the proxy can't reach the database.
7. Give the container a fixed address, in a subnet you choose.
8. Find everything by hand: `ip -br addr`, `bridge link`, `sudo iptables -t nat -L DOCKER -n`. Which line is your published port?
9. Podman: two containers in a network, by name. What address does a container on the standard network have?
10. Run nginx with `--network host`. What does `-p` do now?

## How to solve

1. ```bash
   A=docker.io/library/alpine:3.25
   docker run -d --init --name c1 $A sleep 1d; docker run -d --init --name c2 $A sleep 1d
   ip=$(docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' c2)
   docker exec c1 ping -c 1 -W 1 "$ip" | grep loss
   docker exec c1 ping -c 1 -W 1 c2 || echo "no names on the standard network"
   docker network create n1; docker network connect n1 c1; docker network connect n1 c2
   docker exec c1 ping -c 1 -W 1 c2 | grep loss
   docker rm -f c1 c2; docker network rm n1
   ```

   Notice: `network connect` works on a container that is running.
2. ```bash
   docker network create shop
   docker run -d --name db --network shop docker.io/library/redis:8-alpine
   docker run -d --name app --network shop -p 8000:8000 -e REDIS_HOST=db visits:1.1; sleep 1
   curl -s localhost:8000; curl -s localhost:8000
   nc -zvw1 10.97.0.11 6379 || echo "closed"
   ```

   From box2 the same `nc`, and also straight at the container's address: `sudo ip route add 172.18.0.0/16 via 10.97.0.11`, then `nc -zvw1 172.18.0.2 6379`. Docker drops that too.
3. ```bash
   docker run -d --name local -p 127.0.0.1:8081:80 docker.io/library/nginx:1.30-alpine
   docker run -d --name open -p 8082:80 docker.io/library/nginx:1.30-alpine; sleep 1
   curl -s localhost:8081 | grep -c title; ss -tln | grep -E '808[12]'
   ```

   On box2: `curl -m 2 box1:8081` is refused, `box1:8082` answers.
4. ```bash
   sudo ufw allow ssh; sudo ufw --force enable; sudo ufw deny 8082
   podman run -d --name pod3 -p 8083:80 docker.io/library/nginx:1.30-alpine
   ```

   From box2: 8082 **still answers**, 8083 doesn't (ufw refuses what isn't allowed, and Podman follows it). To stop 8082:

   ```bash
   dev=$(ip route show default | awk '{print $5; exit}')
   sudo iptables -I DOCKER-USER -i "$dev" -p tcp -m conntrack --ctorigdstport 8082 --ctdir ORIGINAL -j DROP
   ```

   `--ctorigdstport`, since the port has already been changed to 80 when the packet gets here. The rule is gone after a restart unless you save it. Clean up:

   ```bash
   sudo iptables -F DOCKER-USER; sudo ufw --force disable
   podman rm -f pod3; docker rm -f local open
   ```
5. ```bash
   cd ~/web && (python3 -m http.server 9000 >/dev/null 2>&1 & echo $! > /tmp/http.pid); sleep 1
   A=docker.io/library/alpine:3.25
   docker run --rm $A wget -qO- -T 2 localhost:9000 || echo "localhost is the container"
   docker run --rm --add-host host.docker.internal:host-gateway $A wget -qO- -T 2 host.docker.internal:9000 | head -1
   podman run --rm $A wget -qO- -T 2 host.containers.internal:9000 | head -1
   kill "$(cat /tmp/http.pid)"
   ```
6. ```bash
   docker rm -f app; docker network create front
   docker run -d --name app --network shop -e REDIS_HOST=db visits:1.1
   docker network connect front app
   docker run -d --name proxy --network front docker.io/library/nginx:1.30-alpine; sleep 1
   docker exec proxy wget -qO- -T 2 http://app:8000/
   docker exec proxy ping -c1 -W1 db || echo "the proxy doesn't know db"
   docker rm -f proxy app db; docker network rm front shop
   ```
7. ```bash
   docker network create --subnet 10.201.1.0/24 fixed
   docker run --rm --network fixed --ip 10.201.1.50 docker.io/library/alpine:3.25 ip -4 addr show eth0 | grep inet
   docker network rm fixed
   ```

   Names are nearly always better than fixed addresses.
8. ```bash
   docker run -d --name web -p 8080:80 docker.io/library/nginx:1.30-alpine
   ip -br addr | grep -E 'docker0|veth'; bridge link
   sudo iptables -t nat -L DOCKER -n | grep 8080
   docker rm -f web
   ```

   `DNAT … to:172.17.0.2:80` *is* the published port.
9. ```bash
   A=docker.io/library/alpine:3.25
   podman network create pnet
   podman run -d --init --name one --network pnet $A sleep 1d
   podman run --rm --network pnet $A ping -c1 -W1 one | grep loss
   podman run --rm $A ip -4 addr | grep inet
   podman rm -f one; podman network rm pnet
   ```

   The same address as box1: that is `pasta`.
10. Nothing: Docker says that published ports are discarded. nginx takes port 80 on the host directly, and collides if something else is there.

    ```bash
    docker run -d --name web --network host -p 8080:80 docker.io/library/nginx:1.30-alpine; sleep 1
    curl -s localhost:80 | grep -c title; docker rm -f web
    ```
