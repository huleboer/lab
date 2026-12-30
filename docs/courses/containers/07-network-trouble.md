# 7. When the network doesn't work

> **Estimate:** Read: ~15 min | Exercises: ~1.5 h | Total: ~2 h

## What this means

Don't guess. Go from the inside out, one step at a time, and stop at the first *no*:

| | Ask | How |
|---|---|---|
| 1 | Does it run? | `docker ps -a`, `docker logs web` |
| 2 | Does the program **listen**, on which address and port? | `docker exec web netstat -tln` |
| 3 | Does it answer *inside* the container? | `docker exec web wget -qO- localhost:80` |
| 4 | Is the port published, and to the **right** port inside? | `docker port web` |
| 5 | Does it answer *on the host*? | `curl -v localhost:8080` |
| 6 | Does it answer from *another machine*? | `curl -v box1:8080`; if not: firewall, or published on 127.0.0.1 |

And from container to container: *are they on the same network?* → *does the name give an address?* → *does the port answer?*

### What the error message says

| | Means | Look at |
|---|---|---|
| `Connection refused` | the machine is there, nobody listens on that port | steps 2 and 4 |
| `Connection reset by peer`, `Empty reply` | the port is published, but nothing listens *behind* it | the port inside; does it listen on `127.0.0.1`? With Podman: try `127.0.0.1` instead of `localhost` (IPv6, module 6) |
| a long wait, `timed out` | the packet disappears | firewall, wrong route, networks that collide |
| `bad address`, `could not resolve`, `Name or service not known` | DNS | on the standard network there are no names; `cat /etc/resolv.conf` |
| `port is already allocated`, `address already in use` | somebody has it | `sudo ss -tlnp \| grep 8080`, `docker ps` |
| `502 Bad Gateway` from nginx | the proxy is fine, the app behind it isn't | the same steps, seen from the proxy |
| small answers work, large ones hang | MTU: common over VPN | `ping -M do -s 1400`; `--opt com.docker.network.driver.mtu=1400` |

### There are no tools in the image

Good images have no `curl`, `ps` or `ping`. Don't install them there. Come as a guest instead:

```
docker run --rm -it --network container:web docker.io/nicolaka/netshoot
```

This one has `curl`, `dig`, `ss`, `tcpdump`, `iperf3` and more, and *shares the network* with `web`: `localhost` is the same. With `--pid container:web` you see its processes too. This works even when the image has no shell.

Or use the host's own tools, in the container's network:

```
sudo nsenter -t "$(docker inspect -f '{{.State.Pid}}' web)" -n ss -tlnp
```

### See the packets

```
sudo tcpdump -ni any port 80
```

Seen on `docker0` but not on the container's interface: the bridge or a rule. Seen going *in* but no answer: the program. Not seen at all: it never reached this machine.

## Exercises

1. Do steps 1 to 6 on a container that works, and write down what each *should* look like.
2. Provoke each of these: refused, reset, timed out, bad address, already allocated.
3. Start `tiny:1.0` (no shell). Find which port it listens on, and fetch its page *from inside*, without changing the image.
4. Watch with `tcpdump` one request from the host to a container. Which addresses and ports do you see?
5. Do cases 2, 3, 4, 8 and 10 in `~/containers/broken` (`./broken start 2`). Say which step you stopped at.

## How to solve

1. ```bash
   docker run -d --name web -p 8080:80 docker.io/library/nginx:1.30-alpine; sleep 1
   docker ps --filter name=web --format '{{.Status}} {{.Ports}}'
   docker exec web netstat -tln
   docker exec web wget -qO- localhost:80 | grep title
   docker port web
   curl -sI localhost:8080 | head -1
   ```
2. ```bash
   A=docker.io/library/alpine:3.25
   curl -sS -m 3 localhost:9999
   docker run -d --name wrong -p 8089:81 docker.io/library/nginx:1.30-alpine; sleep 1; curl -sS -m 3 localhost:8089
   curl -sS -m 3 http://192.0.2.1
   docker run --rm $A ping -c1 web
   docker run --rm -p 8080:80 $A true
   docker rm -f wrong
   ```
3. ```bash
   docker run -d --name tiny tiny:1.0; sleep 1
   docker run --rm --network container:tiny docker.io/library/alpine:3.25 sh -c 'netstat -tln; wget -qO- localhost:8080'
   sudo nsenter -t "$(docker inspect -f '{{.State.Pid}}' tiny)" -n ss -tlnp
   docker rm -f tiny
   ```
4. ```bash
   ip=$(docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' web)
   (sudo timeout 4 tcpdump -nni docker0 -c 6 "host $ip and port 80" 2>/dev/null &) ; sleep 2
   curl -s "http://$ip" >/dev/null; sleep 2.5
   docker rm -f web
   ```

   First three packets: `[S]`, `[S.]`, `[.]`, the handshake. Only `[S]` again and again = nobody answers. `[R]` = refused.
5. 2: step 4. 3: step 2 (it listens on `127.0.0.1`, so it answers inside but not through the bridge). 4: different networks, and one of them has no names. 8: `ip route get` shows that the packets to box2 go into a bridge on box1. 10: step "does the name give an
   address". The repairs are in module 13.
