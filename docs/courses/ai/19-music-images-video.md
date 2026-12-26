# 19. Songs, images and video

For fun, and because you will see a lot of it. What it is, how it is made, and where the limits go.

## What this means

### How it works

Images, video and music are mostly made by **diffusion**: the model has learnt to remove noise. It starts with pure
noise and removes a little at a time, steered by your text, until something is left. Video does this for many frames at
once, so that they fit together. That is why it is heavy, why clips are short, and why hands, text and physics go wrong.

The same request with the same **seed** gives the same result; a new seed, a new variant. Professionals make many and
throw most away.

### Songs

Tools: **Suno** and **Udio** (whole songs with vocals), **ElevenLabs** (voices, effects, music), Google's **Lyria** through
Gemini. Suno has a free level *without* commercial rights; paid from $10 a month ($8 yearly)
(<https://suno.com/pricing>). ElevenLabs: from $6 (<https://elevenlabs.io/pricing>).

How people get good ones:

1. **Write the lyrics separately**, with a language model or yourself, and edit them. Concrete pictures, few clichés.
2. **Mark the structure**: `[Verse]`, `[Chorus]`, `[Bridge]`, `[Outro]`.
3. **Describe the sound, not an artist**: "Norwegian 80s synth-pop, 118 bpm, female voice, gated drums, bright chorus,
   melancholic verse". Artist names are usually refused, and describe less precisely anyway.
4. **Make many**, choose the best, extend or replace the weak part.
5. **Finish it** in an audio program: export the stems (voice, drums, bass), adjust, master.

### Images

Built into Gemini, ChatGPT and others; Midjourney and Adobe Firefly; locally **ComfyUI** with open models. Say: subject,
action, place, light, lens or style, format. And *edit* instead of starting over: "the same, but in the evening".

### Video, and all the film stars

Tools in late 2026: Google's video models in Gemini, **Runway** (its own and others' models), **Kling**, **Seedance**; locally
**Wan** and **LTX-Video**, which need a good GPU (module 10). OpenAI shut down the Sora app and API in 2026. The names change every few months.

The videos you see are seldom one command. They are made roughly like a film:

1. **Idea and script** with a language model: a list of *shots* of a few seconds each.
2. **A picture per shot**, with the *same* character reference each time. This is the secret behind a face that stays the same.
3. **Image to video**: each picture gets movement: "slow push-in, he turns, rain". Short, one action per shot.
4. **Voice and lip sync**, effects and music, each with its own tool.
5. **Editing** in DaVinci Resolve, CapCut or similar. This is what makes it look like a film, and hides the errors.

An hour of work gives perhaps thirty seconds. The famous faces come from models that have seen thousands of film pictures, from open
models where nobody says no, or from swapping a face onto an actor. The large services try to refuse, more and more.

**The line.** That it is easy doesn't make it allowed:

- **Real people**, famous or not, have the right to their own face and voice. Without their consent: don't make them say
  or do things. In Norway this touches the right to one's own picture (åndsverkloven § 104), and it can be fraud, harassment
  or defamation. Sexual content, and anything to deceive people, is out of the question.
- **Known characters** are somebody's property too.
- **Say that it is AI.** Since August 2026 the EU AI Act requires deepfakes to be labelled (module 17), and most platforms do.
- Parody has some room, but the law on it differs between countries, and "it was a joke" doesn't help once it is shared without the label.

You lose nothing by inventing your own hero. *"A square-jawed 1980s action hero called Rolf Hammer, moustache, torn vest, film grain"*
gives the same fun, and is yours.

**Copyright on what you make**: a result with little human contribution may have no protection. The law on training data isn't settled
either: some record companies have made agreements with Suno and Udio, others were still suing in the autumn of 2026. For anything
commercial, read the terms of your plan.

### Spotting it

Look at hands, text in the background, reflections, earrings, teeth, and whether things *continue* behind something. Listen for
breathing. But don't rely on it: it is better every month. Ask instead: *who published it, and does anyone reliable have the same?*
For money and passwords "from the boss" or "from a daughter": call back on a number you know. Agree on a code word in the family.

## Exercises

1. **A song about the lab.** Lyrics with Claude, ChatGPT or Gemini: two verses and a chorus about a server that never got its backup
   tested. Then Suno. Make four, choose one, and improve the weakest part.
2. **A trailer.** 20 seconds for a film that doesn't exist, with *your own* character: script with five shots, five pictures with the same
   character, movement, music, editing. The free levels are enough.
3. **Seed.** Make the same picture three times, then change *one* word. What moves?
4. **Mark it.** Put "Made with AI" in the video, and look for *Content Credentials* in a picture you have made
   (<https://contentcredentials.org/verify>).

## How to solve

1. "Write lyrics about X" gives clichés. Better: "Give me ten concrete pictures from a server room at 03:00 first". Choose three, then
   ask for the lyrics.
2. Make the character first: one good portrait from the front, one from the side, neutral light. Use them as reference for every shot. When a face
   changes: shorter shots, less movement, cut away.
3. Without a fixed seed, everything moves. With one, you see what the word does.
4. The marking often disappears when a picture is shared or a screenshot is taken. That is why it is a help and no proof.
