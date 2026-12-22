#!/usr/bin/env python3
"""pfsense.py - unattended pfSense install through the Netgate Installer, for mkvm.

    pfsense.py install <spec.json>
    pfsense.py serial-iso <installer.iso> <copy.iso>

serial-iso: the installer ISO boots on the video console only (the CD boot path
ignores /boot.config). The copy gets console="comconsole" in /boot/loader.conf,
patched in place at the same size, so the hidden boot images stay intact.

The Netgate Installer has no answer file, but its menus are a front end to an HTTP
API on the installer itself. Over the serial console this script gets to the
installer's rescue shell and drives that API with curl: WAN on DHCP (it downloads
pfSense from Netgate), disk, version, install. Then it rewrites the new system's
config.xml from the spec (hostname, interfaces, IPs, gateways, DHCP, SSH, admin
password) and reboots into it.

spec.json (written by mkvm):
  vm        libvirt domain name
  hostname, domain
  password  admin password (GUI, SSH and console)
  version   part of the version to install, e.g. "2.8"; empty = the newest offered
  fs        "UFS" or "ZFS"
  log       console log file
  nics      in NIC order: vtnet0 = WAN, vtnet1 = LAN, vtnet2... = OPT1...
            each: {"descr": "WAN", "ip": "10.0.0.2/24" or "dhcp" or "",
                   "gw": "10.0.0.1" or "", "dhcp": "10.0.0.100-10.0.0.199" or ""}
"""

import base64
import gzip
import json
import re
import sys
import time
import xml.etree.ElementTree as ET
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from console import Console, Timeout  # noqa: E402

API = 'A(){ curl --cacert /var/etc/cert.pem -sN "$@" | jq -M -c .; }; U=https://installer.pfsense/installer'


def log(msg):
    print(f"pfsense: {msg}", flush=True)


class Installer:
    def __init__(self, con):
        self.c = con

    def sh(self, cmd, timeout=120, check=True):
        st, out = self.c.run(cmd, timeout=timeout)
        if check and st != 0:
            raise RuntimeError(f"command failed ({st}): {cmd}\n{out}")
        return out

    def api(self, endpoint, *data, timeout=120, retries=0):
        args = " ".join(f"-d '{d}'" for d in data)
        for attempt in range(retries + 1):
            out = self.sh(f"A {args} $U/{endpoint}", timeout=timeout).strip()
            last = out.splitlines()[-1] if out else ""
            try:
                res = json.loads(last)
            except ValueError:
                res = {"status": "fail", "message": out}
            if res.get("status") == "ok":
                return res
            if attempt < retries:
                time.sleep(10)
        raise RuntimeError(f"installer API {endpoint} {data}: {res}")

    def info(self):
        return json.loads(self.sh("A $U/info").strip().splitlines()[-1])


def build_config(xml_text, spec):
    """The installer's default config.xml, changed to the spec."""
    root = ET.fromstring(xml_text)

    def sub(parent, tag, text=None):
        e = ET.SubElement(parent, tag)
        if text is not None:
            e.text = text
        return e

    def child(parent, tag):
        e = parent.find(tag)
        return e if e is not None else sub(parent, tag)

    system = root.find("system")
    child(system, "hostname").text = spec["hostname"]
    child(system, "domain").text = spec["domain"]
    for u in system.findall("user"):
        if u.findtext("name") == "admin":
            child(u, "bcrypt-hash").text = "@ADMIN_HASH@"
    ssh = child(system, "ssh")
    child(ssh, "enable").text = "enabled"

    # Interfaces: vtnet0 = wan, vtnet1 = lan, vtnet2... = opt1...
    ifaces = root.find("interfaces")
    for e in list(ifaces):
        ifaces.remove(e)
    for tag in ("gateways", "dhcpd", "dhcpdv6"):
        e = root.find(tag)
        if e is not None:
            root.remove(e)
    gateways = ET.Element("gateways")
    dhcpd = ET.Element("dhcpd")
    default_gw = None
    for n, nic in enumerate(spec["nics"]):
        name = "wan" if n == 0 else "lan" if n == 1 else f"opt{n - 1}"
        descr = nic.get("descr") or name.upper()
        e = sub(ifaces, name)
        sub(e, "enable")
        sub(e, "if", f"vtnet{n}")
        sub(e, "descr", descr)
        ip = nic.get("ip") or ""
        if ip == "dhcp":
            sub(e, "ipaddr", "dhcp")
        elif ip:
            addr, prefix = ip.split("/")
            sub(e, "ipaddr", addr)
            sub(e, "subnet", prefix)
        sub(e, "spoofmac")
        if nic.get("gw"):
            gwname = re.sub(r"\W", "", descr.upper()) + "_GW"
            g = sub(gateways, "gateway_item")
            sub(g, "interface", name)
            sub(g, "gateway", nic["gw"])
            sub(g, "name", gwname)
            sub(g, "weight", "1")
            sub(g, "ipprotocol", "inet")
            sub(g, "descr", f"{descr} gateway")
            sub(e, "gateway", gwname)
            default_gw = default_gw or gwname
        if nic.get("dhcp"):
            start, end = nic["dhcp"].split("-")
            d = sub(dhcpd, name)
            sub(d, "enable")
            r = sub(d, "range")
            sub(r, "from", start)
            sub(r, "to", end)
    if default_gw:
        sub(gateways, "defaultgw4", default_gw)
    pos = list(root).index(ifaces) + 1
    root.insert(pos, gateways)
    root.insert(pos + 1, dhcpd)

    ET.indent(root, space="\t")
    return '<?xml version="1.0"?>\n' + ET.tostring(root, encoding="unicode") + "\n"


