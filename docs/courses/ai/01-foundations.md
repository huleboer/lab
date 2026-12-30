# 1. How it works

> **Estimate:** Read: ~10 min | Exercises: ~1.8 h | Total: ~2 h

## What this means

**A large language model (LLM)** predicts the next piece of text, a *token* (about ¾ of an
English word; more tokens per word in Norwegian and in code). It has read a lot, up to a
training cut-off date. It does not look things up unless somebody gives it a tool to do so.
How it came to be like that is module [1b](01b-how-llms-work.md).

**The model remembers nothing between calls.** Every time you press Enter, the program
sends the whole conversation again: instructions, files it has read, your messages, its own
answers. That pile is the **context**, and its maximum size is the **context window**
(typically 200,000 to 1 million tokens for cloud models, 4,000 to 64,000 in practice for
local ones). Three things follow, and they explain most of what goes wrong:

1. What is not in the context does not exist for the model.
2. A long context costs more on every turn, and makes the model less precise: the
   important line drowns.
3. "Memory" is always a trick: a program saves notes, and puts them in the context next time.

**An agent** is a model in a loop with tools:

```
   your task ─> model ─> "run the tests" ─> program runs them ─> output into the context ─┐
                  ^                                                                       │
                  └───────────────────────── until the model says it is done ─────────────┘
```

The program around the model is the **harness**: Claude Code, Codex, Copilot CLI, Antigravity. It
decides which tools exist, what needs your approval, and what goes in the context. The same
model behaves differently in different harnesses. So there are always two choices: *which
harness* and *which model*.

| Word | Meaning |
|---|---|
| Prompt / system prompt | what you write / the standing instructions the program adds first |
| Reasoning, thinking, effort | the model writes a draft for itself first; better on hard tasks, slower, costs tokens |
| Tool use, function calling | the model asks the program to do something; the program does it |
| MCP | Model Context Protocol: a standard plug for tools (module 6) |
| RAG | search your documents first, put the hits in the context, then answer |
| Hallucination | a fluent, confident, wrong answer |
| Knowledge cut-off | the training data ends here; newer things must come through tools |
| Token cache | an unchanged start of the context is billed much cheaper on the next turn |

### Choosing a model

All vendors have the same ladder: a small fast one (Claude Haiku, Gemini Hydrogen), a
middle one for daily work (Claude Sonnet, Gemini Helium), and large ones for hard problems
(Claude Opus and Fable, Gemini Neon and Carbon). OpenAI's GPT-6 family is
split the same way: Luna and Terra fast, Sol for daily work, Astra for the hardest. Start in the middle. Go up when it fails on something
hard, down for bulk work. "Auto" lets the program choose, and is a fine default.

Beside these are the **open-weight** models, which anybody may download: Qwen, DeepSeek, GLM, Kimi, Mistral, Gemma and others. The largest compete with the
closed ones and need a server room; the small ones run on your own machine. Module 9 has a table. Names last a few months, so learn the *ladder*, not the names.

### Prompting: say what a new colleague would need

Magic phrases are mostly gone; information is what helps. A good request has:

1. **Goal**: what you want, and why.
2. **Context**: what it can't see or guess. Paste the real error, attach the real file.
3. **Limits**: what must not change, what to avoid.
4. **Done means**: how you will judge it. Best of all, something it can run.

| Instead of | Write |
|---|---|
| "fix the login" | "Users are thrown out after 30 minutes although the session should last 8 h. Look at the token refresh in `src/auth/`. Write a failing test first, then fix it. Don't touch the database schema." |
| "write about backup" | "One page for non-technical managers: why we must test restores. Norwegian, no jargon, end with the decision I need from them." |
| "is this good?" | "Find the three weakest points in this plan, and what would make each fail." |

Also: ask for options before a solution; ask it to interview you when *you* are unclear
("ask me one question at a time until you can write the spec"); show one example of the
result you want. When it goes wrong twice, don't argue: start again with a better request.

### Don't believe it, check it

A model is as confident when wrong as when right. It is most often wrong on: exact numbers,
dates and quotes; version-specific options; links; anything recent; anything about you that
you haven't told it. It also tends to agree with you. So:

- Ask for a source, and *open* it.
- Ask the neutral question ("compare A and B for this use"), not "A is best, isn't it?".
- Prefer answers that can be run: a script and its output beats a claim.
- For anything important, let a fresh session (or another model) attack the answer.

And don't paste in what you may not share: customer data, passwords, personal data. Module 2
says which plans train on your data, module 8 the rest.

## Exercises

1. **Tokens.** On the lab VM, ask the local model to count for you:

   ```
   curl -s http://localhost:11434/api/generate -d '{"model":"qwen3.5:0.8b","stream":false,
     "think":false,"prompt":"The backup failed last night."}' | jq '{prompt_eval_count, eval_count}'
   ```

   Do it again with the sentence in Norwegian. Which costs more?
2. **No memory.** Call the same API twice: first "My server is called birch. Reply OK.", then
   "What is my server called?". Then use `/api/chat` and send both messages *and* the first
   answer in one call. What did the chat program do for you all along?
3. **Hallucination.** Ask a model *without* web search for "three books about ZFS on Linux
   with ISBN numbers". Check the ISBNs. Then ask the same with search on.
4. **Prompting.** Take a real, small task from your job. Ask with one line. Start a new chat
   and ask with goal, context, limits and "done means". Compare.
5. **Sycophancy.** Give a model a plan with a deliberate flaw and say "I'm happy with this,
   agree?". In a new chat: "Find the most serious flaw in this plan."

## How to solve

1. `prompt_eval_count` is tokens in (it includes the chat template around your text),
   `eval_count` tokens out. Norwegian usually takes noticeably more tokens than English.
2. The second call can't know. With `/api/chat`:

   ```
   curl -s http://localhost:11434/api/chat -d '{"model":"qwen3.5:2b","stream":false,"think":false,"messages":[
     {"role":"user","content":"My server is called birch. Reply OK."},
     {"role":"assistant","content":"OK"},
     {"role":"user","content":"What is my server called?"}]}' | jq -r .message.content
   ```

   The program resends the history each time. That is all "the conversation" is.
3. Expect plausible titles with wrong ISBNs, less often with a large model. With search, open
   the links: a real page can still be quoted wrongly.
4. The difference is usually in what it did *not* have to guess.
5. The first phrasing invites a yes. Keep the second as a habit.
