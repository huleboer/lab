# 9. Local models: Ollama and llama.cpp

> **Estimate:** Read: ~18 min | Exercises: ~2.2 h | Total: ~2½ h

## What this means

You can download a model and run it yourself. **Open weights** means that the file is free to fetch; the licence says what you may
use it for. The large closed ones (Claude, GPT, the largest Gemini) can't be downloaded.

| Good reasons | Bad reasons |
|---|---|
| the data can't leave the building | "it is free" (hardware and electricity aren't, and your time isn't) |
| it must work without a network | "it is as good as Claude" (not on your laptop) |
| many simple tasks: sort, extract, search | the hard agent work |
| learning how it works | |

Not sure whether you need this at all? [Module 9b](09b-local-or-cloud.md) compares local models with ChatGPT, Claude and Google, job by job.

### The pieces

- **llama.cpp**: the engine. A C++ program that runs models on nearly anything. File format: **GGUF**.
- **Ollama**: a friendly service around such engines: `ollama run`, a library of models, an API on port 11434. Start here.
- **Open WebUI**: a web page like ChatGPT in front of it. In the lab: <http://10.96.0.10:3000>. It can also search the web through your own
  [SearXNG](https://docs.searxng.org/). For ideas about what to connect at home (speech to text, pictures, code help, Home Assistant), see Techno Tim's
  [Self-Hosted AI That's Actually Useful](https://www.youtube.com/watch?v=GrLpdfhTwLg) (12 min, with a sponsor). It is from July 2024: use the ideas, not the model names.
- **LM Studio**, **Jan**: the same with a window, for a PC or a Mac.
- **vLLM**: for a server with many users at once (module 10).
- **Gufo**: an engine made only for AMD Ryzen AI with shared memory. See below.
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
| 20–35 B | `gemma4:26b-a4b`, `qwen3.8:27b`, `inkling-2-mini`, `qwen4:35b-a3b` | 16–40 GB | useful assistant, small agent tasks |
| 100 B and up | `mistral-5-nano` (95 B), DeepSeek V4.1 Flash | 60 GB and up | near the cloud, expensive hardware |

### Which models are current?

Read on 2026-12-27 from the models' own pages on [Hugging Face](https://huggingface.co/models?sort=trending) and [Ollama](https://ollama.com/search). Not tried by us. Check the date
before you trust the table.

| Model | From | Size | Licence | Where it can run |
|---|---|---|---|---|
| [Qwen4 35B-A3B](https://huggingface.co/Qwen/Qwen4-35B-A3B) | Alibaba, December 2026 | 36 GB in Ollama | Apache 2.0 | 48 GB card or 64 GB shared memory; fast, since only 3 B are used per token |
| [Qwen3.8 27B](https://huggingface.co/Qwen/Qwen3.8-27B) | Alibaba, August 2026 | 18 GB in Ollama | Apache 2.0 | a 24 GB card |
| [Inkling 2 Mini](https://ollama.com/library/inkling-2-mini) | Thinking Machines | 26 B, 20 GB | Apache 2.0 | a 24 GB card, a Mac with 32 GB |
| [Gemma 4](https://ollama.com/library/gemma4) | Google | 2 B to 31 B | see the page | from a phone to a 24 GB card |
| [Mistral 5 Nano](https://ollama.com/library/mistral-5-nano) ("NemoChonk"), preview | Mistral, December 2026 | 95 B, from 53 GB | its own, read it | 128 GB shared memory |
| [DeepSeek V4.1 Flash](https://huggingface.co/deepseek-ai/DeepSeek-V4.1-Flash-1214) | DeepSeek, December 2026 | 511 GB in Ollama | MIT | a server; very hard quantized on 128 GB |
| [GLM-5.4](https://huggingface.co/zai-org/GLM-5.4), [Kimi K3.1 Pro](https://huggingface.co/moonshotai/Kimi-K3.1-Pro), [Mistral Large 4](https://huggingface.co/mistralai/Mistral-Large-4-1T-A52B) | Z.ai, Moonshot, Mistral | up to 2,800 B | their own, read them | a data centre, or rented |

- **35B-A3B** means 35 billion parameters, of which 3 are used per token (a *mixture of experts*). It needs memory for 35 and has the speed of 3.
- **`:cloud` in Ollama is not local.** `glm-5.4:cloud` and `kimi-k3.1-pro:cloud` run on Ollama's servers, and your text goes there. If privacy is the reason you are here, look at the name.
- **"Open" isn't one thing.** Apache 2.0 and MIT let you do nearly anything. The makers' own licences can have limits on commercial use.
- **The table of results on a model's page is the maker's.** Test on your own tasks (module 12d).

### Reasoning models vs. Instruction models

A major development in modern models is the distinction between **instruction models** and **reasoning models**:

- **Instruction models** (or a reasoning model with thinking turned off): predict the next answer token immediately. Fast, cheap, and ideal for straightforward transforms, log parsing, and routine boilerplate.
- **Reasoning models** (most new models, open and closed: many can switch it on and off): generate hidden internal "chain-of-thought" reasoning tokens before outputting their final answer.
  - **When to use them:** Hard architectural dilemmas, tricky race conditions, subtle regex/script bugs, and incident root cause analysis where superficial answers fail.
  - **Trade-off:** Noticeably slower (often 3–5x longer per turn) and produce more tokens. Turn off thinking (`/set nothink`) or use instruction models when you just need fast summaries or formatting.

### Gufo: for AMD Ryzen AI

[Gufo](https://github.com/gufo-org/gufo) is not a model but an engine, like llama.cpp: open source (MIT), first published in August 2026, version 0.45 in December. It runs only on AMD's
chips with shared memory (*Strix Halo*, *Gorgon Halo*, *Strix Point*, *Gorgon Point*; 32 to 192 GB), with a short list of chosen models: text, search, speech, images, video, music.

| For | Against |
|---|---|
| tuned for this one chip: the project itself measured 135 tokens per second with Qwen4 35B-A3B on Strix Halo (short answers, one user) | useless on NVIDIA, Intel, Apple and ordinary Radeon cards, and in the lab VM |
| speaks both OpenAI's and Anthropic's API; made for agents that send the same long conversation again | few models: at most two of each kind |
| also has a server for speech, images and embeddings | young, and changes fast |

On such a machine, after the [set-up](https://github.com/gufo-org/gufo/blob/main/docs/quickstart.md):

```
gufo diagnose                                                    # drivers, rights, memory
gufo serve llm --model qwen4-35b-a3b-q4 --served-model-name qwen # downloads about 37 GB the first time; needs about 40 GB free
curl -s http://127.0.0.1:8080/v1/models
```

Codex, OpenCode and others connect to `http://127.0.0.1:8080/v1` ([how](https://github.com/gufo-org/gufo/blob/main/docs/server/clients.md)). **Claude Code with Qwen models isn't
supported**, says the project: every request reads the whole conversation again. Like Ollama, it has no login: keep it on `127.0.0.1`.

Another machine? Ollama or llama.cpp. Have a Ryzen AI Max? Try both, and measure (exercise 9).

### Three settings that matter

- **Context length.** Ollama gives 4,096 tokens on machines with little GPU memory, and *cuts silently* when the text is longer. That is the most common reason
  that "local models are stupid". Agents need 64,000 or more. `OLLAMA_CONTEXT_LENGTH`, or `num_ctx` per call; the lab has 32,768. It costs memory.
- **Thinking.** Many models think aloud first. On a CPU that takes minutes: `/set nothink` in the chat, `"think": false` in the API.
- **Temperature.** 0 for sorting and extracting; higher for ideas.

### Same model, worse answers?

Two people run "the same" model, and one of them finds it stupid. Level1Techs looks at why in
[What Can You Do to Make Your Local AI Give You Quality Results?](https://www.youtube.com/watch?v=YO5F3akGEzE) (October 2026, 10 min), and the forum threads
[behind it](https://forum.level1techs.com/t/pow3rtool-and-nvfp4-and-oh-my/258986) go [deeper](https://forum.level1techs.com/t/why-your-local-llm-feels-dumber-than-it-is/253917). Speed and memory are
easy to measure, so that is what people compare. The question is how much of the model survived the trip to your machine.

What can differ, roughly in the order to check it: the context that was cut (above), the wrong *chat template* or sampling settings (the model's page says which), the quantization of the
**weights**, the quantization of the **KV cache** (`OLLAMA_KV_CACHE_TYPE`; the default isn't quantized), and last the engine and the graphics card.

- **Be careful with the KV cache.** In six difficult places picked out for the video, an 8-bit cache broke the form of five tool calls; a model with 4-bit *weights* broke one, and two were unfinished. Chosen
  examples, not a failure rate, but a good reason to leave the cache alone and save memory elsewhere.

- **One different token can be enough.** In their tests a changed calculation method, with the same weights, made the model choose another network interface in a command to a router. In prose you
  wouldn't notice. In a tool call it is another port.
- **The harness hides it.** The agent gets an error, tries again, and the test ends as "passed". So count the *tool calls and retries* too, not only whether it got there.
- **Long conversations show more than short questions.** Three quick prompts prove little.
- **Different isn't always worse.** Tools such as their [Qwenception](https://pow3rtool.github.io/Qwenception/) (recorded runs, in the browser) and llama.cpp's
  [`llama-perplexity --kl-divergence`](https://github.com/ggml-org/llama.cpp/tree/master/tools/perplexity) measure the distance from the original, not who is right. For that you need your own cases (module 12d).

In practice: choose the largest quantization that fits *with the context you need*, change one thing at a time, and run the same cases before and after.

### Open WebUI, step by step

In the lab: <http://10.96.0.10:3000>. Pictures from version 0.14.3, 2026-12-28. The first account you make is the administrator, and exists only on the VM.

![The list of models](img/webui-01-model.png)

1. The name in the message box is the model that answers. Click it to change.
2. `nomic-embed-text` is in the list, but **can't chat**. It turns text into numbers for searching (module 11).
3. `qwen3.5:2b` is the one to use here. The lab chooses it for you.

![A document and a question](img/webui-02-document.png)

1. **+** > *Upload Files*.
2. Wait until the file is listed with its size.
3. A question you can check. This file is ten lines about a backup routine.

![The answer, with its source](img/webui-03-answer.png)

1. *Read file*: it used the document.
2. Both parts are right: 8 weeks, and no backup of the test machines.
3. *1 Source* shows which file. **Open the document and find the sentence.** A small model can name the right file and still read it wrong.

**Start with a short document.** This one took under half a minute on our CPU. With this repo's `labs.md` (35 kB) the model was given over 11,000 tokens, and we stopped
it after three minutes without a word. On a CPU, *reading* is what costs. The lab therefore turns off thinking and the extra calls Open WebUI makes for titles, tags and search words.
In an Open WebUI of your own you find them under *Admin Panel* > *Settings*.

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
8. **Open WebUI.** Make an account (it exists only on the VM), upload a short document, and ask about it. Ask also for something that isn't in it.
9. **Choose a model.** For your own computer, or one you would like: which model in the table fits, with 32,000 tokens of context? Write down size, licence and expected speed. If you have the
   machine: measure two of them (or Ollama against Gufo on a Ryzen AI) on *the same* three tasks from your own work.
10. **What does quantization cost?** The lab's `qwen3.5:2b` is Q8. Fetch `qwen3.5:2b-q4_K_M` as well, and run the twelve incidents in `~/ai-course/api/cases.jsonl` through both, three times. Count right answers *and* how
    often the two disagree. Is the difference bigger than between two runs of the same model?

## How to solve

1. `ollama ps` lists currently loaded models. In `/show info`, note the model's
   size and capabilities. Ask a question with an answer you can check, then see
   whether the answer stays correct with thinking turned off.
2. On our VM (6 virtual CPUs, no GPU): `qwen3.5:2b` wrote 13 tokens per second. A reasonable GPU is ten to fifty times faster (module 10).
3. ```
   curl -s http://localhost:11434/api/chat -d '{
     "model": "qwen3.5:2b", "stream": false, "think": false, "options": {"temperature": 0},
     "messages": [{"role": "user", "content": "Extract: Disk sda on birch is 91% full since Monday"}],
     "format": {"type": "object", "required": ["host", "disk", "percent"], "properties": {
       "host": {"type": "string"}, "disk": {"type": "string"}, "percent": {"type": "integer"}}}
   }' | jq -r .message.content
   ```

   Check the HTTP status, then parse and validate the returned content before
   using it. A valid shape does not make `birch`, `sda` or `91` correct.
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
   If the upload fails in a lab you made before 2026-12-28, see the pitfall in [the lab's documentation](../../labs.md).
9. Size of the file plus context must fit in memory, with some to spare (module 10 has the sum). Compare the same quantization, or you measure that instead (see 6). And quality first: a
   model that is twice as fast and wrong is slower.
10. ```bash
    ollama pull qwen3.5:2b-q4_K_M                                    # 1.9 GB
    cat > ~/quant.py <<'EOF'
    import json, pathlib, urllib.request
    MODELS = ["qwen3.5:2b", "qwen3.5:2b-q4_K_M"]
    RULES = ("Severity of this incident. high = many users or customers can't work now, or a security breach. "
             "medium = nobody is stopped yet, but it will get worse or a safety net is gone. low = the rest.")
    FORM = {"type": "object", "required": ["severity"],
            "properties": {"severity": {"type": "string", "enum": ["low", "medium", "high"]}}}
    cases = [json.loads(l) for l in (pathlib.Path.home() / "ai-course/api/cases.jsonl").read_text().splitlines()]

    def ask(model, text, seed):
        body = {"model": model, "stream": False, "think": False, "format": FORM, "options": {"seed": seed},
                "messages": [{"role": "system", "content": RULES}, {"role": "user", "content": text}]}
        r = urllib.request.urlopen("http://localhost:11434/api/chat", json.dumps(body).encode(), timeout=300)
        return json.loads(json.load(r)["message"]["content"])["severity"]

    runs = {(m, s): [ask(m, c["text"], s) for c in cases] for m in MODELS for s in (1, 2, 3)}
    for (m, s), got in runs.items():
        print(f"{m:20} run {s}: {sum(g == c['want'] for g, c in zip(got, cases))}/{len(cases)} right")
    differ = lambda a, b: sum(x != y for x, y in zip(runs[a], runs[b]))
    for m in MODELS:
        print(f"{m:20} run 1 against run 2: {differ((m, 1), (m, 2))} different")
    print("Q8 against Q4, per run:", [differ((MODELS[0], s), (MODELS[1], s)) for s in (1, 2, 3)])
    EOF
    python3 ~/quant.py
    ```
    If Q8 and Q4 disagree no more than Q8 disagrees with itself, these cases show no difference. That isn't proof that there is none: twelve short questions say little about an agent that has worked for an hour.
    With a bigger model, do the same with a task from your own work, and count the failed tool calls.
    (The script was tested against a stand-in, not with the models: write your own numbers here.)
