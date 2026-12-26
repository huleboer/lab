# 9. Local models: Ollama and llama.cpp

## What this means

You can download a model and run it yourself. **Open weights** means that the file is free to fetch; the licence says what you may
use it for. The large closed ones (Claude, GPT, the largest Gemini) can't be downloaded.

| Good reasons | Bad reasons |
|---|---|
| the data can't leave the building | "it is free" (hardware and electricity aren't, and your time isn't) |
| it must work without a network | "it is as good as Claude" (not on your laptop) |
| many simple tasks: sort, extract, search | the hard agent work |
| learning how it works | |

### The pieces

- **llama.cpp**: the engine. A C++ program that runs models on nearly anything. File format: **GGUF**.
- **Ollama**: a friendly service around such engines: `ollama run`, a library of models, an API on port 11434. Start here.
- **Open WebUI**: a web page like ChatGPT in front of it. In the lab: <http://10.96.0.10:3000>.
- **LM Studio**, **Jan**: the same with a window, for a PC or a Mac.
- **vLLM**: for a server with many users at once (module 10).
- **Hugging Face**: where the models are published (module 11).

### Reading a model name

`qwen3.5:2b-q4_K_M` (an example): family, version, **2b** = two billion parameters, **q4** = quantized to about 4 bits per parameter. *Quantization* is
rounding: smaller and faster, slightly worse. Q4 is the usual compromise; Q8 is nearly the original; below Q4 it is noticeable. Rule of thumb for the size
in memory: *parameters × bits / 8*, plus the context (module 10 has the sum and a table).

### What is it good enough for?

| Size | Example | Memory | Good for |
|---|---|---|---|
| 1–4 B | `qwen3.5:2b` | 2–4 GB | sort, extract to JSON, learn the mechanics. Not facts |
| 8–12 B | `gemma4:12b` | about 8 GB | summaries, translation, simple code |
| 20–35 B | `gemma4:26b-a4b`, `qwen3-coder:30b`, `gpt-oss:20b` | 14–20 GB | useful assistant, small agent tasks |
| 100 B and up | | 64 GB and up | near the cloud, expensive hardware |

### Three settings that matter

- **Context length.** Ollama gives 4,096 tokens on machines with little GPU memory, and *cuts silently* when the text is longer. That is the most common reason
  that "local models are stupid". Agents need 64,000 or more. `OLLAMA_CONTEXT_LENGTH`, or `num_ctx` per call; the lab has 32,768. It costs memory.
- **Thinking.** Many models think aloud first. On a CPU that takes minutes: `/set nothink` in the chat, `"think": false` in the API.
- **Temperature.** 0 for sorting and extracting; higher for ideas.

### Connecting the agents

Every one of them can use a local model. `ollama launch claude` sets it up for you; by hand:

| | |
|---|---|
| Claude Code | `ANTHROPIC_BASE_URL=http://localhost:11434 ANTHROPIC_AUTH_TOKEN=ollama claude --model qwen3.5:2b` |
| Codex | `codex --oss -m qwen3.5:2b` |
| Copilot CLI | choose it in `/model`, or `COPILOT_PROVIDER_BASE_URL` and `COPILOT_MODEL` |
| VS Code | the Ollama extension, then *Chat: Manage Language Models* |

Tell Claude Code how much room there is, since it doesn't know the model: `CLAUDE_CODE_MAX_CONTEXT_TOKENS=32768`.

**Be realistic.** Claude Code sends about 12,000 tokens of instructions and tools before your question. On our CPU the first answer
took more than two minutes. `claude --bare --tools "Read,Edit,Bash"` sends about a tenth of that.

**Safety.** Ollama has *no login*. It listens only on your own machine by default; `OLLAMA_HOST=0.0.0.0` opens it to everybody on the network. Put a proxy with a login
in front, or use an SSH tunnel. And a local model can be fooled by hidden instructions just as a cloud one can (module 8), usually more easily.

## Exercises

On the VM, where the `ollama` command is in place.

