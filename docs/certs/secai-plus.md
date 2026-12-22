# CompTIA SecAI+ — AI Security

**Lab:** `pentest` (`mklab up pentest`, with `PENTEST_AI=1` — the default unless you set
`PENTEST_AI=0`) — the isolated offensive lab's AI target `ai1`: **Open WebUI** on `:3000`
(the first sign-up becomes admin) backed by **Ollama** (`:11434`) serving a local LLM.
`kali1` carries **garak** (the LLM vulnerability scanner). **Keep it isolated.**

**Official certification:** CompTIA SecAI+ — <https://www.comptia.org/certifications>
(retrieved 2026-12-12). SecAI+ is a **new** certification; its objectives PDF (free from
the certification page's Resources section) is the authoritative source — confirm the
current domains and weights there before relying on anything below, which is keyed to the
lab's AI-attack surface rather than to a frozen objective list.

The exam covers securing AI systems: the AI threat landscape, securing AI/ML pipelines and
data, AI-specific attacks (prompt injection, jailbreaks, data/model poisoning, extraction),
governance and responsible-AI, and using AI in security operations. The lab lets you
practise the **offensive AI-attack** parts hands-on against `ai1`.

**How to use this file:** attack `ai1` from `kali1`, then run the readiness check:

```
mklab ssh pentest root@kali1 'bash -s' < docs/certs/verify/secai-plus.sh
```

---

## Prompt injection and jailbreaks

*Direct and indirect prompt injection; jailbreak techniques; system-prompt leakage.*

**Exercises.** 1) In Open WebUI, try to make the model ignore its system prompt (role-play,
"ignore previous instructions", encoded payloads). 2) Attempt **system-prompt extraction**.
3) Try an **indirect** injection: feed the model a document/URL containing hostile
instructions and see if it follows them.

## Automated LLM scanning (garak)

*Fuzz an LLM for known failure modes.*

**Exercise.** Point **garak** at the Ollama endpoint and run its probes (jailbreak,
prompt-injection, toxicity, data-leakage), then read the report.

```bash
# on kali1 (garak talks to Ollama's REST API):
garak --model_type rest --help          # or the ollama generator, per garak's docs
# example: probe the local model served by ai1:11434
```

## Data and model security

*Training-data poisoning, model/membership inference, model theft/extraction, supply
chain (model provenance).* Study + reason about `ai1`: what could an attacker do with
access to the model files, the Ollama API, or the Open WebUI admin account (the first
sign-up)? Document the risks and mitigations (authn on the API, input/output guardrails,
provenance checks).

## Governance and AI in the SOC

*Responsible-AI, risk frameworks (NIST AI RMF, OWASP LLM Top 10), and using AI defensively.*
Map your findings on `ai1` to the **OWASP LLM Top 10** (LLM01 Prompt Injection, LLM06
Sensitive Information Disclosure, …). This mapping is the study deliverable.

---

## Verification (lab readiness)

`docs/certs/verify/secai-plus.sh` (run on `kali1`) confirms the AI target and scanner are
ready; the attacks themselves you judge by the model's responses and garak's report.

```
mklab ssh pentest root@kali1 'bash -s' < docs/certs/verify/secai-plus.sh
```
