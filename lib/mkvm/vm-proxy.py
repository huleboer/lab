#!/usr/bin/env python3
# vm-proxy.py - resolve a lab VM name to its address and connect a TCP stream to it,
# for use as an ssh ProxyCommand (so 'ssh <vm>.<lab>.<domain>' just works without the
# host's resolver knowing the libvirt networks). It asks libvirt (virsh) directly, so
# it works whatever /etc/resolv.conf says.
#
#   ssh ... -o ProxyCommand="vm-proxy %h %p"
#
# A name matches a VM by: the DNS names libvirt holds for it (the FQDN, the short host
# name and the hypervisor name <prefix>-<short>), or the reservation/lease host name.
# LIBVIRT_DEFAULT_URI is honoured; from a remote machine, run it on the KVM host
# (ssh ProxyJump), because the VM address is only reachable from there.
import os
import socket
import subprocess
import sys
import xml.etree.ElementTree as ET

URI = os.environ.get("LIBVIRT_DEFAULT_URI", "qemu:///system")


def virsh(*args):
    try:
        out = subprocess.run(["virsh", "-c", URI, "-q", *args],
                             capture_output=True, text=True, timeout=15)
        return out.stdout
    except (OSError, subprocess.SubprocessError):
        return ""


def names_for_ip(host):
    """Build name -> ip from every network's DHCP reservations and DNS host entries."""
    mapping = {}
    for line in virsh("net-list", "--name").splitlines():
        net = line.strip()
        if not net:
            continue
        try:
            root = ET.fromstring(virsh("net-dumpxml", net) or "<network/>")
        except ET.ParseError:
            continue
        for h in root.findall(".//ip/dhcp/host"):
            ip, name = h.get("ip"), h.get("name")
            if ip and name:
                mapping.setdefault(name.lower(), ip)
        for h in root.findall(".//dns/host"):
            ip = h.get("ip")
            for hn in h.findall("hostname"):
                if ip and hn.text:
                    mapping.setdefault(hn.text.lower(), ip)
    return mapping


def resolve(host):
    host = host.lower()
    # A literal address: pass it through
    try:
        socket.inet_aton(host)
        return host
    except OSError:
        pass
    mapping = names_for_ip(host)
    if host in mapping:
        return mapping[host]
    short = host.split(".", 1)[0]
    if short in mapping:
        return mapping[short]
    # DHCP leases, as a fallback (a VM that answered but has no reservation)
    for net in virsh("net-list", "--name").splitlines():
        for row in virsh("net-dhcp-leases", net.strip()).splitlines():
            cols = row.split()
            if len(cols) >= 6 and cols[5].split(".")[0].lower() == short:
                return cols[4].split("/")[0]
    return None


def main():
    if len(sys.argv) != 3:
        sys.exit("usage: vm-proxy <host> <port>")
    host, port = sys.argv[1], int(sys.argv[2])
    ip = resolve(host)
    if not ip:
        sys.exit(f"vm-proxy: can't resolve '{host}' to a lab VM (is the lab up?)")
    try:
        sock = socket.create_connection((ip, port), timeout=15)
    except OSError as e:
        sys.exit(f"vm-proxy: can't connect to {ip}:{port}: {e}")
    # Shuttle stdin/stdout <-> socket (blocking select) until either side closes
    import select
    stdin_fd, stdout_fd, sock_fd = 0, 1, sock.fileno()
    sock.setblocking(True)
    open_fds = [stdin_fd, sock_fd]
    while open_fds:
        r, _, _ = select.select(open_fds, [], [])
        if stdin_fd in r:
            data = os.read(stdin_fd, 65536)
            if data:
                sock.sendall(data)
            else:
                open_fds.remove(stdin_fd)
                try:
                    sock.shutdown(socket.SHUT_WR)
                except OSError:
                    pass
        if sock_fd in r:
            data = sock.recv(65536)
            if data:
                os.write(stdout_fd, data)
            else:
                break


if __name__ == "__main__":
    main()
