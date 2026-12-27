# 17. ITIL 5, service management and governance

> **Estimate:** Read: ~12 min | Exercises: ~1.8 h | Total: ~2 h

## What this means

### ITIL (Version 5) and AI

PeopleCert released ITIL (Version 5) in early 2026 (Foundation in January/February; sources differ on the
day). PeopleCert calls it *AI-native*: AI isn't an appendix, but something every part assumes may be there. The main
differences from ITIL 4:

- From "IT services" to **digital products and services**, with one lifecycle for both, and more weight on
  the user's **experience**.
- **AI everywhere** in the guidance, with governance and trust as part of it.
- A module of its own, **ITIL AI Governance**: how to establish, assess and improve the governance of AI.
- Modules: Foundation (with a *Bridge* for those with ITIL 4 Foundation), Product, Service, Experience,
  Strategy, Transformation, and practice modules.

<https://www.peoplecert.org/browse-certifications/it-governance-and-service-management/ITIL-1>. ITIL 4
certificates remain, but check dates with PeopleCert before you book an ITIL 4 exam.

**The 6C model** in ITIL sorts AI by *what it does*. Useful since each kind has its own risk. In our own words,
with examples from operations:

| Capability | Example | Typical risk | Control |
|---|---|---|---|
| **Creation** | drafts a knowledge article | wrong, but well written | a person approves |
| **Curation** | keeps the knowledge base tidy, finds duplicates | removes the right one | log, undo |
| **Clarification** | summarizes a long incident | leaves out the important thing | link to the source |
| **Cognition** | finds patterns, suggests the cause | mistakes coincidence for cause | a proposal, not a decision |
| **Communication** | chatbot towards users | promises something, gives away data | says it is AI; a way to a person |
| **Coordination** | agents that carry out steps | does the wrong thing, quickly | limits, approval, stop button |

(The names are from PeopleCert's model; the table's examples, risks and controls are this course's.)

### AI in the practices you know

| Practice | Start with | Later, with care |
|---|---|---|
| Service desk | suggest category and answer to the *agent* (the human one) | answer users directly |
| Incident | summary and timeline, similar earlier incidents | run a known, reversible fix |
| Problem | draft of cause analysis from logs | |
| Change enablement | read the change: what is missing, what may it hit? | auto-approve *standard changes* |
| Knowledge | draft an article from a solved ticket | find articles that are out of date |
| Monitoring and events | group alerts | |
| Service request | fill in the form from an e-mail | carry it out |

ITIL's guiding principles fit well: *start where you are*, *progress iteratively with feedback*, *keep it simple*,
and **optimize before you automate**: AI on a bad process gives a bad process at high speed.

How far may an agent go alone? Look at two things: **can it be undone**, and **how many does it hit?**

| | Affects one | Affects many |
|---|---|---|
| **Can be undone** | alone, logged | alone within limits, person informed |
| **Can't be undone** | person approves | person decides and does it |

An agent that changes production **is a change**. It needs an account of its own, a trail in the log, an owner,
and a way to be stopped, like anything else that has rights there. Also keep a list of the AI services you have:
they belong in the CMDB with owner, model, data and supplier.

### Other frames

| | What it is |
|---|---|
| **EU AI Act** | law. Sorts by risk: some uses forbidden, high-risk strictly regulated, and duties to tell people when they talk to an AI or see generated content |
| **GDPR** | applies fully: legal basis, data processing agreement, transfer out of the EEA |
| **ISO/IEC 42001** | a management system for AI, can be certified; like 27001 for security |
| **NIST AI RMF** | free, practical risk framework: govern, map, measure, manage |

**EU AI Act, dates as of 2026-12-26** (after the "Digital Omnibus" changed them this summer): prohibitions since
2 February 2025; rules for general models since 2 August 2025; most of the transparency duties since 2 August
2026; **high-risk uses (Annex III: for example recruitment, credit) moved to 2 December 2027**, and AI in regulated
products to 2 August 2028. Those who use AI at work must also take measures so that the staff know enough about
it (Article 4, *AI literacy*). Timeline: <https://artificialintelligenceact.eu/implementation-timeline/>. Norway takes the
act in through the EEA agreement; check the status with Nkom or Datatilsynet, as it wasn't confirmed here. This is
an overview, not legal advice.

## Exercises

1. **Sort.** Take five uses of AI you know, at work or here in the course. Which of the six C's? Which cell in the
   can-be-undone table?
2. **Incident.** Take an old, *anonymized* incident with a log. Have an agent write the timeline, likely cause and
   three measures. Then check every timestamp.
3. **Change.** Give an agent a change plan (for example "upgrade the lab's Kubernetes to the next version"), and ask:
   "You are on the change advisory board. What is missing before you approve?"
4. **Chatbot.** Users should be able to ask your service desk's AI. Write: what may it answer, what must it never do, when
   does a person take over, how do you see that it answers correctly?
5. **Register.** Make a table of the AI services in your team: name, owner, model/supplier, data, what it can do by
   itself, risk, how it is stopped.

## How to solve

1. For example: the ticket summary is *Clarification*, and harmless. An agent that restarts services is
   *Coordination*: can be undone, but may hit many. Limits and notification.
2. The typical errors are made-up precision ("at 14:03") and a cause that is only the first error in the log.
3. A good answer: rollback, backup of etcd, version skew, deprecated APIs, maintenance window, who is
   informed, how success is measured. If it only praises the plan: ask for the three weakest points.
4. Never: promise compensation, ask for passwords, change access. A person takes over: on request, after two misses,
   at anything about security or health. Measure: a sample read by people every week, not only thumbs up.
5. If "how it is stopped" is empty anywhere, start there.