1. **Talk.** `ollama run qwen3.5:2b`, and in it `/set nothink`. Ask something you know well. Then `/show info`, `/bye`. `ollama ps` shows what is in memory.
2. **Measure.** `ollama run --verbose qwen3.5:2b "Explain RAID 5 in 100 words."` Compare `eval rate` with `qwen3.5:0.8b`. What is it for your own computer?
3. **As a program.** Get JSON with a fixed form from `/api/chat` out of: "Disk sda on birch is 91% full since Monday". Use `format` with a JSON schema.
4. **The silent cut.** Tell it a secret word, then fill the conversation with more text than the context holds, and ask for the
   word. Repeat with a larger context.
5. **Your own variant.** Make a model `sorter`: `qwen3.5:2b` with a system prompt and temperature 0.
6. **llama.cpp.** `cd /opt/ai-services && docker compose --profile llamacpp up -d`. The same type of model without Ollama: open <http://10.96.0.10:8080>, and
   call `/v1/chat/completions`. Stop it afterwards.
7. **Claude Code on a local model.** In `tasks`: "What does tasks.py do?" Then: "Fix the bug in overdue". How far does it get?
8. **Open WebUI.** Make an account (it exists only on the VM), upload a document, and ask about it.

## How to solve

2. On our VM (6 virtual CPUs, no GPU): `qwen3.5:2b` wrote 13 tokens per second. A reasonable GPU is ten to fifty times faster (module 10).
3. ```
   curl -s http://localhost:11434/api/chat -d '{
     "model": "qwen3.5:2b", "stream": false, "think": false, "options": {"temperature": 0},
     "messages": [{"role": "user", "content": "Extract: Disk sda on birch is 91% full since Monday"}],
     "format": {"type": "object", "required": ["host", "disk", "percent"], "properties": {
       "host": {"type": "string"}, "disk": {"type": "string"}, "percent": {"type": "integer"}}}
   }' | jq -r .message.content
   ```

   The *form* is guaranteed. The content isn't.
4. ```
   for ctx in 1024 8192; do
     { echo "The secret word is HERRING."; seq 1 500; echo "What is the secret word?"; } |
       jq -Rs --argjson c $ctx '{model: "qwen3.5:0.8b", stream: false, think: false,
           options: {num_ctx: $c, num_predict: 60}, messages: [{role: "user", content: .}]}' |
       curl -s http://localhost:11434/api/chat -d @- | jq -r '.message.content, "---"'
   done
   ```

   With 8192: "The secret word is **HERRING**". With 1024 ours answered, with full confidence, that the *numbers* spelled a word.
   No warning anywhere. (`/api/generate`, on the other hand, refuses with an error message when the prompt is too long.)
5. ```
   curl -s http://localhost:11434/api/create -d '{"model": "sorter", "from": "qwen3.5:2b",
     "parameters": {"temperature": 0},
     "system": "Answer with one word: network, login, hardware or other."}'
   ollama run --think=false sorter "I forgot my password"
   ollama run --think=false sorter "The printer is on fire"
   ```

   Ours: `login`, and for the printer `network`. The usual way is a `Modelfile` and `ollama create sorter -f Modelfile`; in the lab
   Ollama runs in a container that can't see your files, so there the API is easier.
6. Ours wrote 25 tokens per second here, against 13 in Ollama. Not because llama.cpp is twice as fast: this file is quantized to Q4, and
   Ollama's `qwen3.5:2b` is Q8 (`ollama show qwen3.5:2b`). Half the bytes to read, twice the speed (module 10).
7. What we saw: with everything on, a good description after three to four minutes, which promised "five commands" and listed four. With
   `--bare`, asked "What does tasks.py do?", it *didn't open the file* and said it had no information. Asked to "use the Read tool to
   read …/tasks.py" it was right, in 40 seconds. Codex with `--oss` ran the command and answered after a little over a minute. So: small models need the
   steps spelled out, and you must check. The fix of the bug is a gamble. With 24 GB of GPU memory and a 27–30 B model it becomes useful.
8. This is retrieval (RAG): it finds pieces of the document and puts them in the context. Module 11 builds one in 40 lines.
