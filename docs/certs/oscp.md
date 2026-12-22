# OSCP — OffSec Certified Professional (PEN-200)

**Lab:** `pentest` (`mklab up pentest`) — an isolated offensive lab: `kali1` (the
attacker; RDP to `.10` or `mklab ssh pentest kali1`), `dc1` (Samba AD domain with weak
accounts), `web1` (vulnerable web apps + a Linux privesc box) and `ai1` (a local LLM,
`PENTEST_AI=0` to skip). **Keep it isolated — the targets are vulnerable on purpose.**
Spoilers/accounts are in `dc1:/root/corp-accounts.txt`.

```
mklab ssh pentest kali1          # or RDP to 10.75.0.10 (your user/password)
```

**Official course/exam:** OffSec PEN-200 — <https://www.offsec.com/courses/pen-200/>;
the syllabus PDF is at <https://www.offsec.com/documentation/penetration-testing-with-kali.pdf>
(retrieved 2026-12-12). The OSCP exam is a **24-hour hands-on practical** plus a report;
OffSec does not publish domain weights. There are no "right answers" to verify here —
you succeed by getting the flags (`local.txt`, `proof.txt`) and the hashes. The checker
below confirms the lab is **ready to attack** (targets up, tools present).

**How to use this file:** attack from `kali1`; the check confirms readiness:

```
mklab ssh pentest root@kali1 'bash -s' < docs/certs/verify/oscp.sh
```

---

## Information gathering & vulnerability scanning

**Practice.** `nmap -sC -sV` the subnet; enumerate SMB/LDAP on `dc1`
(`enum4linux-ng`, `nxc smb/ldap`); enumerate the web services on `web1`.

```bash
nmap -sC -sV 10.75.0.0/24
nxc smb 10.75.0.20 --shares; nxc ldap 10.75.0.20 -u '' -p ''
```

## Web application attacks

**Practice.** `web1` runs **Juice Shop** (:3000), **DVWA** (:8080, admin/password →
Create/Reset DB), **WebGoat** (:8081/WebGoat). Drill SQLi, XSS, command injection, file
upload, IDOR and SSRF with Burp Suite and `sqlmap`.

## Password & Active Directory attacks

**Practice.** On `dc1`: spray weak passwords, **AS-REP roast**, enumerate the service
SPN. (Note: the DC is **Samba** — AS-REP roasting works end to end; Kerberoasting only
*enumerates* the SPN here, see the pentest section in [docs/labs.md](../labs.md).)

```bash
impacket-GetNPUsers -no-pass -dc-ip 10.75.0.20 corp.pentest.lab.internal/<asrep-user>
nxc smb 10.75.0.20 -u users.txt -p passwords.txt        # spray
impacket-GetUserSPNs -dc-ip 10.75.0.20 corp.pentest.lab.internal/<user>:<pass>
```

## Privilege escalation (Linux) & pivoting

**Practice.** Get a foothold on `web1` (anonymous FTP, SSH, a web foothold), then escalate
(a `sudo` rule, a world-writable root cron job, the docker group; `linpeas`). Capture
`local.txt` then `proof.txt`. Pivot from `web1` toward `dc1` with `ligolo-ng`/`chisel`.

```bash
# on web1 after a foothold:
sudo -l; cat /etc/cron.d/*; id | grep -o docker
```

## Client-side, AV evasion, reporting

Study from PEN-200; the lab's Linux/web targets cover most of the exam surface (the
client-side and Windows-AV-evasion modules want a Windows target, which this KVM lab does
not include yet).

---

## Verification (lab readiness)

`docs/certs/verify/oscp.sh` (run on `kali1`) confirms the targets answer and the tools are
present — your real "verification" is capturing the flags.

```
mklab ssh pentest root@kali1 'bash -s' < docs/certs/verify/oscp.sh
```
