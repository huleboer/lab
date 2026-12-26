# Keeping track, and remembering

Three tools that work together on the [courses](courses/) and the [certification guides](certs/):

| Tool | For | |
|---|---|---|
| **`course`** (in this repo) | what you have read, done, and passed in the lab | in the terminal |
| **[Obsidian](https://obsidian.md/download)** | reading the texts, ticking, your own notes | free app |
| **[Anki](https://apps.ankiweb.net/)** | remembering it until the exam | free on Linux, Windows, Mac and Android; the iPhone app costs money |

You can use only the first. The other two are worth it when you read a lot (Obsidian), or have a date for an exam (Anki).

## Start

The progress lives in **a folder of its own, best a private git repo**, never in this one (it is public). `course` refuses this repo, and refuses to push to a GitHub repo that is public (when `gh` is installed).

```
./setup.sh                                  # puts 'course' in ~/bin
course init ~/src/study                     # new folder with git in it
gh repo create study --private --source ~/src/study --remote origin
course sync                                 # commit, pull, push: your backup
```

On the next machine: `course init ~/src/study git@github.com:YOU/study.git`. If you tick on both, `course sync` puts it together exercise by exercise. (A plain `git pull` merges by line, and may give a conflict: use `course sync`.)

## Every day

```
course                          # overview: how far, days to the exam, what is next
course next containers
course open containers 6        # read it here, or in Obsidian
course read containers 6
course done containers 6.4 -m "ufw does not stop Docker"
course check containers         # runs the verify script in the lab; what passes once stays ticked
course exam cka 2027-03-01      # sorts by date, and counts down
course sync
```

`course list` shows everything there is, and `course -h` all commands. New courses and guides appear by themselves: the exercises are read from the text. When exercises get new numbers, the ticks follow the title.

What is stored is Markdown, `progress/containers.md`:

```
## 6. Networking
- [x] **6** Read ✅ 2026-12-26
- [x] **6.4** The firewall ✅ 2026-12-26
  - 2026-12-26: ufw does not stop Docker
```

Tick by hand if you like, write under an exercise (indented), or add your own headings: `course` keeps it, and fills in the date.

## Reading in Obsidian

*Open folder as vault*, and choose the folder from `course init`. There you have:

- **`Home.md`**: the overview, made by `course`. Don't write in it.
- **`progress/`**: one file per course, with tick boxes, and a link to each text.
- **`lab/`**: a copy of this repo's `docs`, renewed every time you run `course`. It is **read-only**, so that you don't lose what you write there: change the text in the repo, and keep notes in files of your own.
- **Your own notes**, anywhere else, such as `notes/networking.md`. Link to a course page by writing `[[06-networking`.

`lab/` is a copy and not a link, because [Obsidian advises against links out of the vault](https://obsidian.md/help/symlinks). It isn't in git, so it isn't on GitHub or the phone.

Settings that help: *Editor > Default view for new tabs: Reading view* (tick boxes work there too). Command blocks have a copy button. No plugins are needed; with the community plugin *Tasks*, the ✅ dates are understood, and you can list what you did last week.

## Remembering with Anki

Anki shows a card just before you would forget it. That beats reading again, but only if you **start early**: some weeks before the exam, ten minutes a day.

```
course anki cka lfcs            # or 'all', or nothing: those you have started
```

The file is `anki/cards.txt` in your folder. In Anki: *File > Import*. Each course and certification becomes a deck (`Certs::cka`). Front: an exercise. Back: its solution. Import again after the texts have changed: cards are updated, and your history is kept. (In another language than English the note type isn't called *Basic*: choose it in the import window.)

- **Say or type the answer before you turn the card.** For a hands-on exam, do it in the lab if you can't say it.
- **Not all guides give cards.** Only exercises with a written solution do. Guides that are mostly work in a web page give few or none; `course list` shows how many.
- **Make your own from what you got wrong.** Those are the best cards. Write them in `cards/cka.md` in your folder, and they come along next time:

  ```
  - Which flag shows the log of the container that crashed?
    - `kubectl logs POD --previous`
  ```

### Before the exam

| When | What |
|---|---|
| **From 6 weeks** | `course exam cka DATE`. Import the deck. 5 to 10 new cards a day |
| **From 2 weeks** | No new cards. Do the exercises again on a fresh lab (`mklab down`, `mklab up`), with a clock. What you miss becomes a card of your own |
| **The last 2 days** | *Tools > Create Filtered Deck* with the search `deck:Certs::cka`: all cards, whether they are due or not. Delete the filtered deck afterwards (the cards go home) |
| **The same day** | Only your own cards. Then stop |

A pass on cards isn't a pass on a hands-on exam. The lab decides whether you can do it; the cards make you fast.

## What is tested

On 2026-12-26: `course` with two machines and a git server, and the import in Anki 26.11's own library (529 cards, a second import, a changed card). Not tried: Obsidian itself, and the windows in Anki.
