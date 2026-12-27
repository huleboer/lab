# 20. Making games, and bringing old ones back

> **Estimate:** Read: ~15 min | Exercises: ~3.5 h | Total: ~4 h

Games are a good place to learn agents: you see at once whether it works, and a mistake hurts nobody.

## Part 1: a game from scratch

### What this means

An agent can write all the code in a small game. What it *can't* is know whether it is fun. That is your job, so arrange things
so that you play often.

**Choose the tool by what the agent can test by itself:**

| | Good for | With an agent |
|---|---|---|
| **One HTML file** (canvas, JavaScript) | the first game, an evening | excellent: Canvas or an Artifact; you play at once |
| **Phaser**, **Three.js** | 2D, 3D in the browser | very good; the agent can test it with Playwright (module 13) |
| **Godot** | real 2D and 3D games | good: scenes and scripts are text files, runs without a window (`--headless`), free |
| **Python + pygame** | learning | good |
| **Unity**, **Unreal** | large games | works for code; much is hidden in the editor and in binary files. Has MCP connections |

**How to do it:**

1. **One page of design**, `GAME.md`: what does the player do every five seconds? How do you win, how do you lose? What is *not* included?
   Let it interview you (module 14).
2. **The smallest thing that can be played**: grey boxes, no menus, no sound. Is it fun? If not, change the idea. Not the graphics.
3. **Separate rules from drawing.** A `step(state, input) → state` without graphics can be tested in milliseconds. Ask for this from the
   start; it is the most useful sentence in this chapter.
4. **One thing at a time**, commit, play. Numbers (speed, gravity, damage) in *one* file you can adjust yourself.
5. **Give it eyes**: a test that plays 1,000 random steps without crashing, and a screenshot it can look at.
6. **Graphics, sound and music last** (module 19), in one style: a palette and a reference picture in the project. Check the licences.
7. **Watch somebody else play**, without explaining.

A prompt to start with:

```
Read GAME.md. Make the smallest playable version in one HTML file: rectangles, no sound, no menu.
Keep the rules in a pure function step(state, input, dt) apart from drawing, with all tuning
numbers in one object at the top. Fixed time step. Write tests for step(): collision, losing,
and that 10,000 random steps never give NaN or a player outside the world. Then stop, and let me play.
```

### Typical trouble

- **It grows until nobody has an overview.** Ask for files with one responsibility each, and clean up *before* the next feature.
- **"The jump feels wrong."** The agent can't feel it. Say it in numbers: higher, falls faster than it rises, 100 ms grace after the edge.
- **It runs differently on different machines**: missing fixed time step.

## Part 2: an old game on a new machine

You own a game from the nineties and want it to run on Ubuntu at 4K (3840×2160).
An agent with a disassembler can come surprisingly far: people have published ports of
whole games made mostly by agents in 2026. "Fix everything for me" may work, but often gives something that *resembles* the game, with
rules the agent made up. The method below is about preventing that.

### First: does it exist already?

Search before you start. Many are done: **ScummVM** (adventure games), **OpenRA**, **OpenTTD**, **GZDoom**, **DOSBox Staging**, and
hundreds of *source ports*. Also check whether the source has been released.

### Existing Linux compatibility tools

Before asking an agent to port anything, try the compatibility path that matches
the game:

