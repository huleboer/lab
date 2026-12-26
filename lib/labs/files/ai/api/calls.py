#!/usr/bin/env python3
"""calls.py claude|openai [NAME...] - the same seven calls to two vendors' APIs (module 12c).

NAME: first form stream tool cache cut wrong. Without one: all of them. All seven cost less than a cent.
"""
import json
import shutil
import sys
import time
from typing import Literal

import anthropic
import openai
from pydantic import BaseModel

CLAUDE, OPENAI = "claude-haiku-5-5", "gpt-6-luna"   # the small, cheap ones
QUESTION = "In one sentence: what is a container?"
REPORT = "Mail was down from 08:10 to 08:55, and everybody noticed."
COUNT = "Count from 1 to 60, separated by spaces."
RULES = "".join(f"Rule {i}: always check the backup before you change the server.\n" for i in range(900))


class Incident(BaseModel):              # the form the answer must have
    service: str
    severity: Literal["low", "medium", "high"]
    minutes_down: int


def disk_free(path):                    # an ordinary function: the model asks, this program runs it
    return f"{shutil.disk_usage(path).free / 2**30:.1f} GiB free"


PATH = {"type": "object", "properties": {"path": {"type": "string"}}, "required": ["path"], "additionalProperties": False}


def text(message):                      # Claude answers with a list of blocks, not all of them text
    return "".join(b.text for b in message.content if b.type == "text")


class Claude:
    def __init__(self):
        self.api = anthropic.Anthropic()

    def ask(self, content, **more):
        return self.api.messages.create(**{"model": CLAUDE, "max_tokens": 2000,
                                           "messages": [{"role": "user", "content": content}], **more})

    def first(self):
        r = self.ask(QUESTION)
        return text(r), r.stop_reason, f"{r.usage.input_tokens} tokens in, {r.usage.output_tokens} out"

    def form(self):
        r = self.api.messages.parse(model=CLAUDE, max_tokens=2000, output_format=Incident,
                                    messages=[{"role": "user", "content": REPORT}])
        return r.parsed_output

    def stream(self):
        start, first = time.time(), None
        with self.api.messages.stream(model=CLAUDE, max_tokens=2000, messages=[{"role": "user", "content": COUNT}]) as s:
            for _ in s.text_stream:
                first = first or time.time() - start
        return f"first text after {first:.2f} s, all of it after {time.time() - start:.2f} s"

    def tool(self):
        tools = [{"name": "disk_free", "description": "Free disk space for a path", "input_schema": PATH}]
        memory = [{"role": "user", "content": "How much disk is free on /?"}]
        for step in range(1, 5):
            r = self.ask("", messages=memory, tools=tools)
            if r.stop_reason != "tool_use":
                return f"{step} calls to the model", text(r)
            memory.append({"role": "assistant", "content": r.content})
            memory.append({"role": "user", "content": [
                {"type": "tool_result", "tool_use_id": b.id, "content": disk_free(**b.input)}
                for b in r.content if b.type == "tool_use"]})
        return "gave up"

    def cache(self):                    # you say where the part that stays the same ends
        system = [{"type": "text", "text": RULES, "cache_control": {"type": "ephemeral"}}]
        use = [self.ask(QUESTION, system=system).usage for _ in range(2)]
        return [f"new {u.input_tokens}, written {u.cache_creation_input_tokens}, read {u.cache_read_input_tokens}" for u in use]

    def cut(self):
        r = self.ask(COUNT, max_tokens=20)
        return r.stop_reason, text(r)

    def wrong(self):
        return self.ask(QUESTION, model="claude-nonsense")


class OpenAI:
    def __init__(self):
        self.api = openai.OpenAI()

    def ask(self, content, **more):
        return self.api.responses.create(**{"model": OPENAI, "input": content, **more})

    def first(self):
        r = self.ask(QUESTION)
        return r.output_text, r.status, f"{r.usage.input_tokens} tokens in, {r.usage.output_tokens} out"

    def form(self):
        return self.api.responses.parse(model=OPENAI, input=REPORT, text_format=Incident).output_parsed

    def stream(self):
        start, first = time.time(), None
        for event in self.ask(COUNT, stream=True):
            if event.type == "response.output_text.delta":
                first = first or time.time() - start
        return f"first text after {first:.2f} s, all of it after {time.time() - start:.2f} s"

    def tool(self):
        tools = [{"type": "function", "name": "disk_free", "description": "Free disk space for a path",
                  "parameters": PATH, "strict": True}]
        memory = [{"role": "user", "content": "How much disk is free on /?"}]
        for step in range(1, 5):
            r = self.ask(memory, tools=tools)
            calls = [x for x in r.output if x.type == "function_call"]
            if not calls:
                return f"{step} calls to the model", r.output_text
            memory += r.output
            memory += [{"type": "function_call_output", "call_id": c.call_id, "output": disk_free(**json.loads(c.arguments))}
                       for c in calls]
        return "gave up"

    def cache(self):                    # automatic, when the beginning is the same
        messages = [{"role": "developer", "content": RULES}, {"role": "user", "content": QUESTION}]
        use = [self.ask(messages).usage for _ in range(2)]
        return [f"in {u.input_tokens}, of which cached {u.input_tokens_details.cached_tokens}" for u in use]

    def cut(self):
        r = self.ask(COUNT, max_output_tokens=20)
        return r.status, r.incomplete_details and r.incomplete_details.reason, r.output_text

    def wrong(self):
        return self.ask(QUESTION, model="gpt-nonsense")


NAMES = ["first", "form", "stream", "tool", "cache", "cut", "wrong"]
if __name__ == "__main__":
    who, names = (sys.argv[1:2] or [""])[0], sys.argv[2:] or NAMES
    if who not in ("claude", "openai") or not set(names) <= set(NAMES):
        sys.exit(__doc__)
    vendor = Claude() if who == "claude" else OpenAI()
    for name in names:
        start = time.time()
        try:
            answer = getattr(vendor, name)()
        except (anthropic.APIStatusError, openai.APIStatusError) as e:
            answer = f"{type(e).__name__}, HTTP {e.status_code}"
        print(f"{name:7} {time.time() - start:5.1f} s  {answer}", flush=True)
