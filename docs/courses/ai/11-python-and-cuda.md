# 11. Under the hood: Hugging Face, PyTorch, CUDA

> **Estimate:** Read: ~12 min | Exercises: ~1.8 h | Total: ~2 h

You don't need this to *use* AI. You need it to understand what people talk about, to run a model
that isn't in Ollama, and to find out why "it doesn't use the GPU".

## What this means

### The layers

```
your program, Open WebUI, ComfyUI
   transformers, diffusers, sentence-transformers, vLLM       "load this model and use it"
      PyTorch  (or TensorFlow, JAX)                           arithmetic on large tables; training
         CUDA libraries: cuBLAS, cuDNN, NCCL                  the same arithmetic, tuned for the GPU
            CUDA runtime                                      start work on the GPU, move memory
               NVIDIA driver (a kernel module)                talks to the card
                  the card
```

Ollama and llama.cpp are the shortcut: one program in C++, straight down to CUDA, ROCm, Vulkan or
Metal, without Python.

### CUDA, properly

A CPU has a few fast cores that do different things. A GPU has thousands of simple ones that do *the
same thing to many numbers at once*. AI is multiplying large tables of numbers, which is exactly that.

**CUDA** is NVIDIA's way of letting ordinary programs use the GPU for this: a programming language
extension, a runtime, and above all fifteen years of tuned libraries. It runs on NVIDIA cards only.
This is why NVIDIA dominates: not only the card, but everything that was written for it. AMD's
answer is **ROCm** (made to be so like CUDA that PyTorch code runs unchanged, and even calls it
`torch.cuda`), Intel's is **oneAPI**, Apple's is **Metal**.

The word is used for three different things, and mixing them up is the usual problem:

| | What it is | Do you install it? |
|---|---|---|
| **The driver** | kernel module; `nvidia-smi` belongs to it | **yes**, from the distribution |
| **CUDA runtime and libraries** | what programs link to | **no**: comes with PyTorch, Ollama and containers |
| **CUDA Toolkit** | compiler `nvcc` and headers | only to *compile* CUDA code |

