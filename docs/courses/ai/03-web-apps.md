# 3. In the browser

> **Estimate:** Read: ~12 min | Exercises: ~1.8 h | Total: ~2 h

> Written from the vendors' pages, not tried with an account. Tick it off in [Still to try](still-to-try.md).

## What this means

The web and phone apps are the quickest way in, and enough for most writing, analysis and
small tools. All of them now do more than chat: they search, read files, run code, produce
finished documents, and build small web apps. The names differ, the ideas don't:

| Idea | Claude (claude.ai) | ChatGPT (chatgpt.com) | Gemini (gemini.google.com) | Microsoft 365 Copilot |
|---|---|---|---|---|
| A work area with files and standing instructions | Projects | Projects | notebooks (NotebookLM, now shown as Gemini Notebook) | notebooks, agents |
| A document or app beside the chat | Artifacts | Sites; previews of files | **Canvas** | in Word, Excel, PowerPoint |
| A reusable recipe | Skills | Skills, plugins (custom GPTs are being moved to plugins) | Skills (Gems are on their way out) | agents |
| Long research with sources | Research | Deep research | Deep Research | Researcher |
| Your mail, files, tools | Connectors | Apps/plugins | Google apps | Microsoft 365, that is the point of it |
| Remembers across chats | Memory | Memory | Personal context | Memory |

(ChatGPT's desktop app holds both **ChatGPT**, for general work, and **Codex**, for code.
Menu names move often. If one is missing, look under + in the message box.)

### Five habits that matter more than the product

1. **One subject per chat.** Old subjects disturb new ones (module 1).
2. **Files and instructions you use again go in a project**, not in your first message.
3. **Edit your question instead of arguing.** Going back and rewriting the message that
   went wrong gives a cleaner context than "no, I meant…".
4. **Ask for a file or an app when that is what you need**: "as an .xlsx with formulas",
   "as a page where I can change the numbers".
5. **Read what you share.** A public link to a Canvas app or an Artifact can expose the data
   in it; in Gemini's own words, people with the public link can view and change an app's data.

### Standing instructions

Every service has a field for what it should always know about you (Claude: Settings, personal
preferences; ChatGPT: Settings > Personalization; Gemini: Settings, personal context). Short
and concrete works:

```
I'm a system administrator (Linux, VMware, Kubernetes). Answer in the language I write in.
Give the command first, the explanation after. Say when you are unsure, and link the source
for version-specific claims. Don't praise my questions.
```

### Gemini Canvas

gemini.google.com > + (Add files) > **Canvas**, or just ask for an app. Google's guide:
<https://support.google.com/gemini/answer/16047321>. You get the chat on the left, the result
on the right, and can:

- edit the text or the code directly, or **select a part and ask** for a change to just that;
- see the code, and open the **console** when the app fails, then ask Gemini to fix the error;
- **add Gemini features**: the app itself calls the model (needs an adult account);
- turn a document or a research report into a web page, a quiz, an infographic or an audio overview;
- share, or export to Docs, Slides or the code itself.

Claude's **Artifacts** work the same way: ask for a page, app, diagram or document, change it
by chatting, publish it if you want. In ChatGPT, **Sites** makes and publishes a page or app.

### When to leave the browser

When there are many files, a git repository, or commands to run. Copying code between a chat
and an editor is a sign that you want an agent there instead (modules 4 and 5).

## Exercises

Use the same task in at least two of the services, and write down what differed.

1. **Project.** Create a project (notebook in Gemini) "Lab". Add two or three of your own
   non-secret documents: this repo's `README.md` and `docs/labs.md` will do. Add an instruction:
   "Answer from the files; say so when the answer isn't there." Ask one question that is
   answered in the files, and one that isn't.
2. **Canvas.** In Gemini Canvas, build a subnet calculator: type a CIDR, see network, first and
   last address, broadcast, and number of hosts. Then change it by *selecting* a part. Then
   break it: ask for /31 and /32, and see what it says.
3. **Same app, other tools.** The same prompt as a Claude Artifact and in ChatGPT.
4. **Research.** Ask for Deep Research: "What changed in ITIL version 5 compared with ITIL 4,
   from PeopleCert's own pages where possible". Open five of the links. Do they say what the
   report claims?
5. **Documents.** Upload a spreadsheet or a log and ask for the three things that stand out,
   *and* how it calculated them.
6. **Standing instructions.** Write yours, and check in a new chat that they work.

## How to solve

1. A good answer to the second question is "not in the files". If it answers from general
   knowledge anyway, sharpen the instruction, and remember that it is only an instruction.
2. A prompt that works:

   ```
   Build a single-page subnet calculator. Input: an IPv4 CIDR such as 10.96.0.0/24. Show
   network, netmask, first and last usable address, broadcast and number of usable hosts,
   updated as I type. Handle /31 (RFC 3021: two usable) and /32 (one). Show a clear error for
   bad input. Include a small table of test cases with expected and actual values.
   ```

   The last sentence is the trick: the page checks itself, and so can you. Check 10.96.0.0/24:
   254 hosts, .1 to .254, broadcast .255.
3. Look at: did it ask questions, did it handle the edge cases, how easy was the *second* change.
4. Expect one or two that don't quite support the claim. That is the normal rate, and the
   reason you open them.
5. If it can't show the calculation (or the code it ran), it may have guessed.
6. "What do you know about how I want answers?" in a new chat shows it.
