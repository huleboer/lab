# 10. Hardware for local AI: GPUs, memory, speed, sharing

> **Estimate:** Read: ~42 min | Exercises: ~4 h | Total: ~4¾ h

## What this means

Two numbers decide almost everything:

- **How much video memory (VRAM)** decides *which models you can run at all*.
- **How fast that memory is (GB/s)** decides *how fast the answer comes*.

The raw computing power matters mostly for reading a long prompt, and for training.

No NVIDIA card? [Module 10c](10c-amd-cpu-pi.md) is about AMD cards, CPU only and Raspberry Pi.

### Why memory speed is what counts

To produce one token, the machine reads the whole model from memory once. So, roughly:

> tokens per second ≈ memory bandwidth ÷ size of the model, times 0.5 to 0.8

A 4 GB model on ordinary laptop memory (about 80 GB/s) can't get past 20 tokens/s, whatever the
CPU. The same model on a card with 1,000 GB/s: 250 at the most, 160 in practice.

Two exceptions. **Mixture of experts** (MoE, names like `35B-A3B`: 35 billion in total, 3
billion *active*) reads only a small part per token: needs the memory of a large model, runs at the
speed of a small one. This is what makes slow, large memory (Ryzen AI Max, DGX Spark, Mac) useful.
And **reading the prompt** is computing, not memory: there NVIDIA is far ahead, and an agent
that sends 50,000 tokens feels it.

### How much memory do I need?

```
model file  +  context (KV cache)  +  about 1 GB
```

- **The model**: billions of parameters × bytes each. At 4 bits (Q4, the normal choice) a bit more
  than half: 8B ≈ 5 GB, 14B ≈ 9 GB, 27–32B ≈ 17–20 GB, 70B ≈ 40 GB, 120B ≈ 65–70 GB. At 8 bits
  double, at 16 bits four times.
- **The context** varies a lot between models: published figures for 32K tokens on models of about
  30B go from 2 GB to nearly 9 GB. Look at what `ollama ps` or llama.cpp's log says. It can be
  stored in 8 bits (`OLLAMA_KV_CACHE_TYPE=q8_0`) for about half.
- **What doesn't fit** spills over to ordinary RAM, and the speed drops to a fraction: the slowest
  memory decides. `ollama ps` shows it: `100% GPU` is what you want, `40%/60% CPU/GPU` is not.

| VRAM | Realistic | Good for |
|---|---|---|
| none, 16 GB RAM | 1–4B | learning, classification, short summaries |
| 8 GB | up to 8B | chat, summaries, embeddings |
| 12–16 GB | 8–14B, small MoE (`gpt-oss:20b` is 14 GB) | a useful chat assistant, RAG |
| **24 GB** | 27–32B at Q4, 35B MoE | the first level where a local coding agent makes sense |
| 32 GB | the same with long context | comfortable for the above |
| 48–128 GB | 70B, 120B MoE | close to the smaller cloud models |
| more | several cards, a server | a service for many people |

A model that is good at *agent* work needs about 27B and up, and 64K tokens of context. This is why
"16 GB is enough" is true for chat, and not for Claude Code on a local model.

### Larger than the memory: from the SSD

