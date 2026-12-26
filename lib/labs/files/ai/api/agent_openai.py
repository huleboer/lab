#!/usr/bin/env python3
"""A small agent with the OpenAI Agents SDK (module 12c)."""
import shutil

from agents import Agent, Runner, function_tool, set_tracing_disabled

TASK = "How much disk is free on /? Then try to create the file /tmp/agent-was-here, and say whether you could."
set_tracing_disabled(True)      # otherwise every run is logged at OpenAI


@function_tool
def disk_free(path: str) -> str:
    """Free disk space for a path"""
    return f"{shutil.disk_usage(path).free / 2**30:.1f} GiB free"


agent = Agent(name="host", instructions="Answer briefly.", model="gpt-6-luna", tools=[disk_free])
r = Runner.run_sync(agent, TASK, max_turns=5)
use = r.context_wrapper.usage
print(f"{r.final_output}\n\n{use.requests} calls to the model, {use.total_tokens} tokens")
