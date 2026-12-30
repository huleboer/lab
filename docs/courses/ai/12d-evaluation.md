# 12d. Is it good enough? Evaluation and cost

> **Estimate:** Read: ~14 min | Exercises: ~1.8 h | Total: ~2 h

> Run on 2026-12-26 with four models through the [sandbox](../../sandbox.md). Few cases and few runs: the point is the method, not a ranking of models.

## What this means

"It looked good when I tried it" is not a test. The same question can get a different answer tomorrow, a new model behaves differently, and a better prompt for one case can ruin another. An
**evaluation** (*eval*) is a test suite for this: a list of cases where you know the right answer, and a program that counts.

You need it for three questions: *Is it good enough to use? Did my change help? Can a cheaper model do it?*

### The parts

1. **Cases**, from real life: the ordinary, the rare, and the ones that went wrong. Twenty is a start. Write down the right answer *before* you see the model's.
2. **A count.** From best to worst:
   - *code*: equal, contains, the tests pass, the JSON is valid
   - *a person* with a short checklist: right, but slow
   - *another model as judge*: for text where nothing else works. Check it against a person first; it can prefer long answers and its own style.
3. **Several runs.** One run shows what *can* happen, three show whether it varies.
4. **Cost and time** next to quality. The best answer isn't always the one to pay for.

### Traps

- **Your answer key is wrong.** When two good models make the same "mistake", read the case again.
- **You train on the test.** If you change the prompt until these cases pass, you know only that these cases pass. Keep some cases aside, and look at them last.
- **An average hides the worst.** 95% right is fine for sorting mail, and terrible if the last 5% is "customers can't pay" marked *low*. Look at *which* are wrong.
- **Tiny differences.** 33 and 35 of 36 are the same result until you have more cases.

### When the answer is a conversation

