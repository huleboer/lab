# 6. Ubuntu and open source (Desktop, 10%)

> **Estimate:** Read: ~20 min | Exercises: ~45 min | Total: ~1 h

## What this means

### Releases

- **The version is the date**: 26.04 = April 2026. New every six months, in April and October.
- **LTS** (*long term support*) in April of every even year. The ones between live nine months.
- **An LTS gets five years** of security updates for everybody, for the packages in `main`. **[Ubuntu Pro](https://ubuntu.com/pro)** gives ten, *and* covers `universe` (ESM). It is free for five machines for a person. [The cycle](https://ubuntu.com/about/release-cycle).
- **Point releases**, 26.04.1 and so on, are the same version with the updates in it. Servers on an LTS are offered the next LTS when its *first* point release is out.
- **The code name** has two words with the same letter: *Noble Numbat* is 24.04, *Resolute Raccoon* is 26.04. The first word is used in the package sources: `noble`, `resolute`.
- **HWE**: a newer kernel on an old LTS, for new hardware. Default on the desktop.

### Where packages live

| | Free software | Not free |
|---|---|---|
| **Canonical looks after it** | `main` | `restricted` (drivers) |
| **The community does** | `universe` | `multiverse` |

And the *pockets*: `noble` (as released), `noble-security`, `noble-updates`, `noble-backports` (newer versions, not chosen by itself) and `noble-proposed` (being tested: not for you).

### Who decides?

- The **[Community Council](https://ubuntu.com/community/governance)** looks after people and conduct, the **Technical Board** after technical choices. Under them teams, and the **LoCo teams** in each country. Canonical pays many of the developers and owns the name.
- The **[Code of Conduct](https://ubuntu.com/community/ethos/code-of-conduct)** holds for everybody. You sign it on Launchpad to become an *Ubuntu Member*.
- **[Launchpad](https://launchpad.net)**: bugs, source code, PPAs, translation. Found a fault: `ubuntu-bug PACKAGE` collects what they need. Questions: Ask Ubuntu and Discourse, not the bug list.
- Most of Ubuntu comes from **Debian** (*upstream*), and Debian's from thousands of projects. A repair ought to go as far up as it can.

### Licences

| | You may | You must |
|---|---|---|
| **MIT, BSD, ISC** | nearly everything, sell it closed too | keep the name and the licence text |
| **Apache 2.0** | the same, and you get a right to the patents | the same, and say what you changed |
| **LGPL** | use the library from a closed program | give out changes to *the library* |
| **GPL 2, 3** | use, change, sell | give the source, under the same licence, **to those you give the program to** |
| **AGPL 3** | the same | give the source to those who use it **over the network** too |
| **CC BY, CC BY-SA** | texts and pictures | name the author; SA: same licence |

*Copyleft* is that the freedoms must be passed on. If you only use the program yourself, not even the GPL asks for anything. "Free" is about freedom, not price: you may sell GPL software.

## Exercises

1. **Read the machine.** Which release, which code name, supported until when? How many of your packages are covered, and by whom?
2. **On paper:** which of these are LTS: 24.04, 24.10, 25.04, 26.04, 26.10? When does the standard support for 24.04 end?
3. **Where from?** Find component and pocket for `bash`, `htop` and `ubuntu-restricted-addons`.
4. **Which licence** has `bash`, `openssh-server` and `python3`? Without the web.
5. **Licences in practice.** (a) You change a GPL program and use it only in your own company. (b) You sell a router with a changed Linux kernel. (c) You put an MIT library in a closed app. (d) You offer a changed AGPL program as a web service. Who must get the source?
6. **Who do you go to?** A fault in `nautilus`; somebody behaves badly in a forum; a wish to change the default editor in Ubuntu; "how do I mount a USB stick?"

## How to solve

1. `lsb_release -a` or `/etc/os-release`; `pro security-status` counts the packages from `main` and `universe`, and says when the support ends.
2. 24.04 and 26.04: even year *and* April. The standard support for 24.04 goes to 2029: five years after April 2024.
3. `apt-cache policy htop` shows for instance `resolute/universe`. `bash` is in `main`, `htop` in `universe` or `main` depending on the release, `ubuntu-restricted-addons` in `multiverse`.
4. `/usr/share/doc/PACKAGE/copyright`. GPL 3 or newer; BSD and similar; the Python licence.
5. (a) Nobody. (b) Everybody who buys the router can ask for the kernel's source, with the changes. (c) Nobody, but the licence text must come with the app. (d) Those who use the service.
6. `ubuntu-bug nautilus` (goes to Launchpad); the Community Council, or the forum's moderators first; a proposal on Discourse, and in the end the Technical Board or the desktop team; Ask Ubuntu, or the documentation.
