# 10c. AMD, CPU only, and Raspberry Pi

> **Estimate:** Read: ~15 min | Exercises: ~2 h | Total: ~2¼ h

Most guides assume an NVIDIA card. This is for the other machines. [Module 10](10-hardware.md) has the theory, the speed tables and the general recipes; here is what is special for these three.

**The short answer:**

| You have | Works well | Doesn't |
|---|---|---|
| **An AMD card**, 16–24 GB | everything in Ollama and llama.cpp, about as on NVIDIA | some new research code; older cards need Vulkan |
| **Only a CPU**, 16–32 GB RAM | models of 1–4B, speech to text, search in notes, jobs that can take all night | coding agents, long documents |
| **A Raspberry Pi 5** | models of 1–2B, small fixed jobs, running an *agent* whose model is elsewhere | chatting like in ChatGPT |

One rule from module 10 explains all of it: *tokens per second ≈ memory speed ÷ size of the model × 0.5 to 0.8*.

| | Memory speed | A 2 GB model writes, about |
|---|---|---|
| Radeon RX 7900 XTX | 960 GB/s | faster than you can use |
| Ryzen AI Max+ 395 | 256 GB/s | 75 tokens/s |
| Ordinary PC, two DDR5 modules | 80–100 GB/s | 25 |
| Raspberry Pi 5 (LPDDR4X-4267, 32 bits wide) | 17 GB/s | 5 |

(Estimates, times 0.6.)

## AMD graphics cards

### Three ways in

