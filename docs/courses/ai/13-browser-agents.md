# 13. AI in the browser, and automating it

> **Estimate:** Read: ~12 min | Exercises: ~1.8 h | Total: ~2 h

## What this means

Three different things are called "AI in the browser":

1. **An assistant beside the page**: summarizes, explains, writes. Reads what you see.
2. **An agent that uses your browser**: clicks, fills in, moves between pages, *logged in as you*.
3. **A browser that a program controls**: its own, empty browser for testing and automation.

Number 3 is by far the safest, and the one that can be automated properly. Number 2 is the most impressive.

| | Where | Needs | Note |
|---|---|---|---|
| **Claude in Chrome** | Chrome, Edge and others; also from Claude Code (`claude --chrome`) | a paid Claude plan | asks per site; stops at login and CAPTCHA |
| **ChatGPT browser extension**, built-in browser, computer use | Chrome, Edge, Brave, Opera, Vivaldi with the desktop app | a ChatGPT account; differs by plan | not in the Codex CLI |
| **Antigravity** `/browser` | its own browser, or Chrome through DevTools | Google account | made for testing your own web app |
| **Gemini in Chrome** | Chrome | AI Pro/Ultra for "auto browse" | auto browse was US only, and not in the EU/EEA, in December 2026, according to several sources |
| **Playwright** (script, MCP or CLI) | a separate browser, also headless | free | every agent can use it |

*Computer use* is the same idea for the whole desktop: the model sees screenshots and moves the mouse.
Slow and dear, and for programs that have no other way in.

### How it works

The agent gets either a **screenshot** or, better, the page's **accessibility tree**: a list of "button
*Order*", "text field *Name*". It chooses an action, the browser does it, and the new page goes back into the
context. Each step is a model call: seconds and cents. A script takes milliseconds and is free.

### Choose the lowest step that works

1. **An API** or an export. Always look for that first.
2. **A script** (Playwright) with fixed steps. The same every time, in cron or CI.
3. **A script that an agent wrote**, and repairs when the page changes. *The best mix, and too little used.*
4. **An agent that decides itself**, each time: for tasks that differ, or that you do once.

So: use the agent to *find out how*, and let a script do it afterwards.

### How far can it be automated?

- **Well**: testing your own web app, fetching from pages without an API, filling in internal forms, taking
  screenshots for documentation, checking that a page works.
- **Badly**: pages that defend themselves against robots (CAPTCHA), long chains where one mistake spoils it
  all, two-factor login (as it should be).
- **Not at all, in our view**: payments, signing, deletion and messages in your name without you looking.
  Also: many sites forbid automation in their terms.

### Why number 2 is risky

Everything on a page is untrusted text (module 8), and this agent has your logins: all three parts of the
dangerous mix at once. Therefore:

- a **separate browser profile**, logged in only to what the task needs;
- allow **one site at a time**; never bank, mail and administration in that profile;
- **watch** while it is new; let it stop *before* sending;
- for your own web app: use Playwright, with a test user.

### Scheduling

An agent doesn't have to wait for you to type:

| | For |
|---|---|
| cron or a systemd timer with `claude -p`, `codex exec`, `copilot -p` | your own machine; you have the log and the cap |
| Scheduled tasks in ChatGPT, Claude and Antigravity (`/schedule`) | the vendor's cloud, or their app if it is open |
| n8n (module 12) | many systems, visible flow |
| GitHub Actions, GitLab flows (module 16) | things that concern the code |

What runs by itself needs: a cap, a time limit, a log, and *a message when it fails*. Silent failure is the
normal state of forgotten automation.

## Exercises

In `~/ai-course/browser` on the VM. `site/` is a small order form with a bug.

1. **A fixed script.** Start the page: `python3 -m http.server 8000 -d site &`. Read and run
   `.venv/bin/python check.py`. All pass, but the page has a bug. Read the comment in `site/index.html` and
   find which case is missing. Add it to `check.py`, see it fail, then fix the page.
2. **An agent with a browser.** Connect Playwright MCP to your agent:

   ```
   claude mcp add playwright -- playwright-mcp --headless --isolated --browser chromium \
       --executable-path "$(ls ~/.cache/ms-playwright/chromium_headless_shell-*/*/chrome-headless-shell)"
   ```

   Restore the bug (`git stash`) and ask: "Test the order form at http://localhost:8000 as a critical tester. The
   rule is 10% off from 10 disks. Report what is wrong. Don't read the source code." Did it find it?
3. **From agent to script.** Ask it to write what it did as a test in `check.py`. Run it without AI. That is step 3
   on the list above.
4. **Your own browser.** If you have Claude in Chrome or ChatGPT's extension: a *new* profile, and "find the three
   newest entries in the release notes of [a program you use] and make a table". Watch what it asks for.
5. **Scheduled.** Make a systemd user timer that runs `check.py` every hour, and writes to `alert.log` only when it fails.

## How to solve

1. The missing case is exactly 10 disks: `(10, False, 900)`. The page says `count > 10`; it should be `>= 10`. The limit
   itself is where bugs like to live.
2. Usually yes, if you gave it the *rule*. Without it, it can't know that 1000 is wrong. Count the steps and look at
   `/usage`: compare with 1.
3. Ask for `get_by_role` and `get_by_label` rather than CSS paths: they survive a redesign.
4. Notice how often you say yes without reading. That is the real weakness.
5. ```
   systemd-run --user --on-calendar=hourly --unit=shopcheck --working-directory="$PWD" \
       bash -c '.venv/bin/python check.py || date >> alert.log'
   systemctl --user list-timers
   ```

   (This lasts until the next boot. For good: unit files in `~/.config/systemd/user/`, and
   `loginctl enable-linger`.)
