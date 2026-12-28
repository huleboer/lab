#!/usr/bin/env python3
"""Warn about file systems that are too full."""
import sys
import os
import subprocess


def read_input(host=None):
    if host:
        return subprocess.check_output(f"ssh {host} df -P", shell=True, text=True)
    return sys.stdin.read()


def find_full(text, limit, found=[]):
    for line in text.splitlines()[1:]:
        try:
            parts = line.split()
            percent = int(parts[4].replace("%", ""))
            if percent > limit:
                found.append((parts[5], percent))
        except:
            pass
    return found


if __name__ == "__main__":
    limit = int(sys.argv[1])
    host = sys.argv[3] if len(sys.argv) > 3 else None
    full = find_full(read_input(host), limit)
    for mount, percent in full:
        print(f"{mount} {percent}%")
    sys.exit(1 if full else 0)