| Way | What it is | Choose it when |
|---|---|---|
| **Vulkan** | the graphics interface that games use; comes with the ordinary Linux driver (Mesa) | always first. Works on nearly any card, also old ones |
| **ROCm** | AMD's answer to CUDA; a large package | you need PyTorch, vLLM or ComfyUI, or it is faster on your card |
| **Gufo** | an engine for Ryzen AI with shared memory only ([module 9](09-local-models.md#gufo-for-amd-ryzen-ai)) | you have such a machine |

For running language models Vulkan isn't second best: in the [measured speeds](10-hardware.md#measured-speeds) it is as fast as ROCm or faster on every ordinary Radeon card in the table. That changes with versions, so measure.

### Which cards?

From [Ollama's list](https://docs.ollama.com/gpu), read 2026-12-31:

| Card | In Ollama on Linux | On Windows |
|---|---|---|
| RX 9060 to 9070 XT, Radeon AI PRO R9700 | ROCm or Vulkan | Vulkan |
| RX 7600 to 7900 XTX | ROCm or Vulkan | ROCm or Vulkan |
| RX 6800 to 6950 XT | ROCm or Vulkan | Vulkan |
| Ryzen AI Max, Ryzen AI 9 (built-in graphics) | ROCm or Vulkan | Vulkan |
| RX 6700 and smaller, RX 5000 and older | Vulkan | Vulkan |

"Vulkan" means that the card isn't on the ROCm list. It should work, but isn't promised card by card. Old cards also have little memory: with 8 GB the limit is a model of about 8B.

**Buying?** Memory first: 16 GB is a start, 24 GB (RX 7900 XTX) or 32 GB (R9700) is where local coding agents begin to make sense. Compared with NVIDIA you normally get more memory for the money, slower *reading* of long prompts, and more to arrange yourself
outside Ollama and llama.cpp.

### From card to answer

1. **Driver and access** (Ubuntu): `sudo apt install mesa-vulkan-drivers vulkan-tools`, `sudo usermod -aG render,video "$USER"`, log out and in.
2. **Is the card seen?** `vulkaninfo --summary` must name the Radeon. Only `llvmpipe` is the CPU pretending to be a card.
3. **Ollama.** Vulkan is on by default. For ROCm: its v7 driver and Ollama's [extra ROCm package](https://docs.ollama.com/linux).
4. **Is it used?** `ollama ps` must say `100% GPU` while a model is loaded. If it doesn't: `journalctl -u ollama | grep -iE 'vulkan|rocm|amdgpu'`.

In a container there is no toolkit to install, unlike NVIDIA; you hand over the devices:

```
docker run -d --device /dev/kfd --device /dev/dri -v ollama:/root/.ollama \
  -p 127.0.0.1:11434:11434 --name ollama ollama/ollama            # Vulkan. For ROCm: ollama/ollama:rocm
```

`/dev/kfd` exists only with AMD's kernel driver for computing; leave that line out if you use only Vulkan and don't have it.

| Trouble | Likely cause |
|---|---|
| `100% CPU` although the card is fine | the service's user can't open `/dev/dri` or `/dev/kfd`: `sudo usermod -aG render ollama`, then restart the service |
| the wrong card is used (built-in and separate) | `GGML_VK_VISIBLE_DEVICES=0` (Vulkan) or `ROCR_VISIBLE_DEVICES=0` (ROCm) for the service; try 1 too |
| ROCm crashes or gives nonsense | turn it off, use Vulkan. Or for a near relative of a listed chip: `HSA_OVERRIDE_GFX_VERSION=10.3.0`, a trick without support |
| PyTorch says `cuda.is_available()` is `False` | the ordinary PyTorch was installed, not the [ROCm build](https://pytorch.org/get-started/locally/). (Yes, it is called `cuda` on AMD too: [module 11](11-python-and-cuda.md)) |
| a guide says `pip install` and assumes CUDA | look for "ROCm" in the project's documentation *before* you spend the evening |

## CPU only

Every model runs on a CPU. The question is how long you wait, and there are two waits:

- **Reading** your text is computing. More cores and newer instructions help. On a CPU this is the painful one.
- **Writing** the answer is memory speed. More cores help only until the memory is busy.

We measured it on a laptop (Core Ultra 7 255H, 32 GB RAM, Ollama 0.40, `gemma4:12b` at Q4, 100% CPU, a prompt of 715 tokens, 2026-12-31, one run each):

| Threads | Reads, tokens/s | Writes, tokens/s |
|---|---|---|
| 4 | 19 | 4.8 |
| 6 | 30 | **5.4** |
| 12 | **37** | 3.5 |

More threads made reading faster and writing *slower*. And see what it means in practice: a question of one line is answered at about half reading speed, but a document of 10,000 tokens takes 10,000 ÷ 30 ≈ five and a half minutes before the first word.

### What to choose

| RAM | Model | Expect |
|---|---|---|
| 8 GB | `qwen3.5:2b` | 13 tokens/s in our lab VM; sorting, extracting |
| 16 GB | `qwen3.5:4b`, `gemma4:e4b` | useful for short texts |
| 32 GB | `gemma4:26b-a4b-it-q4_K_M` (18 GB) | a mixture of experts: the quality of a larger model at nearly the speed of a small one (not measured by us). Probably the best use of a PC with much RAM |

Avoid dense models from 20B and up: about 3 tokens/s.

### Making it faster, in order of effect

1. **A smaller or a MoE model.**
2. **Short prompts.** Send the relevant page, not the whole document. Turn off thinking: it is writing you wait for.
3. **Two memory modules instead of one**: twice the memory speed, for the price of a module.
4. **The right number of threads.** `num_thread` in Ollama, `-t` in llama.cpp. Start with the number of performance cores.
5. **Let it work while you sleep.** 5 tokens/s is 144,000 tokens in eight hours: hundreds of short summaries.

A **built-in GPU** (Intel, or Radeon in a Ryzen) uses the same memory, so it writes about as slowly, but it can read several times faster. Worth trying through Vulkan. Is the "CPU" a virtual machine? Give it CPU type `host`.

**Not everything is a chat model.** Speech to text (Whisper), text to speech (Piper, Kokoro), embeddings and classic machine learning run well on a CPU. A CPU-only server at home is quite useful, just not as a ChatGPT.

## Raspberry Pi

### What to expect

The [Raspberry Pi 5](https://www.raspberrypi.com/products/raspberry-pi-5/) comes with 1 to 16 GB of memory. Its memory is slow: about a fifth of an ordinary PC's. So **more GB gives room for larger models, but they are slower still**.
Measured with Ollama on a Pi 5 by [the Slips project](https://stratospherelinuxips.readthedocs.io/en/develop/immune/research_rpi_llm_performance.html), all at Q4 (read 2026-12-31; the models are a generation old, but size is what decides):

| Model | Memory in use | Writes, tokens/s |
|---|---|---|
| Gemma 3 1B | 1.4 GB | 11.5 |
| Llama 3.2 1B | 2.4 GB | 11.2 |
| Qwen 2.5 1.5B | 1.8 GB | 10.0 |
| Qwen 2.5 3B | 3.0 GB | 5.2 |
| Llama 3.2 3B | 4.7 GB | 4.7 |

They also found that a prompt of 5,000 tokens takes around 15 minutes with a 3B model. That, and not the writing, is why a coding agent on a model *on* the Pi is hopeless.

A Pi 4 or a Pi Zero? Speech commands and sensors, not language models. The exception that impresses: Jeff Geerling [ran a hard-compressed Qwen3 30B-A3B](https://jeffgeerling.com/blog/2026/raspberry-pi-ai-hat-2) on a 16 GB Pi 5, a mixture of experts again. It works; he calls it no speed demon.

### Setting it up

You need a Pi 5 with 8 GB or more, the 27 W power supply, active cooling, 64-bit Raspberry Pi OS, and preferably an SSD: model files are large, and memory cards slow.

- **Ollama** has a package for ARM64: follow "ARM64 install" and the startup service in [its guide](https://docs.ollama.com/linux). Then as in module 9: `ollama run --verbose qwen3.5:0.8b`.
- **llama.cpp** has a ready build whose name ends in `ubuntu-arm64` in [its releases](https://github.com/ggml-org/llama.cpp/releases). If it won't start on Raspberry Pi OS (another version of the system libraries), build it: `cmake -B build && cmake --build build -j4`.

While it works, in another window:

```
uname -m                    # aarch64: 64 bits. armv7l: the wrong system
free -h                     # is it using swap? Then the model is too large
vcgencmd measure_temp       # it slows down at 80-85 degrees
vcgencmd get_throttled      # 0x0 is good; anything else: too hot, or too weak a power supply
```

### Does an AI HAT help?

An AI HAT is a card with an accelerator (NPU) on top of the Pi. There are two kinds, and the names are nearly the same:

| | Made for | Language models? |
|---|---|---|
| **AI HAT+** (Hailo-8, Hailo-8L) | cameras: finding people, cars, birds | no |
| **[AI HAT+ 2](https://www.raspberrypi.com/products/ai-hat-plus-2/)** (Hailo-10H, 8 GB of its own, listed at $200) | cameras, and small language and picture-reading models | yes, those Hailo has converted, around 1–2B |

For language models, don't expect speed. Geerling tested both, and the Pi's own CPU was clearly faster at writing; the HAT was close on one model only. What it does give is about 3 W instead of 10, a CPU that is free for other things, and faster *reading* ([0.3 seconds
against 2](https://www.raspberrypi.com/news/introducing-the-raspberry-pi-ai-hat-plus-2-generative-ai-on-raspberry-pi-5/) for 96 tokens, in Raspberry Pi's own test). For chat, spend the money on a Pi with more memory or a used PC. **For a camera, buy a HAT**: that is what it is good at.
The set-up is in [Raspberry Pi's documentation](https://www.raspberrypi.com/documentation/computers/ai.html).

### What a Pi is really good for

**Don't ask how large a model it can run, but what should always be on.** It draws a few watts, so let it be the *hands*, and let something stronger be the *head*:

| Job | On the Pi | The model |
|---|---|---|
| Voice control with Home Assistant | wake word, speech to text, text to speech | small, on the Pi; or a PC when it is on |
| A camera that tells you what it saw | AI HAT+ | on the HAT |
| Night watch over servers | the script and the timer | your PC, or a cheap cloud model |
| n8n, or a small agent of your own | the program | in the cloud, or on the machine with the card |
| Sorting messages into five groups | everything | 1–2B on the Pi |

An agent program weighs next to nothing; it is the model that is heavy. So a Pi can run a capable agent as long as the model is elsewhere: `OLLAMA_HOST=http://192.0.2.10:11434 ollama run gemma4:12b` uses the PC from the Pi (and see
[the warning about the missing login](10-hardware.md#which-machine-for-which-job)). Give such an agent a user of its own with few rights ([module 8](08-sandboxing.md)): the Pi is often on the same network as everything else you own.

## Exercises

No programming, and the first four need only a computer with Ollama, or the lab VM. On the VM, use `qwen3.5:2b`.

1. **What have you got?** Find card, memory, memory speed and number of performance cores on your machine. Which row in the first table is yours? For an AMD card: which of the three ways applies, and what does `vulkaninfo --summary` say?
2. **The CPU against the card.** Start `ollama run --verbose qwen3.5:2b`, ask for 100 words about RAID 5, and note both *rates*. Then write `/set parameter num_gpu 0` and ask again. What says `ollama ps` in another window? On the VM both are the CPU: what do you expect then?
3. **How many threads?** In the same chat: `/set parameter num_thread 2`, then 4, then all you have. Paste a page of text each time, and ask for a summary. Which number is best for reading, and which for writing?
4. **Calculate a Pi before you buy it.** Memory at 17 GB/s. How fast will `qwen3.5:0.8b` (1.0 GB), `qwen3.5:4b` (3.3 GB) and `qwen3.5:9b` (6.6 GB) write? Which would you use for a voice assistant that should start to answer at once, and which for a report at night?
5. **Divide the work.** You have a Raspberry Pi 5 with 8 GB, a PC with an RX 7900 XTX that is on in the evenings, and a Claude or ChatGPT subscription. Place these: voice control of the lights, a coding agent, a summary of the night's logs at 06:00, private letters to be summarized, a bird camera.
6. **On a real Pi** *(needs one)*. Install Ollama, run `qwen3.5:0.8b` and `qwen3.5:2b`, and compare with your answer in 4. Keep it going for ten minutes: does `get_throttled` stay at `0x0`, and does the speed hold?

## How to solve

1. `lspci | grep -iE 'vga|3d|display'`, `free -h`, `lscpu`, and `sudo dmidecode -t memory | grep -E 'Locator|Speed'`. Performance cores: `lscpu --extended` shows the cores with the highest MHz. If `vulkaninfo` names your Radeon, Vulkan works; then see whether the card is on the ROCm list, in case you need it.
2. `eval rate` is writing, `prompt eval rate` is reading. With a separate card the difference is ten times or more, and `ollama ps` goes from `100% GPU` to `100% CPU`. With built-in graphics, writing is nearly the same. On the VM nothing changes, since there was no GPU to turn off.
   If you see no change with a real card either, it wasn't used in the first place.
3. Use *new* text each time: text it has just read comes from the cache, and the reading rate looks fantastic. Writing is usually best at about the number of performance cores and falls after that; reading goes on getting faster a bit longer. On our laptop 6 was best for writing and 12 for reading.
   In the VM you have six virtual cores, and more than six threads only makes it worse.
4. 17 ÷ 1.0 × 0.6 ≈ 10 tokens/s, 17 ÷ 3.3 × 0.6 ≈ 3, and 17 ÷ 6.6 × 0.6 ≈ 1.5. The voice assistant: the smallest, with short prompts, and for "turn on the light" no language model at all, only fixed sentences. The report: 4B, if the text to be read is short. 9B fits in 8 GB only just, and leaves nothing for the rest.
5. One good answer. Lights: the Pi, which is always on. Coding agent: the subscription; for private code, try a 27B model on the PC. Logs at 06:00: the PC is off, so either a small model on the Pi with *few* lines picked out by a script first, or a cheap cloud model after the names are removed. Letters: the PC, in the evening.
   Bird camera: the Pi with an AI HAT+. Note that nothing here needed a large model on the Pi.
6. Expect about 10 and 4–5 tokens/s. If the speed falls after some minutes, look at the temperature: without a fan it will. If it is far lower from the start, check for swap in `free -h` and for a weak power supply.
