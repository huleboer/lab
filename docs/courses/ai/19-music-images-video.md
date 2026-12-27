# 19. Voice, audio, music, images and video

> **Estimate:** Read: ~15 min | Exercises: ~1.8 h | Total: ~2 h

For hands-free working, studying, creativity, and because you will meet it everywhere. What it is, how it is made, and where the limits go.

## What this means

### 1. Talking to AI: speech-to-text and hands-free interaction

Typing is slow, and when you have an RSI or shoulder injury, keyboard and mouse use should be kept to a minimum. Talking to an AI is often faster than typing, especially for brainstorming, explaining an issue, or giving context.

| Tool | Where | How it works | Best for |
|---|---|---|---|
| **ChatGPT Advanced Voice** | iOS, Android, macOS, Windows | native audio-to-audio: model hears tone and speaks directly, interruptible in real time | natural spoken dialogue, brainstorming |
| **Gemini Live** | Android, iOS | native audio-to-audio with Google's speech models | real-time conversational assistance, phone use |
| **Browser mic buttons** | Claude, ChatGPT, Gemini web | browser Web Speech / Whisper transcription to text | dictating a prompt without typing |
| **Whisper / nerd-dictation** | Linux desktop & terminal | local open model (`whisper.cpp`, `faster-whisper`) bound to a push-to-talk key | dictating into bash, coding agents, or editors |

**How real-time voice works.** Older assistants used three steps: Speech-to-Text (STT) → language model → Text-to-Speech (TTS). Each step added latency (1–3 seconds), tone was lost, and you could not interrupt naturally. **Native audio-to-audio models** (ChatGPT Advanced Voice, Gemini Live) process the raw audio tokens directly: latency drops to ~300 ms, laughter and hesitation are understood, and you can speak over the AI to redirect it instantly.

**Hands-free on Linux (push-to-talk in the terminal):**
To speak directly into your terminal or editor without mouse clicks:
1. Use an open speech model: **Whisper** (OpenAI, open weights from `tiny` to `large-v3`).
2. Tools like `nerd-dictation` or `whisper-typer` run Whisper locally (CPU or GPU).
3. Bind a key (e.g. `Caps Lock` or `F8` with the healthy hand): hold to speak, release to type the transcribed text into the active window. No cloud, zero subscription cost.

### 2. Text-to-speech (TTS): turning documentation into audio

If you are studying for certifications (CKA, RHCSA, Vault, Linux) or reading long postmortems, listening is often easier and can be done while resting or walking.

| Tool | Type | Cost | Strength |
|---|---|---|---|
| **Google NotebookLM** | Cloud app | Free | **Audio Overview**: turns your Markdown notes or PDFs into an engaging 2-person podcast |
| **edge-tts** | CLI / Python | Free | Fast, high-quality neural voices from Microsoft Edge; perfect for scripting `.md` to `.mp3` |
| **Kokoro** | Local model | Free (open weights) | 82M parameters, Apache 2.0; runs on CPU with studio quality, zero data leakage |
| **ElevenLabs** | Cloud API | Free tier, then from $5/mo | Industry benchmark for emotion, voice cloning, and custom voice design |

**NotebookLM: The study podcast.** Upload your study guide (e.g. `docs/certs/rhcsa.md` or `cka.md`) at <https://notebooklm.google.com>. Click **Generate Audio Overview**. Two AI hosts discuss your material for 10–15 minutes: they explain difficult concepts with real-world analogies, challenge each other, and summarize key exam points. You can download the `.m4a` file and listen on your phone.

**edge-tts: Instant CLI audiobook.** A Python library that reaches Microsoft's neural TTS without an Azure key:
```bash
pip install edge-tts
# Convert a study guide directly into an MP3 audiobook:
edge-tts --voice en-US-GuyNeural --text "$(cat docs/certs/lfcs.md)" --write-media lfcs.mp3
# For Norwegian text:
edge-tts --voice nb-NO-FinnNeural --text "Systemd håndterer prosesser." --write-media test.mp3
```

### 3. Songs and music

Music models generate full songs (vocals, instruments, arrangement) from text prompts.

Tools: **Suno** and **Udio** (complete songs with vocals), **ElevenLabs** (voices, instruments, SFX), Google's **Lyria** through Gemini. Suno has a free level *without* commercial rights; paid plans start at $10 a month.

