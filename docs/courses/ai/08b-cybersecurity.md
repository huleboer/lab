# 8b. AI in cybersecurity: detection, triage and defensive review

> **Estimate:** Read: ~20 min | Exercises: ~3 h | Total: ~3.5 h

## What this means

Let tools collect evidence, let AI help explain it, and have a person verify it
before acting. This module is about defending software and systems you operate.
It builds on [sandboxing](08-sandboxing.md) and prepares you for
[incident response](16b-operations.md).

### Network detection and response

[Suricata EVE](https://docs.suricata.io/en/latest/output/eve/eve-json-output.html)
records alerts, anomalies and metadata in JSON. [Zeek's connection log](https://docs.zeek.org/en/current/reference/logs/conn.html)
records details such as endpoints, duration and byte counts. In an IDS, an alert is
a signal to investigate; an IPS can also block traffic when deployed inline. An
LLM that summarizes alerts is neither.

Identify unusual activity by service, time and identity, not just source address.
Automation can look like malicious activity, and one source can represent many
clients behind a proxy. TLS hides application payloads from passive network sensors;
correlate their metadata with application, gateway and identity logs where
authorized. An anomaly score or confident model summary does not establish who
acted, why, or whether access succeeded.

Give an AI analyst redacted event fields and stable IDs, not raw customer traffic
or credentials. Logs and alerts may contain attacker-controlled text: treat them
as data. Start with read-only access, retain the original evidence, and leave
blocking, account changes and incident declarations to the authorized responder.

### Review code and dependencies

| Layer | What it answers | Example |
|---|---|---|
| Static application security testing (SAST) | Does source match a risky pattern? | [Semgrep rules](https://docs.semgrep.dev/writing-rules/rule-syntax) |
| Software composition analysis (SCA) | Is an installed or locked dependency version affected by a known advisory? | [Trivy filesystem scanning](https://trivy.dev/docs/latest/target/filesystem/) |
| Software bill of materials (SBOM) | What components are present? | Inventory to compare with advisories; not a security verdict |
| AI-assisted review | What requirement or boundary should a human check? | Ask for a file, relevant line, violated invariant and proposed fix |

A scanner reports candidates, not proof of application impact. Check the version,
advisory and whether the component is shipped. A clean result does not prove
there are no bugs. For security-sensitive code, compare the recommendation with
the library documentation, use established primitives, and test normal and
invalid input. See [Python's HMAC documentation](https://docs.python.org/3/library/hmac.html#hmac.compare_digest)
for an example. References checked 2026-12-27.

### Agents that look for holes, and try them

New in 2026. A classic scanner matches patterns. These read the code, form a theory, and try to *confirm* it before they report, which should mean fewer false alarms:

| | Runs where | Status, read 2026-12-28 |
|---|---|---|
| [Claude Security plugin](https://code.claude.com/docs/en/claude-security) | in Claude Code, the shell or GitHub Actions; a second agent checks every finding | paid plan or API key |
| [Codex Security](https://learn.chatgpt.com/docs/security/cli) | in Codex, as a CLI, or in CI | ChatGPT login or API key; some requests need extra approval |
| [CodeMender](https://cloud.google.com/blog/products/identity-security/find-and-fix-software-vulnerabilities-with-codemender) | Google Cloud; can run proof-of-concept exploits | preview |

- They come *in addition to* Trivy and Semgrep: those are cheap, give the same answer every time, and know the published advisories.
- Scan only what you own or have permission to test. A whole repository can take hours and a good part of your plan: start with a diff.
- **Codex Security's CLI runs with your rights and doesn't ask**, and may inherit your environment, says its own documentation. Use a VM or container without other keys.
- The report describes holes that aren't fixed yet. Treat it as a secret, and keep it out of the repository.
- "Confirmed" by a model is still a claim. Reproduce it, fix it, and keep the test.

## Exercises

1. **Review a static finding.** In a scratch directory, use this local Semgrep
   rule as `rule.yml` and a Python file containing `import hashlib` and
   `hashlib.md5(b"sample")`. Run `semgrep scan --config rule.yml --metrics=off sample.py`
   if installed, or inspect the rule by hand. Ask an assistant whether a finding
   means the code is exploitable. Decide what you would change and why.

   ```yaml
   rules:
     - id: review-md5-use
       message: Check whether this digest is used for a security purpose.
       languages: [python]
       severity: WARNING
       pattern: hashlib.md5(...)
   ```

2. **Triage a dependency advisory.** Inspect an approved local project's lockfile
   with `trivy fs --scanners vuln .`, or use this fictional result:
   `reporting-lib | 2.4.0 installed | 2.4.3 fixed | HIGH | transitive`.
   Write a short remediation note without inventing an advisory ID or proof
   that the package is reachable.
3. **Review an integrity check.** The API accepts an HMAC-SHA-256 tag encoded as
   64 hexadecimal ASCII characters. Implement verification with the standard
   library. Test a valid tag, altered message, wrong tag, invalid length and
   non-hex input. Ask the model to find any missing test or wrong assumption
   and verify its comments against the documentation.
4. **Triage three events.** E1: gateway logs 30 denied sign-ins for the same
   account in one minute. E2: identity logs a successful sign-in for that
   account two minutes later. E3: the service calendar shows a scheduled load
   test, but does not name the account. Have an assistant separate observations
   from hypotheses, list missing evidence and suggest one read-only next step.
5. **Make a defensive decision.** Contrast a fixed rule that flags repeated
   denials followed by a success with an AI-generated incident summary. Test a
   benign lookalike and a case with missing logs. Decide when the summary
   helps a responder and when it should abstain.

## How to solve

1. The rule checks for a call site, not the purpose of the digest. Ask what
   relies on it: a cache identifier and a security integrity check have different
   requirements. Document the actual use; use an approved primitive for security.
2. Confirm the dependency path and whether the package ships. Update the parent
   dependency or approved lockfile resolution, rerun its tests and rescan for the
   fixed version. Record an owner and deadline if it cannot be updated now.
3. Validate the public tag format first, then compare same-type digests using
   `hmac.compare_digest`. HMAC checks authenticity and integrity; it does not,
   by itself, establish freshness.

   ```python
   import hmac
   import re

   def verify_tag(key: bytes, message: bytes, tag: str) -> bool:
       if re.fullmatch(r"[0-9a-fA-F]{64}", tag) is None:
           return False
       expected = hmac.digest(key, message, "sha256")
       return hmac.compare_digest(expected, bytes.fromhex(tag))
   ```

4. Report E1 and E2 in order. E3 is a possible explanation, not proof. Check
   the identity event's correlation fields and whether the test owner can
   match the account and time. Do not infer compromise or close the incident
   from this packet alone.
5. The rule is repeatable but can flag a legitimate retry sequence. The summary
   can show what evidence is absent or conflicting. Require event IDs for
   observations, no attribution without evidence, and a handoff when records
   are insufficient. Never let the summary block an account by itself.
