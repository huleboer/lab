#!/usr/bin/env python3
"""A minimal MCP server (stdio transport), standard library only, to see how MCP works."""
import json
import os
import platform
import shutil
import sys

TOOLS = [{
    "name": "host_facts",
    "description": "Facts about the machine this server runs on: OS, CPUs, load, free disk space. Read-only.",
    "inputSchema": {
        "type": "object",
        "properties": {"path": {"type": "string", "description": "Where to measure disk space (default /)"}},
    },
    "annotations": {"readOnlyHint": True},
}]


def host_facts(path="/"):
    disk = shutil.disk_usage(path)
    return {
        "hostname": platform.node(),
        "kernel": platform.release(),
        "cpus": os.cpu_count(),
        "load": os.getloadavg(),
        "disk_free_gib": round(disk.free / 2**30, 1),
        "disk_total_gib": round(disk.total / 2**30, 1),
    }


def handle(method, params):
    if method == "initialize":
        return {
            "protocolVersion": params.get("protocolVersion", "2025-06-18"),
            "capabilities": {"tools": {}},
            "serverInfo": {"name": "host-facts", "version": "1.0.0"},
        }
    if method == "ping":
        return {}
    if method == "tools/list":
        return {"tools": TOOLS}
    if method == "tools/call":
        if params.get("name") != "host_facts":
            raise ValueError(f"unknown tool {params.get('name')}")
        try:
            text, error = json.dumps(host_facts(**params.get("arguments") or {})), False
        except (OSError, TypeError) as e:
            text, error = str(e), True        # a tool error goes to the model, as text
        return {"content": [{"type": "text", "text": text}], "isError": error}
    raise NotImplementedError(method)


def serve():
    for line in sys.stdin:
        if not line.strip():
            continue
        msg = json.loads(line)
        if "id" not in msg:                   # a notification: nothing to answer
            continue
        reply = {"jsonrpc": "2.0", "id": msg["id"]}
        try:
            reply["result"] = handle(msg.get("method"), msg.get("params") or {})
        except NotImplementedError as e:
            reply["error"] = {"code": -32601, "message": f"method not found: {e}"}
        except ValueError as e:
            reply["error"] = {"code": -32602, "message": str(e)}
        print(json.dumps(reply), flush=True)  # stdout is the protocol: log to stderr only


if __name__ == "__main__":
    if "--selftest" in sys.argv:
        print(json.dumps(handle("tools/call", {"name": "host_facts"}), indent=2))
    else:
        serve()