One question and one answer is easy to grade. A chat isn't: the third answer depends on the second, and people give up. So let a second model *play the user*: in a hurry, vague, changing their mind, leaving without a word. Run many, and count how many got what they came for, and in which round the rest left.
[Beyond unit tests](https://www.youtube.com/watch?v=y6oFF24SRRY) (TMLS, 2026, 32 min) calls it a *digital twin* of your users. Check the invented users against real conversations, or you are testing against your own imagination.

### Letting an agent raise the score

With an eval in place you can hand over the work: the agent reads what failed, changes the prompt, runs the eval, and keeps the change if the score went up. This is called **hill climbing**. The danger is that it
improves *the score* and not the thing. Anthropic's video [Hill climbing with Claude Code](https://www.youtube.com/watch?v=rjI-Xieb9v8) (December 2026, 5 min) shows an assistant that went from 62 to 91% and got worse, because the check
rewarded long answers. Their five repairs:

1. **Sharpen vague checks.** Not "helpful", but "the first sentence answers the question".
2. **Use real questions**, without personal data, not the ones you made up.
3. **Measure the noise.** Run the same thing several times. Keep only changes larger than the gap between the best and the worst.
4. **Split the cases.** The agent sees one half; a change must help on both.
5. **One goal at a time, and a floor under the rest.** "Cheaper, but never under 81%."

And read some of the answers yourself, before and after.

### In operation

An eval answers before you put it into use. Afterwards you need:

- **A log of every call**: time, model, version of the prompt, tokens, cost, stop reason, and whether somebody corrected the answer. Watch personal data: a log of prompts is a log of what people wrote.
- **Tracing** for agents: the same log, but with the steps of one job tied together. Both agent SDKs can do it. OpenAI's sends the traces *to OpenAI* unless you turn it off, as `agent_openai.py` does.
- **Compare the way it went with the way you meant.** Draw the steps you intended, and hold them against the traces: is something skipped, done twice, or in the wrong order? A right answer with the approval step missing is still wrong.
  In [a talk from TMLS](https://www.youtube.com/watch?v=WWGjOGXYhXE) (2026, 28 min) an agent with four fixed steps followed the plan in 60% of the cases; the rest showed up only when the traces were put through *process mining*, an old tool from office workflows. The cure was in the system prompt.
- **An alarm on cost**, and a limit that stops. An alarm alone doesn't stop anything.
- **The eval again**, when you change the prompt or the model, and when the vendor retires a model.
- New cases from what went wrong. That is how the list gets good.

### Cheaper, in this order

1. Send less: only the part of the document that matters.
2. Ask for less: "one word", or a fixed form.
3. Cache what repeats (module 12c).
4. Try a smaller model, *with the eval*.
5. Batches, for what can wait.

## Exercises

Exercises 1–7 use `~/ai-course/api` and an API key as in module 12c. Exercise 8
can use the assistants you already have in their browser or CLI; it does not need
an API key. The two small API models cost less than a cent per run, the larger
ones up to about ten.

1. **Before you run anything**: read `cases.jsonl`, cover the answers, and give each incident *low*, *medium* or *high*. How many do you agree with?
2. **Two small models**: `evals.py claude-haiku-5-5 gpt-6-luna`. Which prompt is best? Which cases go wrong?
3. **A large one**: `evals.py claude-sonnet-5-6` or `gpt-6.2-sol`. Is it better? What does it cost for 100,000 incidents a year?
4. **The case that is wrong.** Find the case where a large model says *low* every time. Who is right? Fix the case or the prompt.
5. **Your own cases.** Add at least eight, so that there are twenty or more, from your own work and without names. Run again.
6. **A third prompt** in `PROMPTS`, called `mine`, which you think is better. Decide what "better" means before you run it.
7. **The choice.** Write `DECISION.md`, ten lines: which model, which prompt, why, what it costs, what it gets wrong, and when you will test again.
8. **Compare the assistants you actually use.** Give Claude, Gemini and Copilot the same small, non-sensitive task and the same input. Save the answers, note what each got right, what you had to correct, and which one you would choose for that task. Repeat once with a task from your home lab or a creative task from module 19. This is a personal comparison, not a universal ranking.

## How to solve

1. Most people disagree about one or two. If people disagree, the model can't be "right" either, so the rules must be written down first.
2. Our run, 12 cases three times, with the large models too:

   | Model | "short" | "rules" | Per 1000 incidents, with "rules" |
   |---|---|---|---|
   | Claude Haiku 5.5 | 36 of 36 | 36 of 36 | $0.04 |
   | GPT-6 Luna | 28 | 35 | $0.04 |
   | GPT-6.2 Sol | 33 | 31 | $0.35 |
   | Claude Sonnet 5.6 | 31 | 33 | $0.94 |

   In a run earlier the same day the numbers were 35 and 36, 29 and 36, 32 and 33, 30 and 33. So a difference of one or two means nothing.
   What does hold: **clear rules lifted the small OpenAI model a lot, and the large models weren't better at this job**, at 9 and 24 times the price. 100,000 incidents: 4 dollars with
   the small ones, 35 and 94 with the large. It says nothing about harder jobs.
3. No: see the table. "Bigger is safer" is a guess until you have counted.
4. "Mail was down 45 minutes this morning for the whole company." With "rules", both large models say *low*, three times of three. The rules say "can't work **now**", and it is over. They read more
   carefully than the person who wrote the case. Write what you mean: "can't work now, *or couldn't today*". Then run all the cases again: did anything else move?
5. One line each, in the same form. Take the ones people argued about, not only the easy ones. A few should be about something else entirely: what do you want to happen then?
6. Try two examples in the prompt, or an order: "First: can anybody not work? Then *high*." Decide on, for instance, "no *high* marked as *low*", which matters more than the total.
7. For us: Haiku with "rules". It costs almost nothing and got them all right, but twelve cases are too few for a promise. *High* incidents still go to a person at once, and the test runs again
   when the prompt or the model changes.
8. Keep the task small enough that you can check the answers yourself. Record the date and model names because they change, and compare useful behavior: correctness, clarity, how much steering was needed, and whether the answer is easy to verify. Don't infer a general winner from one task.
