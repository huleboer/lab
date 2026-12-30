# 1b. Inside a language model

> **Estimate:** Read: ~15 min | Exercises: ~5 h (3.5 of them is a video) | Total: ~5¼ h

No programming here. You watch, use ready-made web pages, and paste a few commands that ask a small model on the lab machine.

## What this means

Module 1 said that a model predicts the next token. This module says how it came to be able to, and why that explains
what it is good and bad at. The backbone is Andrej Karpathy's
[Deep Dive into LLMs like ChatGPT](https://www.youtube.com/watch?v=7xTGNNLPyMI) (February 2025, 3 h 31 min). It is made for
people who don't program. Read this page first, then watch it in four pieces (exercise 1).

### The whole thing on one page

```
 the Internet ──> 1. pretraining ──> BASE MODEL ──> 2. learning from ──> ASSISTANT ──> 3. practice with ──> REASONING
 (filtered text)     months,         continues         good answers       answers        checked answers     MODEL
                     thousands       any text          written by people  questions      (reinforcement      thinks first
                     of GPUs                                                             learning)
```

Karpathy compares it to a school book: first you *read* the chapters (1), then you study the *worked examples* (2), then
you do the *problems* yourself and look up the answer (3).

| Step | What goes in | What changes | What you notice later |
|---|---|---|---|
| 1. Pretraining | a filtered copy of the web; the example in the video is 44 TB, 15 trillion tokens | all the numbers in the network | what it *knows*, and the cut-off date |
| 2. Supervised fine-tuning | conversations that show how an assistant answers | the same numbers, a little | tone, format, what it refuses |
| 3. Reinforcement learning | problems with an answer that can be checked | the same numbers, a little | it tries, checks and starts again: "thinking" |
| 3b. RLHF | people's ranking of answers, for things with no right answer | the same | pleasant answers, and some flattery |

After that the numbers are **frozen**. Your chat doesn't train the model while you talk. (The vendor may use the chat for the *next* model: module 2.)

### Tokens: what it sees

The model never sees letters. Text is cut into pieces from a fixed list, about 100,000 for GPT-4, and each piece is a number. Common English
words are one piece. Norwegian words, names and long compounds are several. So:

- Norwegian costs more, and fills the context faster.
- Counting letters, spelling backwards and lining up columns is hard: it has to *remember* how a piece is spelled.

### The network: a very large formula

- **Parameters** (weights) are the numbers in the formula. GPT-2 had 1.6 billion in 2019, Llama 3.1 has 405 billion in its largest edition. "2b" in a
  model's name is this number (module 9).
- Each token becomes a long list of numbers, an **embedding**. Tokens that are used alike get similar lists. That is also what search by meaning uses.
- In **attention** each token looks back at the earlier ones and fetches what matters for it. That is how "bank" after "river" becomes something
  else than "bank" after "loan". It is also why a long context costs more: there is more to look back at.
- This happens in many **layers**, one after the other. Out comes a chance for *every* token in the list. The program draws one, puts it at the end of the text, and
  runs everything again for the next. This is **inference**, and the reason that answers arrive piece by piece.
- **Training** is the same formula, with the answer known: see how wrong the guess was (the **loss**), and move every number a tiny bit so that it would have been
  less wrong. Repeat, for months. Nobody wrote the rules it ends up with, and nobody can read them straight out of the numbers.

### The draw: temperature

The model gives chances; *the program* draws. **Temperature** decides how boldly. At 0 it takes the likeliest every time. At 1 it follows the chances.
Far above that it writes nonsense. This is why the same question gives different answers, and why "it worked when I tried it" is not a test (module 12d).

### What follows from this

| You see | Because | So |
|---|---|---|
| Made-up facts, in a confident tone | it continues with what *looks* right, and in step 2 it learned from confident answers | give it the source, or a search tool (3b) |
| Better answers when you paste the text | the parameters are a *vague memory*; the context is what it has in front of it | paste, don't refer to |
| It fails at sums and counting | each token gets the same small amount of computing; there is no room for a big step | "use code", or let it work step by step |
| Reasoning models are better, and slower | they spread the work over many tokens | use them for the hard things (9) |
| Brilliant on one thing, silly on the next | it was trained on some kinds of problems more than others | check, also when the last ten were right |
| It is wrong about itself | "who are you" is also just a likely continuation, or a line in the system prompt | look in the program, don't ask the model |

### What has happened since the video

The video is from February 2025. The steps are the same, but the models named in it are old, and "thinking" was new and experimental then. Now most models can
do it, tools are the normal case, and context windows are longer. For names and sizes use module 9, not the video.

## Exercises

Exercises 4 to 8 ask the model on the lab machine directly. On `ai1`, first:

```
O=http://localhost:11434/api
BASE=smollm:360m-base-v0.2-q8_0      # stopped after step 1: a base model, 386 MB
CHAT=qwen3.5:0.8b                    # all the steps; already there
curl -s $O/pull -d '{"model":"'$BASE'","stream":false}'
```

1. **The video, in four pieces.** Write *one* sentence in your own words after each:
   [0:00-0:59](https://www.youtube.com/watch?v=7xTGNNLPyMI) pretraining and the base model ·
   [0:59-2:07](https://www.youtube.com/watch?v=7xTGNNLPyMI&t=3563s) the assistant, and its "psychology" ·
   [2:07-2:48](https://www.youtube.com/watch?v=7xTGNNLPyMI&t=7648s) reinforcement learning ·
   [2:48-3:31](https://www.youtube.com/watch?v=7xTGNNLPyMI&t=10106s) RLHF and the summary.
   Short of time? Watch the second piece: it is the one that changes how you *use* the thing.
2. **See the pieces.** Open [Tiktokenizer](https://tiktokenizer.vercel.app/). Paste a sentence in English, the same in Norwegian, a line from a log, and `strawberry`.
   Which is cut into most pieces for its length?
3. **See inside.** Open [Transformer Explainer](https://poloclub.github.io/transformer-explainer/), which runs GPT-2 in your browser. Write the start of a sentence, look at
   the list of chances, and pull the temperature up and down. Then walk through [the 3D model](https://bbycroft.net/llm). Don't try to
   understand every box: find the embedding, the attention and the chances at the end.
4. **A base model isn't an assistant.** Ask both the same:

   ```
   curl -s $O/generate -d '{"model":"'$BASE'","raw":true,"stream":false,"options":{"num_predict":60},
     "prompt":"What is the capital of Norway?"}' | jq -r .response
   curl -s $O/generate -d '{"model":"'$CHAT'","think":false,"stream":false,"options":{"num_predict":60},
     "prompt":"What is the capital of Norway?"}' | jq -r .response
   ```

   What does the first one do that the second doesn't? Are the facts right?
5. **Look at the chances.** Do it with `The capital of Norway is`, and then with `My favourite colour is`:

   ```
   curl -s $O/generate -d '{"model":"'$BASE'","raw":true,"stream":false,"logprobs":true,"top_logprobs":6,
     "options":{"num_predict":1,"temperature":0},"prompt":"The capital of Norway is"}' |
     jq -r '.logprobs[0].top_logprobs[] | "\(.logprob|exp*100|round)%  \(.token)"'
   ```

   What is the difference between the two lists, and what does it say about "knowing"?
6. **Temperature.** Run this twice for each of 0, 1 and 2.5:

   ```
   curl -s $O/generate -d '{"model":"'$BASE'","raw":true,"stream":false,"prompt":"The server went down because",
     "options":{"num_predict":22,"temperature":0,"top_k":0,"top_p":1}}' | jq .response
   ```
7. **Sums in the head.** Ask `$CHAT` for `What is 4817 * 236? Answer with the number only.` three times (as in exercise 4, second command). Then
   `echo $((4817*236))`. What should you have asked for instead?
8. **Memory or paper.** Ask `$CHAT`: `Who is Orvald Trestakk? Answer in two sentences.` (The name is invented.) Then put this in front, and ask when Trestakk was born:
   `Text: Orvald Trestakk ran the ferry at Lysvik from 1931 to 1958. Use only the text.`
9. **Explain it.** Tell somebody, or a chat in voice mode, in two minutes: *why does it make things up, and why does it help to paste the text?* Ask the chat what you got wrong.

## How to solve

What is quoted here was run on 2026-12-30 with Ollama 0.40.26 on a PC, not in the lab VM. Yours will differ: that is the point of exercise 6. The web pages in 2 and 3 were
checked to be there, not clicked through.

1. For example: (1) It learned to continue web pages, and that squeezed a blurred copy of the web into the numbers. (2) People showed it how an assistant
   answers, so I am talking to an imitation of those people. (3) On problems with a right answer it practised by itself, and found out that thinking aloud helps.
   (4) Where there is no right answer it learned to please a *model* of people's taste, which can be fooled.
2. Usually the Norwegian sentence and the log line: numbers, paths and rare words are cut into small bits. `strawberry` is a few pieces, none of which is a letter.
3. With a low temperature one candidate takes nearly everything; with a high one they even out. The order between them doesn't change, only how often the less likely ones are drawn.
4. The base model just goes on writing. Here it wrote "Bergen is the capital of Norway", then a *new question*, "How did Norway become a country?", because pages with one question often have more.
   The chat model answered "Oslo", and stopped sounding like a web page. It then added a wrong history lesson about King Christian II in 1814. Being an *assistant* and being *right* are two things.
5. Here ` Oslo` got 56%, then ` the` 9%. For the colour: ` blue` 19%, ` purple` 10%, ` green` 9%. One sharp peak where the web agrees, a flat hill where it doesn't. Notice that the model
   that said Bergen in 4 has Oslo on top here: the wording decides what it "remembers". And there is no list with "I don't know" on it unless somebody trained it in.
6. At 0: the same text twice ("of a power outage..."). At 1: two different, readable ones. At 2.5: "Frozen Potato More Haskford pale coins". `top_k` and `top_p` are other brakes on the draw; they are turned off here so that you see the temperature alone.
7. 1,136,812 is right. The small model said 7807972, 565972 and 520222: three answers, all wrong, all sure. Better: "calculate it with a tool", or let an agent run `echo`. Step by step
   is better for a model that is large enough; this one filled 500 tokens without finishing. A larger model may manage this one, but not sums of any length.
8. Without the text it made up a nobleman from *The Lord of the Rings*. With the text it said that the birth date isn't there. It is the same model: only the context changed.
9. Something like: "It writes what usually comes next, and a wrong answer looks just like a right one. What it learned is a blurred memory. What I paste lies in front of it."

## Further

- 3Blue1Brown, with better drawings than anybody: [Large Language Models explained briefly](https://www.youtube.com/watch?v=LPZh9BOjkQs), then
  [Transformers](https://www.youtube.com/watch?v=wjZofJX0v4M) and [Attention](https://www.youtube.com/watch?v=eMlx5fFNoYc).
- [FineWeb](https://huggingface.co/spaces/HuggingFaceFW/blogpost-fineweb-v1): how a copy of the web is cleaned for training. Long; skim the pictures.
- Module 9 uses this for choosing and running local models; module 11 shows the pieces in code.
