# 22. Certifications

> **Estimate:** Read: ~14 min | Exercises: ~20 min | Total: ~½ h

Read on 2026-12-26. Most of these are new and change often: open the link before you pay. Prices are from the
vendor's page, except those marked *, which are from third parties. "?" means we didn't find it.

**In short:** no certificate proves that you use AI well. A few come close, since they are about agents in
practice. Do the capstone first; it is what you can show.

## How much of each exam does this course cover?

**These are estimates, not promises.** On 2026-12-28 Claude read the published exam topics, judged how much of each topic area the modules cover (0–100%), and weighted it with the exam's own percentages.
The areas come from the vendors, the judgement is one reader's: count on being 10 points off either way, and 15 for those marked ~. It is the share of the *topics* you have met if you have done **the exercises**, not only read.
It is **not** the chance of passing, and 70% here isn't the same as a score of 700.

| Exam | Covered | Where you stand well | What is missing |
|---|---|---|---|
| **GH-600** Agentic AI Developer | **70%** | plans and approval, tools and permissions, guardrails, evaluation (4–8, 12b, 12d, 16) | MCP registries and allow lists, rules for how long memory lives, recovery when one of several agents fails |
| **GH-300** GitHub Copilot | **60%** | prompting, agent mode, CLI, review (1, 4, 5, 14, 15b) | content exclusions, the public code filter, how Copilot handles a request inside, organization policies, audit log and REST API, Spaces and Spark |
| **GH-700** Agentic AI Business Professional | **60%** | choosing models and instructions, approval, agentic workflows (6, 16) | GitHub Projects, wikis, budgets, checkpoints |
| **SecAI+** | ~**55%** | prompt injection, AI in security work (8, 8b) | attacks on models and training data. The lab `pentest` and [its guide](../../certs/secai-plus.md) come on top |
| **Generative AI Leader** (Google) | ~**55%** | concepts, prompting, grounding (1–3b, 14) | Google Cloud's product names |
| **MCPA** | **50%** | what MCP is for, risk and permissions (6, 8, 16b) | the protocol itself, which is the largest area: messages, resources and prompts, transports, error handling, OAuth |
| **NCP-AAI** | ~**50%** | design, evaluation, human control (7, 12b–12d) | NVIDIA's platform, scaling, a RAG system built by you. It also expects 1–2 years of practice |
| **NCA-AIIO** | ~**50%** | GPUs, sharing, Kubernetes (10, 10b, 11) | networks (InfiniBand, DPU), power and cooling in a data centre |
| **AB-730** Microsoft 365 | **45%** | risks, prompting, what Copilot does where (1, 3b, 18) | doing it: this course has *read about* Copilot in Office, not tried it. Work IQ, Pages, Facilitator, Cowork in practice |
| **AB-731** AI Transformation Leader | **45%** | concepts, cost, responsible use (1, 2, 17) | which Microsoft product fits which need |
| **AWS AI Practitioner** | ~**45%** | generative AI and prompting (1, 12c, 14) | AWS's services, classic machine learning |
| **Agentic Architect** (Google) | **40%** | coding agents (4–8): three quarters of that area | Google's platform: ADK (a short introduction in 12c), Agent2Agent, identity, gateway. **The hands-on labs are nearly all this** |
| **NCA-GENL** | **35%** | how models work, embeddings (1, 11) | data analysis, training experiments, Python libraries |
| **AI-901** | **30%** | the concepts | Microsoft Foundry, which is more than half |
| **AWS Generative AI Developer** | ~**30%** | evaluation, cost, safety (12c, 12d) | building on AWS |
| **AI-103** | **20%** | agents and prompting in general | Azure and Foundry, vision, text and document services |
| **AB-900** | **10%** | the risks of Copilot | Microsoft 365, Entra and Purview administration |

**Not calculated**, since we found no public weights or didn't read the full topic list: ITIL AI Governance and AIGP (module 17 is a short introduction to both, so expect to need the official book), AAIA, AAISM, the Claude certifications, AB-100,
AWS AI Business Strategist, and NVIDIA's other professional exams. NCP-GENL and Google's ML Engineer are about *training* models, which this course hardly touches.

