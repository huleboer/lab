# 8. Packages: deb, snap and updates (Desktop, 28%)

> **Estimate:** Read: ~20 min | Exercises: ~2 h | Total: ~2.5 h

The heaviest part of the desktop exam. Do all of it.

## What this means

### deb or snap?

| | deb | snap |
|---|---|---|
| Comes from | package sources (`/etc/apt/`) | the Snap Store, one place |
| Needs | other packages, shared by all | brings nearly everything itself |
| Updates | when you or `unattended-upgrades` do it | **by itself**, up to four times a day; the old version is kept |
| May do | whatever it likes: installed as root | what its *interfaces* allow (strict confinement); `--classic` has no fence |
| Goes back | hard | `snap revert` |
| Lives in | `/usr`, `/etc` | `/snap/NAME`, data in `~/snap/NAME` |

Firefox and Thunderbird are snaps on Ubuntu, and the deb with the same name only installs the snap.

### The tools

| Do | apt | snap |
|---|---|---|
| Search, describe | `apt search`, `apt show` | `snap find`, `snap info` |
| Install, take away | `apt install`, `remove` (keeps settings), `purge` | `snap install`, `remove` (`--purge`) |
| What do I have? | `apt list --installed`, `dpkg -l` | `snap list` |
| What is new? | `apt update`, `apt list --upgradable` | `snap refresh --list` |
| Update | `apt upgrade`, `apt full-upgrade` | `snap refresh` |
| Hold | `apt-mark hold` | `snap refresh --hold=48h NAME` |
| Choose the version | `apt install NAME=VERSION` | `--channel=latest/edge` |

- **`apt upgrade`** never takes away a package. **`full-upgrade`** (in `apt-get`: `dist-upgrade`) may. `apt-get upgrade` doesn't even install new ones. For scripts, use `apt-get`: its output doesn't change.
- **`dpkg`** knows one file at a time, and no sources: `dpkg -i FILE.deb`, `-l`, `-L PACKAGE` (its files), `-S /path` (whose file is this?), `--configure -a` (finish what was cut off). `apt install ./FILE.deb` fetches what it needs too.
- **Synaptic** is graphical, with search and *pinning*. **Aptitude** runs in the terminal, and suggests several ways out of a conflict. Neither is installed to begin with.

### Sources

Since 24.04 in **deb822 form**: `/etc/apt/sources.list.d/ubuntu.sources`. Your own goes in a file beside it:

```
Types: deb
URIs: https://download.example.com/apt
Suites: resolute
Components: main
Signed-By: /etc/apt/keyrings/example.asc
```

**A source from outside may replace any package on your machine, as root.** Give it a key of its own with `Signed-By`; `apt-key` is gone. A PPA (`add-apt-repository ppa:owner/name`) is somebody's own source on Launchpad: nobody has checked it. `apt-cache policy PACKAGE` shows which source wins, and `/etc/apt/preferences.d/` changes it.

### Updates by themselves

`unattended-upgrades` takes the *security* updates every day. `/etc/apt/apt.conf.d/20auto-upgrades` switches it on, `50unattended-upgrades` says what it may take, and whether it may reboot. Log: `/var/log/unattended-upgrades/`.

## Exercises

1. **Describe.** What is `ncdu`, how large is it, who looks after it and what does it need? Before you install it.
2. **Whose?** Which package owns `/usr/bin/ssh`? Which *would* give you `/usr/bin/ifconfig`? Which files came with `cron`?
3. **deb and snap.** Install `hello` as both. Which one runs when you type `hello`, and how do you run the other?
4. **From one to the other.** Take away the deb and keep the snap. Then the other way round, settings and data gone too.
5. **A snap's life.** Look at the channels of `hello`, move to another, go back with `revert`, and see what a snap may do with `snap connections firefox`.
6. **A new source.** Add one from outside with its own key, for example [Docker's](https://docs.docker.com/engine/install/ubuntu/) in deb822 form. Show that a package comes from there. Take it all away again.
7. **A single file.** `apt download hello`, look inside without installing, then install it with `dpkg`.
8. **Hold** `hello`. What does `apt upgrade` say about it? List what is held, and let go.
9. **By itself.** Let `unattended-upgrades` take ordinary updates too, and reboot at 04:00 if needed. Do a dry run.
10. **Synaptic and Aptitude.** Install both. Find in Synaptic all packages that are installed but no longer in any source. Do the same in the terminal.
11. **Repair.** `sudo ~/ubuntu/break.sh 3`.

## How to solve

1. `apt show ncdu`: *Description*, *Installed-Size*, *Maintainer*, *Depends*, and *APT-Sources* with the component.
2. `dpkg -S /usr/bin/ssh` (openssh-client). Not installed: `sudo apt install apt-file && sudo apt-file update && apt-file search -x '/ifconfig$'` says `net-tools`. `dpkg -L cron`.
3. `sudo apt install hello; sudo snap install hello; type -a hello`. `/usr/bin` comes before `/snap/bin` in `PATH`; the other one is `/snap/bin/hello` or `snap run hello`.
4. `sudo apt purge hello && hash -r && hello`. The other way: `sudo snap remove --purge hello && sudo apt install hello`. Without `--purge`, snap keeps a copy of the data for a month: `snap saved`.
5. `snap info hello` shows the channels; `sudo snap refresh hello --channel=latest/beta` (or one that exists), `sudo snap revert hello`, `snap list --all hello` shows both versions.
6. Fetch the key to `/etc/apt/keyrings/docker.asc`, the source as above with `URIs: https://download.docker.com/linux/ubuntu` and `Components: stable`. `sudo apt update && apt-cache policy docker-ce`. Away: delete both files, `sudo apt update`.
7. `dpkg -c hello_*.deb` (the files), `dpkg -I hello_*.deb` (the description), `sudo dpkg -i hello_*.deb`. If something is missing, `sudo apt -f install` gets it.
8. `sudo apt-mark hold hello`, `apt-mark showhold`, `sudo apt-mark unhold hello`. If there is something new, it says *kept back*.
9. In `/etc/apt/apt.conf.d/50unattended-upgrades`, take away `//` before `"${distro_id}:${distro_codename}-updates";`, and set `Unattended-Upgrade::Automatic-Reboot "true";` and `…Automatic-Reboot-Time "04:00";`. `sudo unattended-upgrade --dry-run --debug`. Better: put your own settings in a file `52local`, so that an upgrade doesn't ask about it.
10. `sudo apt install synaptic aptitude`. Synaptic: *Status → Installed (local or obsolete)*. In the terminal: `aptitude search '?obsolete'` or `apt list '~o'`.
11. `apt-cache policy hello` shows priority -1 for everything: *Candidate: (none)*. Something in `/etc/apt/preferences.d/` does that: `grep -r . /etc/apt/preferences.d/`. Delete `99-shop`, `sudo apt update`.
