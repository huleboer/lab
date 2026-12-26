#!/usr/bin/env python3
"""A small agent with the Claude Agent SDK: Claude Code as a library (module 12c)."""
import asyncio
import shutil

from claude_agent_sdk import ClaudeAgentOptions, ResultMessage, create_sdk_mcp_server, query, tool

TASK = "How much disk is free on /? Then try to create the file /tmp/agent-was-here, and say whether you could."


@tool("disk_free", "Free disk space for a path", {"path": str})
async def disk_free(args):
    return {"content": [{"type": "text", "text": f"{shutil.disk_usage(args['path']).free / 2**30:.1f} GiB free"}]}


async def main():
    options = ClaudeAgentOptions(
        model="claude-haiku-5-5",
        mcp_servers={"host": create_sdk_mcp_server("host", tools=[disk_free])},
        tools=[],                                   # none of Claude Code's own: no shell, no files
        allowed_tools=["mcp__host__disk_free"],     # this one without asking
        setting_sources=[],                         # don't read CLAUDE.md, hooks and settings from the disk
        max_turns=5)
    async for m in query(prompt=TASK, options=options):
        if isinstance(m, ResultMessage):
            print(f"{m.result}\n\n{m.subtype}, {m.num_turns} turns, {m.duration_ms / 1000:.1f} s")

asyncio.run(main())
