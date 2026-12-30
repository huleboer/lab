# ubuntu-desktop.sh - turn an Ubuntu Server VM into Ubuntu Desktop (GNOME, NetworkManager), with LXD.
# The first start of the desktop needs a reboot (ubuntu.lab does it).
#   LAB_USER   the user of the desktop, who may use LXD
export DEBIAN_FRONTEND=noninteractive NEEDRESTART_SUSPEND=1
if ! dpkg -s ubuntu-desktop-minimal 2>/dev/null | grep -q '^Status: install ok installed'; then
    log "ubuntu-desktop-minimal (a large download)"
    retry 3 apt-get -qq update
    retry 3 apt-get -qq install -y ubuntu-desktop-minimal >/dev/null
fi
retry 3 apt-get -qq install -y man-db acl jq >/dev/null

# As on a desktop: NetworkManager has the network. The address stays (a reservation for this MAC).
if ! grep -qsr 'renderer: NetworkManager' /etc/netplan; then
    log "NetworkManager instead of systemd-networkd"
    printf 'network:\n  version: 2\n  renderer: NetworkManager\n' > /etc/netplan/01-network-manager-all.yaml
    chmod 600 /etc/netplan/*.yaml
    netplan generate
fi
# The server's own way must go: networkd, and the network in the initramfs (dracut), which would take
# every card with DHCP before NetworkManager comes
systemctl disable -q $(systemctl list-unit-files 'systemd-networkd*' --state=enabled --no-legend | awk '{print $1}') 2>/dev/null || true
if command -v dracut >/dev/null && [[ ! -e /etc/dracut.conf.d/90-mklab.conf ]]; then
    echo 'omit_dracutmodules+=" network systemd-networkd network-manager iscsi nfs "' > /etc/dracut.conf.d/90-mklab.conf
    update-initramfs -u >/dev/null 2>&1
fi

# No screen lock and no welcome tour: this is a lab
install -d /etc/dconf/profile /etc/dconf/db/local.d
printf 'user-db:user\nsystem-db:local\n' > /etc/dconf/profile/user
cat > /etc/dconf/db/local.d/00-mklab <<X
[org/gnome/desktop/session]
idle-delay=uint32 0
[org/gnome/desktop/screensaver]
lock-enabled=false
X
dconf update
home=$(getent passwd "$LAB_USER" | cut -d: -f6)
install -d -o "$LAB_USER" -g "$LAB_USER" "$home/.config"
[[ -e $home/.config/gnome-initial-setup-done ]] || { echo yes > "$home/.config/gnome-initial-setup-done"; chown "$LAB_USER:" "$home/.config/gnome-initial-setup-done"; }
systemctl -q set-default graphical.target

if ! command -v lxd >/dev/null; then
    log "LXD (snap)"
    snap wait system seed.loaded
    retry 3 snap install lxd >/dev/null
fi
lxd waitready --timeout 120
lxc storage show default &>/dev/null || lxd init --minimal
usermod -aG lxd "$LAB_USER"          # = root on this VM
log "$(. /etc/os-release; echo "$PRETTY_NAME"), GNOME $(dpkg-query -W -f '${Version}' gnome-shell), LXD $(lxd --version)"