So: **a new enough driver on the host is nearly always all you need.** The driver runs programs made
for older CUDA versions, not newer ones. "CUDA Version: 13.x" in `nvidia-smi` means *the newest this
driver can run*, not that CUDA is installed. Each CUDA version states its minimum driver
(<https://docs.nvidia.com/deploy/cuda-compatibility/>); 13.x needs at least 580.

In containers: the driver on the host, the rest in the image, and the **NVIDIA Container Toolkit** joins
them: `docker run --gpus all …`.

### The Python libraries

| Library | For | Meet it when |
|---|---|---|
| **NumPy, pandas** | tables of numbers, data | always |
| **scikit-learn** | classic machine learning: is this mail spam, what will the disk use be | you have a table, not text. Fast, on a CPU, often better than an LLM for that |
| **PyTorch** | neural networks; the standard in research and for language models | almost every new model |
| **TensorFlow** / **Keras** | the same, from Google; much used in older production code and on phones. Keras runs on top of TensorFlow, PyTorch or JAX | existing projects |
| **JAX** | the same, for very large training on Google's TPUs | rarely |
| **transformers** | download and run nearly any published model | trying a new model the day it is out |
| **diffusers** | image generation | |
| **sentence-transformers** | embeddings: text to numbers, for search and RAG | exercise 3 below |
| **PEFT, TRL, Unsloth** | fine-tuning: teach a model a style or a task (LoRA) | after prompting, skills and RAG weren't enough |
| **vLLM** | serve a model to many users | your own server |
| **LangChain, LlamaIndex, CrewAI** | glue: prompts, tools, documents, agents | module 12 |
| `anthropic`, `openai`, `google-genai` | the vendors' APIs | your own programs |

PyTorch or TensorFlow? For anything new, and for language models: **PyTorch**.

### Hugging Face

<https://huggingface.co> is **GitHub for AI models**: a site where companies and people publish models,
datasets and small demos (*Spaces*). Most "open" models live there: Qwen, Gemma, Llama, Mistral, gpt-oss.
The company also makes the libraries `transformers`, `diffusers` and `datasets`. Downloading is free; an
account is needed for some models that want you to accept terms. PRO costs $9 a month, and you don't
need it here (<https://huggingface.co/pricing>).

Reading a model's page:

- **Name**: `Qwen3.5-2B-GGUF`: family, 2 billion parameters, file format. `Instruct`/`it` = made for
  conversation; `Base` = raw, for training further.
- **Licence**: Apache-2.0 and MIT are free to use. Others have conditions. "Open weights" isn't "open
  source": you get the finished model, not the data.
- **Files**: **safetensors** (for PyTorch, vLLM) and **GGUF** (for llama.cpp and Ollama).
  `Q4_K_M` in a GGUF name is the number of bits.
- **Who published it?** Prefer the maker, or a known converter. Old `.bin`/`.pt`/pickle files can *run code*
  when loaded; safetensors and GGUF only hold numbers. `trust_remote_code=True` is exactly what it says.

Ollama can fetch straight from there: `ollama run hf.co/unsloth/Qwen3.5-2B-GGUF:Q4_K_M`.

### Search by meaning, and why it misses

RAG is a search first and a model afterwards. The search works like this: each piece of text is turned into a list of numbers (an *embedding*), and texts that mean nearly the same get numbers that lie close to each other. The question is turned into numbers too, and
the nearest pieces go to the model. A **vector database** only keeps the numbers and finds the nearest ones fast. For some thousand pieces you don't need one: exercise 3 does it in memory. After that, **pgvector** in the PostgreSQL you already run,
or Chroma for trying things out, before a new system that somebody must operate.

When the answer is wrong, it is usually one of these:

| It misses because | Example | Try |
|---|---|---|
| **meaning isn't spelling** | `ERR_CON_RESET`, `srv-db-02`, a part number | keyword search (BM25) *as well*, and join the two lists: **hybrid search** |
| **the pieces are cut badly** | the command is in one piece, the warning in the next | cut at headings; put the title in every piece |
| **the model doesn't know the language** | Norwegian compound words | a multilingual model (solution 3) |
| **the answer isn't there** | it gives you the nearest anyway | a limit for how near, and "not found" as a legal answer |
| **the text is old** | two versions of the same routine | date and version on each piece, and *delete* old ones |

Joining two lists is simple: give each hit 1/(60 + its place) in each list, and add up (*reciprocal rank fusion*). What is high in both wins, and you needn't compare two kinds of points.
**Measure the search by itself**: twenty questions where you know which piece is right, and count how often it is among the first five (module 12d). Module 16b has the same for runbooks.

To go deeper, from freeCodeCamp: [Vector Databases for Beginners](https://www.youtube.com/watch?v=lR931Iz8Z6U) (November 2026, 1 h 40 min) from the numbers up, and [PostgreSQL Hybrid Search](https://www.youtube.com/watch?v=kT7nXO32L-Q) (October 2026, 1 h), which builds both kinds in one
database. It uses Tiger Data's cloud and extensions; the ideas are the same without.

### Train, fine-tune, or neither?

People say "train it on our documents" and often mean RAG. First try the no-VM
[source-checking exercise in module 3b](03b-grounded-work.md). Then, in order, stop
when it is good enough:

1. a better **prompt**, with examples;
2. **give it the text**: attach, search, RAG; a skill;
3. **fine-tune** for a *style, format or narrow task*, with hundreds of good examples. Not for facts;
4. **train** from scratch: not you.

## Exercises

In `~/ai-course/ml` on the VM. PyTorch is installed there without CUDA, to save several GB.

1. **Train something.** Run `.venv/bin/python hello_torch.py`, then read it. How many parameters? What do
   the four lines in the loop do? Change 32 to 4 and to 256: what happens?
2. **What did PyTorch bring?** `uv pip list --python .venv | grep -iE 'torch|nvidia|cuda'`. Then look at what
   the ordinary build needs:
   `curl -s https://pypi.org/pypi/torch/json | jq -r '.info.requires_dist[]' | grep -iE 'nvidia|cuda'`.
3. **Search by meaning.** `.venv/bin/python search.py "how do I give a VM a fixed address"`. Copy this
   repo's `docs/labs.md` and `README.md` to a folder first, and set `DOCS` to it. Ask with words that
   *aren't* in the text. This is the "R" in RAG.
4. **Finish the RAG.** Write `rag.py`: take the three best pieces, put them in a prompt with "Answer from
   these only", and send it to Ollama. (Let an agent write it. You know what it should do now.)
5. **Hugging Face.** Find a model of at most 4B that is good at Norwegian. Note licence, who published it,
   downloads, and which GGUF file you would choose for 8 GB of memory.
6. **Read an error.** `RuntimeError: CUDA out of memory`. And: `torch.cuda.is_available()` is `False` on a
   machine where `nvidia-smi` works. What do you check?

## How to solve

1. 2,410 parameters: 64×32+32 and 32×10+10. Guess, measure how wrong, find which way is less wrong, take a
   small step. Everything from this to the largest models is trained that way. With 4 it gets clearly
   worse, with 256 hardly better: larger isn't always the answer.
2. The first shows `+cpu`. The second shows the CUDA runtime, cuBLAS, cuDNN and more as ordinary Python
   packages: the reason you don't install the Toolkit yourself.
3. It finds the right piece without a common word, since both were turned into nearby points. **For Norwegian text, change the model**:
   `all-MiniLM-L6-v2` in `search.py` is made for English. Use a multilingual one, such as
   `sentence-transformers/paraphrase-multilingual-MiniLM-L12-v2` (and take out or replace the pinned `revision`). See [module 19](19-music-images-video.md#norwegian-speech-in-speech-out-and-your-own-data).
4. The core of it:

   ```python
   prompt = f"Answer from this text only. Say so if the answer isn't there.\n\n{context}\n\nQuestion: {question}"
   body = json.dumps({"model": "qwen3.5:2b", "prompt": prompt, "stream": False, "think": False}).encode()
   request = urllib.request.Request("http://localhost:11434/api/generate", body)
   print(json.load(urllib.request.urlopen(request))["response"])
   ```

   When a RAG answers wrongly, look first at *which pieces it found*. That is where it usually fails.
5. Filter by language "no"/"nb" and by size, sort by downloads. Look at the National Library's
   [Borealis](https://huggingface.co/collections/NbAiLab/borealis) (270M to 27B, Gemma licence) beside an ordinary multilingual model.
   Then try both on the same text: benchmarks in Norwegian are few.
6. Out of memory: smaller model, fewer bits, shorter context, smaller batch, or another program holds the
   memory (`nvidia-smi`). Not available: nearly always the `+cpu` build of PyTorch, then a driver older than
   the CUDA version in the build, then a container started without `--gpus all`.
