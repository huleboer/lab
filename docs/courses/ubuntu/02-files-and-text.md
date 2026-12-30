# 2. Files, searching and pipes (Terminal, 34%)

> **Estimate:** Read: ~20 min | Exercises: ~2 h | Total: ~2.5 h

## What this means

### Around the filesystem

| Where | What |
|---|---|
| `/etc` | settings, as text |
| `/var` | what grows: logs, databases, mail |
| `/usr` | programs; `/usr/local` is yours, not the package system's |
| `/proc`, `/sys` | the kernel, dressed as files |
| `/run` | since the last boot |
| `/srv`, `/opt` | what you serve; programs from outside |

`ls -lah`, `stat FILE`, `file FILE`, `du -sh *`, `df -h`, `readlink -f`. A **hard link** is one more name for the same content (same filesystem, not for folders); a **symbolic link** is a signpost that can point at nothing.

### Finding

```bash
find /var/log -name '*.log' -size +1M -mtime -7       # name, size, changed in the last week
find /home -user mari -type f -exec chmod o-r {} +    # and do something with them
grep -rin 'error' /etc/ssh                            # in the content: folders, any case, line number
locate, which, type                                   # by index; in PATH; what the shell really runs
```

### Regular expressions

| | | | |
|---|---|---|---|
| `.` | any character | `^` `$` | start and end of the line |
| `*` | none or more of the one before | `[abc]` `[^0-9]` | one of these; none of these |
| `+` `?` `{2,4}` | one or more; none or one; 2–4 | `(a\|b)` | a or b |

The last row needs `grep -E`. **Always put the pattern in single quotes**, or the shell eats it. And `*` in the shell (`*.log`) is something else than `*` in a regular expression.

### Pipes and redirection

| | |
|---|---|
| `>` `>>` | write over; add at the end |
| `2>` | the error messages |
| `> all.txt 2>&1` or `&> all.txt` | both. **The order matters**: `2>&1 > all.txt` leaves the errors on the screen |
| `<` | read from a file |
| `\|` | the output into the next one; `\|&` with the errors |
| `tee FILE` | both to file and screen; `sudo tee` when the file is root's |

The workhorses: `sort`, `uniq -c`, `cut -d: -f1`, `awk '{print $1}'`, `sed 's/a/b/g'`, `head`, `tail -f`, `wc -l`, `tr`, `diff -u`, `xargs`.

## Exercises

In `~/ubuntu`: `access.log` is from a web server.

1. **Around.** Make `~/work/a/b/c` in one command, copy `/etc/hosts` there, rename it, make a symbolic and a hard link to it, and delete the original. Which link still works?
2. **Search.** Find all files under `/etc` changed in the last day, without error messages on the screen. Find the three largest files under `/var`.
3. **Regular expressions** on `access.log`: lines with status 500; lines from `192.0.2.` followed by one or two digits; lines that are *not* for `/`; how many between 08:00 and 08:59.
4. **Who is it?** The five addresses with the most calls, with counts. Which one is up to no good, and how do you see that?
5. **Compare** `app.old.conf` and `app.new.conf`. What has changed? Make a patch file, and use it on a copy of the old one.
6. **Change** `log_level` from `debug` to `info` in the new one with `sed`, with a backup copy. Then write all the settings' names, sorted, without the comment.
7. **Redirect.** Run `ls /etc/hosts /nothing` so that the answer goes to `ok.txt` and the error to `err.txt`. Then both to `all.txt`.
8. **Root's file.** `sudo echo hello > /etc/motd-test` fails. Why, and what do you write instead?

## How to solve

1. ```bash
   mkdir -p ~/work/a/b/c && cd ~/work/a/b/c
   cp /etc/hosts . && mv hosts names
   ln -s names soft && ln names hard && rm names
   cat hard; cat soft
   ```
   `hard` works: the content lives until the last name is gone. `soft` points at nothing.
2. `sudo find /etc -type f -mtime -1 2>/dev/null` and `sudo find /var -type f -printf '%s %p\n' | sort -rn | head -3`.
3. ```bash
   grep '" 500 ' access.log
   grep -E '^192\.0\.2\.[0-9]{1,2} ' access.log
   grep -v '"GET / HTTP' access.log
   grep -c '2026:08:' access.log
   ```
   Without a backslash, `.` means *any character*. The answers for the first and last: 26 and 60.
4. `awk '{print $1}' access.log | sort | uniq -c | sort -rn | head -5`. `uniq` only sees lines beside each other, so `sort` first. `203.0.113.66` asks for `/.env`, `/admin` and `/wp-login.php` and gets 403 and 404: `grep '^203.0.113.66' access.log | awk '{print $7, $9}' | sort | uniq -c`.
5. `diff -u app.old.conf app.new.conf > app.patch`: workers, log level, and a timeout that went from 30 to 3, which is probably a slip. `cp app.old.conf copy.conf && patch copy.conf app.patch`.
6. `sed -i.bak 's/^log_level = debug$/log_level = info/' app.new.conf`, and `grep -v '^#' app.new.conf | cut -d' ' -f1 | sort`.
7. `ls /etc/hosts /nothing > ok.txt 2> err.txt` and `ls /etc/hosts /nothing > all.txt 2>&1`.
8. Your own shell opens the file before `sudo` starts, and it isn't root. `echo hello | sudo tee /etc/motd-test`. (Delete it afterwards.)