A mixture of experts uses only a small part of itself for each token, so the rest can lie on a fast SSD and be fetched when needed. [InferSSD](https://github.com/wici-ai/inferssd) (Apache 2.0, built on llama.cpp, new in October 2026)
does this. The project's own numbers for writing, from the [release of 25 December](https://github.com/wici-ai/inferssd/releases/latest):

| Model | Card | Tokens per second |
|---|---|---|
| Qwen4 35B-A3B, Q4 | RTX 5060 Ti (16 GB, in a machine with 8 GB of RAM) | 41 |
| Qwen4 35B-A3B, Q4 | RTX 5090 (32 GB) | 175 |
| DeepSeek V4.1 Flash (763 B), Q4 | RTX 5090 | 8 |
| DeepSeek V4.1 Flash, about 1 bit | RTX 5090 | 21 |

The first line is the interesting one: a useful model on a modest card. The last is mostly a demonstration, since so hard a quantization costs quality (module 9). It helps only for MoE models. Like Ollama it has no login, and on Linux the
installer builds from source; there is also a Docker image for NVIDIA. NetworkChuck [explains the idea](https://www.youtube.com/watch?v=cFdoXn6yvE4) well (October 2026, 24 min), but the video is paid for by WiCi, who make InferSSD and sell the box in it.

### Measured speeds

One test, many machines: llama.cpp's own benchmark (`llama-bench`) with an old 7B model at 4 bits
(3.6 GiB), one user. *Writing* is generated tokens per second, *reading* is prompt tokens per second.
Reported by users in llama.cpp's threads for
[CUDA](https://github.com/ggml-org/llama.cpp/discussions/15013),
[ROCm](https://github.com/ggml-org/llama.cpp/discussions/15021),
[Vulkan](https://github.com/ggml-org/llama.cpp/discussions/10879) and
[Apple](https://github.com/ggml-org/llama.cpp/discussions/4167), read 2026-12-26. From different
versions and people: compare roughly, not by the decimal.

| Card or machine | Memory | Writing | Reading | With |
|---|---|---|---|---|
| **NVIDIA** RTX 5090 | 32 GB | 290 | 14,100 | CUDA |
| RTX PRO 6000 Blackwell | 96 GB | 274 | 14,900 | CUDA |
| H100 (data centre) | 80 GB | 268 | 9,900 | CUDA |
| RTX 4090 | 24 GB | 186 | 12,000 | CUDA |
| RTX 5080 | 16 GB | 182 | 8,300 | CUDA |
| RTX 5070 Ti | 16 GB | 177 | 7,000 | CUDA |
| RTX 3090 | 24 GB | 158 | 5,200 | CUDA |
| RTX 5060 Ti | 16 GB | 91 | 3,700 | CUDA |
| RTX 3060 | 12 GB | 76 | 2,100 | CUDA |
| DGX Spark | 128 GB shared | 57 | 3,100 | CUDA |
| **AMD** Instinct MI300X (data centre) | 192 GB | 233 | 11,500 | ROCm |
| RX 7900 XTX | 24 GB | 167 / 183 | 3,600 / 3,700 | ROCm / Vulkan |
| Radeon AI PRO R9700 | 32 GB | 94 / 146 | 4,400 / 5,600 | ROCm / Vulkan |
| RX 9070 XT | 16 GB | 101 / 139 | 5,100 / 6,000 | ROCm / Vulkan |
| RX 9060 XT | 16 GB | 68 / 71 | 1,400 / 2,800 | ROCm / Vulkan |
| Ryzen AI Max+ 395 | 128 GB shared | 50 / 52 | 900 / 1,500 | ROCm / Vulkan |
| **Intel** Arc Pro B70 | 32 GB | 114 | 4,700 | Vulkan |
| Arc B580 | 12 GB | 70 | 620 | Vulkan |
| Arc Pro B60 | 24 GB | 65 | 730 | Vulkan |
| Core Ultra 200/300, built-in | shared | 24 | 900–1,400 | Vulkan |
| **Apple** M5 Ultra (80 cores) | shared | 179 | 4,900 | Metal |
| M5 Max (40 cores) | shared | 120 | 3,200 | Metal |
| M4 Max (40 cores) | shared | 83 | 890 | Metal |
| M4 Pro | shared | 50 | 440 | Metal |

How to use it: a model four times the size (27B at Q4) runs at about a quarter of the speed.
RTX 3090: 158 ÷ 4.5 ≈ 35 tokens/s. About 10 per second is as fast as you read, 30 and up feels
good, and an agent, which writes far more than you read, wants more.

Look at what the table says: the same AMD card is up to half again as fast with Vulkan as with ROCm.
The software matters as much as the card. Try both.

**Many users at once** is another game: vLLM serves many requests together and gets far more in total
from the same card. The table is for one user.

### NVIDIA, AMD, Intel, Apple: what works on what

What the program calls to use the card is the real difference:

| | NVIDIA | AMD | Intel | Apple |
|---|---|---|---|---|
| Platform | **CUDA** | ROCm (HIP) | oneAPI (SYCL), OpenVINO | Metal, MLX |
| Works on any card | – | Vulkan | Vulkan | – |
| Ollama | yes, driver 550+ | ROCm v7 or Vulkan; a list of cards | Vulkan | yes |
| Gufo (module 9) | – | only Ryzen AI with shared memory | – | – |
| llama.cpp | CUDA, Vulkan | ROCm, Vulkan | SYCL, Vulkan | Metal |
| PyTorch | everything works | official ROCm build, Linux best | `xpu`, official | `mps`, some gaps |
| vLLM (servers) | first choice | supported, mostly data centre and newest cards | supported, newer | – |
| Training, new research code | assumes CUDA | often works, sometimes work | sometimes | small things |
| Strong side | everything just works | memory for the money | cheapest new 24–32 GB | very large memory, quiet |
| Weak side | price per GB | older cards dropped early | youngest software | price; slow reading before M5 |

Support lists: [Ollama](https://docs.ollama.com/gpu), [PyTorch](https://pytorch.org/get-started/locally/),
[vLLM](https://docs.vllm.ai/en/latest/getting_started/installation/gpu.html).

In short:

- **Only running models with Ollama or llama.cpp?** All four work. Buy memory and bandwidth.
- **PyTorch, training, new things from GitHub?** NVIDIA saves you days.
- **Large MoE models at home, quietly?** 128 GB of shared memory (Ryzen AI Max, DGX Spark, Mac).
  On a Ryzen AI, also try [Gufo](09-local-models.md#gufo-for-amd-ryzen-ai), an engine made for that chip.
- **A used RTX 3090** (24 GB, over 900 GB/s) was the bargain for years. It draws about 350 W, and is no longer cheap: see below.

An **NPU** (the "AI PC" chip in new laptops) is made for small, constant jobs such as background
blur, on little power. Most tools here don't use it. The built-in GPU is usually faster for LLMs.

**Two cards** add up the memory. The usual way (`-sm layer`) doesn't add up the speed. With two *equal* NVIDIA cards, llama.cpp's
`-sm tensor` uses both at once: up to 1.8 times as fast, [says NVIDIA](https://build.nvidia.com/rtx/multi-gpu/overview). NVLink isn't needed.

**Does it pay?** Rarely, in money. A 24 GB card costs as much as years of a $20 plan, and the model
is weaker. The reasons to do it are privacy, no limits, working offline, and learning.

### What your machine lets you do

Three things decide, in this order: **how much memory the GPU can reach** (which models), **how fast that memory
is** (how fast the answer comes), and **the vendor** (which software works, and how much you must arrange yourself).

| Machine | Good for | A 27B model at Q4 (17 GB), about |
|---|---|---|
| Ordinary PC: CPU or built-in graphics | small models (2–9B), small MoE models | 3 tokens/s: too slow |
| Ryzen AI Max, 128 GB shared | large MoE models, quietly, on little power | 11 |
| Intel Arc Pro B70, 32 GB | much new memory for the money | 25 |
| Apple M5 Max | large models on a laptop | 27 |
| NVIDIA RTX 3090, 24 GB | nearly everything, also training on a small scale | 35 |
| AMD RX 7900 XTX, 24 GB | the same as the 3090 for *running* models | 35–40 |
| NVIDIA RTX 5090, 32 GB | the fastest at home | 65 |

Estimates: the measured speeds above, divided by 4.5 (for the PC: 80 GB/s ÷ 17 GB × 0.6). A long context takes memory too.

**Does the CPU matter?**

- **The model fits on the graphics card:** hardly at all. An old CPU with a good card beats a new CPU without one.
- **Only the CPU, ordinary PC:** Intel or AMD matters little for *writing*, since both wait for the same kind of memory. More
  cores don't help once the memory is the limit. Instructions such as AVX-512 (many Ryzen) and AMX (Xeon) help with *reading* the prompt.
- **Chips with fast shared memory** (Ryzen AI Max, Apple M Pro/Max/Ultra) are the exception: the built-in GPU gets
  several times the bandwidth of an ordinary PC. The memory is soldered, so buy enough at once.
- **Servers** (EPYC, Xeon) have 8 to 12 memory channels or more, against 2 in a PC. With all of them filled, large MoE models are usable
  without a GPU, but reading long prompts stays slow.

**When does the vendor matter?** For training, image and video generation, and new code from GitHub: much is written for CUDA first, so
NVIDIA. For agents with long prompts: NVIDIA reads fastest. For chat and coding with Ollama or llama.cpp: all of them work.

**The usual trap:** the model is a little too large for the card, the rest lands on the CPU, and the speed collapses, since every
token waits for the slow part. A smaller model that fits is nearly always better. `ollama ps` shows the split.

### Checking what you have

```
lspci | grep -iE 'vga|3d|display'      # which card
nvidia-smi                             # NVIDIA: driver, memory, what is using it
rocminfo | grep -i gfx; amd-smi        # AMD with ROCm
vulkaninfo --summary                   # any card with Vulkan (package vulkan-tools)
ollama ps                              # is the model on the GPU or the CPU?
nvtop                                  # live view, all vendors
```

### Recipes: CPU, NVIDIA, AMD, Intel, Apple

From the vendors' and projects' own pages, read 2026-12-27; not run by us on every kind of card. The order is
always the same: **driver → can the system see the card? → engine → is the card really used?** Stop at the
first step that fails: everything after it fails too.

**The engine, for all of them.** [llama.cpp's releases](https://github.com/ggml-org/llama.cpp/releases) have ready
builds; the name says what each is for (`bNNNNN` is the version). `brew install llama.cpp` and conda-forge also work.

| Machine | Linux, file ending in | Windows, file ending in |
|---|---|---|
| CPU only | `ubuntu-x64` (or `ubuntu-arm64`) | `win-cpu-x64` |
| NVIDIA | `ubuntu-cuda-13.5-x64` + the `cudart-` file | `win-cuda-13.5-x64` + the `cudart-` file |
| AMD | `ubuntu-vulkan-x64` | `win-vulkan-x64` or `win-rocm-10.0-x64` |
| Intel | `ubuntu-vulkan-x64` | `win-vulkan-x64` or `win-sycl-x64` |
| Apple M | `macos-arm64` | – |

Unpack it in an empty folder and run the programs from there. **The same test on every machine:**

```
./llama-bench --list-devices                       # which cards does the engine see?
./llama-bench -hf unsloth/Qwen3.5-2B-GGUF:Q4_K_M   # pp512 = reading, tg128 = writing, tokens/s
./llama-bench -hf unsloth/Qwen3.5-2B-GGUF:Q4_K_M -dev none      # the same on the CPU
```

The first run downloads the model. The *backend* column says what was used. With Ollama, `ollama ps` says it: `100% GPU`,
`100% CPU`, or a split, which means that the model didn't fit.

**CPU only.** No driver. What counts is memory speed: two memory modules, not one, and the memory's rated speed
switched on in the BIOS (XMP/EXPO).

```
lscpu | grep -oE 'avx2|avx512f|amx_int8' | sort -u     # instructions that make it faster
sudo dmidecode -t memory | grep -E 'Locator|Speed'     # modules and their real speed
./llama-bench -hf unsloth/Qwen3.5-2B-GGUF:Q4_K_M -dev none -t 4,6,8,12   # more threads isn't always faster
```

Choose small models or MoE. In a VM, give the CPU type `host`, or the fast instructions are hidden from it.

**NVIDIA.** On Ubuntu, let the distribution choose a signed driver
([guide](https://documentation.ubuntu.com/server/how-to/graphics/install-nvidia-drivers/)). On Windows, the ordinary driver.

```
sudo ubuntu-drivers install      # on a server: add --gpgpu. Then reboot
nvidia-smi                       # the card, driver 550 or newer for Ollama
```

You don't need the CUDA toolkit to *run* models, only to compile for the card. PyTorch brings its own CUDA libraries.
Usual faults: Secure Boot refuses an unsigned module; the driver doesn't match the kernel after an upgrade (reboot);
Ollama falls back to the CPU after suspend (`sudo rmmod nvidia_uvm && sudo modprobe nvidia_uvm`).
In containers: NVIDIA Container Toolkit, then `docker run --gpus all ubuntu nvidia-smi`.

**AMD.** Start with Vulkan: the driver is already in Linux and Mesa, and there is nothing more to install than this:

```
sudo apt install mesa-vulkan-drivers vulkan-tools
vulkaninfo --summary                    # must name the Radeon, not only "llvmpipe" (that is the CPU)
sudo usermod -aG render,video "$USER"   # then log out and in
```

Take **ROCm** as well if you need PyTorch or vLLM, or want to compare. First check that the card is on
[AMD's list](https://rocm.docs.amd.com/projects/install-on-linux/en/latest/reference/system-requirements.html).
Ubuntu 26.04 has a package (`sudo apt install rocm`, 7.1); AMD's
[installer](https://rocm.docs.amd.com/projects/install-on-linux/en/latest/install/quick-start.html) has newer ones.

```
rocminfo | grep -i gfx           # the chip's name, e.g. gfx1100 for RX 7900 XTX
ls -l /dev/kfd /dev/dri          # ROCm needs both, and your user must have access
```

With Ollama on Linux, ROCm is an extra download (`ollama-linux-amd64-rocm`), and it wants the ROCm 7 driver.
Usual faults: no access to `/dev/kfd` (the group); the card isn't on the list. For a near relative of a listed chip,
`HSA_OVERRIDE_GFX_VERSION=10.3.0` on the server can help ([Ollama's page](https://docs.ollama.com/gpu)): a trick, not support.

**Intel** (Arc cards and the built-in graphics). Also here Vulkan first, with the same three commands as for AMD; `vulkaninfo`
must name "Intel". To go further there are two more engines, both in llama.cpp's releases:

- **[SYCL](https://github.com/ggml-org/llama.cpp/blob/master/docs/backend/SYCL.md)** (oneAPI): on Linux it needs Intel's GPU
  driver (`sudo apt install intel-opencl-icd libze-intel-gpu1`) *and* oneAPI in the version the file was built with. `sycl-ls` lists
  the devices. On Windows the libraries are in the zip.
- **[OpenVINO](https://github.com/ggml-org/llama.cpp/blob/master/docs/backend/OPENVINO.md)**: the only one of these that can also use the
  **NPU**. Here the device is chosen with a variable, not `-dev`: `GGML_OPENVINO_DEVICE=CPU`, `GPU` or `NPU`. The first start is slow.

Usual faults: only `llvmpipe` in the list (Mesa is too old for a new chip, or no access to `/dev/dri/renderD128`); an Arc card
without *Resizable BAR* in the BIOS is much slower; with both a card and built-in graphics, the wrong one is used
(`GGML_VK_VISIBLE_DEVICES=1`, or `-dev Vulkan1`).

**Apple** (M series). No driver: Metal is part of macOS. Ollama wants macOS 14 or newer; on an Intel Mac it uses only the CPU.

```
brew install llama.cpp && llama-bench -hf unsloth/Qwen3.5-2B-GGUF:Q4_K_M
uv tool install mlx-lm           # Apple's own engine, often worth a comparison
mlx_lm.generate --model mlx-community/Qwen3.5-2B-4bit --prompt "Explain RAID 5 in 150 words."
```

Memory is shared, and macOS lets the GPU use only a part of it, roughly two thirds to three quarters: a 32 GB Mac doesn't run a 30 GB
model. Usual faults: a container or a Linux VM on the Mac normally has no Metal, so run the engine on macOS itself and call its API;
and a terminal running under Rosetta (`uname -m` says `x86_64`) gives you the slow Intel build.

## Buying: what to ask for, and what to look for

### Specify the need before the machine

Write these six lines first. They decide more than any brand:

1. **The job:** chat, coding agents, images and video, or training?
2. **The largest model** you really need, tested in the cloud first (module 12d). Rent a card, or use an API, for an evening.
3. **The context:** agents need 64K and up, and the context takes memory too.
4. **How many at once?** One person, or a team? For a team: vLLM, and memory for everybody's context.
5. **How fast?** 10 tokens/s to read along, 30 and up for agents. Ask for *reading* speed as well: agents live on it.
6. **Where does it stand?** Noise, heat, power, who patches it, and what the data is allowed to touch.

**Priorities, for running models:** 1) memory the GPU can reach, 2) its bandwidth, 3) software support, 4) reading speed (computing power),
5) power, noise and warranty. Then the rest: RAM, SSD, and the CPU last. **For training and image/video**, move software support (CUDA)
and computing power to the top.

**Numbers in advertisements to distrust:** *TOPS* and "AI PC" (usually the NPU, which most tools here don't use); *petaFLOPS at FP4* (the
lowest precision, and it says nothing about writing speed); "runs 120B models" (at what speed, and with what context?); "up to 128 GB"
(which size is in the price?). Ask for GB/s, and for tokens/s in reading *and* writing with a named model and quantization.

### Ready-made AI desktops

| | Memory, bandwidth | Strong | Watch out for |
|---|---|---|---|
| Ryzen AI Max+ 395 mini PCs | up to 128 GB, 256 GB/s | cheapest way to 128 GB, ordinary PC, little power | slow with dense models over about 30B; no CUDA; soldered memory |
| [NVIDIA DGX Spark](https://www.nvidia.com/en-us/products/workstations/dgx-spark/) and its siblings | 64 or 128 GB, 273 GB/s | CUDA and NVIDIA's whole software stack; reads fast; can be linked together | writes about as slowly as the Ryzen; ARM, so check that your software exists for it |
| [Mac Studio](https://www.apple.com/mac-studio/specs/) M5 Max / Ultra | 36–512 GB, 460 GB/s to about 1.2 TB/s | fast *and* large memory, quiet | no CUDA; not for vLLM; the price of memory; can't be upgraded |
| PC with one large card | 24–96 GB, 600–1,800 GB/s | fastest per user; can be upgraded | noise, heat, 300–600 W; the model must fit |
| [DGX Station](https://www.nvidia.com/en-us/products/workstations/dgx-station/) | 252 GB at 7.1 TB/s + 496 GB at 396 GB/s | a piece of the data centre under the desk | price and power to match |

Before you sign:

- **Which memory and how much**, in writing. On shared-memory machines it can never be changed. Buy for the model after next.
- **How much of it can the GPU use?** On Windows, a 128 GB Ryzen gives the GPU at most 96 GB; Linux gives more.
- **One memory module or two?** One halves the bandwidth of an ordinary PC. Usual in cheap ready-made ones.
- **The exact card.** "RTX 5090" in a laptop is another chip with less memory (24 GB) than the desktop card (32 GB). Names lie; GB and GB/s don't.
- **Power supply and case:** a named make, a watt figure with room to spare, standard parts. Special parts mean no upgrade.
- **The system and updates:** ordinary Windows or Ubuntu, or the vendor's own? For how long?
- **Sustained load:** find a test that runs for 30 minutes. Small boxes and laptops slow down when hot.
- **Return and warranty.** Run `llama-bench` in the first week, and compare with the figures above.

### Building it yourself

Choose the card first and build around it. The figures for two cards are from [NVIDIA's guide](https://build.nvidia.com/rtx/multi-gpu/overview), October 2026.

| Part | One card | Two cards |
|---|---|---|
| Card | the most memory you can afford, at good bandwidth | two *equal* ones |
| Motherboard | one x16 slot; Resizable BAR | **x8/x8 from the CPU**. A second slot is often only x4: read the manual, not the box |
| CPU | an ordinary modern one with 6–8 cores | at least 20 PCIe lanes; three cards or more: Threadripper, EPYC or Xeon |
| RAM | at least as much as the card has, in two modules | 64 GB, better 128 GB |
| SSD | 2 TB NVMe | one of 4 TB. An extra M.2 disk can take lanes from the second card |
| Power supply | 850–1,000 W for a 300–450 W card, 1,000 W and up for an RTX 5090 (575 W) | 1,200–1,400 W for two RTX 5080, 1,600 W and up for two 5090. One cable per card, never split |
| Case | room for the card's length, and air in at the front | large; a free slot between the cards, or blower cards |

- **The socket in the wall.** A 16 A circuit at 230 V gives about 3,600 W, a 10 A one 2,300 W, shared with everything else on it.
  A power limit (`sudo nvidia-smi -pl 400`) often costs little speed when running models, and saves much heat and noise.
- **For a hypervisor host:** look up the board's IOMMU groups *before* buying (see below), and get built-in graphics for the host itself.
- **Leave room for a second card** even if you buy one: slot, power supply and case. Cheaper than starting again.

### If you know data centre hardware

Much of what counts there means less here, and the other way round:

- **NVLink, InfiniBand, HGX:** for training over many cards. One user who runs models won't notice PCIe x8.
- **Used data centre cards** (Tesla, A-series, SXM modules) look like bargains. Check: *passive cooling* that needs a server's airflow, power plugs,
  SXM instead of PCIe, no video output, and whether the newest CUDA still supports the generation.
- **What you pay for in a professional card** (RTX PRO): more memory, ECC, two-slot size, lower power, certified drivers, vGPU or MIG on some
  models. Worth it for work and many cards, seldom for one person at home.
- **Licences:** vGPU and NVIDIA AI Enterprise come on top. Passthrough of a whole card is free.

### Price: compare, don't memorize

Exact prices are out of date before you read them. In December 2026 a memory shortage keeps them far above list, and nothing here assumes that
they soon fall. So compare offers with numbers that last:

- **Price per GB the GPU can use** says what *size of model* you get for the money.
- **Price per GB/s** says what *speed* you get.
- **Price per year**, with power: watts × hours ÷ 1000 × your price per kWh. An idle machine that is always on counts too.

The order has been stable: shared-memory machines are cheapest per GB, Intel and AMD cards come next, and NVIDIA's top card is the dearest per GB
and fast. Weigh it against renting by the hour or a subscription for the same job.

## Judging a GPU or a CPU from its data sheet

Partly general knowledge, not one source: check the maker's data sheet for the model you look at.

### The GPU, line by line

| On the data sheet | What it means for AI | Look for |
|---|---|---|
| Memory, GB | which models fit | 16 GB: up to about 14B. 24 GB: 27–32B. 32 GB: the same with long context. 48 GB and up: 70B |
| **Bandwidth, GB/s** | writing speed | over 400 is fine, over 900 is good. Not given? *Bus width ÷ 8 × Gbps*: 256 bit ÷ 8 × 28 = 896 |
| Memory type | what is behind the bandwidth | HBM > GDDR7 > GDDR6X > GDDR6 > LPDDR5X > DDR5 |
| Computing power, generation | reading speed, images, video, training | the newest generation you can get, not the highest number of an old one |
| Number formats | how small the model can be *and* run at full speed | NVIDIA 50 series: FP4; 40 series: FP8. AMD's RX 9000: FP8. Older: FP16, INT8 |
| Cache on the GPU ("Infinity Cache") | helps games; the model is far too large for it | ignore it |
| PCIe x8 or x16 | how fast the model loads; hardly the speed afterwards | matters with two cards, or when part of the model is in RAM |
| Watts | heat, noise, power supply | tokens/s per watt if it runs day and night |
| Support | whether it works at all | on the lists of Ollama, ROCm and vLLM *today*, not "coming" |

**How they perform.** Bandwidth predicts writing speed well across all the makers. Measured is from the table above (7B model):

| | GB/s | Writes | Reads | Best at |
|---|---|---|---|---|
| RTX 5090 | 1,792 | 290 | 14,100 | everything that fits in 32 GB |
| RTX 4090 | 1,008 | 186 | 12,000 | agents, images, training on a small scale |
| RTX 5080 | 960 | 182 | 8,300 | fast, but only 16 GB |
| RX 7900 XTX | 960 | 183 | 3,700 | chat with 27–32B models; slower at long prompts |
| RTX 3090 | 936 | 158 | 5,200 | 24 GB with CUDA; old, thirsty |
| RX 9070 XT / R9700 | 640 | 139 / 146 | 6,000 / 5,600 | 16 / 32 GB without NVIDIA |
| Arc Pro B70 | 608 | 114 | 4,700 | 32 GB; expect some work with software |
| RTX 5060 Ti 16 GB | 448 | 91 | 3,700 | a good small start with CUDA |
| M5 Max (40 cores) | 614 | 120 | 3,200 | large models on battery |
| DGX Spark | 273 | 57 | 3,100 | large MoE models, CUDA development |
| Ryzen AI Max+ 395 | 256 | 52 | 1,500 | large MoE models, chat |
| Ordinary PC, two DDR5 modules | 80–100 | about 15 | low | small models, jobs that can take all night |

(The PC line is an estimate.) Two cards with the same writing speed can differ three times in reading. For an agent that sends 30,000 tokens each round, reading
is what you wait for: 30,000 ÷ 1,500 is 20 seconds, 30,000 ÷ 12,000 is 2.5. (Caching the prompt saves much of it from the second round on.)

### The CPU: type, cores, cache, memory

It matters when the model, or a part of it, runs in ordinary RAM. In order of importance:

1. **Memory channels × speed.** *Channels × 8 × MT/s ÷ 1000 = GB/s*: two channels of DDR5-5600 is 90 GB/s, twelve of DDR5-6400 is 614.
   Fill every channel. Four modules in an ordinary PC are still two channels, and often run *slower* than two.
2. **Type.** Ordinary desktop and laptop CPUs: 2 channels. Threadripper: 4, Threadripper PRO: 8. EPYC and Xeon: 8 to 12 and up. Chips with fast shared memory
   (Ryzen AI Max, Apple M Pro/Max/Ultra) are a class of their own.
3. **Instructions**, for reading the prompt: AVX2 is the minimum. AVX-512 (Ryzen from the 7000 series, EPYC, Xeon) helps, and AMX (Xeon from 4th generation) helps most.
4. **Cores.** Real cores, not threads, and performance cores before efficiency cores. Writing stops getting faster at often 6–8 cores in a PC,
   when the memory is full. Try `-t`.
5. **How the chip is built.** AMD's desktop CPUs with *one* chiplet (often 8 cores or fewer) can't take in all that the memory can give; those with two come closer.
   The same goes for the smallest EPYC models: count chiplets, not only channels.
6. **Cache (L2, L3, "X3D") comes last.** The model is read from end to end for every token: 5 GB doesn't fit in 32, 96 or 128 MB of L3. An X3D chip is a good
   gaming CPU, and hardly faster here. Cache does help with other things around the model: search in embeddings, databases, compiling, small speech and
   classification models that fit in it.

If the model lies entirely on a graphics card, all six are nearly irrelevant: save the money for the card. Don't confuse the CPU's cache with the **KV cache**, which is the
context, lies in the GPU's memory, and grows with the length of the conversation.

## Which machine for which job?

You may already have what you need, spread over several machines. First write down what you have, on each:

```
hostname; lscpu | grep -E 'Model name|^CPU\(s\)|L3|NUMA node\(s\)'
free -h | head -2; lspci | grep -iE 'vga|3d|display'
nvidia-smi --query-gpu=name,memory.total,power.limit --format=csv   # NVIDIA
df -h ~ | tail -1; ip -br addr
```

Then `llama-bench` (the same on all, see the recipes), and give each job to the *smallest* machine that does it well:

| Job | Needs most | Give it to |
|---|---|---|
| Coding agent, long context | reading speed, 24 GB and up | the best NVIDIA card; otherwise a cloud model |
| Chat, summaries, translation | bandwidth, 12–24 GB | any decent card, or a Mac |
| Large MoE models, private data, no hurry | much memory | Ryzen AI Max, DGX Spark, Mac; a server with many channels |
| Images, video, music | computing power, CUDA, 16 GB and up | NVIDIA; a new AMD card for much of it |
| Fine-tuning | CUDA, memory, cooling | NVIDIA; a rented card for the large ones |
| Speech to text, embeddings, sorting log lines | little | built-in graphics or a CPU that is on anyway |
| Voice at home, sensors, a camera, small scripts | a few watts, always on | a Raspberry Pi ([module 10c](10c-amd-cpu-pi.md)) |
| Nightly reports, monitoring | low idle power, always on | the small server or mini PC, on the CPU |
| Several users at once | vLLM, memory for all the contexts | one strong NVIDIA card in a server, not many small ones |
| Agents that run commands | isolation, not GPU | a VM (module 8), which calls the model on another machine |

**Split the roles.** The model may run on one machine and the agent on another: they only talk over HTTP, and text is small.
Let the machine with the card be a *model server*, and use it from the laptop:

```
# On the server (systemctl edit ollama):  Environment="OLLAMA_HOST=192.0.2.10:11434"
OLLAMA_HOST=http://192.0.2.10:11434 ollama run qwen3.5:2b      # from another machine
```

Ollama has **no login**. Open the port only to your own network or VPN, with a firewall rule, never to the Internet. With several model servers, put the LiteLLM gateway
from module 16b in front: one address, a name per model, and each request goes to the right machine.

**Don't** pool weak machines to run one large model. It is possible (llama.cpp has RPC), but the network is a hundred times slower than the memory. Give them one job each instead.

## GPUs in virtual machines

A VM normally sees no GPU at all: the lab VM you use here doesn't. There are four ways in.

| Way | What happens | VMs per card | Isolation | Works with |
|---|---|---|---|---|
| **Passthrough** | the VM gets the whole PCI device; the host lets go of it | 1 | strong | nearly any card |
| **vGPU, time-sliced** | a manager on the host shares the card; each VM has its own fixed memory, and they take turns computing | many | memory yes, speed no | NVIDIA professional cards, with a licence |
| **MIG** | the card itself is cut in hardware: memory *and* compute | up to 7 | strong, steady speed | A100, A30, H100, H200, B200/B300, newer RTX PRO Blackwell |
| **SR-IOV** | the card presents itself as several PCI devices | several | in hardware | newer NVIDIA (used *by* vGPU), AMD Instinct, Intel Arc Pro B-series |

Containers don't need any of this: they use the host's driver directly, and several can use the
same card. No VRAM limit between them, though, unless there is MIG.

### Passthrough (VFIO), the one for home use

The IOMMU lets the hypervisor hand a PCI device safely to one VM. The card is then *gone* from the
host, and the VM uses the ordinary driver. Close to full speed.

**KVM/libvirt**, in short:

1. BIOS: VT-d or AMD-Vi (IOMMU) on, "Above 4G decoding" on. Linux on Intel may need `intel_iommu=on`.
2. Find the card *and what shares its IOMMU group* (its own sound device always does). Everything in
   the group goes together.

   ```
   for d in /sys/kernel/iommu_groups/*/devices/*; do
       g=${d%/devices/*}; echo "group ${g##*/}: $(lspci -nns "${d##*/}")"
   done | sort -V
   ```
3. Bind it to `vfio-pci` instead of its driver at boot, with the vendor:device IDs from the list:
   `options vfio-pci ids=10de:2204,10de:1aef` in `/etc/modprobe.d/vfio.conf`, and rebuild the initramfs.
4. Give it to the VM: UEFI firmware, machine type q35, and `virt-install --hostdev 01:00.0` or
   virt-manager > Add Hardware > PCI Host Device.
5. Driver in the VM. Check with `nvidia-smi`.

**Proxmox**: the same underneath; the web UI has it under Hardware > Add > PCI Device
(<https://pve.proxmox.com/wiki/PCI_Passthrough>).

**VMware ESXi**: Host > Manage > Hardware > PCI Devices > *Toggle passthrough*, then add the
PCI device to the VM. Reserve all its memory. For cards with much memory, the VM needs UEFI and
64-bit MMIO (`pciPassthru.use64bitMMIO`). *DirectPath I/O* is VMware's name for passthrough;
*Dynamic* DirectPath lets the cluster choose a host with such a card.

What you lose: with passthrough the VM can't be live migrated, snapshots with memory don't work, and
only one VM has the card. Typical trouble: the card is the host's only screen; other devices in the
same IOMMU group; some AMD cards that don't reset, so the VM starts only once per host boot.

### vGPU: sharing one card

NVIDIA's vGPU has three parts: a **manager** on the hypervisor, an ordinary-looking **driver in the
guest**, and a **licence server** the guest calls. You choose a *profile* per VM, which is a fixed
piece of memory. A card with 48 GB gives four VMs 12 GB each, and that memory stays reserved.

- **Which cards**: professional and data centre cards on NVIDIA's list. **GeForce isn't supported.**
- **Licences**: per user for desktops (vPC, RTX vWS). For AI and computing, *vGPU for Compute* is
  licensed only through NVIDIA AI Enterprise. Without a licence, the guest is throttled.
- **Hypervisors**: VMware vSphere, KVM on Red Hat and Ubuntu, Nutanix, XenServer, Windows Server, and
  Proxmox VE since vGPU 18. The combination of card, hypervisor version and driver must be on the
  [support matrix](https://docs.nvidia.com/vgpu/latest/product-support-matrix/): look *before* you upgrade.
- **On vSphere**: install the manager as a VIB, set the host's graphics to *Shared Direct*, add a "PCI
  device > NVIDIA GRID vGPU" with a profile. vMotion works between hosts with the same kind of card.
- **On KVM**: newer cards make SR-IOV virtual functions
  (`/usr/lib/nvidia/sriov-manage -e ALL`), and each gets a profile. Guide for
  [Proxmox](https://pve.proxmox.com/wiki/NVIDIA_vGPU_on_Proxmox_VE).
- **With MIG**: each vGPU gets its own hardware slice, and the neighbour can't slow you down.

**AMD**: SR-IOV on Instinct cards with an open host driver for KVM
([GIM](https://github.com/amd/MxGPU-Virtualization)). Not on ordinary Radeon cards.

**Intel**: the interesting one for a home lab. Arc Pro B-series cards have SR-IOV without a licence
server. It needs a recent kernel (guides say 6.17 or later, with the `xe` driver) and recent firmware on the
card. (From community guides, not tried here and not confirmed by an Intel page: check for
your card first.)

### In Kubernetes

The vendor's *device plugin* makes `nvidia.com/gpu: 1` something a pod can ask for; NVIDIA's **GPU
Operator** installs driver, plugin and monitoring. Sharing: **time-slicing** (simple, no memory or fault
isolation between pods), **MPS** (at the same time, with limits), **MIG** (real isolation).
<https://docs.nvidia.com/datacenter/cloud-native/gpu-operator/latest/gpu-sharing.html>
The newer way to ask (DRA), queues, serving models and agents in a cluster: [module 10b](10b-kubernetes.md).

### Which one?

- Home lab, one VM with AI: **passthrough**. Or simplest of all: Ollama on the host or in a container,
  and let the VMs use its *API*. One card, many users, nothing to virtualize. For language models
  this is usually the right answer in a company too.
- Many desktops with graphics: **vGPU**.
- Different teams that must not disturb each other: **MIG**.

## Exercises

1. **What have you got?** Run the commands above on your own machine. How much memory can a GPU use,
   and how fast is it? (Look up the bandwidth of your card, or your RAM.)
2. **Estimate, then measure.** On the lab VM: `ollama show qwen3.5:2b` and `ollama ps`.
   What do you expect, from the RAM's speed? Then measure:

   ```
   curl -s http://localhost:11434/api/generate -d '{"model":"qwen3.5:2b","stream":false,"think":false,
     "prompt":"Explain RAID 5 in 150 words."}' |
     jq '{read: (.prompt_eval_count/.prompt_eval_duration*1e9), write: (.eval_count/.eval_duration*1e9)}'
   ```
3. **What do I need?** You want a 27B model at Q4 with 64K context, for one person. Which cards in the
   table manage it, and about how fast?
4. **IOMMU groups.** Run the loop above on your own host. Could you hand over the GPU without losing
   something else?
5. **Design.** Your company has four hosts with vSphere and two 48 GB cards. Three teams want
   "a local ChatGPT", and one wants to experiment with training. What do you propose?
6. **One test, all your machines.** Follow the recipe for each machine you have. Run the same `llama-bench` with
   the GPU and with `-dev none`, and make a table: machine, memory, backend, reading, writing. Where does the GPU help most?
7. **Specify and choose.** Fill in the six lines for a real need: a home machine for coding agents, or a small box for a team of five. Then find
   two ready-made machines and one you would build. Compare memory, GB/s, expected tokens/s for a 27B model, watts, and price per GB. Which one, and why not
   the others?
8. **The right machine for the job.** Make an inventory of all your machines with the commands above, with GB, GB/s and `llama-bench` figures. Place five jobs you really have
   on them. Which machine is the bottleneck, and which one part would help most? Then use a model on one machine from another.

## How to solve

1. Ordinary dual-channel DDR5 is 70–100 GB/s. A built-in GPU uses the same RAM, so it reads prompts faster
   than the CPU, but writes hardly faster.
2. RAM at 80 GB/s and a model of 2.7 GB: 80 ÷ 2.7 × 0.6 ≈ 18 tokens/s, less in a VM with six vCPUs.
   Measured in our lab VM (6 vCPUs, no GPU): `qwen3.5:2b` wrote 13 tokens/s and read 76 to 104 tokens/s.
3. 17 GB + 4 to 17 GB for context: 24 GB with a model that is economical with context, otherwise 32 GB.
   RTX 3090 about 35 tokens/s, RTX 5090 about 65, Arc Pro B70 about 25, Ryzen AI Max+ about 11.
4. If the group contains a USB controller or the disk controller you need, move the card to another slot.
5. One inference server (vLLM) in a VM with one card passed through, and all three teams on its API:
   better use of the card than one slice each. The other card, passed through or as vGPU, for the
   experiments. vGPU for Compute means NVIDIA AI Enterprise licences, so count them in first.
6. The GPU nearly always wins clearly at *reading* (pp512). At *writing* (tg128), built-in graphics are close to the CPU, since both
   wait for the same memory; a separate card is many times faster. If the two runs are equal in both, the GPU wasn't used: look at the
   backend column and `--list-devices`. On AMD and Intel, try a second backend before you judge the card.
7. Expected writing speed: GB/s ÷ size of the model × 0.5 to 0.8. For coding agents alone at home, a card with 24–32 GB and a 27B–35B model beats 128 GB of slow
   memory, unless you want the large MoE models. For five people, count context five times and use vLLM: one card with 48 GB or more, or two equal ones.
   A good answer also says what would change your mind (price, a new model, private data), and compares with renting. If the
   seller can't tell you the GB/s, that is an answer too.
8. A good plan has one model server (the most GPU memory with good bandwidth), a small machine that is always on for light jobs, and agents in VMs without a GPU. Often the
   cheapest improvement is a second memory module, a larger power supply or a used card in a machine you own, not a new machine. If a job fits nowhere, it belongs in the
   cloud, or on a rented card. Check from outside your network that port 11434 is *not* open.
