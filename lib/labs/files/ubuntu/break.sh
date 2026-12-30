#!/bin/bash
# break.sh N - makes fault number N on this machine, for you to find and repair (module 15).
# Only for the lab VM. Take a snapshot first, or make the lab again afterwards.
#   1-6: things stop working.  "list" says what a user would report, not what is wrong.
set -euo pipefail
report=(""
"1: 'The shop page (the service shop-demo, port 8088) doesn't start.'"
"2: 'mari can't log in any more, and it worked yesterday.'"
"3: 'apt says that it can't install anything.'"
"4: 'I can't find any machine by name, but ping 9.9.9.9 works.'"
"5: 'Everything is slow.'"
"6: 'The team can't save files in /srv/team any more.'")
if [[ ${1:-} == list ]]; then printf '%s\n' "${report[@]:1}"; exit; fi
[[ ${1:-} =~ ^[1-6]$ ]] || { echo "usage: sudo ./break.sh 1-6 | list"; exit 1; }
[[ $EUID == 0 ]] || { echo "run it with sudo"; exit 1; }
[[ $(systemd-detect-virt) != none ]] || { echo "this isn't a VM: no"; exit 1; }
case $1 in
1)  id shop &>/dev/null || useradd --system --no-create-home --shell /usr/sbin/nologin shop
    install -d -m 750 /srv/shop-demo; echo '<h1>shop</h1>' > /srv/shop-demo/index.html
    printf '%s\n' '[Unit]' 'Description=Shop demo' '[Service]' 'User=shop' 'WorkingDirectory=/srv/shop-demo' \
        'ExecStart=/usr/bin/python3 -m http.server 8088' '[Install]' 'WantedBy=multi-user.target' > /etc/systemd/system/shop-demo.service
    systemctl daemon-reload; systemctl start shop-demo || true ;;
2)  id mari &>/dev/null || useradd -m -s /bin/bash mari
    echo "mari:$(head -c 12 /dev/urandom | base64)" | chpasswd; chage -E 2020-01-01 mari ;;
3)  printf 'Package: *\nPin: release *\nPin-Priority: -1\n' > /etc/apt/preferences.d/99-shop ;;
4)  install -d /etc/systemd/resolved.conf.d
    printf '[Resolve]\nDNS=192.0.2.53\nDomains=~.\n' > /etc/systemd/resolved.conf.d/shop.conf; systemctl restart systemd-resolved ;;
5)  systemd-run -q --unit shop-report --nice=-5 bash -c 'for i in $(seq $(($(nproc) * 2))); do while :; do :; done & done; wait' ;;
6)  groupadd -f team; [[ -d /srv/team ]] || install -d -m 2770 -g team /srv/team
    setfacl -m g:team:rwx,m::r-x /srv/team ;;
esac
echo "${report[$1]}"
