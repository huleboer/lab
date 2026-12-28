# 5. In the editor: VS Code and Antigravity

> **Estimate:** Read: ~40 min | Exercises: ~3 h | Total: ~3.5 h

> Tried on 2026-12-26 in VS Code, with models through the [sandbox](../../sandbox.md): Copilot (*Ask*, inline chat, plan with a comment,
> checkpoint, *Compare models*) and the Codex extension; on 2026-12-28 in Antigravity's app, and completion, *Code Review*, line comments and the browser with Copilot. **Not** tried: a task in Claude's extension, Remote-SSH
> and a task in Antigravity's IDE. Those parts are from the vendors' pages: see [Still to try](still-to-try.md).

## What this means

In the editor you see the code while the agent works, and approve changes line by line. Three
different kinds of help, from small to large:

1. **Completion**: grey text while you type. Tab accepts, Esc rejects.
2. **Inline chat** (Ctrl+I): select code, say what to change.
3. **An agent** in the chat panel or a window of its own: a task over many files.

### Who is running? Harness, model, place

VS Code can hold several agents at once, so know what you are talking to:

- **Harness** ("Session Target" in the chat box): **Copilot**, **Claude**, **Codex**, or **Cloud**
  (Copilot on GitHub's machines). *Local* is the old built-in one, removed by February 2027.
- **Model**: chosen separately. A Claude model in a Copilot session is still Copilot: its tools,
  its files, its bill.
- **Place**: your folder, a new git worktree, a dev container, a remote machine, the cloud.

| Way in | You need | Install |
|---|---|---|
| Copilot in VS Code | GitHub account, Free or up, **or** a model of your own (below) | built in; sign in |
| Claude Code extension | Claude plan or API key | "Claude Code" by Anthropic |
| Codex extension | ChatGPT plan or API key | "Codex" by OpenAI |
| Antigravity extension | Google account | "Google Antigravity" by Google |
| Local model | Ollama | the Ollama extension, or "Chat: Manage Language Models" |

Start with one. Docs: <https://code.visualstudio.com/docs/agents/overview>.

**Copilot without a GitHub login.** "Chat: Manage Language Models" > *Add Models* takes a key from Anthropic, OpenAI, Google and
others, or a *Custom Endpoint* with a supported API. For the Copilot harness, enable
`chat.agentHost.byokModels.enabled`. Supported BYOK models can work in Chat and the
desktop Agents window without GitHub sign-in. The browser Agents window, inline
code suggestions and some search features still require GitHub. See
[model providers](https://code.visualstudio.com/docs/agent-customization/model-providers)
and [Agents window accounts](https://code.visualstudio.com/docs/agents/run/agents-window-configuration#_manage-ai-providers-and-accounts).
With a custom endpoint, a file opens where you fill in the model's name and address. If the list shows an empty name
afterwards, run "Developer: Reload Window".

The **Agents window** is for several sessions at a time: a list of what is running, on which
branch, and what waits for you. The **Chat view** is for one task beside your code.

New there in late 2026, partly in preview (a [short video](https://www.youtube.com/watch?v=gH06PX1Hqy8) from the
VS Code team shows them, except Fusion):

| | What for |
|---|---|
| [Connectors](https://code.visualstudio.com/docs/agent-customization/copilot-connectors) | Slack, Notion and others as context, without setting up an MCP server; tied to your GitHub account |
| [Canvases](https://code.visualstudio.com/docs/agents/run/canvases) | a surface you and the agent share: a board, a diagram |
| [Copilot Fusion](https://docs.github.com/en/copilot/concepts/models/copilot-fusion) | a choice in the model list that picks the models for you, and can let one write and another review. You choose the effort, not the model |
| [Compare models](https://code.visualstudio.com/docs/agents/run/compare-models) | the same task to several, each in its own worktree; keep the best |
| Inbox mode | which sessions wait for *you* |
| [Automations](https://code.visualstudio.com/docs/agents/run/automations) | a saved prompt on a schedule, on your machine or in GitHub's cloud |

### Plan mode, the most useful habit

`/plan` makes the agent read and think without touching anything. You get a document with
steps, files and tests. In Copilot a **Review Plan** card appears: *Open Full Plan*, write
comments in it, *Submit Feedback*, and only then approve. Claude's extension opens the plan as a
Markdown file, with comments in the same way.

Wrong direction costs a minute in a plan, and an hour in a diff. Plan when the change touches
several files, when there is more than one sensible way, or when you don't know the code. Skip
it when you could describe the diff in one sentence.

What to look for in a plan:

- Has it understood the goal? (Read the first paragraph as if you were the customer.)
- Which files? Any that surprise you?
- What does it *assume*? Ask: "List your assumptions and the decisions you made for me."
- How will it be tested, and does that prove the goal?
- What is missing: errors, old data, documentation, rollback?

### Give it context

`#` (Copilot) or `@` (Claude, Codex) attaches files, symbols, the problems list or terminal
output. Selected text usually goes along by itself. Drag in a screenshot for UI work. Precise
beats much.

### Approve, review, undo

- Permission levels in Copilot: **Manual**, **Assisted** (a model judges what you need to see),
  **Allow all**. Separately, a **Sandbox** toggle for commands (module 8), and **Autopilot**,
  a mode where it continues until done.
- Changed files show as diffs: *Keep* or *Undo*, per change.
- **Restore Checkpoint** (Copilot) and **Rewind code to here** (Claude) take the files back to an
  earlier message. Neither undoes what a *command* did. Git does the rest: commit before
  you start.

We tried that last point. An agent changed `tasks.py` with its editing tool and made a new file with a shell command. After
*Restore Checkpoint* in Copilot, and after *Undo* in Codex, `tasks.py` was back, but the new file was still there. In Copilot
the message about it was gone from the chat too, so nothing told you. `git status` did.

### Working on the lab VM from your own VS Code

Install the *Remote - SSH* extension, then "Remote-SSH: Connect to Host". `mklab ssh-config`
prints entries for `~/.ssh/config`. The files, the terminal and the agent's commands are then
on the VM; only the window is on your machine. This is the safe way to do these exercises.

### Google Antigravity

The same idea built around the agents instead of the editor. It exists as an app, a CLI
(`agy`), an IDE and a VS Code extension: <https://antigravity.google/docs>. Worth knowing:

- You work with **artifacts**: the plan, the task list, a walkthrough, screenshots or recordings
  from its browser. You comment on them, and the agent takes it from there.
- `/grill-me` interviews *you* until the task is clear. `/goal` works until a condition is met.
  `/browser` tests a web page in a real browser. `/swarm` and four other ways use several agents:
  see [module 7](07-context-and-agents.md).
- Presets: **Request Review**, **Auto**, **Turbo**. In the app the terminal sandbox is on by default, hides
  things like `~/.ssh`, and blocks the network. *Turbo turns the sandbox off.* In the CLI it is
  off until you use `--sandbox` or auto mode.

Install the app on Ubuntu from Google's apt repository
(<https://antigravity.google/download/linux>), and sign in with a Google account.

## Step by step, with pictures

The pictures are from VS Code 1.151 on Linux, 2026-12-28, in a clean profile with this course's `tasks` project. The program is real, and so are the test runs and the changes. The *answers* come
from a small stand-in model that says what we told it to, so that nobody had to log in or pay. Buttons move between versions: look for the word, not the place.

Steps 9 to 12 are the exception: there we were logged in to GitHub, and the answers are Copilot's own. The user name is replaced with "you".

**The short version.** Most days you need only this:

| You want to | Do this |
|---|---|
| Open the chat | `Ctrl+Alt+I` |
| Ask, and change nothing | **Ask** in the chat box |
| Get something done | **Agent**, with *Manual permissions* |
| Think first | `/plan` and the task (step 6) |
| Change a few lines | select them, `Ctrl+I` (step 7) |
| Point at a file or an error | `#`, and choose |
| Take or refuse a change | **Keep** or **Undo** (step 4) |
| Go back | **Restore Checkpoint** (step 5) |
| Have the code checked | *Code Review* in Source Control (step 10) |
| Test a web page | ask for it, in the Agents window (step 12) |

**If you get lost:** `Ctrl+Shift+P` opens the *Command Palette*. Type what you want ("chat", "undo", "model") and pick it from the list. Everything in the menus is there, so you never have to remember where a button is.

### 1. Find your way in the window

![VS Code with the file list, the editor and the chat](img/vscode-01-window.png)

1. **The files.** Open the project with *File > Open Folder*. The agent sees the folder you opened, so open the project and not your home folder.
2. **The editor.** The file you look at is also what the chat offers to include.
3. **The chat.** Missing? `Ctrl+Alt+I`. Too narrow? Drag its left edge.
4. **Sign In**, if you have GitHub Copilot (the free plan is enough) ...
5. ... or **Add Models**, if you have a key of your own or a local model.
6. These buttons show and hide the panels at the left, below and at the right. If something disappeared, it is one of these.

With a model of your own: *Add Models*, and pick the vendor (1), or *Custom Endpoint* (2) for anything that speaks the same language, such as a gateway or a local server.

![The list of models, with the menu under Add Models](img/vscode-02-add-models.png)

### 2. The chat box: look here before you press Enter

![The chat box](img/vscode-03-chat-box.png)

1. **+** adds context: files, a screenshot, an issue.
2. **Agent** or **Ask**. *Ask* can only read and answer. Start there in a project you don't know.
3. **The model.** The number beside it is how much text it has room for.
4. **Send.** While it works, this is the *stop* button.
5. **The harness**, that is, whose agent it is: Copilot, Claude or Codex. It can only be changed before the first message.
6. **The mode**, and beside it **the permissions**. These two decide how much happens without you.

| Agent or Ask | Harness |
|---|---|
| ![The menu with Agent and Ask](img/vscode-05-agent-ask.png) | ![The menu with Copilot, Local, Claude, Codex and Cloud](img/vscode-04-harness.png) |

| Mode | Permissions |
|---|---|
| ![Interactive, Plan and Autopilot](img/vscode-06-mode.png) | ![Manual, Assisted and Allow all, and the Sandbox switch](img/vscode-07-permissions.png) |

Good to begin with: **Agent**, **Interactive**, **Manual permissions**. VS Code recommends *Assisted*, where a model judges what you need to see. Take that when you know what the questions usually look like. The *Sandbox*
switch at the bottom is worth turning on in any case (module 8).

### 3. Give it a task, and answer when it asks

Write "Fix the failing test" and press Enter. It reads files without asking. When it wants to run a command, it stops:

![The question before a command is run](img/vscode-09-approve.png)

1. **Read the command.** This is the only thing that matters here. What does it change, and can it be undone?
2. **Allow Once** is the safe yes. The arrow has two more: for this session, and *always*. Use "always" for things like the tests, never for `git push`, `rm` or `curl`.
3. **Skip** says no, and the agent goes on without. Write why in the box, so it doesn't try the same thing in another way.
4. **Explain** tells you what the command does, in a chat beside this one. Use it; there is no shame in it.

### 4. Look at what it did

![The change in the file, red and green, and Keep and Undo](img/vscode-10-result.png)

1. **Red is out, green is in.** The change is already in the file, but marked.
2. **Keep** or **Undo** for this one change, and arrows to the next.
3. **Keep** or **Undo** for *everything*. Don't press this before you have been through them.
4. All the changes in one list: best when there are several files.
5. Git's own view. The number says how many files are changed since the last commit.

Read the answer as well: "I did not add a test for the second point". So ask for one.

### 5. Back to before

Hold the mouse over one of your earlier messages, and **Restore Checkpoint** (1) comes up above it. Over the *first* message it says *Start Over*. It asks once more (*Discard Edits*).

![Restore Checkpoint above a message](img/vscode-11-checkpoint.png)

The small fork beside it starts a *new* conversation from that point, and keeps the old one. A checkpoint does not undo what a command did (see above). Git does.

### 6. Plan first

Write `/plan` and then the task. You get a short card, and nothing is changed yet:

![The plan in the editor, and a comment in the card](img/vscode-12-plan.png)

1. **Open Full Plan.** The card is a summary. The interesting part is in the document.
2. Go straight to **the assumptions**. Here: "`Home` and `home` are different". Is that what you want?
3. Write what should be different.
4. **Submit Feedback**, and you get a new plan. The button for approval is grey until you have sent or removed the comment.

When it is good, look twice at the button:

![The choices for approving a plan](img/vscode-13-plan-approve.png)

The big blue one (1) says **Implement with Autopilot**: the agent works until it is done. To follow along, press the arrow and choose **Implement Plan** (2). *Approve Plan Only* stops there, and lets you start later.
Which one is blue can vary, since the agent recommends one of them. So read it each time.

### 7. A small change, right in the code

![The box for inline chat above the selected lines](img/vscode-14-inline.png)

Select the lines (1), press `Ctrl+I`, write what you want (2) and send (3). The change shows in place, with the same choice between keeping and undoing. This is quicker than the chat for anything smaller than one function.

### 8. Several at a time: the Agents window

`Ctrl+Shift+P`, "Agents Window":

![The Agents window](img/vscode-15-agents-window.png)

1. **The sessions**, by project, with what they are doing. The numbers are lines added and removed.
2. **Where the next one works.** *Branch* means in your folder. Change it to *New Worktree* when two are to work at the same time, or they will write over each other.
3. Changes, files, browser and terminal for the session you have chosen.
4. Back to the ordinary window.

Wait with *several* until one agent feels easy. The window itself is useful before that: steps 11 and 12 use it with one.

### 9. Grey text while you type

This needs a GitHub login; the free plan is enough. Write a comment that says what you want, and start the line below:

![Grey text in the editor](img/vscode-17-completion.png)

1. The comment is the prompt. The better it is, the better the guess.
2. `def` was enough. The rest of the line came by itself: **Tab** takes it, **Esc** says no.
3. A new line, and here comes the next. `Ctrl+→` takes one word at a time.

### 10. Have the changes reviewed, and get a commit message

Open **Source Control** (`Ctrl+Shift+G`), the third icon at the left:

![Code Review as a comment in the code, and the commit message](img/vscode-16-code-review.png)

1. **Code Review**, the speech bubble by *Changes*. It took under twenty seconds.
2. **The stars** write the commit message.
3. The finding comes as a comment on the line it is about.
4. **Apply** takes the suggested change, if there is one. **Discard** removes the comment.

Now read them both, because *both are wrong*. The review says that no test covers a task due today. Look at line 25 to 30: that is exactly what the test does, and it was the test that failed in the first place. And the message
speaks of completed tasks, but not of the bug we fixed. This was the first answer we got; we did not go looking for a bad one. A review is a list of things to check (module 15), and the message is a draft.

### 11. Comment on lines, and send them all together

In the ordinary window you say *Keep* or *Undo*. In the **Agents window** you can write on the lines, as in a pull request:

![A comment on a line in the Changes tab](img/vscode-22-line-feedback.png)

1. **Changes**: everything this session has changed.
2. **Select some code**, and *Add Feedback* appears.
3. Press the box, write, and Enter. Nothing is sent yet.
4. The same *Code Review* as in step 10 is here too.

![Submit Feedback](img/vscode-23-submit-feedback.png)

The files show how many comments they have (1). When you have been through it all, press **Submit Feedback** (2 or 3), and the agent gets them together. Ours answered with one line in the code: `# Reject DNS rebinding and cross-site browser requests.`
So this is also a good way to *ask* about code you don't understand.

### 12. Let it test in the browser, and point

In the Agents window:

```text
Add web.py: a small web page on 127.0.0.1:8000 that lists the tasks, marks
overdue ones in red, has a Done button and a form to add one. Standard library
only, under 120 lines. Then start it with TASKS_FILE=/tmp/demo.json, open it in
the browser, add a task due yesterday and one due tomorrow, and check that only
the first is red.
```

![The question before the browser is opened](img/vscode-18-browser-ask.png)

1. It asks before it opens the page. Read the address.
2. **Allow in this Session** is fine for a page on your own machine. The arrow has more choices.
3. **Skip** says no.

![The page in the built-in browser](img/vscode-19-browser-test.png)

1. The coloured frame means that the agent can see and use this page. It filled in the form itself.
2. **Sharing with Agent**: press it to stop. A page *you* open is not shared until you press it, and then it is shared with your login and all.
3. **Point at something** on the page ...
4. ... or press the arrow for more:

![The menu for adding things from the page to the chat](img/vscode-20-element-menu.png)

(1) one element, (2) comments on several, (3) the errors from the console, (4) a picture. After (1), press the thing on the page:

![The button is attached to the message](img/vscode-21-element-chat.png)

It lies in the chat box (1). Write what you want (2) and send (3). The buttons were green 21 seconds later, and it had looked at the page again. It says `button`, not which one, so look at the result. More: [browser tools](https://code.visualstudio.com/docs/agents/run/browser-tools).

### Which Copilot is which?

The name is used for several things, and that is confusing:

- **Copilot in VS Code** is what you see here. The *chat* is the window; Copilot is the agent in it, and you can choose Claude or Codex in the same window.
- **Copilot on github.com** is a chat in the web browser, at <https://github.com/copilot> and on every page there. Ask it about a repository, an issue or a pull request without having the code on your machine
  ([GitHub's guide](https://docs.github.com/en/copilot/how-tos/chat-with-copilot/chat-in-github)). [Module 15b](15b-automatic-review.md#copilots-review-on-github-step-by-step) shows it on a pull request, with pictures.
- **Copilot as reviewer** writes comments on a pull request: [module 15b](15b-automatic-review.md).
- **Copilot CLI** is the one in the terminal ([module 4](04-cli-agents.md)).
- **Microsoft 365 Copilot** in Word and Outlook is another product, with another bill ([module 18](18-office-apps.md)).

**What it cost.** *Copilot Fusion* chose the model for us: a small one for the failing test (0.1 credits), a larger one for the web page (1.4 credits for the green button alone). Hold the mouse over an answer to see model and price.

### Antigravity: review, plan, and test in the browser

Antigravity has two graphical programs: the **app**, built round the conversations, and the **IDE**, which looks like VS Code. Google points new users to the app, so that is the one in the pictures: version 2.43.1 on Linux,
2026-12-28, logged in with a personal Google account, on the same `tasks` project. Here the answers are real too (Gemini Neon). Name and mail address are replaced with "you". In the two pictures with the web page, the page was captured separately and put in its place.

The first time, it asks to use your conversations to improve the product, and to send you mail. Both were off when we got there; leave them off if you like. Then choose the folder: *No Project* > *New Project* > *Add Folder*. Take **the project**, not your home folder.

#### 1. The box you write in

![The start page of the Antigravity app](img/antigravity-02-start.png)

1. **Where it works**: on this computer, or remote.
2. **The project**, that is, the folder it gets.
3. **The branch.**
4. **The model**, and how hard it thinks.
5. **How much it may do.** *Request Review* asks before every command. *Turbo* never asks.
6. **A new conversation.** One for each task.

Look once in *Settings > Permissions*. Ours had *Request Review* for this computer (1), but **Turbo for remote** (2), without us choosing it:

![The permission settings](img/antigravity-11-permissions.png)

#### 2. Give it a task, and answer

"Fix the failing test":

![The question before a command is run](img/antigravity-03-approve.png)

1. **Read the command.** Here it only looks.
2. **Yes, this time**: the safe choice. Then *Submit*.
3. *Always* goes by the first word of the command. "Always allow `ls`" is harmless; "always allow `python3`" is a yes to anything at all.
4. **No**, and write what it should do instead.
5. **Needs Input.** With several conversations going, this is where you see who is waiting for you.

#### 3. Review the code, line by line

This is the part to learn well. When it is done, there is a card with *2 files changed*:

![The Review panel with the changes](img/antigravity-04-review.png)

1. **Review** opens the changes beside the conversation. Red is out, green is in.
2. **Hold the mouse over a line, and a + appears.** Press it to comment on just that line.
3. **For Turn** means that you see only what *this answer* changed. The panel stays there when the agent does more, so you may be looking at old code. Press the x, and you get **Uncommitted**: everything since the last commit.
4. **Commit**, when you are satisfied. The arrow has *Amend* and *Push*.

![A comment on one line](img/antigravity-05-line-comment.png)

Press + (1), write what you want (2), *Add Comment* (3). Nothing happens yet, so go through all the changes and comment as you go.

![The comment waits by the message box](img/antigravity-06-send-comment.png)

The comments gather by the message box (1). **Send** (2), and the agent gets all of them, each with its line. Ours was fixed in 23 seconds, and the tests were run again.

#### 4. Let it review the code

Start a **new** conversation, so that it doesn't defend its own work, and write:

```text
Review the uncommitted changes and the rest of tasks.py. Do not change any files.
List real bugs only, worst first, with the line and an input that shows each one.
```

![The findings, with file, line and an example](img/antigravity-07-ai-review.png)

1. The file and line are links. Press them and read the code yourself.
2. **An input that shows the bug.** This is what makes the answer worth something: you can try it.

It found six things. We tried the first: a task due `2026-2-5` was missing from the overdue list, and one due `01/01/2099` was on it. Quite right, and no test had noticed. Number 5 (a changed `tasks.PATH` has no effect) is true, but matters to nobody who uses the program.
That is the normal mix. *You* decide what gets fixed: "Fix 1 and 3. Leave the rest."

For pull requests on GitHub and GitLab, where the review comes as comments on the web page: [module 15b](15b-automatic-review.md).

#### 5. Plan first, and comment on the plan

`/plan Add web.py: a small web page on 127.0.0.1:8000 that lists the tasks, marks overdue ones in red, and has a form to add one. Standard library only.`

![The plan, with a comment](img/antigravity-08-plan.png)

1. **Proceed** approves the plan as it is. Wait with that.
2. Press the card to open the plan. **Select some text**, and choose *Comment*.
3. Write what should be different, *Add Comment*, and send. We added "The plan is fine with this change. Go ahead."

Then it built the page with the button we asked for, in 118 lines, with tests of its own.

#### 6. Let it test in the browser, and point at what you want changed

The app has a browser built in. Say what is to be checked, not only "test it":

```text
/browser Start web.py with TASKS_FILE=/tmp/demo.json and open
http://127.0.0.1:8000. Add a task due yesterday and one due tomorrow,
check that only the first is red, press Done on it, and report any
console errors.
```

It asks before it opens the address. Then it fills in the form and presses the buttons in a tab at the right, while you watch, and reports each point with a screenshot.

Now the best part. You don't have to explain *which* button you mean:

![Pointing at a button on the page and commenting on it](img/antigravity-09-pick-element.png)

1. **Select element**, the arrow in the browser's toolbar.
2. Press the thing on the page. Choose *Comment*.
3. Write what you want, *Add Comment*, and send.

![The buttons are green](img/antigravity-10-result.png)

1. It changed the code, restarted the server and looked at the page again. Notice that **both** buttons turned green, though we pointed at one. Reasonable here, but look for it.
2. The change is one line, and has a **Review** as always.
3. The camera adds a picture of the page to the conversation: good for "why does this look wrong?"

Use it on your own pages and test systems. A page from the internet can contain text meant for the agent ([module 8](08-sandboxing.md)), and in a browser where you are logged in, it acts as you.
More: [the browser](https://antigravity.google/docs/browser/), [reviewing changes](https://antigravity.google/docs/review-changes/), [plans](https://antigravity.google/docs/implementation-plan/), [permissions](https://antigravity.google/docs/permissions/).

#### The same thing, two names

| What you want | Antigravity app | VS Code |
|---|---|---|
| Decide how much it may do | *Request Review*, *Auto*, *Turbo* | *Manual*, *Assisted*, *Allow all* |
| Plan first | `/plan`, select text and *Comment* | `/plan`, *Submit Feedback* |
| Approve the plan | **Proceed** | *Implement Plan* |
| Look at changes | **Review**, + on a line | *Keep*, *Undo*; *Add Feedback* in the Agents window |
| Have the code reviewed | ask, in a new conversation | *Code Review* |
| Let it test a web page | `/browser`, *Select element* | ask; *Add Element to Chat* |

#### The IDE

![The question about trusting a folder, in Antigravity IDE](img/antigravity-01-trust.png)

This is the first real question in the IDE. *Yes* (1) lets the project's own settings and scripts take effect, so say it only about code you know. Notice the message in the corner (2): the setting for running commands was changed
to *Default* from *Require Review*. Open the settings and see what you have.

The agent is in a panel at the right (`Ctrl+L`), and the buttons for changes are **Accept all** and **Reject all** ([Google's page](https://antigravity.google/docs/ide/agent-side-panel/), not tried).

**With a key from Google AI Studio?** It doesn't replace the login in the app: sign in with a personal Google account first, then *Settings > Models > API Keys*, paste it, and *Relaunch*. After that you pay per token, and get Gemini
models only. The IDE doesn't take such a key. The terminal does, without any login: `"modelProvider": "gemini"` in `~/.gemini/antigravity-cli/settings.json`, and `GEMINI_API_KEY` in the environment
([Google's page](https://antigravity.google/docs/gemini-api/), read 2026-12-28, not tried).

### Habits that make it easier

- **One small task per conversation**, and a new one (`+`) for the next. Long conversations get slow and forgetful (module 7).
- **Commit before you start.** Then nothing you press can cost you more than the last few minutes.
- **Say how it can check itself**: "run the tests, and show me the output".
- Learn four shortcuts and forget the rest: `Ctrl+Shift+P` (everything), `Ctrl+Alt+I` (chat), `Ctrl+I` (here in the code), `Ctrl+P` (open a file).
- **Still hard to find your way?** Do the same task in the terminal (module 4). It is the same agent, and there is only one place to look.

## Exercises

In VS Code, over Remote-SSH, in `~/ai-course/tasks`.

1. **Completion.** Write a comment `# return the tasks with priority 1` in `tasks.py` and let it
   complete. Accept word by word (Ctrl+→).
2. **Inline.** Select `show()`, Ctrl+I: "add the number of days left, or 'overdue'". Undo it.
3. **Ask.** Choose *Ask*: "How would I add tags to tasks? Compare two ways." It can't change files.
4. **Plan, with resistance.** `/plan Add tags: "add --tag work", "list --tag work". Old
   tasks.json files must still load.` Find at least one thing to change in the plan, comment on
   it, and only then approve. Commit the result.
5. **Two harnesses.** Give the same small task to Copilot and to Claude or Codex, each in its own
   worktree (or with *Compare models* in the Agents window). Compare the diffs, keep one.
6. **Antigravity.** Open the same folder. `/grill-me I want to share my task list with my
   family`. Answer five questions. Stop there: was the idea clearer?
7. **Undo.** Let an agent make a mess ("rename every variable to a colour"), and get back, once
   with the checkpoint and once with git.
8. **Review, both ways.** In Antigravity, or in VS Code (steps 10 and 11): let it fix the failing test, and comment on *one line* of the change. Then
   a new conversation: ask for a review with "an input that shows each bug". Try the first finding yourself.
9. **Point at it.** Let it build the small web page from the pictures, test it with `/browser`, and change one thing with
   *Select element*. Which other parts of the page changed as well?

## How to solve

1. If nothing appears: are you signed in, and is completion on for Python (the Copilot icon in the
   status bar)?
2. *Reject* in the inline chat, or Ctrl+Z.
3. Typical: a list of strings in each task, or `#tags` in the title. Good answers mention old files.
   We asked *Ask* to add a line to a file as well: it answered that it was in read-only mode, and the file was unchanged.
4. Old tasks have no `tags` key: the code must use `t.get("tags", [])`, and there must be a test
   with an old file. That is the thing to look for in the plan. When we tried, Copilot with Sonnet 5.6 first asked two
   questions (one tag or several? does case matter?). Our comment, "Ignore case when filtering. Do not change README.md", gave a
   new plan with exactly that, and the result followed it: 28 seconds of work, 6 tests passed. Look at the commands it asks to
   run, too: it changed its own plan file with a small Python script.
5. Worktree: choose *New Worktree* in the Agents window, or `git worktree add ../tasks-b -b b`.
   Keep one with `git merge`, remove the other with `git worktree remove`.
   *Compare models* is the scales icon in the model list, in the Agents window only. The project needs a commit and a git
   remote; a bare clone on the same disk is enough. Our task was "Add a command: remove ID. It deletes one task and must not make
   later IDs collide." GPT-6.2 Sol (23 s) and Sonnet 5.6 (14 s) found the same solution, highest ID plus one. Both therefore
   reuse the number if you remove the *last* task. Only Sonnet said so. The diffs were equally good; the difference was in what
   they told you.
6. Usually yes, and often the answer is "a different, smaller thing".
7. `git restore .` for changed files, `git clean -n` (then `-f`) for new ones. The checkpoint asks twice before it does anything:
   *Discard Edits*, and then a dialog.
8. *Review* on the card, + beside the line, *Add Comment*, send. If the change you asked for doesn't show, the panel is still on *For Turn*: press the x.
   Trying a finding: `TASKS_FILE=/tmp/t.json python3 tasks.py add "Pay taxes" --due 2026-2-5`, and then the same with `overdue`. The task is missing, since the dates are compared as text.
   If a finding has no input that shows it, ask for one, or drop it.
9. The agent changes the style for *all* the buttons of that kind, because that is the simplest. If you want only one: say so in the comment. `git diff` shows the truth; the page only shows what you look at.
