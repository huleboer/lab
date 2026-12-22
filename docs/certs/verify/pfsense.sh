#!/bin/bash
# pfsense.sh - check pfSense lab connectivity (docs/certs/pfsense.md) FROM a client (e.g.
# client-a). Read-only. The rule/VPN/HA config itself is validated in the pfSense web GUI.
#   mklab ssh pfsense client-a 'bash -s' < docs/certs/verify/pfsense.sh
# Optional: set CLIENT_B=<ip/name of the site-B client> to test the site-to-site VPN.
pass=0 fail=0
ck() { local l=$1; shift
    if "$@" >/dev/null 2>&1; then printf 'PASS  %s\n' "$l"; pass=$((pass+1))
    else printf 'FAIL  %s\n' "$l"; fail=$((fail+1)); fi; }

GW=$(ip route 2>/dev/null | awk '/^default/{print $3; exit}')
echo "default gateway: ${GW:-none}"
ck "a default gateway is set"  bash -c '[[ -n "'"$GW"'" ]]'
ck "gateway (firewall) pings"  bash -c 'ping -c1 -W2 "'"$GW"'" >/dev/null 2>&1'
ck "NAT to Internet works"     bash -c 'ping -c1 -W3 1.1.1.1 >/dev/null 2>&1'
ck "DNS resolves"              bash -c 'getent hosts example.com >/dev/null 2>&1 || nslookup example.com >/dev/null 2>&1'
if [[ -n ${CLIENT_B:-} ]]; then
    ck "site-to-site: reach CLIENT_B" bash -c 'ping -c1 -W3 "'"$CLIENT_B"'" >/dev/null 2>&1'
else
    echo "INFO  set CLIENT_B=<site-B client> to test the site-to-site VPN"
fi

echo "----"; printf '%d passed, %d failed\n' "$pass" "$fail"
echo "(The gateway should be a CARP VIP once HA is configured; check Status -> CARP in the GUI.)"
[[ $fail -eq 0 ]]