### The three closest, area by area

Use this to decide what to read first. A large area with a low number is where the points are.

| Exam | Area | Weight | Covered |
|---|---|---|---|
| **GH-600** | Agent architecture and SDLC | 15–20% | 75% |
| | Tools and environment | 20–25% | 70% |
| | Memory, state, execution | 10–15% | 65% |
| | Evaluation, error analysis, tuning | 15–20% | 65% |
| | **Several agents** | 15–20% | **55%** |
| | Guardrails and accountability | 10–15% | 80% |
| **GH-300** | Responsible use | 15–20% | 75% |
| | Features | 25–30% | 60% |
| | **Data and architecture** | 10–15% | **40%** |
| | Prompting and context | 10–15% | 85% |
| | Productivity | 10–15% | 85% |
| | **Privacy, content exclusions, safeguards** | 10–15% | **15%** |
| **MCPA** | MCP fundamentals | 16% | 70% |
| | Architecture and components | 14% | 50% |
| | **Interactions and execution** | 26% | **20%** |
| | Security and governance | 24% | 60% |
| | Use cases and ecosystem | 20% | 70% |

Sources: the study guides for [GH-300](https://learn.microsoft.com/en-us/credentials/certifications/resources/study-guides/gh-300) (topics from August 2026) and [GH-600](https://learn.microsoft.com/en-us/credentials/certifications/resources/study-guides/gh-600), and the
[MCPA page](https://training.linuxfoundation.org/certification/model-context-protocol-associate-mcpa/). The other weights are on the exam pages linked above.

**What it says:** the exams about *working with agents* fit best. Those named after a cloud test that cloud. For GH-300 the gap is small and easy to read up on: an evening with GitHub's pages on content exclusion, policies and data handling.
For MCPA, read the [specification](https://modelcontextprotocol.io/specification/latest) and write a server with resources and prompts, not only tools.

## About using AI: look at these first

| Certification | What it covers | Format | Price | Fits you if |
|---|---|---|---|---|
| [GitHub Copilot (GH-300)](https://learn.microsoft.com/en-us/credentials/certifications/github-copilot/) | features, responsible use, privacy and prompting | 100 min | check price by region | you use GitHub Copilot routinely |
| [GitHub Agentic AI Developer (GH-600)](https://learn.microsoft.com/en-us/credentials/certifications/agentic-ai-developer/) | architecture, tools, memory and state, evaluation, several agents, guardrails | 120 min, pass 700 | $99–165* | you want **the closest to this course** |
| [Model Context Protocol Associate (MCPA)](https://training.linuxfoundation.org/certification/model-context-protocol-associate-mcpa/), Linux Foundation | MCP: how tools are connected to agents, and safely (module 6) | 90 min, multiple choice, one retake, valid 2 years | $250 | you want something not tied to one vendor |
| [Microsoft AI Business Professional (AB-730)](https://learn.microsoft.com/en-us/credentials/certifications/ai-business-professional/) | Copilot Chat, Cowork, Outlook, Word, Teams, Excel (module 18). No code | 45 min | ? | you use Microsoft 365 at work. The English exam changes on 11 January 2027 |
| [Claude certifications](https://www.pearsonvue.com/us/en/anthropic.html) | Associate, Architect and Developer, at Foundations and Professional level | see the page | $99–175* | your employer is in the Claude Partner Network. As a private person you probably can't take it |

## Building agents and AI services

| Certification | What it covers | Format | Price |
|---|---|---|---|
| [Google Cloud Professional Agentic Architect](https://cloud.google.com/learn/certification/agentic-architect) | agents on Google Cloud, coding agents included | 2 h multiple choice, **then hands-on labs**. Valid 1 year. 3+ years of experience recommended | $200 |
| [NVIDIA Agentic AI (NCP-AAI)](https://www.nvidia.com/en-us/learn/certification/agentic-ai-professional/) | building and running agents | 120 min, 60–70 questions, valid 2 years. 1–2 years of experience expected | $200 |
| [NVIDIA Generative AI LLMs, Associate (NCA-GENL)](https://www.nvidia.com/en-us/learn/certification/generative-ai-llm-associate/) | how language models work and are used in programs | 1 h, 50–60 questions, valid 2 years | $125 |
| [NVIDIA Generative AI LLMs, Professional (NCP-GENL)](https://www.nvidia.com/en-us/learn/certification/generative-ai-llm-professional/) | training, tuning and optimizing models | 2 h | $200 |
| [Microsoft Azure AI Apps and Agents Developer (AI-103)](https://learn.microsoft.com/en-us/credentials/certifications/azure-ai-apps-and-agents-developer-associate/) | apps and agents on Azure | 100 min | ? |
| [Microsoft Agentic AI Business Solutions Architect (AB-100)](https://learn.microsoft.com/en-us/credentials/certifications/exams/ab-100/) | designing agent solutions on Microsoft's platform | needs one of Microsoft's associate certifications too | ? |
| [AWS Generative AI Developer, Professional](https://aws.amazon.com/certification/certified-generative-ai-developer-professional/) | AI applications on AWS | 180 min, 75 questions | $300 |
| [Google Cloud Professional ML Engineer](https://cloud.google.com/learn/certification/machine-learning-engineer) | building and running models: another trade | 2 h | $200 |

## Concepts, for beginners and leaders

| Certification | What it covers | Format | Price |
|---|---|---|---|
| [Google Cloud Generative AI Leader](https://cloud.google.com/learn/certification/generative-ai-leader) | concepts and Google's products | 90 min | $99 |
| [AWS AI Practitioner](https://aws.amazon.com/certification/certified-ai-practitioner/) | concepts and AWS's services | 90 min, 65 questions, valid 3 years | $100 |
| [Microsoft Azure AI Fundamentals (AI-901)](https://learn.microsoft.com/en-us/credentials/certifications/exams/ai-901/) | concepts and Azure's services | ? | ? |
| [Microsoft Copilot and Agent Administration Fundamentals (AB-900)](https://learn.microsoft.com/en-us/credentials/certifications/copilot-and-agent-administration-fundamentals/) | **administering** Copilot, agents and Microsoft 365 | 45 min | ? |
| [Microsoft AI Transformation Leader (AB-731)](https://learn.microsoft.com/en-us/credentials/certifications/ai-transformation-leader/) | adopting AI in a company | 45 min | ? |
| [GitHub Agentic AI Business Professional (GH-700)](https://learn.microsoft.com/en-us/credentials/certifications/agentic-ai-business-professional/) | agents, for leaders | beta | ? |
| [AWS AI Business Strategist](https://aws.amazon.com/certification/certified-ai-business-strategist/) | choosing, justifying and governing AI | beta: 170 min, 85 questions | $50 in beta, then $100 |

## Governance, audit and security

| Certification | What it covers | Format | Price |
|---|---|---|---|
| [ITIL AI Governance (Version 5)](https://www.peoplecert.org/browse-certifications/it-governance-and-service-management/ITIL-1/itil-ai-governance-version-5-4234) | AI in service management (module 17) | 90 min, 40 questions, open book, pass 70% | see the page; differs with or without a course |
| [IAPP AIGP](https://store.iapp.org/aigp-exam/) | AI governance, law and risk | see the page | $799, members $649 |
| [ISACA AAIA](https://www.isaca.org/credentialing/aaia) | auditing AI | for those who hold CISA or certain other audit titles | $599, members $459, plus $50 |
| [ISACA AAISM](https://www.isaca.org/credentialing/aaism) | managing AI security | for those who hold CISM or CISSP | $599, members $459, plus $50 |
| [CompTIA SecAI+](../../certs/secai-plus.md) | AI security | this repo has a study guide and a lab (`pentest`) | see the guide |

ISO/IEC 42001 certifies *companies*; for people there are lead implementer and lead auditor courses from several providers.

## Infrastructure

NVIDIA's [list](https://www.nvidia.com/en-us/learn/certification/) has an associate exam, AI Infrastructure and Operations
(NCA-AIIO, $125), and professional ones on infrastructure (NCP-AII, $400), operations (NCP-AIO, $500) and networking (NCP-AIN, $400).
They are about GPUs, networks and AI data centres (modules 10 and 11), and say nothing about *using* AI. If you hold
NCA-AIIO already, NCA-GENL or NCP-AAI is the step from the hardware towards use.

## Free, without a real exam

- [Hugging Face's agents course](https://huggingface.co/learn/agents-course/unit0/introduction): code, and a certificate at the end.
- [Anthropic's courses](https://anthropic.skilljar.com/): open to everybody.
- [OpenAI Academy](https://academy.openai.com/): courses for users, builders and leaders. A proctored OpenAI exam is
  announced, but not open to individuals*.
- [GitLab University](https://university.gitlab.com/pages/certifications): we found no exam of its own for Duo.

**Exam courses on YouTube**, free, from freeCodeCamp. Chosen by title and description, not watched. Check the date against the exam's current topics:

| Exam | Course | Length |
|---|---|---|
| **NCA-AIIO** | [free study course](https://www.youtube.com/watch?v=0WjfKQdfeMU), March 2026. For power, cooling and networks, which this course lacks: [Inside an AI Factory](https://www.youtube.com/watch?v=QKNsHZatiWU), October 2026 | 4 h; 8 h |
| **AI-901** | [certification course](https://www.youtube.com/watch?v=rCx4SCd4N-s), November 2026 | 4 h 45 min |
| **MCPA** | the security part only: [MCP Security Fundamentals](https://www.youtube.com/watch?v=gYXLRMycVMk), October 2026 | 2 h 10 min |
| **Claude Architect**, Foundations | [prepare for the exam](https://www.youtube.com/watch?v=reDRM0tqhNs), July 2026. Useful as a course on agents also if you can't take the exam | 12 h 40 min |
| **Claude Developer**, Foundations | [certification course](https://www.youtube.com/watch?v=C_1QKZAcJjk), September 2026 | 7 h |

### Is GitHub's exam hands-on?

Microsoft's pages for GH-300 and GH-600 say only that you "may have interactive components to complete". We found no
source confirming graded labs. Expect scenario questions, and be prepared for tasks in the exam window. The one that
clearly *does* have practical labs is Google's Agentic Architect.

### Google Cloud: how related is it?

Partly. *Generative AI Leader* overlaps with modules 1 to 3. *Agentic Architect* is related in thinking (agents, tools,
evaluation, guardrails), but on Google's platform. *ML Engineer* is about making and running models, which this course
hardly touches. None of them is about Gemini in daily use, Canvas or Antigravity.

### A suggestion

1. This course with the capstone.
2. **GH-300**: recognized. About 60% is here; read up on privacy, content exclusions and policies.
3. **GH-600** when you have worked with agents for a couple of months. It has the best overlap, about 70%.
4. Then by interest: **MCPA** if you connect tools to agents, **AB-730** if your day is in Outlook and Teams,
   **NCP-AAI** or **Agentic Architect** if you build agents.
5. In service management: **ITIL Foundation (Version 5)**, then AI Governance.

Choose by the current exam objectives, not just the title. Check duration, price,
expiry and renewal on the exam page before you book.

## Exercises

1. **Choose an exam or defer it.** Open the current objectives for one certificate
   above. Map three objectives to things you have actually done. Write down one
   gap to practise and decide whether the exam is worth paying for. Compare with the
   table above: is your own number higher or lower?

## How to solve

1. Your number is the one that counts: a module you only read is worth half, at most.
   For GH-300 (Microsoft Learn, checked 2026-12-27), map responsible use to module
   8, Copilot features to modules 4–6 and prompt engineering to modules 1 and 14.
   If you mostly practise in a terminal, do the editor lab in module 5 before
   booking. If you need a work sample rather than a credential, do the capstone.
