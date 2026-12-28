# 3. In the browser

> **Estimate:** Read: ~17 min | Exercises: ~1.8 h | Total: ~2 h

> The parts with pictures were done with real accounts on 2026-12-28. The rest is from the vendors' pages: see [Still to try](still-to-try.md).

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

gemini.google.com > **+** > *More tools* > **Canvas**, or just ask for an app. Step by step with pictures [below](#an-app-in-gemini-canvas-step-by-step). Google's guide:
<https://support.google.com/gemini/answer/16047321>. You get the chat on the left, the result
on the right, and can:

- edit the text or the code directly, or **select a part and ask** for a change to just that;
- see the code, and open the **console** when the app fails, then ask Gemini to fix the error;
- **add Gemini features**: the app itself calls the model (needs an adult account);
- turn a document or a research report into a web page, a quiz, an infographic or an audio overview;
- share, or export to Docs, Slides or the code itself.

Claude's **Artifacts** work the same way: ask for a page, app, diagram or document, change it
by chatting, publish it if you want. In ChatGPT, **Sites** makes and publishes a page or app.

### A project, step by step

Pictures from 2026-12-28. The buttons move; the order of the work doesn't.

**In Claude**: *Projects* > *New project*.

![The New project dialog in Claude](img/claude-01-project.png)

1. A name you will recognise.
2. What it is for.
3. The files. Look at the project's page afterwards: are they there? Ours weren't the first time, and we added them again under *Context* > **+**.
4. *Project coordinator* is for large jobs that run in the background. You don't need it to ask about files.

Then open *Instructions* on the project's page and write: `Answer from the files; say so when the answer is not there. Name the file you used.`
Ask two things in one message: one that is in the files, and one that isn't.

![Claude's answer, with the file names](img/claude-02-answer.png)

1. The question: how to list and delete labs, *and* what a VMware licence costs.
2. and 3. Each part names its file. **Open the file and check one of them.** The name is a claim, not proof.

About the price, it said that it "isn't in either file", and offered to look on the web. That is the answer you want.

**In ChatGPT**: *New project*, add the files under *Sources*, then open the project's settings.

![Project settings in ChatGPT](img/chatgpt-01-instructions.png)

1. *Instructions* folds out.
2. The same text as in Claude.
3. *Save*. It is easy to forget.

The same question gave the right commands here too. For the price it first said that the files don't have it, and then **searched the web without being asked**.
If you want only the files, write that: `Do not search the web.`

### An app in Gemini Canvas, step by step

![The menu with More tools and Canvas](img/gemini-01-canvas-menu.png)

1. **+** in the message box (it becomes an × while the menu is open).
2. *More tools*.
3. *Canvas*.

![The request, with Canvas chosen](img/gemini-02-prompt.png)

1. *Canvas* is on.
2. The request. It says what goes in, what comes out, the odd cases, and **asks for test cases**. You find the text under *How to solve*, number 2.
3. Send.

![The finished calculator](img/gemini-04-tests.png)

1. Try it with something you know the answer to.
2. The page's own tests: 6 of 6 passed. The app wrote both the code and the tests, so check one by hand too.
3. *Code* and *Preview*: look at the code, or use the app.
4. *Ask Gemini*: the next change.

We asked for one small thing: a button that copies the values. **That broke the whole app**:

![The app after the change, with an error](img/gemini-03-error.png)

1. The new button is there, but all the fields are empty.
2. *Fix error* sends the error back to Gemini. It worked at the first try.
3. The console, with the real message: `SyntaxError: Unexpected token '}'`. Read it yourself, too: it says whether the *code* is broken or the *answer* is wrong. Gemini sees only the first kind.

Lesson: **test everything again after a small change**, not just the new part. The tests in the page make that one glance.

### The same app as a Claude Artifact

The same request in a normal chat with Claude. The app opens beside the conversation.

![A change to the calculator in Claude](img/claude-03-artifact.png)

1. The change: "Add a button that copies all the values as text. **Do not change anything else.**" The last sentence is worth copying.
2. What it says it did. Compare it with the page: is the rest the same?
3. *Share*. Nobody else sees the app until you do that. Read habit 5 above first.

### Is what you write used for training?

Look once in each service, before you put anything from work in it. In both our accounts the switch was **on**.

![Privacy in Claude's settings](img/claude-04-privacy.png)

1. Claude: *Settings* > *Privacy*.
2. *Help improve our AI models*.

![Data controls in ChatGPT's settings](img/chatgpt-02-privacy.png)

1. ChatGPT: *Settings* > *Data controls*.
2. *Improve the model for everyone*.

A company account has its own rules, set by the administrator. And turning it off doesn't make it right to paste in a password or a customer's data.

On the phone the camera and the voice matter more than the window: [module 3c](03c-phone.md).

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
