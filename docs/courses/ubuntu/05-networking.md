# 5. Networking (Desktop, 25%)

> **Estimate:** Read: ~20 min | Exercises: ~2 h | Total: ~2.5 h

## What this means

### Who has the network?

| | Desktop | Server |
|---|---|---|
| Runs it | **NetworkManager** | **systemd-networkd** |
| You use | *Settings → Network*, `nmcli`, `nmtui` | `/etc/netplan/*.yaml` |
| Above both | **netplan**, which hands the settings to one of them (`renderer:`) | |

What you do in the desktop's settings becomes a netplan file too: `/etc/netplan/90-NM-….yaml`. `networkctl` and `nmcli device` say who has which card.

```bash
nmcli device status                                         # the cards
nmcli connection show                                       # the profiles
nmcli con add type ethernet ifname enp2s0 con-name lab ipv4.method manual ipv4.addresses 10.80.2.11/24
nmcli con mod lab ipv4.dns 9.9.9.9 && nmcli con up lab      # changes count from "up"
ip -br address; ip route; resolvectl status                 # what is really so
```

### Layer 2: between neighbours

- A **MAC address** is 48 bits: six pairs of hexadecimal digits, the first three pairs tell the maker. It works only inside your own network; a router doesn't pass it on.
- **ARP** asks "who has 10.80.1.1?" to everybody (`ff:ff:ff:ff:ff:ff`), and the one who has it answers with its MAC. The answer is kept: `ip neigh`. IPv6 uses **NDP** and multicast instead.
- **Broadcast** goes to all in the network; **multicast** to those who have asked for it (`224.0.0.0/4`, `ff02::/16`; the MAC begins with `01:00:5e` or `33:33`); **unicast** to one.
- A **switch** learns which MAC is behind which port. A **VLAN** splits it into several networks. A **bridge** is a switch in software.

**What happens when you open a web page:** the name is looked up (DNS) → is the address in my own network? No → to the *gateway* → ARP for the *gateway's* MAC → the packet goes with the server's IP address and the gateway's MAC.

### When it doesn't work, from the bottom up

| Ask | With |
|---|---|
| Is the cable in? | `ip -br link` (`NO-CARRIER`) |
| Do I have an address? | `ip -br a` (`169.254.…` means that nobody answered) |
| Do I reach the gateway? | `ping`, `ip neigh` (`FAILED` or `INCOMPLETE`: nobody there) |
| Do I get out? | `ping 9.9.9.9`, `tracepath` |
| Do names work? | `resolvectl query canonical.com`, `dig` |
| Is the service there? | `ss -tlnp` over there, `nc -vz HOST 443` here |

## Exercises

1. **Who has it?** Find the network cards of `desk1`, their MAC addresses, who runs them, the gateway and the DNS servers.
2. **A fixed address** on the second card: `10.80.2.11/24`, no gateway, in *Settings → Network*. Then look at the profile with `nmcli`, and the file in `/etc/netplan`.
3. **The same with `nmcli`** in a new profile called `priv`, and choose between the two profiles.
4. **ARP.** Look at the neighbours. Delete the gateway's entry, ping it, and watch the question and answer with `tcpdump`.
5. **Which kind?** `ff:ff:ff:ff:ff:ff`, `01:00:5e:00:00:fb`, `33:33:00:00:00:01`, `52:54:00:12:34:56`, `224.0.0.251`, `10.80.1.255` in `10.80.1.0/24`.
6. **On paper:** you ping `9.9.9.9` from `desk1`. Whose MAC does the packet have as receiver, when it leaves your card?
7. **A name of your own.** Make `shop.example.internal` point at `10.80.2.11` on this machine only.
8. **Break it and repair it.** `sudo ~/ubuntu/break.sh 4`.
9. **Wi-Fi on paper**: which commands list the networks around you and connect to one?

## How to solve

1. `ip -br link`, `nmcli device status`, `ip route | grep default`, `resolvectl status`. `/etc/resolv.conf` only says `127.0.0.53`, which is systemd-resolved on your own machine.
2. The gear beside the card → *IPv4* → *Manual*. Leave the gateway empty and tick *Use this connection only for resources on its network*. `sudo grep -r 10.80.2.11 /etc/netplan/` finds the file.
3. The name of the card is from exercise 1:

   ```bash
   sudo nmcli con add type ethernet ifname enp2s0 con-name priv ipv4.method manual ipv4.addresses 10.80.2.11/24 ipv4.never-default yes ipv6.method link-local
   sudo nmcli con up priv && ip -br a
   ```
4. In one terminal `sudo tcpdump -eni enp1s0 arp`. In the other: `sudo ip neigh flush to 10.80.1.1; ping -c1 10.80.1.1`. You see `Request who-has 10.80.1.1 tell 10.80.1.11`, sent to `ff:ff:ff:ff:ff:ff`, and `Reply 10.80.1.1 is-at 52:54:…`, sent only to you.
5. Broadcast; IPv4 multicast (mDNS); IPv6 multicast (all nodes); one machine (`52:54:00` is QEMU's); multicast (mDNS: that is how `printer.local` works); broadcast.
6. The gateway's. The IP address is that of `9.9.9.9` all the way, and the MAC is new for each hop.
7. A line in `/etc/hosts`: `10.80.2.11 shop.example.internal`. `getent hosts shop.example.internal` asks the way programs do; `dig` doesn't look in that file.
8. `ping 9.9.9.9` works, `resolvectl query` doesn't, so it is DNS. `resolvectl status` shows a server in *Global* that nobody has answered from, 192.0.2.53. Where from? `grep -r 192.0.2.53 /etc/systemd`. Delete `/etc/systemd/resolved.conf.d/shop.conf` and `sudo systemctl restart systemd-resolved`.
9. `nmcli device wifi list`, and `nmcli --ask device wifi connect NAME`, which asks for the password so that it doesn't end up in the history.
