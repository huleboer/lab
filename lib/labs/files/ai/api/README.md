# api - call the models from Python (modules 12c and 12d)

| | |
|---|---|
| `calls.py` | `calls.py claude` or `calls.py openai`: seven small calls, one function each |
| `agent_claude.py`, `agent_openai.py` | the same small agent, with each vendor's agent SDK |
| `evals.py`, `cases.jsonl` | 12 incidents with a right answer: which model and which prompt is best, and what does it cost? |

It needs an API key, which costs money: set a limit at the vendor first. In the `sandbox` lab, on agent1:

```
sandbox-env .venv/bin/python calls.py claude
```

With keys of your own, put them in `~/.config/ai-course.env` (`chmod 600`), and load them without showing them:

```
set -a; . ~/.config/ai-course.env; set +a       # ANTHROPIC_API_KEY=..., OPENAI_API_KEY=...
.venv/bin/python calls.py claude
```