How people get good results:
1. **Write lyrics separately**, with a language model or yourself. Mark structure: `[Verse]`, `[Chorus]`, `[Bridge]`, `[Outro]`, `[Guitar Solo]`.
2. **Describe sound, tempo and instruments**: "Norwegian 80s synth-pop, 118 bpm, female vocal, gated snare, bright analog synth".
3. **Inpainting and Extending:** Suno and Udio let you highlight a weak 10-second section and regenerate only that segment without throwing away the rest of the song.
4. **Audio-to-Audio:** Hum or whistle a melody into your microphone; the model arranges real instruments around your melody.
5. **Separating stems:** Run open models like **Demucs** (Meta) or **UVR (Ultimate Vocal Remover)** locally to split any generated track into 4 clean tracks: vocals, drums, bass, and other instruments. Import them into a DAW (Reaper, Ableton) for mastering.

### 4. Images and visual control

Built into Gemini (Imagen), ChatGPT (DALL-E / GPT-4o), Midjourney, and Adobe Firefly. For full local control on your own GPU: **ComfyUI** with open models.

Key tools in modern image generation:
- **Flux** (Flux.1 Schnell / Dev): open-weights diffusion model by Black Forest Labs. Exceptional photorealism and legible text rendering on signs/labels.
- **ComfyUI**: node-based workflow editor for local diffusion. Unlike simple web UIs, you connect prompt nodes, model loaders, samplers, and post-processors visually (like n8n for graphics).
- **ControlNet**: forces the model to respect an existing image's layout (depth map, edge detection/canny, human pose/openpose).
- **LoRA (Low-Rank Adaptation)**: small plug-in files (50–200 MB) trained to inject a specific character, style, or company logo without retraining the whole model.

### 5. Video

Tools in late 2026: Google's video models in Gemini, **Runway**, **Kling**, **Seedance**; locally **Wan** and **LTX-Video** (which need 16–24 GB VRAM; module 10).

Realistic AI video production workflow:
1. **Script and shot list**: detailed prompt for each 3–5 second scene.
2. **Character consistency**: generate a front and side portrait first, and feed it into every subsequent generation as an image reference (IP-Adapter).
3. **Image-to-video**: animate still frames ("slow camera pan, subtle head turn").
4. **Lip sync and speech**: tools like **LivePortrait** or **Hedra** synchronize a still portrait to an audio speech track.
5. **Editing**: combine shots, SFX, and pacing in DaVinci Resolve or CapCut.

### The line: ethics and law

- **Real people**: famous or not, everyone has the right to their own face and voice (Norway: åndsverkloven § 104). Without consent, deepfakes of real people can lead to fraud or defamation charges.
- **Label AI content**: the EU AI Act (effective August 2026) requires synthetic audio, images, and video to be marked as AI-generated.
- **Voice authentication warning**: voice cloning can fool bank and phone security systems. Establish a family code word or verify via callback on a trusted number.

## Exercises

1. **Audiobook from markdown.** Install `edge-tts` with `pip install edge-tts`. Pick a study guide or documentation page from this repo (e.g. `docs/certs/lfcs.md` or `docs/courses/ai/01-foundations.md`), convert it to an MP3 with a high-quality neural voice, and listen to the first five minutes.
2. **Study podcast with NotebookLM.** Go to <https://notebooklm.google.com>, upload `docs/courses/ai/16b-operations.md` (or a cert guide you are studying for), and click *Generate Audio Overview*. How well did the hosts explain the tradeoffs?
3. **Voice to text.** Test dictation: use the microphone in your browser (ChatGPT, Claude, or Gemini) or test `whisper` locally. Dictate a complex technical question with three sentences without touching the keyboard.
4. **A song with structure.** Write lyrics with a language model about an SRE dealing with an outage at 03:00. Mark `[Verse]`, `[Chorus]`, and `[Outro]`. Generate the track in Suno or Udio.
5. **Prompt a picture with text.** Prompt an image model to make an incident dashboard showing a green status check and the exact text "SYSTEM OK". Which models spell it correctly?
6. **Spotting the synthetic.** Inspect a generated image or video: check hands, text continuity, ear reflections, and background physics. Verify metadata with Content Credentials (<https://contentcredentials.org/verify>).

## How to solve

1. Run:
   ```bash
   edge-tts --voice en-US-GuyNeural --text "$(cat docs/courses/ai/01-foundations.md)" --write-media foundations.mp3
   ```
   Play with `mpv foundations.mp3` or transfer to your phone.
2. NotebookLM extracts the main arguments and presents them as dialogue. It often invents conversational metaphors to make dry points memorable.
3. Keep a steady pace and speak punctuation ("period", "comma", "new line"). Local Whisper models (`small` or `medium`) handle English and Norwegian technical terms well.
4. "Describe sound, not an artist": e.g. "industrial rock, 130 bpm, distorted bass, urgent male vocals". Specify genre and mood rather than copyrighted band names.
5. Modern models like Flux and GPT-4o handle short text in quotes reliably; older models blur letters together.
6. Look for geometric inconsistencies (e.g., cables that don't connect, asymmetric eyeglass frames, repeating background patterns).
