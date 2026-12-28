# 19. Voice, audio, music, images and video

> **Estimate:** Read: ~25 min | Exercises: ~2.3 h | Total: ~2¾ h

For hands-free working, studying, creativity, and because you will meet it everywhere. What it is, how it is made, and where the limits go.

## What this means

### 1. Talking to AI: speech-to-text and hands-free interaction

Typing is slow, and when you have an RSI or shoulder injury, keyboard and mouse use should be kept to a minimum. Talking to an AI is often faster than typing, especially for brainstorming, explaining an issue, or giving context.

| Tool | Where | How it works | Best for |
|---|---|---|---|
| **ChatGPT Advanced Voice** | iOS, Android, macOS, Windows | native audio-to-audio: model hears tone and speaks directly, interruptible in real time | natural spoken dialogue, brainstorming |
| **Gemini Live** | Android, iOS | native audio-to-audio with Google's speech models | real-time conversational assistance, phone use |
| **Browser mic buttons** | Claude, ChatGPT, Gemini web | browser Web Speech / Whisper transcription to text | dictating a prompt without typing |
| **whisper.cpp**, or **nerd-dictation** (VOSK) | Linux desktop & terminal | local open model bound to a push-to-talk key. Two different engines: only Whisper knows Norwegian | dictating into bash, coding agents, or editors |

**How real-time voice works.** Older assistants used three steps: Speech-to-Text (STT) → language model → Text-to-Speech (TTS). Each step added latency (1–3 seconds), tone was lost, and you could not interrupt naturally. **Native audio-to-audio models** (ChatGPT Advanced Voice, Gemini Live) process the raw audio tokens directly: latency drops to ~300 ms, laughter and hesitation are understood, and you can speak over the AI to redirect it instantly.

**The hands-free paradigm: Numbers grids and neural dictation**

To eliminate mouse and keyboard strain entirely, modern operating systems combine **Voice Access (numbers grid)** with **neural speech dictation**:
- **Why not Computer Vision AI?** As shown in [module 13](13-browser-agents.md), vision agents (taking screenshots and guessing coordinates) take 5–10 seconds per step and cost money. OS-level voice access tags every clickable element with a small number in under 50 ms, runs 100% locally, and costs nothing.

#### Hands-free setup 1: Windows 11 (Voice Access)

The most complete and responsive out-of-the-box solution for desktop work:
1. **Activation:** Press `Win + Ctrl + S` (or search for *Voice Access* in the Start menu). Set it to start automatically on sign-in.
2. **The core navigation commands:**
   - `"Show numbers"`: overlays temporary numbers (1, 2, 3...) on every clickable button, menu, tab, and link across all open applications.
   - `"Click 14"` (or just `"14"`): clicks that element immediately.
   - `"Show grid"`: overlays a 3×3 numbered grid for clicking non-standard UI elements.
   - Scrolling: `"Scroll down"`, `"Scroll up"`, `"Page down"`, `"Next page"`.
3. **Everyday desktop apps:**
   - **Chrome / Edge / PDF:** say `"Open Chrome"`, `"Show numbers"` to open bookmarks or click search results. In PDF viewers (SumatraPDF, Edge, Adobe), say `"Next page"` or `"Page down"` to flip pages hands-free.
   - **Microsoft Teams:** say `"Open Teams"`, `"Show numbers"` to select a team channel or direct message, click the chat box by number, dictate your message, and say `"Press Enter"`.
   - **WhatsApp & Facebook Messenger:** say `"Open WhatsApp"`, say `"Show numbers"` to pick a conversation, dictate your reply with natural punctuation, and say `"Press Enter"`.
4. **Dictation and text correction:**
   - Neural punctuation is automatic: just speak naturally at your normal speed.
   - Specific voice commands: *"comma"*, *"period"*, *"new line"*, *"select last word"*, *"delete that"*.

#### Hands-free setup 2: Samsung & Android (Mobile & Tablet)

This is about steering without hands. For using AI on the phone in general, iPhone included, see [module 3c](03c-phone.md).

Ideal for studying or communicating from a couch or bed while resting arms and shoulders:
1. **Activation:** Go to **Settings → Accessibility → Interaction and dexterity → Voice Access** (or install *Google Voice Access* from Google Play). Turn it on.
2. **Hands-free communication:**
   - Numbers appear continuously over app icons and buttons.
   - Say: `"Open WhatsApp"` or `"Open Messenger"`.
   - Say: `"Tap 4"` to enter the active chat.
   - Tap the microphone or dictate directly into Gboard / Samsung Voice Input: speak your message, and say `"Tap Send"`.
   - In Microsoft Teams mobile: join meetings, mute/unmute, and reply to channels entirely by voice commands.