def push_file(inst, data, path):
    """Copy bytes to a file in the guest through the console (gzip + base64, line by line)."""
    b64 = base64.encodebytes(gzip.compress(data)).decode()
    c = inst.c
    c.buf = b""
    c.send("cat > /tmp/push.b64 <<'__EOF__'\r")
    for line in b64.splitlines():
        c.send(line + "\r")
        c.expect(re.escape(line[-20:]), 10)        # wait for the echo: simple flow control
    c.send("__EOF__\r")
    c.expect(r"# $", 10)
    inst.sh(f"b64decode -r < /tmp/push.b64 | gunzip > {path}")
    size = int(inst.sh(f"wc -c < {path}").strip())
    if size != len(data):
        raise RuntimeError(f"copy of {path} is {size} bytes, expected {len(data)}")


def pull_file(inst, path):
    out = inst.sh(f"gzip -9c {path} | b64encode -r x")
    return gzip.decompress(base64.b64decode("".join(out.split())))


def serial_iso(src, dst):
    import shutil
    import subprocess
    out = subprocess.run(["xorriso", "-indev", src, "-find", "/boot/loader.conf", "-exec", "report_lba"],
                         capture_output=True, text=True).stdout
    m = re.search(r"File data lba:\s*0\s*,\s*(\d+)\s*,\s*\d+\s*,\s*(\d+)\s*,\s*'/boot/loader.conf'", out)
    if not m:
        raise RuntimeError(f"no /boot/loader.conf in {src}")
    lba, size = int(m.group(1)), int(m.group(2))
    with open(src, "rb") as f:
        f.seek(lba * 2048)
        old = f.read(size).decode()
    # Make room: drop settings for Netgate hardware and comments, add the serial console
    keep = [ln for ln in old.splitlines()
            if ln.strip() and not ln.startswith("#") and not ln.startswith("hw.e6000sw")
            and not ln.startswith("kern.shutdown.secure_halt") and not ln.startswith("console=")]
    tail = [ln for ln in keep if ln.startswith("loader_conf_files")]
    body = [ln for ln in keep if ln not in tail] + ['boot_serial="YES"', 'console="comconsole"'] + tail
    new = ("\n".join(body) + "\n").encode()
    if len(new) != size and len(new) > size - 2:
        raise RuntimeError(f"serial console settings don't fit in {src}:/boot/loader.conf ({len(new)} > {size})")
    if len(new) < size:                       # pad with a comment line to the same size
        new += b"#" * (size - len(new) - 1) + b"\n"
    shutil.copyfile(src, dst + ".tmp")
    with open(dst + ".tmp", "r+b") as f:
        f.seek(lba * 2048)
        f.write(new)
    Path(dst + ".tmp").rename(dst)


