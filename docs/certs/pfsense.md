# pfSense Plus — Fundamentals and Practical Application Certification

**Lab:** `pfsense` (`mklab up pfsense`) — an **HA pair** `fw-a1`/`fw-a2` with **two WANs**
at site A, a single firewall `fw-b1` at site B, and a client on each LAN (`client-a`,
`client-b`). The firewalls are installed and addressed; **HA, VPNs, multi-WAN, rules etc.
are left for you to configure** (that is the practice). `mklab info pfsense` prints the
topology and addresses. The host is `.250` on the LANs to reach the web GUIs.

**Official certification:** Netgate — <https://www.netgate.com/training/pfsense-fundamentals-and-advanced-application>,
FAQ <https://info.netgate.com/pfsenseplus-certification-faq> (retrieved 2026-12-12). A
60-minute multiple-choice exam **plus a virtual lab**; certificates valid one year.
Topics: **firewall rules**, **NAT**, **DHCP and DNS** services, **VPNs** (IPsec and
OpenVPN), **multi-WAN**, **traffic shaping**, **high availability** and **monitoring**.

**How to use this file:** configure the firewalls in the web GUI, then run the
connectivity check **from a client**:

```
mklab ssh pfsense client-a 'bash -s' < docs/certs/verify/pfsense.sh
```

---

## Firewall rules and NAT

**Exercises.** 1) LAN rules that allow `client-a` out and block a test destination. 2)
**Outbound NAT** (confirm `client-a` reaches a WAN host via the firewall). 3) A **port
forward** (DNAT) to a client service.

## Services: DHCP and DNS

**Exercises.** 1) Confirm the LAN **DHCP** server (or set a static lease for `client-a`).
2) Configure the **DNS Resolver** (Unbound) and verify resolution from `client-a`.

## High availability (CARP + pfsync)

**Exercises.** 1) Set up **CARP** VIPs on the site-A LAN/WAN and **pfsync** between
`fw-a1`/`fw-a2`. 2) Confirm `client-a` uses the CARP VIP as its gateway. 3) Fail over
(reboot the master) and confirm traffic continues.

## Multi-WAN, VPN, traffic shaping, monitoring

**Exercises.** 1) A **gateway group** across the two WANs with failover. 2) A **site-to-site
VPN** (IPsec or OpenVPN) between site A and `fw-b1`, so `client-a` can reach `client-b`.
3) A **traffic-shaping** (limiter/queue) policy. 4) Explore **monitoring** (dashboard,
Status → Gateways, Monitoring graphs).

---

## Verification

`docs/certs/verify/pfsense.sh` runs **on a client** and checks that the firewall is the
default gateway, NAT to a WAN host works, DNS resolves, and (once the site-to-site VPN is
up) the other site's client is reachable. Read-only. The rule/VPN/HA configuration itself
is validated in the pfSense web GUI (Status pages).

```
mklab ssh pfsense client-a 'bash -s' < docs/certs/verify/pfsense.sh
```
