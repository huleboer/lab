# 10. Hardware for local AI: GPUs, memory, speed, sharing

> **Estimate:** Read: ~15 min | Exercises: ~1.8 h | Total: ~2 h

## What this means

Two numbers decide almost everything:

- **How much video memory (VRAM)** decides *which models you can run at all*.
- **How fast that memory is (GB/s)** decides *how fast the answer comes*.

The raw computing power matters mostly for reading a long prompt, and for training.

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
- **A used RTX 3090** (24 GB, over 900 GB/s) has been the bargain for years. It draws about 350 W.

An **NPU** (the "AI PC" chip in new laptops) is made for small, constant jobs such as background
blur, on little power. Most tools here don't use it. The built-in GPU is usually faster for LLMs.

**Two cards** add up the memory, not the speed, when a model is split across them. NVLink isn't
needed to *run* models that way.

**Does it pay?** Rarely, in money. A 24 GB card costs as much as years of a $20 plan, and the model
is weaker. The reasons to do it are privacy, no limits, working offline, and learning.

### Checking what you have

```
lspci | grep -iE 'vga|3d|display'      # which card
nvidia-smi                             # NVIDIA: driver, memory, what is using it
rocminfo | grep -i gfx; amd-smi        # AMD with ROCm
vulkaninfo --summary                   # any card with Vulkan (package vulkan-tools)
ollama ps                              # is the model on the GPU or the CPU?
nvtop                                  # live view, all vendors
```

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
