# 20b. Mobile apps, and a swarm of testers

> **Estimate:** Read: ~12 min | Exercises: ~1.8 h | Total: ~2 h

## What this means

Agents have made it realistic to build a small phone app for yourself, also without a Mac. This module follows the ideas in freeCodeCamp's
[Build iOS & Android Apps Using Parallel AI Agents](https://www.youtube.com/watch?v=DGDjlGCrHB0)
([article](https://www.freecodecamp.org/news/build-ios-android-apps-with-claude-code-expo-and-parallel-ai-agents)). It uses Claude Code, React Native and Expo to make a travel planner. The part worth
taking with you even if you never make an app is the *testing*.

> Written from the article and Expo's documentation, 2026-12-26. We haven't built the app. See [Still to try](still-to-try.md).

### First: do you need an app?

| | Good for | Costs |
|---|---|---|
| **A web page** that can be put on the home screen (PWA) | nearly everything you make for yourself | nothing |
| **React Native with [Expo](https://docs.expo.dev)** | one code base for iPhone and Android; camera, notifications | free to start |
| **Swift / Kotlin** | everything the phone can do | two code bases, and a Mac for the iPhone |

In the shops you also need a developer account: Apple's is a yearly fee, Google's is paid once. Look them up before you plan on it. On your own Android phone you can install the file directly.

### The Android toolchain on Linux

Expo is a quick route to a working app. It is also useful to know the tools
Android developers use when they build and debug native apps:

| Tool | What it does |
|---|---|
| [Android Studio](https://developer.android.com/studio) | IDE, project setup, SDK manager and emulator controls |
| Android SDK and Gradle wrapper | compile the app, run checks and package an APK; the project wrapper pins the Gradle version |
| [Android Emulator](https://developer.android.com/studio/run/emulator) | run a virtual Android device on your Linux machine; a real phone is useful for camera, battery and performance checks |
| [`adb`](https://developer.android.com/tools/adb) | install the build, open a device shell, copy files and collect device logs |
| `logcat` | inspect app and system messages when something crashes or behaves differently on-device |

A practical loop is: ask the agent for a small change, inspect the diff, run the
project's tests/build, install it in the emulator or on your phone, reproduce the
issue, then inspect `adb logcat`. Keep personal data and tokens out of logs before
sharing them. [Android Studio's install guide](https://developer.android.com/studio/install)
lists current Linux requirements;
the emulator needs hardware virtualization and can use a fair amount of RAM.

### The road

1. **Plan** with the agent, in plan mode: which screens, which data, what is *not* included in the first version.
2. **A skeleton**: `npx create-expo-app@latest`. Commit.
3. **Give the agent skills for the tool.** Expo publishes its own, so that the agent doesn't work from old memories. Read a skill before you install it: it is instructions to something that runs commands.
4. **See it.** On your phone with the Expo Go app; in an Android emulator; or in **Expo Simulators**, which run iPhone and Android in the cloud and show them in
   the browser. That one is on the paid plans.
5. **The screens first, with made-up data. Then the logic.** One thing at a time, commit in between.
6. **Let the agent use the app**: open it, press, take screenshots, report. It has eyes only if you give it some.
7. **Before it goes out**: a landing page, a privacy policy, terms. The agent writes a draft. *You* are responsible for it being true: what does the app really collect?

### A swarm of testers

Expo's [QA Swarm](https://docs.expo.dev/agentic-workflows/qa-swarm/) starts several agents at once, each with **its own simulator and one short flow**. It takes as long as the slowest, not the sum. Why does this
work, when module 7 warns against many agents? Because the tasks are *independent*, nobody changes the code, and the result of each is one line.

A flow is a text file, and the form is good for any testing by agents:

```markdown
Check that a task can be added.

1. Open the page. Save a screenshot.
2. Add the task "Buy milk". Save a screenshot.
3. Reload. The task is still there.

Out of scope: don't delete anything, don't change settings.
Pass condition: "Buy milk" is in the list after the reload.
```

And the instructions to each tester:

- do *only* the steps in the flow;
- a screenshot after each step;
- write `verdict.md`: the first line is `PASS: …` or `FAIL: …`, then what you did and saw;
- **FAIL when you are not sure**;
- don't change the project's files.

The script around it adds the last piece: no `verdict.md` counts as FAIL. And it hides the tokens the agent doesn't need (`env -u …`).

**What it costs:** each tester is a whole agent session, with many pictures. Use it before a release, not at every commit. What you test every time should be ordinary tests:
have the agent write them once it has found the way (module 13).

**Watch out:** if the testers share a server, one of them can spoil the others' data. One account each.

## Exercises

1. **PWA first.** Have an agent turn your game (module 20) or your vibe-coded page (module 14) into something that can be put on the home screen and works offline. Was that enough?
2. **Three testers.** On the lab VM, with the page in `~/ai-course/browser/site`: write three flows in `~/ai-course/browser/flows/` in the form above. Start three agents at once, each with its own flow
   and its own folder for the verdict.
3. **A planted bug.** Break something on the page. Does exactly the right tester fail?
4. **From swarm to script.** Turn the most useful flow into a Playwright test. Compare the time and the price.
5. **An app.** *(needs a phone)* Make the smallest useful thing you can think of with Expo: a shopping list, a log of the water meter. Phone and computer on the same network, Expo Go on the phone.
6. **The native loop.** *(needs Android Studio and an emulator or phone)* Create a minimal Kotlin app from an Android Studio template. Have an agent change one visible behavior, run the project check/build, install it, then use `adb logcat` to find a deliberately introduced startup error. Remove the error and repeat the loop.

## How to solve

1. It needs a manifest, icons, a service worker, and HTTPS (or `localhost`). For something only you use, this is nearly always enough.
2. Something like this, with the agent you prefer. Playwright MCP is set up in module 13:

   ```bash
   cd ~/ai-course/browser
   for f in flows/*.md; do
       n=$(basename "$f" .md); mkdir -p "verdicts/$n"
       claude -p "You are a tester. Do only this flow. Write verdicts/$n/verdict.md: line 1 is
   'PASS: ...' or 'FAIL: ...', then each step and what you saw. FAIL if you are not sure.
   Don't change other files. The page is http://localhost:8000.

   $(cat "$f")" --permission-mode dontAsk --max-budget-usd 1 \
           --allowedTools "mcp__playwright" "Write(verdicts/$n/**)" >"verdicts/$n/log.txt" 2>&1 &
   done
   wait
   for f in flows/*.md; do
       n=$(basename "$f" .md)
       printf '%-20s %s\n' "$n" "$(head -1 "verdicts/$n/verdict.md" 2>/dev/null || echo 'FAIL: no verdict')"
   done
   ```
3. If all three fail, the flows overlap. If none does, a pass condition is too vague ("the page looks right").
4. The script takes a second and costs nothing. The agent finds what you didn't think of. You want both, for different things.
5. Typical trouble: the phone can't find the computer (a guest network or a firewall), and packages that don't match the Expo version (`npx expo install --check`).
6. Android Studio creates a Gradle project and downloads the selected SDK. The Gradle wrapper runs the project's configured checks and build. `adb devices` shows connected targets; install the generated debug APK with Android Studio or `adb install`, and filter `adb logcat` by the app or error when debugging. Verify current commands in the project's README and Android documentation because templates and Gradle tasks vary.
