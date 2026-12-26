#!/usr/bin/env python3
"""evals.py [-n TIMES] [-p PROMPT] MODEL... - which model, and which prompt? (module 12d)

Asks every model for the severity of every incident in cases.jsonl, TIMES times (default 3), with each
prompt in PROMPTS, and counts right answers, time and cost. The small models cost less than a cent, the large up to about ten.
"""
import argparse
import json
import time
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from typing import Literal

import anthropic
import openai
from pydantic import BaseModel

PROMPTS = {
    "short": "Severity of this incident: low, medium or high.",
    "rules": "Severity of this incident. high = many users or customers can't work now, or a security breach. "
             "medium = nobody is stopped yet, but it will get worse or a safety net is gone. low = the rest.",
}
# USD per million tokens, in and out, read 2026-12-26: platform.claude.com/docs/en/about-claude/pricing
# and developers.openai.com/api/docs/pricing
PRICES = {"claude-haiku-5-5": (0.10, 0.50), "claude-sonnet-5-6": (2, 10), "claude-opus-5-6": (4, 20),
          "gpt-6-luna": (0.10, 0.50), "gpt-6.2-sol": (2, 10)}


class Answer(BaseModel):
    severity: Literal["low", "medium", "high"]


def ask(model, prompt, text):
    """The answer, tokens in, tokens out."""
    if model.startswith("claude"):
        r = claude.messages.parse(model=model, max_tokens=4000, system=prompt, output_format=Answer,
                                  messages=[{"role": "user", "content": text}])
        answer = r.parsed_output
    else:
        r = gpt.responses.parse(model=model, instructions=prompt, input=text, text_format=Answer)
        answer = r.output_parsed
    return answer.severity if answer else "no answer", r.usage.input_tokens, r.usage.output_tokens


parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
parser.add_argument("models", nargs="+", metavar="MODEL", choices=PRICES)
parser.add_argument("-n", type=int, default=3)
parser.add_argument("-p", choices=PROMPTS, help="only this prompt")
args = parser.parse_args()
claude = anthropic.Anthropic() if any(m.startswith("claude") for m in args.models) else None
gpt = openai.OpenAI() if any(m.startswith("gpt") for m in args.models) else None
cases = [json.loads(line) for line in Path(__file__).with_name("cases.jsonl").read_text().splitlines()] * args.n

for model in args.models:
    for name in [args.p] if args.p else PROMPTS:
        start = time.time()
        with ThreadPoolExecutor(6) as pool:
            answers = list(pool.map(lambda c: ask(model, PROMPTS[name], c["text"]), cases))
        wrong = {}
        for case, (got, _, _) in zip(cases, answers):
            if got != case["want"]:
                key = f"{got}, not {case['want']}: {case['text']}"
                wrong[key] = wrong.get(key, 0) + 1
        cost = sum(i * PRICES[model][0] + o * PRICES[model][1] for _, i, o in answers) / 1e6
        print(f"{model:18} {name:6} {len(cases) - sum(wrong.values()):3}/{len(cases)} right  {time.time() - start:4.0f} s  "
              f"${1000 * cost / len(cases):.2f} per 1000", flush=True)
        for key, times in wrong.items():
            print(f"    {times}x {key}")