3. **Hands-free reading of web pages and PDFs:**
   - In Chrome or Samsung Internet, trigger Google Assistant or Gemini Live and say: *"Read this page aloud"* (Norwegian: *"Les denne siden høyt"*).
   - The phone reads articles and documentation with a natural neural voice while highlighting words, allowing you to put the phone down and listen.
   - In PDF apps, enable **Select to Speak** or **TalkBack** to read entire sections hands-free.

#### Hands-free setup 3: Ubuntu & Linux

Linux lacks a unified built-in numbers grid in GNOME, but provides high-performance modular tools for power users:
1. **Talon Voice (<https://talonvoice.com>):**
   - The primary accessibility tool used by software engineers with RSI and shoulder injuries. Works on Ubuntu in an **X11 session**; Wayland is [not supported, and not planned](https://talonvoice.com/docs/reference/official.html).
   - Runs its own local speech engine (Conformer), not Whisper.
   - Features `mouse grid` (divides screens into numbered quadrants to click any coordinate) and noise triggers (e.g. pop your tongue or hiss to click or scroll, saving your voice).
   - Highly programmable via Python for custom macros in editors, terminals, and chat apps.
2. **Zero-mouse web surfing with Vimium (Chrome / Firefox):**
   - Install the **Vimium** extension in Chrome.
   - Press or dictate `f`: every link, button, and input on the page is assigned a 1- or 2-letter hint (e.g. `AD`, `K`).
   - Type or speak the letters to click. Works across web applications: **WhatsApp Web**, **Teams Web**, **Messenger Web**, and Chrome's built-in PDF reader.
   - `d` scrolls down half a page, `u` scrolls up.
3. **Push-to-talk dictation in the terminal:**
   - Use `nerd-dictation` (VOSK) or a script around `whisper.cpp` bound to a single convenient key (e.g. `Caps Lock`, `F8`, or a foot pedal).
   - Hold to speak, release to type the transcribed text into your active terminal, Claude Code, Copilot CLI, or text editor. Zero cloud roundtrips, zero subscription fees.

#### Hands-free messaging: Teams, WhatsApp and Messenger side by side

| Task | Alternative 1: Windows 11 Voice Access | Alternative 2: Samsung / Android Voice Access | Alternative 3: Ubuntu Linux (Vimium + Whisper) |
|---|---|---|---|
| **Open application** | `"Open Teams"` / `"Open WhatsApp"` | `"Open WhatsApp"` / `"Open Messenger"` | Launch PWA or browser tab via app launcher or Talon |
| **Select chat or contact** | Say `"Show numbers"`, then speak the number on the contact row; or `"Search John"`, `"Press Enter"` | Say `"Tap [number]"` over the contact row in the chat list | Press `f` in Vimium to hit the 2-letter hint on the chat, or `/` to search |
| **Focus input field** | `"Show numbers"` -> speak number of the chat box | Automatically focused upon entering chat, or `"Tap [number]"` | Press `gi` (focus first input field) or `f` to select input |
| **Dictate message** | Speak naturally; neural punctuation inserts commas, periods and question marks | Speak via Gboard mic / Samsung Voice Input; neural punctuation | Push-to-talk with `nerd-dictation` or `whisper.cpp` directly into the active field |
| **Send** | Say `"Press Enter"` (or `"Click [number for send icon]"`) | Say `"Tap Send"` (or speak number on send button) | Press `Enter` (or Talon voice command `"enter"`) |
| **Listen to incoming messages** | Windows Narrator (`Win + Ctrl + Enter`) or select message and press read | Say *"Read screen"* / TalkBack reads out incoming text aloud | Trigger text-to-speech on selected text via hotkey |

### 2. Text-to-speech (TTS): turning documentation into audio

If you are studying for certifications (CKA, RHCSA, Vault, Linux) or reading long postmortems, listening is often easier and can be done while resting or walking.

| Tool | Type | Billing | Strength |
|---|---|---|---|
| **Google NotebookLM** | Cloud app | Free access subject to quotas | **Audio Overview**: a podcast based on your sources |
| **edge-tts** | CLI / Python | No key required | Microsoft Edge's online speech service; sends your input text to Microsoft |
| **Kokoro** | Local model | Your hardware and electricity | Open weights. Can run on a CPU without uploading documents |
| **Azure / Google Cloud TTS** | Cloud API | Check price per character and voice | Speech APIs for automated pipelines |
| **ElevenLabs** | Cloud API | Check plan and character allowance | Speech generation and custom voices |

**NotebookLM: The study podcast.** Upload your study guide (e.g. `docs/certs/rhcsa.md` or `cka.md`) at <https://notebooklm.google.com>. Click **Audio Overview**. In the *Deep Dive* format, two AI hosts discuss your material for 10–15 minutes: they explain difficult concepts with real-world analogies, challenge each other, and summarize key exam points. You can download the `.m4a` file and listen on your phone.

#### NotebookLM, step by step

It now calls itself *Gemini Notebook*; the address is the same. Pictures from 2026-12-28, with modules 15 and 15b as sources. **Ask first, and make sound afterwards**: then you know that it has understood the sources.

![A notebook with two sources](img/notebook-01-sources.png)

1. *Sources* adds files, web pages or text. Our Markdown files went straight in.
2. The ticks decide which sources it uses *now*. Take one away to ask only about the other.
3. Ask here.
4. *Studio*: audio, video, quiz, flashcards and more, made from the same sources.

We asked for the three things to check first in code made by AI.

![A citation and the place it comes from](img/notebook-02-citation.png)

1. The small number after a sentence.
2. Point at it: the text it is built on.
3. Click it: the source opens at the left, with the place marked.
4. *View source* does the same.

**This is the reason to use NotebookLM.** Checking takes seconds, so do it for everything you will repeat to others. We had two sources, but all three points came from the first: look at the
numbers to see what it *didn't* use, and ask about that.

![The choices for audio](img/notebook-03-audio.png)

1. The format. *Brief* is short; *Deep Dive* is the long conversation.
2. The language. The sources can be in another one.
3. **What it should be about.** Empty gives you a bit of everything. Better: `For a system administrator. Only the order to review in, and why the tests come before the code.`
4. *Generate now*. It takes some minutes, and you can go on working.

![The player](img/notebook-04-player.png)

1. and 2. Ten seconds back and forward. Ours was 1 minute and 41 seconds long, and the speed is at the left.

There are no numbers in the sound, so nothing shows where a claim comes from. Use it to repeat what you have read, not to learn something you can't check.

**edge-tts: Instant CLI audiobook.** A Python library that reaches Microsoft's neural TTS without an Azure key:
```bash
uv tool install edge-tts
# Convert a study guide directly into an MP3 audiobook:
docs/courses/ai/make-audio.sh docs/certs/lfcs.md
# For Norwegian text:
edge-tts --voice nb-NO-FinnNeural --text "Systemd håndterer prosesser." --write-media test.mp3
```

### Norwegian: speech in, speech out, and your own data

Checked on 2026-12-27 in the makers' pages; not tried by us. In short: **dictation and reading aloud work well in Norwegian. Steering the machine by voice doesn't.**

| | Norwegian? | |
|---|---|---|
| **Steer** with [Windows Voice Access](https://support.microsoft.com/en-us/accessibility/windows/voice-access/set-up-voice-access) | **no** | English, Spanish, German, French, Italian, Chinese, Japanese. Say the commands in English |
| **Steer** with [Android Voice Access](https://support.google.com/accessibility/android/answer/6151848) | **no** | English, Spanish, German, Italian, French, Portuguese, Japanese |
| **Dictate** in Windows: `Win+H` ([voice typing](https://support.microsoft.com/en-us/windows/use-voice-typing-to-talk-instead-of-type-on-your-pc-fec94565-c4bd-329d-e59a-af033fa5689f)) | yes, Bokmål | add the language in Settings, and switch with `Win+Space` |
| **Dictate** to Claude Code: [`/voice`](https://code.claude.com/docs/en/voice-dictation) | yes | `"language": "no"` in the settings, which also makes it *answer* in Norwegian. Needs a claude.ai login and a local microphone (not over SSH); the sound goes to Anthropic |
| **Transcribe** locally: [NB-Whisper](https://huggingface.co/NbAiLab/nb-whisper-medium) | **yes, made for it** | the National Library's Whisper: Bokmål, Nynorsk and English, Apache 2.0 |
| `nerd-dictation` | no | [VOSK](https://alphacephei.com/vosk/models) has a Swedish model, but no Norwegian one |
| **Read aloud**: `edge-tts` | yes | `nb-NO-FinnNeural`, `nb-NO-PernilleNeural`. The text goes to Microsoft |
| **Read aloud** locally: [Piper](https://huggingface.co/rhasspy/piper-voices/tree/main/no/no_NO) | yes | the voice `talesyntese`. **Kokoro has no Norwegian** |
| **Podcast**: NotebookLM's Audio Overview | yes, Bokmål and Nynorsk | Settings > *Output language*; the sources can still be in English |
| **Talk** with ChatGPT or Gemini Live | try it | we found no official list that names Norwegian; choose the language in the app's voice settings |
| **Talk** with Antigravity: [voice mode](https://antigravity.google/docs/voice-mode/), `/voice live` or `F6` in `agy` | try it | "multiple languages", says Google's [video](https://www.youtube.com/watch?v=9Y-bOQkXh-I) (3 min), without a list. You can steer the job and answer permission questions aloud, but `rm`, `sudo` and force-push need a click |

**From speech to text on your own machine.** Good for meetings, interviews and voice notes that must not leave the house:

```bash
git clone --depth 1 https://github.com/ggml-org/whisper.cpp && cd whisper.cpp
cmake -B build && cmake --build build -j --config Release
curl -L -o models/nb-medium-q5.bin https://huggingface.co/NbAiLab/nb-whisper-medium/resolve/main/ggml-model-q5_0.bin
ffmpeg -i opptak.m4a -ar 16000 -ac 1 -c:a pcm_s16le opptak.wav
build/bin/whisper-cli -m models/nb-medium-q5.bin -l no -otxt -f opptak.wav     # writes opptak.wav.txt
```

`-l no` matters: without it English is assumed. There are smaller and larger versions, from `tiny` to `large`. Then let a model tidy the text: "Correct obvious
mishearings, keep the meaning, mark what you are unsure of with [?]". Names, numbers and dialect are where it goes wrong, so check those
against the recording. Tell people before you record them.

**Norwegian documents and data.** The large models read Norwegian well. What goes wrong is usually before or beside the model:

- **Scanned pages**: `sudo apt install tesseract-ocr-nor`, then `tesseract side.png ut -l nor`. Without `-l nor`, æ, ø and å are guessed.
- **Old files with `Ã¸` or `�`**: wrong character set. `file -i data.csv`, then `iconv -f WINDOWS-1252 -t UTF-8 data.csv > ny.csv`.
- **CSV from a Norwegian Excel**: semicolon between columns, and comma as the decimal sign. Say so, or `1,234` becomes over a thousand:
  `pandas.read_csv("data.csv", sep=";", decimal=",")`. The date `03.04.2026` is 3 April: ask for `2026-04-03` in the answer.
- **Search in your own documents (RAG)**: the embedding model must be multilingual (module 11, solution 3). Compound words such as *sikkerhetskopieringsrutine* are
  why keyword search alone misses things.
- **Price**: Norwegian takes more tokens than English (module 1, exercise 1). Instructions in English and answers in Norwegian work fine.
- **Local models**: the small ones are clearly worse in Norwegian. Try the National Library's [Borealis](https://ai.nb.no/borealis/) or the University of Oslo's
  [NorMistral](https://www.mn.uio.no/ifi/english/research/groups/ltg/llms-for-norwegian/) against an ordinary one on *your* text.
- Say "bokmål" or "nynorsk" in the request, and look for Danish and Swedish words in the answer.

### 3. Songs and music

Music models generate full songs (vocals, instruments, arrangement) from text prompts.

Tools: **Suno** and **Udio** (complete songs with vocals), **ElevenLabs** (voices, instruments, SFX), Google's **Lyria** through Gemini.
- **Cost & credits**: Suno and Udio give ~50 free daily credits (makes ~5–10 song generations). Paid subscriptions start at $10/mo for 2,500 credits (~5–10 credits per generation, or ~$0.02–$0.04 per song). Separating stems locally with Demucs is free.

How people get good results:
1. **Write lyrics separately**, with a language model or yourself. Mark structure: `[Verse]`, `[Chorus]`, `[Bridge]`, `[Outro]`, `[Guitar Solo]`.
2. **Describe sound, tempo and instruments**: "Norwegian 80s synth-pop, 118 bpm, female vocal, gated snare, bright analog synth".
3. **Inpainting and Extending:** Suno and Udio let you highlight a weak 10-second section and regenerate only that segment without throwing away the rest of the song.
4. **Audio-to-Audio:** Hum or whistle a melody into your microphone; the model arranges real instruments around your melody.
5. **Separating stems:** Run open models like **Demucs** (Meta) or **UVR (Ultimate Vocal Remover)** locally to split any generated track into 4 clean tracks: vocals, drums, bass, and other instruments. Import them into a DAW (Reaper, Ableton) for mastering.

### 4. Images and visual control

Built into Gemini, ChatGPT (GPT Image; DALL-E is shut down), Midjourney, and Adobe Firefly. For full local control on your own GPU: **ComfyUI** with open models.

- **Cost & credits**:
  - Local ComfyUI + Flux: **$0.00** (0 credits, runs on your own GPU).
  - Hosted open models (fal.ai, Replicate): ~$0.003 (Flux Schnell) to ~$0.03 (Flux Dev) per image.
  - OpenAI: the GPT Image models, by size and quality ([prices](https://developers.openai.com/api/docs/pricing)). `dall-e-3` and `gpt-image-1` are [shut down](https://developers.openai.com/api/docs/deprecations).
  - Midjourney: Basic $10/mo includes ~200 fast GPU minutes (~$0.02–$0.05 per image grid).

Key tools in modern image generation:
- **Flux** (Flux.1 Schnell / Dev): open-weights diffusion model by Black Forest Labs. Exceptional photorealism and legible text rendering on signs/labels.
- **ComfyUI**: node-based workflow editor for local diffusion. Unlike simple web UIs, you connect prompt nodes, model loaders, samplers, and post-processors visually (like n8n for graphics).
- **ControlNet**: forces the model to respect an existing image's layout (depth map, edge detection/canny, human pose/openpose).
- **LoRA (Low-Rank Adaptation)**: small plug-in files (50–200 MB) trained to inject a specific character, style, or company logo without retraining the whole model.

### A repeatable local media workflow

[ComfyUI](https://docs.comfy.org/) is more than an image prompt box: its node
workflows can combine model loading, generation, conditioning, upscaling and
post-processing for image, video and audio workflows, depending on the models and
nodes you install. Save the workflow with the output so you can see how it was
made and run it again. Custom nodes are executable code: inspect their source and
pin or record versions before letting an agent install them.

Use **ffmpeg** and **ffprobe** around the AI step to inspect, convert, trim and
assemble media. Keep source files unchanged, work on copies, and record output
dimensions, frame rate, codec and model/workflow. For video, compare the result at
the actual target resolution; a file tagged 4K can still contain soft or
upscaled lower-resolution frames. For audio, listen for artifacts and inspect
duration and sample rate instead of trusting a model's description.

### 5. Video

Tools in late 2026: Google's video models in Gemini, **Runway**, **Kling**, **Seedance**; locally **Wan** and **LTX-Video** (which need 16–24 GB VRAM; module 10).

- **Cost & credits**:
  - Local open models (Wan 2.1, LTX-Video): **$0.00** (needs a local 16–24 GB VRAM GPU).
  - Cloud video generation (Runway Gen-3, Kling, Luma): billed in video credits. Typically 5–10 credits per 5-second clip. Runway Standard ($15/mo for 625 credits) works out to ~$0.12 per second (~$0.60 per 5s clip, or ~$7.20 per minute of finished video).
  - Talking-head avatars (HeyGen, Synthesia): ~$1.50–$2.50 per minute of generated video. Generating a 15-minute video presentation this way costs ~$25–$35.

### The line: ethics and law

- **Real people**: get permission before cloning someone's voice or publishing an identifiable likeness. In Norway, åndsverkloven § 104 is specifically about reproducing or publicly showing a photograph or film of a person; it has exceptions and is not a blanket legal right to one's voice. Voice imitation may raise separate privacy, data-protection, performer-rights or other issues depending on how it is made and used. See the [Norwegian government's explanation of § 104](https://www.regjeringen.no/contentassets/31f4d50fa83942cc83f6aab8642ff0a6/horingsnotat---endringer-i-straffeloven-mv---nytt-straffebud-om-deling-av-bilder.pdf#page=9).
- **Disclose and mark where required**: from 2 August 2026, Article 50 of the EU AI Act sets transparency duties for certain AI interactions and generated or manipulated content. This includes disclosure for deepfakes and some AI-generated text published to inform the public on matters of public interest; it is not a blanket rule that every synthetic image, audio clip or video must carry a visible label. Check the [Commission's Article 50 guidance](https://digital-strategy.ec.europa.eu/en/faqs/transparency-obligations-under-article-50-ai-act) for scope and exceptions. Norway's implementation is separate: the Norwegian government says the AI Act has not yet been incorporated into Norwegian law, so check the current status before relying on EU dates here.
- **Voice authentication warning**: voice cloning can fool bank and phone security systems. Establish a family code word or verify via callback on a trusted number.

## Exercises

1. **Audiobook from markdown.** Install `edge-tts` with `uv tool install edge-tts`. Pick a study guide or public documentation page from this repo, convert it to an MP3, and listen to the first five minutes.
2. **Study podcast with NotebookLM.** Go to <https://notebooklm.google.com>, upload `docs/courses/ai/16b-operations.md` (or a cert guide you are studying for), and ask one question and check two of its citations. Then make an *Audio Overview*, with a sentence about what it should cover. How well did the hosts explain the tradeoffs?
3. **Voice to text and hands-free apps.** Test voice dictation and app navigation: try Windows 11 Voice Access (`Win+Ctrl+S`), Samsung Voice Access on Android, or Talon/Vimium on Ubuntu. Open Chrome, flip pages in a PDF without touching the mouse, then open Teams, WhatsApp, or Messenger and dictate a two-sentence message hands-free.
4. **A song with structure.** Write lyrics with a language model about an SRE dealing with an outage at 03:00. Mark `[Verse]`, `[Chorus]`, and `[Outro]`. Generate the track in Suno or Udio.
5. **Prompt a picture with text.** Prompt an image model to make an incident dashboard showing a green status check and the exact text "SYSTEM OK". Which models spell it correctly?
6. **Spotting the synthetic.** Inspect a generated image or video: check hands, text continuity, ear reflections, and background physics. Verify metadata with Content Credentials (<https://contentcredentials.org/verify>).
7. **Local workflow.** In ComfyUI, run a built-in workflow with a file you own. Save the workflow with the output, then use `ffprobe` to inspect the media and `ffmpeg` to make a small, clearly named conversion or trim. Note which parts ran locally and which, if any, used a hosted service.
8. **Norwegian, both ways.** Read a paragraph of Norwegian aloud with `edge-tts`, using a text with a name, a date, an amount and an abbreviation. Transcribe the sound file with NB-Whisper. Compare with the original: what was lost? Then record *yourself* reading the same text, and do it again.

## How to solve

1. Run:
   ```bash
   docs/courses/ai/make-audio.sh 01-foundations.md
   ```
   Play with `mpv docs/courses/ai/audio/01-foundations.mp3` or transfer to your phone.
2. NotebookLM extracts the main arguments and presents them as dialogue. It often invents conversational metaphors to make dry points memorable.
3. Keep a steady pace and speak punctuation ("period", "comma", "new line"). For Norwegian, use NB-Whisper or `Win+H`. For hands-free app navigation, use *"Show numbers"* (Windows/Android, in English) or Vimium `f` hints (Chrome/Linux) to select links and conversation threads instantly without mouse movements.
4. "Describe sound, not an artist": e.g. "industrial rock, 130 bpm, distorted bass, urgent male vocals". Specify genre and mood rather than copyrighted band names.
5. Modern models like Flux and GPT Image handle short text in quotes reliably; older models blur letters together.
6. Look for geometric inconsistencies (e.g., cables that don't connect, asymmetric eyeglass frames, repeating background patterns).
7. A useful record includes the input, workflow, model and node versions, output settings and the `ffprobe` summary. If the workflow needs a custom node or model download, check its source and licence first.
8. ```bash
   edge-tts --voice nb-NO-PernilleNeural --text "Kari Nordmann betalte kr 1 249,50 den 3. april 2026, jf. punkt 4." --write-media prove.mp3
   ffmpeg -i prove.mp3 -ar 16000 -ac 1 -c:a pcm_s16le prove.wav
   build/bin/whisper-cli -m models/nb-medium-q5.bin -l no -otxt -f prove.wav
   ```
   Expect the meaning to survive, and the form of amounts, dates and abbreviations to change. A machine voice is easy; your own, with dialect and noise in the room, is the real test.
