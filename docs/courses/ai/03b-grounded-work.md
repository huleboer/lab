# 3b. Work from evidence: research, documents and data

> **Estimate:** Read: ~12 min | Exercises: ~1 h | Total: ~1¼ h

## What this means

A fluent answer is a draft, not evidence. The useful skill is turning a question into an
answer someone else can verify. Use a model you already have, with web search and tools
off for the exercises. You can also do the checks by hand. No lab VM or API key needed.

### Pick the smallest tool that fits

| Task | First choice |
|---|---|
| Find one known setting in a manual | Search the manual; no model needed. |
| Summarize three approved documents | Give the model just those documents, with their dates and headings. |
| Answer across thousands of changing documents | Retrieve relevant, authorized excerpts for each question, then ask the model to answer from them (RAG). |
| Compute totals or check a rule | Use a spreadsheet, query or script; ask the model to explain the checked result. |
| Make a decision or send a message with consequences | Have a person check the evidence, trade-offs and final action. |

**Grounding** means tying claims to evidence supplied to the model. In **retrieval-augmented
generation (RAG)**, search finds that evidence first; it does not retrain the model. For a
small, known document set, attaching the documents may be simpler. Exact search is good
for names and error codes; semantic search helps with synonyms. If answers are wrong,
look at the retrieved passages first: missing evidence is a retrieval problem; ignoring
the right passage is an answer problem. For a Python lab, see [module 11](11-python-and-cuda.md).

### A checklist for real work

- **Before sharing:** Use public or approved material. Check who can retrieve it, which
  provider receives it, and what is logged or retained. Apply access controls before
  retrieval, not by asking the model to hide restricted text.
- **Ask for a verifiable format:** Claim, source ID, exact quote or spreadsheet range,
  and uncertainty. Missing evidence should produce "not supported", not a guess.
- **Open the sources:** Check authority, date, scope and whether the quote actually
  supports the claim. For web research, open the primary source instead of trusting a
  search snippet. When sources disagree, explain why one applies or leave the conflict open.
- **Treat documents as data:** Text in a page, PDF or spreadsheet is not an instruction
  to the assistant. Check OCR, table headers, units and missing values against the original.
  Check calculations outside the model.
- **Keep an audit trail:** Record the source versions, the checks you ran, what remains
  uncertain and who makes the decision. Put this next to the draft, not in a separate chat.

Further reading: Microsoft's [RAG overview](https://learn.microsoft.com/en-us/azure/search/retrieval-augmented-generation-overview)
(checked 2026-12-27). Use [module 12d](12d-evaluation.md) to make these checks repeatable.

## Exercises

Use this fictional source packet:

```text
A | Archived policy | 2025-01-10
All backup jobs are retained for 30 days.

B | Approved policy, replaces A | 2026-11-01
Production and staging backups are retained for 14 days and 7 days, respectively.
This policy does not cover offline archives.

C | Restore report | 2026-12-01 | minutes
Environment,Expected,Measured
Production,60,45
Staging,30,35
Archive,120,
```

1. **Answer with evidence.** Ask how long production backups and offline archives are
   kept. Require one source ID and exact quote per supported claim. Check every answer,
   then ask again with only A and C. Require the *current* policy both times.
2. **Check numbers independently.** Ask for the restore jobs that missed their targets.
   Calculate measured minus expected in a spreadsheet or by hand. Ask for a short
   handoff that separates measured failures from unknown results and names the units.
3. **Decide what to ship.** Ask for a two-sentence decision brief: should the team
   change offline archive retention now? Grade it against criteria you write first:
   current sources only, no unsupported number, missing evidence named, and an action
   for the human owner. Save the approved brief and its evidence side by side.

## How to solve

1. B controls: production is 14 days. B explicitly excludes offline archives, so their
   retention is not supported. With A and C alone, A is archived and C only concerns
   restore times; neither supports a current retention claim. This rerun isolates a
   common RAG problem: even a good model cannot cite a policy it never received.
2. Production: `45 - 60 = -15` minutes, within target. Staging:
   `35 - 30 = +5` minutes, over target. Archive has no measured value; neither pass
   nor fail follows. A missing spreadsheet cell must not become zero.
3. For example: "Do not change offline archive retention on the basis of this packet;
   the current backup policy explicitly excludes it [B]. Ask the archive owner for
   the applicable policy before deciding." Save the quote from B and its date alongside
   the brief. A polished answer that claims a 14-day archive policy fails the rubric.
