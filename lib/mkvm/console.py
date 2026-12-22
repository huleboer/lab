"""console.py - drive a libvirt guest's serial console from Python (a small 'expect').

Used by mkvm for appliances that can only be installed through their console menus.
Only the standard library: it runs 'virsh console --force <vm>' on a pseudo-terminal.

    from console import Console
    with Console("fw1", log="/tmp/fw1.log") as c:
        c.expect(r"Console type \\[vt100\\]:", timeout=300)
        c.send("vt100\\r")
"""

import os
import pty
import re
import select
import signal
import sys
import time

ANSI = re.compile(rb"\x1b\[[0-9;?]*[ -/]*[@-~]|\x1b[()][0-9A-Za-z]|\x1b[=>78]|\x0f|\x0e")


class Timeout(Exception):
    pass


class Console:
    def __init__(self, vm, log=None, echo=False):
        self.vm = vm
        self.pending = b""      # an incomplete escape sequence from the last read
        self.buf = b""          # output not yet consumed by expect(), escapes stripped
        self.log = open(log, "ab") if log else None
        self.echo = echo
        self.pid, self.fd = pty.fork()
        if self.pid == 0:
            os.execvp("virsh", ["virsh", "console", "--force", vm])

    def __enter__(self):
        return self

    def __exit__(self, *exc):
        self.close()

    def close(self):
        try:
            os.write(self.fd, b"\x1d")          # Ctrl+] leaves virsh console
            time.sleep(0.3)
            os.kill(self.pid, signal.SIGTERM)
            os.waitpid(self.pid, 0)
        except OSError:
            pass
        if self.log:
            self.log.close()

    def _read(self, timeout):
        r, _, _ = select.select([self.fd], [], [], timeout)
        if not r:
            return False
        try:
            data = os.read(self.fd, 65536)
        except OSError:
            raise EOFError(f"console of {self.vm} closed")
        if not data:
            raise EOFError(f"console of {self.vm} closed")
        if self.log:
            self.log.write(data)
            self.log.flush()
        if self.echo:
            sys.stdout.buffer.write(data)
            sys.stdout.flush()
        # Serial output comes in small pieces: keep back an escape sequence cut in two
        data = self.pending + data
        self.pending = b""
        esc = data.rfind(b"\x1b")
        if esc >= 0 and len(data) - esc < 16 and not ANSI.match(data, esc):
            data, self.pending = data[:esc], data[esc:]
        self.buf += ANSI.sub(b"", data).replace(b"\r", b"")
        self.buf = self.buf[-200000:]
        return True

    def expect(self, patterns, timeout=60):
        """Wait for one of the regex patterns; return (index, match). Consumes output up to the match."""
        if isinstance(patterns, (str, bytes)):
            patterns = [patterns]
        regs = [re.compile(p.encode() if isinstance(p, str) else p) for p in patterns]
        end = time.time() + timeout
        while True:
            for i, rx in enumerate(regs):
                m = rx.search(self.buf)
                if m:
                    self.buf = self.buf[m.end():]
                    return i, m
            left = end - time.time()
            if left <= 0:
                tail = self.buf[-600:].decode(errors="replace")
                raise Timeout(f"{self.vm}: timed out waiting for {[r.pattern for r in regs]}; last output:\n{tail}")
            self._read(min(left, 1.0))

    def drain(self, quiet=1.0):
        """Read until the console is quiet for `quiet` seconds; return what was read."""
        while self._read(quiet):
            pass
        out, self.buf = self.buf, b""
        return out.decode(errors="replace")

    def send(self, text, delay=0.0):
        """Send text; with delay, one character at a time (for slow serial input)."""
        data = text.encode() if isinstance(text, str) else text
        if delay:
            for b in data:
                os.write(self.fd, bytes([b]))
                time.sleep(delay)
        else:
            os.write(self.fd, data)

    def run(self, cmd, prompt=r"# $", timeout=120):
        """Run a shell command at a '# ' prompt; return its output (without the echoed command)."""
        marker = f"__done_{int(time.time() * 1000) % 100000}__"
        self.buf = b""
        self.send(f"{cmd}; echo {marker} $?\r")
        _, m = self.expect(rf"{marker} (\d+)\n", timeout)
        out = m.string[:m.start()].decode(errors="replace")
        status = int(m.group(1))
        # Drop the echoed command line
        out = out.split("\n", 1)[1] if "\n" in out else ""
        self.buf = m.string[m.end():]
        self.expect(prompt, 10)
        return status, out
