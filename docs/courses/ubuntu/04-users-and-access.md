# 4. Users, rights, sudo and SSH keys (Terminal, 33%)

> **Estimate:** Read: ~25 min | Exercises: ~3.5 h | Total: ~4 h

## What this means

### Users and groups

| File | Holds |
|---|---|
| `/etc/passwd` | name, UID, GID, home, shell. Everybody can read it |
| `/etc/shadow` | the password's *hash*, and the expiry. Only root |
| `/etc/group` | groups and members |
| `/etc/skel` | what a new home gets |
| `/etc/login.defs`, `/etc/adduser.conf` | defaults |

`adduser` (Debian's, asks and makes a home) and `useradd` (the plain one, needs `-m -s /bin/bash`). **`usermod -aG group user`: without `-a` the user loses all other groups.** New groups count from the next login.

### Rights

`rwx` = 4+2+1, for owner, group and others. On a **folder**: `r` lists, `w` makes and deletes, `x` goes through. So deleting a file needs `w` on the *folder*, not on the file.

| | | |
|---|---|---|
| **setuid** `4755` | runs as the file's owner | `passwd`. Find all: `find / -perm -4000` |
| **setgid** `2775` on a folder | new files get the folder's group | shared folders |
| **sticky** `1777` | only the owner may delete their file | `/tmp` |

`umask 027` takes rights away from new files: 640, and 750 for folders.

### Passwords

- **How long they last**: `chage`, for each user, and `/etc/login.defs` for *new* users.
- **How good they must be**: the package `libpam-pwquality` and `/etc/security/pwquality.conf`. See below.
- **How many tries**: `pam_faillock` and `/etc/security/faillock.conf`.
- PAM is the queue all logins go through, in `/etc/pam.d/`. Keep a root shell open while you change something there.

**Complexity**, in `/etc/security/pwquality.conf`:

| Line | Means |
|---|---|
| `minlen = 14` | at least 14 characters |
| `minclass = 3` | at least three of the four kinds: capitals, small letters, digits, others. Which three is up to the user |
| `ucredit = -1`, `lcredit = -1`, `dcredit = -1`, `ocredit = -1` | at least one capital, one small letter, one digit, one other. **The minus is the point**: `1` instead gives a *discount* on the length for having one |
| `maxrepeat = 3` | not more than three of the same in a row |
| `difok = 4` | at least four characters that weren't in the old one |
| `enforce_for_root` | (alone, without `=`) root is stopped too. Otherwise root is only warned |

It counts from the next change of password; the old ones stay as they are. The package puts the line `pam_pwquality.so retry=3` in `/etc/pam.d/common-password` itself, so you need not touch PAM. What is written on *that line* wins over the file.

**Old passwords again** is another module. In `/etc/pam.d/common-password`, on the line after `pam_pwquality.so`: `password required pam_pwhistory.so remember=5 use_authtok`. After that `pam-auth-update` leaves the file alone, since you have changed it by hand.

### sudo

**Always `sudo visudo -f /etc/sudoers.d/NAME`.** It checks before it saves; a mistake written with an ordinary editor locks you out. No dot in the file name, or it is skipped.

```
who     where=(as whom)  [NOPASSWD:] commands, with the whole path
%web    ALL=(root)       /usr/bin/systemctl restart nginx.service, /usr/bin/journalctl -u nginx.service
```

The last line that fits decides. `sudo -l` shows what you may do, `sudo -l -U mari` what mari may.

**26.04:** `sudo` is written anew in Rust (`sudo-rs`). What is here works the same in both, but some old settings are gone.

### SSH keys

`ssh-keygen -t ed25519`, `ssh-copy-id user@host`. The private one never leaves the machine and has mode 600; the public one goes in `~/.ssh/authorized_keys` on the other side. **SSH ignores the file if others may write to it, the folder or the home.**

## Exercises

1. **Users.** Make `mari` and `ola` with homes and bash, and the group `team` with both. `ola` is also to be in `adm`.
2. **A shared folder** `/srv/team`, where everybody in `team` can make and change files, new files belong to the group, nobody can delete each other's, and others see nothing.
3. **Expiry.** `mari` must change password every 90 days, with a warning a week before, and at the next login. The account `temp1` stops on 31 January 2027.
4. **Good passwords.** At least 12 characters and three kinds, for everybody. New users: 180 days.
5. **sudo.** Members of `team` may restart `cron.service` without a password, and nothing else. Test it as `mari`.
6. **Read sudoers.** `~/ubuntu/sudoers.txt` has seven lines. What does each allow? Three of them give away the whole machine: which, and how?
7. **A key** for `mari`, with a passphrase, that gets in on this machine as `ola` without `ola`'s password. Use `ssh-agent` so that you type the passphrase once.
8. **A key that may do one thing only**: show free space.
9. **Find the danger.** All setuid programs, and all files in `/home` that everybody can write to.
10. **Lock** `ola` without deleting anything. Is a login with a key stopped too?
11. **Complexity, one of each.** At least 14 characters, with at least one capital, one small letter, one digit and one other, and never four of the same in a row, also when root sets it. Prove it: one password that fails for each rule, and one that is taken.

## How to solve

1. ```bash
   sudo adduser --disabled-password --gecos '' mari && sudo adduser --disabled-password --gecos '' ola
   sudo groupadd team && sudo usermod -aG team mari && sudo usermod -aG team,adm ola
   id mari; id ola
   ```
2. `sudo install -d -m 3770 -g team /srv/team`: 1 (sticky) + 2 (setgid) = 3. Test: `sudo -u mari touch /srv/team/a`, `sudo -u ola rm /srv/team/a` says *Operation not permitted*. For ola to *change* mari's files they must be made with `umask 002`, or use a default ACL (module 9): `sudo setfacl -d -m g:team:rwx /srv/team`.
3. `sudo chage -M 90 -W 7 -d 0 mari`, and `sudo useradd -m -s /bin/bash -e 2027-01-31 temp1`. `sudo chage -l mari` shows it.
4. `sudo apt install libpam-pwquality libpwquality-tools`, and in `/etc/security/pwquality.conf`: `minlen = 12` and `minclass = 3`. `PASS_MAX_DAYS 180` in `/etc/login.defs`, which doesn't touch those who exist. Test with `pwscore`: `echo 'short1' | pwscore`. Root can set a bad password all the same: exercise 11.
5. `sudo visudo -f /etc/sudoers.d/team`, with the line `%team ALL=(root) NOPASSWD: /usr/bin/systemctl restart cron.service`. mari was told in 3 to choose a new password, and until that is done `sudo` says *Authentication token manipulation error*: `sudo passwd mari` first. Then `sudo -u mari sudo -n systemctl restart cron.service` works, and `sudo -u mari sudo -n systemctl stop cron.service` doesn't.
6. **A** everybody in the group `admins` may do everything, with their password. **B** good: one exact command. **C** looks like everything but one; `sudo bash` and then `passwd root` goes around it, so `!` protects nothing. **D** gives everything: `:!bash` in vim is a root shell. Use `sudoedit /etc/hosts`. **E** gives everything: tar can run programs (`--checkpoint-action`) and write over any file. **F** gives everything if `web` can change that script, and it is in web's own home. **G** asks for the password every time. The three that give it away: **D, E, F** (and C is only for show).
7. ```bash
   sudo -iu mari
   ssh-keygen -t ed25519                         # with a passphrase
   cat ~/.ssh/id_ed25519.pub                     # copy; then, as yourself:
   sudo install -d -m 700 -o ola -g ola ~ola/.ssh
   sudo tee -a ~ola/.ssh/authorized_keys <<< 'ssh-ed25519 AAAA… mari@desk1'
   sudo chown ola: ~ola/.ssh/authorized_keys; sudo chmod 600 ~ola/.ssh/authorized_keys
   ```
   As mari: `eval "$(ssh-agent)"; ssh-add; ssh ola@localhost`. `ssh-copy-id` does the middle part when ola has a password. If it doesn't work: `ssh -v`, and `journalctl -u ssh` on the other side, which says for instance *bad ownership or modes*.
8. In `authorized_keys`, before the key: `restrict,command="/usr/bin/df -h" ssh-ed25519 AAAA…`.
9. `sudo find / -xdev -perm -4000 -type f` and `sudo find /home -xdev -perm -o+w ! -type l`.
10. `sudo usermod -L ola` locks only the *password* (a `!` before the hash in shadow); the key still works. `sudo usermod -L -e 1 ola` stops both, and `-U -e ''` opens again. (An account without a password can't be unlocked with `-U`: then `-e ''` is enough.)
11. ```bash
    sudo cp /etc/security/pwquality.conf{,.before}
    sudoedit /etc/security/pwquality.conf
    ```
    ```
    minlen = 14
    minclass = 3
    ucredit = -1
    lcredit = -1
    dcredit = -1
    ocredit = -1
    maxrepeat = 3
    enforce_for_root
    ```
    ```bash
    for p in 'Ab1-short' 'no-capitals-1234' 'NO-SMALL-ONES-123' 'NoDigitsHere-abc' 'NoOthers12345xyz' 'Aaaaa-1234567xyz' 'Blue-Kettle-1138'; do
        printf '%-20s ' "$p"; echo "$p" | pwscore 2>&1 | tail -1
    done
    ```
    The first six say why not, each for its own rule. The last gets a number: 0 is just good enough, 100 is best.

    Then for real: `sudo -iu mari` and `passwd`, which asks three times and gives up. And as root, `sudo passwd mari` with `short1`: refused, because of `enforce_for_root`. (Don't use the one from the list: now it is written down.) In exercise 4 you wrote `minlen = 12`: change that line, don't add another.