def install(spec_file):
    spec = json.loads(Path(spec_file).read_text())
    if len(spec["nics"]) < 2:
        sys.exit("pfsense: needs at least two NICs (WAN and LAN)")
    vm = spec["vm"]
    with Console(vm, log=spec.get("log")) as c:
        log("waiting for the installer to boot")
        c.expect(r"Console type \[vt100\]:", timeout=600)
        c.send("vt100\r")
        c.expect(r"\[Accept\]", 60)
        time.sleep(1)
        c.send("\r")                                 # accept the copyright notice
        c.expect(r"Rescue Shell", 60)
        time.sleep(1)
        c.send("R\r")                                # menu: Rescue Shell
        c.expect(r"type 'exit' to return", 30)
        c.expect(r"# $", 30)
        inst = Installer(c)
        inst.sh("unset HISTFILE; " + API)

        log("network: WAN vtnet0 on DHCP (the installer downloads pfSense)")
        inst.api("nic-assign", "wan=vtnet0")
        inst.api("nic-assign", "lan=vtnet1")
        inst.api("nic-mode", "if=wan", "mode=dhcp")
        inst.api("connectivity-check", retries=6, timeout=120)
        inst.api("eligibility-check", timeout=180)

        info = inst.info()
        disk = info["disks"][0]["name"]
        log(f"disk {disk}: {spec.get('fs', 'UFS')}, GPT")
        inst.api("disk-fs-type", f"fstype={spec.get('fs', 'UFS')}")
        inst.api("disk-part-scheme", "scheme=GPT")
        inst.api("console-serial", "enable=true")
        inst.api("disk-add", f"disk={disk}")
        inst.api("disk-commit-pre-check")
        inst.api("disk-commit", "accept=1", timeout=300)

        inst.api("fetch-repos", timeout=300, retries=2)
        repos = inst.info()["repos"]
        want = spec.get("version") or ""
        pick = next((r for r in repos if want and (want in r["name"].replace("_", ".") or want in r["desc"])),
                    None if want else repos[0])
        if not pick:
            raise RuntimeError(f"no version matching '{want}'; offered: {[r['desc'] for r in repos]}")
        log(f"installing {pick['desc']} (offered: {', '.join(r['desc'] for r in repos)})")
        inst.api("setup-repo", f"repo={pick['id']}")
        # install streams progress text, not JSON: no jq here
        out = inst.sh("curl --cacert /var/etc/cert.pem -sN -d no-umount=1 $U/install > /tmp/install.log 2>&1;"
                      " tail -3 /tmp/install.log", timeout=3600, check=False)
        if "INSTALL-DONE" not in inst.info()["state"]:
            raise RuntimeError(f"install failed:\n{out}\n(see /tmp/install.log in the installer)")

        log("writing config.xml")
        mnt = inst.info()["install_settings"]["mountp"]
        conf = f"{mnt}/cf/conf"
        xml = build_config(pull_file(inst, f"{conf}/config.xml").decode(), spec)
        push_file(inst, xml.encode(), f"{conf}/config.xml")
        pw = base64.b64encode(spec["password"].encode()).decode()
        inst.sh(f"H=$(chroot {mnt} /usr/local/bin/php -r 'echo password_hash(base64_decode($argv[1]), PASSWORD_BCRYPT);' {pw})"
                f" && [ -n \"$H\" ] && sed -i '' \"s|@ADMIN_HASH@|$H|\" {conf}/config.xml")
        inst.sh(f"! grep -q @ADMIN_HASH@ {conf}/config.xml")
        # Without these the first boot would import the installer's network settings and start the wizard
        inst.sh(f"rm -f {conf}/trigger_initial_wizard {conf}/installer-settings.json")

        log("rebooting into pfSense")
        inst.sh("A $U/disk-umount", check=False)
        c.send("curl --cacert /var/etc/cert.pem -sN -d confirm=1 $U/reboot\r")
        c.expect(r"Enter an option:", timeout=900)
        log("pfSense is up")


def main():
    if len(sys.argv) == 3 and sys.argv[1] == "install":
        install(sys.argv[2])
    elif len(sys.argv) == 4 and sys.argv[1] == "serial-iso":
        serial_iso(sys.argv[2], sys.argv[3])
    else:
        sys.exit(__doc__)


if __name__ == "__main__":
    try:
        main()
    except (Timeout, RuntimeError, EOFError) as e:
        sys.exit(f"pfsense: {e}")
