
#!/usr/bin/env python3
"""One guard for four agents: a hook that refuses shell commands that push or delete recursively.

Claude Code, Codex and Copilot: exit code 2 and the reason on stderr is a no.
Antigravity (--agy): exit code 0 and JSON. When the call can't be read, the answer is no.
"""
import json
import re
import sys

BAD = r"\bgit\b.*\bpush\b|\brm\b.*\s(-\w*[rR]|--recursive)"


def command(e):
    args = e.get("tool_input") or e.get("toolArgs") or (e.get("toolCall") or {}).get("args") or {}
    if isinstance(args, str):
        args = json.loads(args)
    return str(args.get("command") or args.get("CommandLine") or "")


antigravity = "--agy" in sys.argv
try:
    bad = re.search(BAD, command(json.load(sys.stdin)))
    why = "Blocked by guard.py: push and recursive delete are for people" if bad else ""
except Exception as x:
    why = f"Blocked by guard.py: can't read the call ({x})"
if antigravity:
    print(json.dumps({"decision": "deny", "reason": why} if why else {}))
elif why:
    print(why, file=sys.stderr)
    sys.exit(2)