- **Steam game:** Steam Play uses [Proton](https://github.com/ValveSoftware/Proton)
  to run many Windows games on Linux. Check [ProtonDB](https://www.protondb.com/)
  for community reports, but treat them as clues for your exact game version and
  hardware, not a guarantee.
- **Non-Steam Windows game:** [Wine](https://www.winehq.org/about/) is the
  compatibility layer. Keep each game's setup separate and write down the Wine
  version and any configuration that made it work.
- **Resolution and presentation:** [Gamescope](https://github.com/ValveSoftware/gamescope)
  can run a game inside its own compositor, which is useful when testing output
  resolution and scaling. A 4K output mode does not make old low-resolution art
  native 4K; preserve aspect ratio and compare integer scaling, filtering and
  any upscaled assets separately.
- **Measure the result:** [MangoHud](https://github.com/flightlessmango/MangoHud)
  can show and log frame rate, frame times, temperatures and CPU/GPU load. Keep
  the same scene and settings when comparing the original and modified version.

The AI's job can be to read logs, explain a compatibility failure, propose a
small reversible change, and help automate repeatable checks. You still decide
whether the game is faithful and enjoyable.

### Four ways, from small to large

| Way | What you do | Result | Work |
|---|---|---|---|
| **1. Wrapper** | run the original in DOSBox, or with a graphics wrapper such as dgVoodoo2 or DxWnd | sharp scaling, same game | hours |
| **2. Patch** | change resolution, aspect ratio, frame rate in the binary | true higher resolution, if the engine allows | days |
| **3. New engine, original files** | a new program that reads the files from *your* copy | anything: 4K, widescreen, Linux | weeks and up |
| **4. Decompilation** | recover source code that behaves the same (or compiles to the same bytes), and port that | the real game, can be changed | weeks to years |

Try 1 first. Often it is enough. For "4K" the *pictures* are as much work as the program: 320×200 drawings must be scaled up or redrawn.

### How it should be done, with an agent

**The truth is the original, not the agent's understanding.** Everything else follows from this.

1. **Preserve.** The original files read-only, with checksums, outside git. Note version and language: there are often several.
2. **Make the original run**, in an emulator, so that you can compare.
3. **Tools for the agent**: **Ghidra** (free, from the NSA) with an MCP server or in headless mode, a debugger, and the emulator. The agent asks the
   decompiler, and you avoid it guessing.
4. **Write down what is found**, in files: `docs/formats/*.md` for file formats, `docs/functions.md` with address, name, what it does, *and how sure*
   (proven / likely / guess). This is the project's memory: the next session knows nothing else (module 7).
5. **File formats first.** Write a program that unpacks *and packs again*, and check that the result is identical, byte for byte. That is
   proof, and gives you all pictures and sounds.
6. **Then the rules, one function at a time.** For each: decompile, understand, write new code, *test against the original*.
7. **Test against the original automatically** ("golden master"): record input and random seed, run both, compare. State for state in the logic,
   pixel for pixel in the pictures, at the *original resolution*. One who ported *Chromatron* this way found that the agents were eager to
   say that something was the same, and that only comparing pixels gave them real feedback
   (<https://quesma.com/blog/chromatron-recompiled/>).
8. **First the same, then better.** 4K, widescreen and smooth movement come *after* it is equal, each as a switch that can be turned off. Otherwise
   you never know whether a difference is a bug or an improvement.
9. **Keep the logic at the old speed.** Many old games count time in pictures: at 144 per second everything goes ten times too fast. Rules at the
   original tempo, drawing in between.

For `AGENTS.md` in such a project:

```markdown
- The original binary is the only truth. Never invent behaviour, text, fonts or numbers.
- Every claim about the original needs an address in the binary or an offset in a file. No proof: write GUESS.
- Update docs/functions.md and docs/formats/ in the same commit as the code.
- "Same" means that tools/compare passes. Show its output.
- Never commit files from original/ or anything extracted from them.
- New features go behind a setting, default off.
```

And a hook that refuses to commit files from `original/`.

**Upscaling the pictures**: unpack them (step 5), scale with a model (Real-ESRGAN and similar, or in ComfyUI), go through them *by hand*, and
let the game choose between old and new. Take care of transparency, fixed palettes and pictures that must join at the edges. Small pixel drawings
often become porridge: there, sharp whole-number scaling is better, or drawing them again.

### Have you just said "fix everything"?

It isn't wrong, you just lack the proof. You can catch up:

1. `git init`, if it isn't done, and commit what you have.
2. Ask: *"List every behaviour in this port. For each: proven from the binary (address), or assumed? Don't change anything."*
3. Ask it to write `docs/functions.md`, `docs/formats/` and the `AGENTS.md` above from what it knows *now*, before the session is gone.
4. Build the comparison (step 7) for *one* level.
5. Go through the assumed ones, in the order you notice them when you play.

### Is it legal?

A short overview, not advice. **You must own a copy**, and never share the original files, nor decompiled code from them: it is a derivative
of their work. The EU's Software Directive (2009/24/EC, article 6) permits decompiling *without* asking only when it is indispensable for making an
independently created program **work together** with others, with several conditions, and the information can't be used for a program that is
substantially similar in expression. Norway has corresponding rules in åndsverkloven. A full port isn't clearly covered. In practice:

- for yourself, with your own copy: small risk;
- publishing: only *your own* code, which needs the user's original files (way 3 is the safest);
- don't use the name and logo as if it were official, don't take money, and don't go around copy protection;
- ask the rights holder. Some say yes, and some old games have been released freely.

## Exercises

1. **An evening game.** Make a small game in one HTML file with the prompt above, in `~/ai-course/game`. Commit for each step. Let somebody else play it.
2. **Eyes.** Get the agent to test it with Playwright: start, play ten seconds with random keys, take a screenshot, report errors in the
   console.
3. **Reverse something small.** Have an agent make a tiny program with a secret file format, in C, compile it without symbols (`gcc -s`), and *delete the
   source*. A new session, with only the binary and one saved file: "Find the format. Write an unpacker and a packer. Proof: the result is
   identical." Tools: `strings`, `xxd`, `objdump -d`, and Ghidra if you want.
4. **Your own project.** Do the five steps in "Have you just said …" on the game you are working on.

## How to solve

1. If it isn't fun with rectangles, it won't be with graphics. Adjust the *numbers* yourself before you ask for more features.
2. `page.on("pageerror", …)` catches the errors, `page.keyboard.press` plays. Errors that come only after a while are found by random play.
3. The proof is `cmp original.dat repacked.dat` without output. Watch how much easier it is when it may run the program and see what changes in the file
   when *one* value changes. That is the method for large games too.
4. Expect a third to be assumptions. It isn't a defeat: now you know which.
