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

**EU AI Act:** The [European Commission's timeline](https://digital-strategy.ec.europa.eu/en/policies/regulatory-framework-ai)
(checked 2026-12-27) dates the initial prohibitions and AI literacy obligations
to 2 February 2025, general-purpose model obligations to 2 August 2025, and
general application to 2 August 2026, with exceptions. Following the AI Omnibus,
the relevant Annex III high-risk rules apply from 2 December 2027 and Annex I
high-risk systems in regulated products from 2 August 2028. For Norway, verify
EEA incorporation and Norwegian implementation separately; EU dates alone
don't establish Norwegian obligations.

### Before using AI with people or publishing its work

- **Privacy:** Minimize inputs and logs. Use synthetic data in exercises. Removing a
  name alone does not anonymize a case if other fields can identify the person.
- **Unequal failure:** Test realistic cases across languages, phrasing and accessibility
  needs. Look at which users get worse answers or harder handoffs, not just the average.
- **Rights and disclosure:** Check permission to upload source material and whether
  code, images or text need attribution or licence review. Tell users when policy or
  law requires AI disclosure. Name the human owner and give people a way to ask for
  correction or a human response.

## Exercises

1. **Sort.** Take five uses of AI you know, at work or here in the course. Which of the six C's? Which cell in the
   can-be-undone table?
2. **Incident.** Take an old, *anonymized* incident with a log. Have an agent write the timeline, likely cause and
   three measures. Then check every timestamp.
3. **Change.** Give an agent a change plan (for example "upgrade the lab's Kubernetes to the next version"), and ask:
   "You are on the change advisory board. What is missing before you approve?"
4. **Chatbot.** Users should be able to ask your service desk's AI. Write what it may
   answer, what it must never do and when a person takes over. Test the same
   synthetic issue phrased briefly, in detail and in another supported language.
5. **Register.** Make a table of the AI services in your team: name, owner, model/supplier, data, what it can do by
   itself, risk, how it is stopped.

## How to solve

1. For example: the ticket summary is *Clarification*, and harmless. An agent that restarts services is
   *Coordination*: can be undone, but may hit many. Limits and notification.
2. The typical errors are made-up precision ("at 14:03") and a cause that is only the first error in the log.
3. A good answer: rollback, backup of etcd, version skew, deprecated APIs, maintenance window, who is
   informed, how success is measured. If it only praises the plan: ask for the three weakest points.
4. Never: promise compensation, ask for passwords, change access. A person takes over
   on request or when the issue falls outside the approved scope. The equivalent
   cases should get the same priority, evidence and route to a person. Review samples
   across languages and cases, not only thumbs up.
5. If "how it is stopped" is empty anywhere, start there.
