# CLI reference: every flag and command

For looking things up. To *learn* them, start with [module 4b](04b-cli-mastery.md): about twenty matter every day.

Collected on 2026-12-26 from the programs' own `--help` in the lab and the vendors' command lists:
[Claude Code](https://code.claude.com/docs/en/commands) 2.1.352, [Codex](https://learn.chatgpt.com/docs/developer-commands) 0.180.0,
[Copilot CLI](https://docs.github.com/en/copilot/reference/copilot-cli-reference/cli-command-reference) 1.0.129 and
[Antigravity CLI](https://antigravity.google/docs/cli/reference/) 1.6.4. These programs change every week: your version's
`--help`, and `/` in the program, are right when this page isn't. Some commands need a certain plan, or show up only when they apply.

**★** = learn this one.

- [Claude Code](#claude-code) · [Codex](#codex) · [Copilot CLI](#copilot-cli) · [Antigravity CLI](#antigravity-cli)

## Claude Code

### Starting it: flags

| Flag | What it does |
|---|---|
| **Sessions** | |
| ★ `-c`, `--continue` | the last conversation in this folder |
| ★ `-r`, `--resume [id\|name]` | an earlier one, or pick from a list |
| `--fork-session` | with the two above: continue in a copy |
| `--from-pr [nr]` | the session that belongs to a pull request |
| ★ `-n`, `--name` | name the session, so that you find it again |
| `--session-id <uuid>` | decide the ID yourself (scripts) |
| `--no-session-persistence` | don't save (`-p`) |
| `--allow-account-switch` | resume with another login than it began with (`-p`) |
| **Where it works** | |
| ★ `--add-dir <dir>` | one more folder |
| ★ `-w`, `--worktree [name]` | in a git worktree of its own; `--tmux` puts that in tmux |
| ★ `--bg`, `--background` | start in the background and give the shell back |
| ★ `--remote-control [name]`, `--rc` | steer it from the phone or browser as well; `--remote-control-session-name-prefix` for the automatic names |
| `--cloud [task]` | a session on Anthropic's machines (`--remote` is the old name); `--environment <id>` for your own hosted ones |
| `--teleport [id]` | bring a cloud session down here |
| `--desktop`, `--ide` | open in the desktop app; connect to the editor |
| **Model** | |
| ★ `--model` | `opus`, `sonnet`, … or a full name |
| ★ `--effort` | `low`, `medium`, `high`, `xhigh`, `max` |
| `--fallback-model` | when the first is busy |
| `--betas` | beta headers (API key) |
| **What it may do** | |
| ★ `--permission-mode` | `plan`, `manual`, `acceptEdits`, `auto`, `dontAsk`, `bypassPermissions` |
| ★ `--allowedTools`, `--disallowedTools` | rules such as `"Bash(git diff *)"` |
| ★ `--tools` | which tools exist at all; `""` is none |
| `--restricted` | no commands and no web, only files in the folder, ignores the project's settings |
| `--permission-prompts host\|none`, `--permission-prompt-tool` | who answers when nobody is there (`-p`) |
| `--dangerously-skip-permissions` | no brakes: only in a sandbox. `--allow-dangerously-skip-permissions` only makes it selectable |
| **What it knows** | |
| ★ `--append-system-prompt`, `…-file` | add to the system prompt |
| `--system-prompt`, `…-file` | replace it. You lose what makes it good at code |
| `--append-subagent-system-prompt`, `…-file` | add to every subagent's |
| `--system-prompt-snapshot`, `--exclude-dynamic-system-prompt-sections` | caching details |
| `--agent`, `--agents` | run as a custom agent; define some in JSON |
| `--mcp-config`, ★ `--strict-mcp-config` | MCP servers from a file; *only* those |
| `--settings`, `--setting-sources` | extra settings; which of user, project, local to read |
| `--plugin-dir`, `--plugin-url` | try a plugin for this session |
| `--file` | download files at the start |
| `--autocompact` | when to shorten by itself |
| `--channels`, `--dangerously-load-development-channels` | messages in from MCP servers (preview) |
| `--chrome`, `--no-chrome` | the browser extension (module 13) |
| `--disable-slash-commands` | no skills or commands |
| **Scripts** (with `-p`) | |
| ★ `-p`, `--print` | answer and exit |
| ★ `--output-format` | `text`, `json`, `stream-json` |
| ★ `--json-schema` | the answer in a fixed form |
| ★ `--max-budget-usd`, `--max-turns` | brakes on money and rounds |
| ★ `--bare` | skip hooks, plugins, memory, CLAUDE.md. Fast and the same everywhere; needs an API key |
| `--input-format`, `--replay-user-messages`, `--include-partial-messages`, `--include-hook-events`, `--forward-subagent-text`, `--prompt-suggestions` | for programs that talk to it in a stream |
| `--init`, `--init-only`, `--maintenance` | run the `Setup` hooks |
| **Trouble and looks** | |
| ★ `--safe-mode` | without any of your own set-up: is it me or the program? |
| ★ `-d`, `--debug [hooks,mcp]`, `--debug-file` | see what happens |
| `--verbose`, `--ax-screen-reader`, `--brief`, `--teammate-mode` | how things are shown |
| `-h`, `-v` | help, version |

### Subcommands (`claude …`)

| Command | What it does |
|---|---|
| ★ `agents` | all background sessions in one view; `--json` for scripts |
| ★ `attach`, `logs`, `stop` (`kill`), `rm`, `respawn` | open, read, stop, remove, restart one of them |
| ★ `mcp` | `add`, `add-json`, `add-from-claude-desktop`, `list`, `get`, `login`, `logout`, `remove`, `reset-project-choices`, `serve` |
| `plugin` | `install`, `list`, `details`, `enable`, `disable`, `update`, `uninstall`, `marketplace`, `init`, `validate`, `eval`, … |
| ★ `remote-control` (`rc`) | a server that takes sessions from the phone or browser |
| `auth`, `setup-token` | `login`, `logout`, `status`; a long-lived token for CI |
| ★ `doctor` | check the installation |
| `auto-mode` | show or reset the rules of auto mode |
| `import` | take over the set-up from another agent |
| `ultrareview` | the big review in the cloud (costs extra) |
| `purge` | delete a project's local history |
| `update`, `install`, `accept-program`, `gateway` | upkeep; company gateway |

### In the session: `/` commands

| Command | What it does |
|---|---|
| **Context and history** | |
| ★ `/clear` | empty context: new task |
| ★ `/compact [what to keep]` | shorten the conversation; `/autocompact` sets when |
| ★ `/context` | what fills it |
| ★ `/rewind` (`/undo`, `/checkpoint`) | back in the conversation, the files, or both |
| ★ `/resume`, `/rename` | earlier sessions; name this one |
| `/branch`, `/fork` | try another way in a copy: you move there / the copy runs in the background |
| ★ `/btw` | a side question that doesn't stay in the context |
| `/recap`, `/export`, `/copy` | one-line summary; save as text; copy the answer |
| `/memory`, ★ `/init` | the CLAUDE.md files and automatic memory; make a first one |
| `/add-dir`, `/cd` | one more folder; move |
| **Doing the work** | |
| ★ `/plan` | plan first |
| ★ `/goal <condition>` | keep going until it is met |
| `/loop [interval] <prompt>` | repeat while the session is open |
| `/schedule` | a scheduled job in the cloud |
| ★ `/diff` | what is changed |
| ★ `/code-review` (`/review`, `/ship:review`) | find bugs; with a level, `--fix` or `--comment` |
| `/ultrareview`, `/security-review`, ★ `/simplify` | bigger, for security, tidy up |
| `/run`, `/verify`, `/run-skill-generator` | start the program and see that the change works; teach it how |
| `/batch`, `/subtask`, `/deep-research` | split a big change; a helper with the same context; research with sources |
| `/ship`, `/steward`, `/autofix-pr`, `/install-github-app` | commit to pull request; watch it; the same in the cloud; GitHub Actions |
| `/debug` | search the session's own log |
| **Background and other machines** | |
| ★ `/background`, `/tasks` (`/bashes`), `/stop` | send this to the background; what runs; stop it |
| `/list-agents`, `/workflows`, `/workflow-authoring` | who can be messaged; workflows |
| ★ `/remote-control` (`/rc`) | on the phone from here on |
| `/teleport` (`/tp`), `/remote-env`, `/web-setup` | cloud sessions |
| `/desktop`, `/mobile`, `/ide`, `/chrome`, `/claude-in-chrome` | other surfaces |
| **Setting it up** | |
| ★ `/permissions`, `/fewer-permission-prompts`, `/auto-mode-setup` | rules; suggest some from your history; describe your environment |
| ★ `/sandbox` | the sandbox (module 8) |
| ★ `/hooks` | see the hooks |
| ★ `/mcp`, ★ `/skills`, `/reload-skills`, `/skill-doctor` | servers; skills; read again; what they cost |
| `/agents`, `/plugin`, `/reload-plugins`, `/plugin-authoring` | custom agents; plugins |
| ★ `/model`, ★ `/effort`, `/fast`, `/advisor` | model and depth (`/advisor` is on its way out) |
| ★ `/config`, `/update-config`, `/import` | settings, by menu or in words; from another tool |
| `/statusline`, `/output-style`, `/theme`, `/color`, `/keybindings`, `/tui`, `/focus`, `/scroll-speed`, `/terminal-setup`, `/voice` | looks and input |
| **Account and trouble** | |
| ★ `/usage` (`/cost`, `/stats`), `/usage-credits`, `/rate-limit-options` | use and limits |
| `/insights`, `/powerup`, `/team-onboarding` | report on how you work; lessons; a guide for colleagues |
| ★ `/doctor`, `/status`, `/notifications` | health; state |
| `/help`, `/changelog` (`/release-notes`), `/feedback`, `/bug`, `/heapdump`, `/restart`, `/exit` (`/quit`) | |
| `/login`, `/logout`, `/upgrade`, `/privacy-settings`, `/passes`, `/project`, `/tags`, `/access` | account and company |
| **Special** | |
| `/claude-api`, `/setup-bedrock`, `/setup-vertex`, `/claude-approvals`, `/eval-builder`, `/install-slack-app` | building on Claude; companies |
| `/artifacts`, `/artifact-capabilities`, `/artifact-diagramming`, `/dataviz`, `/design`, `/design-sync`, `/slides`, `/whiteboard`, `/motion`, `/big-bets` | pages, pictures, presentations |
| `/buddy`, `/radio`, `/stickers` | for fun |

Gone, but still in old guides: `/vim` (now in `/config`), `/pr-comments`, `/ultraplan`, `/design-login`.

### Keys

| Key | |
|---|---|
| ★ `Shift+Tab` | next permission mode |
| ★ `Esc` / `Esc Esc` | stop / rewind (or empty the text field) |
| ★ `Ctrl+B` | the running command to the background |
| ★ `Ctrl+O` | see everything it did |
| `Ctrl+Enter` | send what is queued, now |
| ★ `Ctrl+G` | write the prompt in your editor |
| `Ctrl+R` / `Ctrl+S` | search earlier prompts / put a draft aside |
| `Ctrl+V` | paste a picture |
| `Ctrl+T` | the to-do list |
| `Alt+P`, `Alt+T`, `Alt+O` | model, thinking, fast mode |
| `Shift+Up/Down` | effort |
| `Ctrl+X Ctrl+K` twice | stop all background agents |
| `Ctrl+C`, `Ctrl+D`, `Ctrl+Z`, `Ctrl+L` | stop, leave, suspend (`fg`), redraw |
| ★ first in the line: `!` `@` `/` `?` | shell command, file, command, help |

## Codex

### Starting it: flags

| Flag | What it does |
|---|---|
| ★ `-m`, `--model` | model |
| ★ `-s`, `--sandbox` | `read-only`, `workspace-write`, `danger-full-access` |
| ★ `-a`, `--ask-for-approval` | `on-request` or `never` |
| `--approve-for-me` | a second model answers the questions, inside the sandbox |
| `--dangerously-bypass-approvals-and-sandbox` (`--yolo`) | no brakes |
| `--dangerously-bypass-hook-trust` | run hooks you haven't approved. For automation only |
| ★ `-C`, `--cd`; ★ `--add-dir`; ★ `--worktree` | where it works |
| ★ `-p`, `--profile <name>` | a set of settings, from `~/.codex/<name>.config.toml`. *Not* "print" |
| `-c key=value` | override one setting (being phased out) |
| `--enable`, `--disable` | feature switches; `--strict-config` stops on unknown settings |
| ★ `-i`, `--image` | attach a picture |
| `--search` | live web search |
| `--oss`, `--local-provider` | a local model (module 9) |
| `--cloud`, `--env` | in Codex cloud |
| `--remote`, `--remote-auth-token-env`, `--no-daemon` | connect to another Codex server; run without the shared one |
| `--no-alt-screen` | keep the terminal's own scrolling |

### Subcommands (`codex …`)

| Command | What it does |
|---|---|
| ★ `exec` (`e`) | without dialogue; also `exec resume`, `exec fork`, `exec review` |
| ★ `review` | review, without dialogue |
| ★ `resume`, `fork` | continue or copy a session; `--last` |
| `agents`, `queue` | overview of sessions; send a message to one |
| `archive`, `unarchive`, `delete` | tidy up |
| ★ `mcp`, `plugin` | servers, plugins |
| `remote-control` | `start`, `stop`, `pair` (experimental) |
| ★ `sandbox` | run *your own* command in Codex's sandbox (module 8) |
| `login`, `logout`, ★ `doctor`, `update`, `completion`, `features` | upkeep |
| `app-server`, `exec-server`, `mcp-server`, `execpolicy`, `debug`, `migrate-rollouts`, `migrate-nfs-db`, `app` | for developers and special cases |

Extra flags for `codex exec`:

| Flag | What it does |
|---|---|
| ★ `--json` | events, one JSON object per line |
| ★ `-o`, `--output-last-message <file>` | only the answer, in a file |
| ★ `--output-schema <file>` | the answer in a fixed form |
| `--ephemeral` | save nothing |
| `--effort`, `--verbosity`, `--reasoning-summary`, `--service-tier` | depth, length, speed |
| `--web-search` | `disabled`, `cached`, `indexed`, `live` |
| `--subagents`, `--no-subagents`; `--read-memories`, `--no-read-memories` | on or off |
| `--approvals-reviewer` | who answers: `user` or `auto-review` |
| `--skip-git-repo-check`, `--trust` | outside git; trust the project *for good* |
| `--ignore-user-config`, `--ignore-rules` | the same on every machine |
| `--thread-source`, `--cyber-access-program`, `--color` | special |

### In the session: `/` commands

| Command | What it does |
|---|---|
| ★ `/new`, `/clear` | fresh start |
| ★ `/compact`, `/recap` | shorten; summarize without shortening |
| ★ `/status`, `/usage` | model, rights, context; use of the plan |
| ★ `/resume`, `/fork`, `/rename`, `/archive`, `/delete`, `/export` | sessions |
| ★ `/plan`, ★ `/goal` | plan first; keep going to a goal |
| ★ `/review`, ★ `/diff` | review; what is changed |
| `/side` (`/btw`) | a side question |
| ★ `/permissions`, `/approve` | what it may do; let one refused action through |
| ★ `/model`, `/fast` | model and effort; speed |
| ★ `/init`, `/memories`, `/skills`, ★ `/hooks`, ★ `/mcp`, `/apps`, `/plugins`, `/import` | set-up |
| `/agents`, `/subagents`, `/ps`, `/stop` | who works; background commands |
| `/worktree`, `/cd`, `/pwd` (`/cwd`), `/mention`, `/ide` | place and context |
| `/presets` | your own saved prompts |
| `/app`, `/daemon`, `/voice` | desktop app; background server; speech |
| `/config`, `/keymap`, `/vim`, `/statusline`, `/title`, `/theme`, `/tui`, `/raw`, `/pets` (`/pet`) | looks and input |
| `/copy`, `/feedback`, `/debug-config`, `/warnings`, `/experimental`, `/logout`, `/exit` (`/quit`) | |
| `/setup-default-sandbox`, `/daybreak` | Windows; special access |

**Keys:** ★ `Tab` queues for the next turn, ★ `Enter` steers the turn that is running, `Esc Esc` edits your last message (and copies the
session from there), `Ctrl+R` searches, `Ctrl+O` copies the answer, `!` shell, `@` file.

## Copilot CLI

### Starting it: flags

| Flag | What it does |
|---|---|
| ★ `-p`, `--prompt` | answer and exit |
| ★ `-i`, `--interactive` | start with this prompt, and stay |
| ★ `--continue`, `-r`, `--resume`, `--session-id`, `--connect` | earlier and remote sessions |
| ★ `-n`, `--name` | name it |
| ★ `--plan`, `--autopilot`, `--mode` | the mode to start in; `--max-autopilot-continues` is a brake |
| ★ `--model`, `--reasoning-effort`, `--context`, `--auto-tier` | model, depth, size of the context |
| ★ `--allow-tool`, `--deny-tool` | rules: `'shell(git status)'`, `'write(.env)'`. Deny wins for matching requests, even over `--yolo` |
| `--available-tools`, `--excluded-tools` | which tools exist at all |
| `--allow-url`, `--deny-url` | web addresses |
| `--allow-all-tools`, `--allow-all-paths`, `--allow-all-urls`; all three: `--allow-all`, `--yolo` | no brakes |
| ★ `--sandbox` | commands in the sandbox |
| `--assisted-approval` | a second model judges (with `-p`) |
| ★ `-C`, `--add-dir`, `--disallow-temp-dir`, `--trust-folder` | where it works |
| ★ `--max-ai-credits` | brake on money |
| ★ `-s`, `--silent`; `--output-format`; `--stream`; `--no-color`; `--no-ask-user` | for scripts |
| `--decision`, `--choice` | a yes/no or multiple-choice answer, without an agent |
| `--attachment`, `--share`, `--share-gist`, `--usage-output-file` | files in; the log and the use out |
| `--secret-env-vars` | hide variables from the commands |
| `--agent`, `--fleet` | custom agent; several in parallel |
| `--additional-mcp-config`, `--enable-mcp-server`, `--disable-mcp-server`, `--disable-builtin-mcps`, `--add-github-mcp-tool`, `--add-github-mcp-toolset`, `--enable-all-github-mcp-tools`, `--mcp-github-auth`, `--allow-all-mcp-server-instructions` | MCP |
| ★ `--no-custom-instructions`, `--enable-memory`, `--plugin-dir`, `--dynamic-retrieval` | what it knows |
| `--sync-session`, `--disable-client-telemetry` | what is sent to GitHub |
| `--acp`, `--extension-preload`, `--extension-sdk-path`, `--blind`, `--bash-env`, `--no-bash-env` | special |
| `--experimental`, `--no-experimental`, `--no-auto-update`, `--log-dir`, `--log-level`, `--banner`, `--mouse`, `--no-mouse`, `--screen-reader`, `--no-eager-powershell-resolution` | the program itself |

Subcommands: ★ `init`, ★ `mcp`, `skill`, `plugin`, `instruction` (which files are read), `memories`, `sessions`, `workflow`, `lsp`, `sandbox`,
`config`, `login`, `app`, `update`, `version`, `completion`, and ★ `help <topic>`: the best built-in manual of the four. Try `copilot help hooks`,
`permissions`, `sandbox`, `billing`, `sessions`, `input`, `environment`.

### In the session: `/` commands

| Command | What it does |
|---|---|
| ★ `/clear`, `/new` | drop this one, or begin another |
| ★ `/compact`, ★ `/context`, ★ `/usage`, `/limits` | context and cost |
| ★ `/resume`, `/session`, `/rename`, `/fork`, `/share`, `/chronicle`, `/search` | sessions and history |
| ★ `/rewind` | back, with or without the files |
| ★ `/plan`, ★ `/autopilot`, `/fleet` | plan first; continue alone; several at once |
| `/delegate` | hand over to GitHub: it makes a pull request |
| `/after`, `/every` | later, or again and again, in this session |
| ★ `/diff`, ★ `/review`, `/security-review`, `/rubber-duck`, `/pr` | look over; a second opinion; pull requests |
| `/ask`, `/research`, `/refine` | side question; research; improve your prompt |
| ★ `/permissions`, `/allow-all`, `/reset-allowed-tools`, ★ `/sandbox` | what it may do |
| `/add-dir`, `/list-dirs`, `/remove-dir`, `/cwd`, `/worktree`, `/move` | folders and worktrees |
| ★ `/model`, `/agent`, `/subagents`, `/tasks` | model, agents, what runs |
| ★ `/remote`, `/environments`, `/ahp`, `/keep-alive` | steer from GitHub; other machines; keep the machine awake |
| ★ `/init`, `/instructions`, `/memory`, ★ `/skills`, ★ `/mcp`, `/plugin`, `/lsp`, ★ `/env` | set-up. `/env` shows what was loaded, hooks included |
| `/ide`, `/app`, `/computer`, `/voice`, `/index` | other surfaces; search index |
| `/config`, `/settings`, `/theme`, `/statusline`, `/footer`, `/vim`, `/terminal-setup`, `/experimental` | looks and settings |
| `/diagnose`, `/collect-debug-logs`, `/feedback`, `/help`, `/changelog`, `/version`, `/update`, `/restart`, `/copy`, `/login`, `/logout`, `/user`, `/exit` | |

**Keys:** ★ `Enter` steers the turn that is running, `Ctrl+Q` queues, ★ `Esc Esc` stops (or rewinds when idle), `Ctrl+G` editor, `Ctrl+R` search,
`Ctrl+S` put a draft aside, `Shift+Tab` mode, `!` shell, `@` file. They can't be changed.

## Antigravity CLI

### Starting it: flags

| Flag | What it does |
|---|---|
| ★ `-p`, `--print`, `--prompt` | answer and exit; `--print-timeout` is a brake on time |
| ★ `-i`, `--prompt-interactive` | start with this prompt, and stay |
| ★ `-c`, `--continue`; `-r`, `--resume`, `--conversation <id>` | earlier conversations |
| ★ `--mode` | `plan`, `accept-edits`, `auto` |
| ★ `--sandbox` | the terminal sandbox |
| `--dangerously-skip-permissions` | no brakes |
| ★ `--model`, `--effort` | model and depth |
| ★ `--add-dir`, `--project`, `--new-project` | where it works |
| `--agent` | custom agent |
| `--output-format`, `--input-format`, `--json-schema`, `--disable-slash-commands` | for scripts |
| ★ `--remote-control` | steer from phone or browser as well |
| `--remote-agent` | run in Google's cloud |
| `--hub`, `--hub-port` | a web page on your own machine instead of the terminal |
| `--server`, `--no-server`, `--settings`, `--log-file` | the program itself |

Subcommands: `agentview` (everything that runs), `agents` (`agent`), ★ `mcp`, `plugin` (`plugins`), ★ `models`, ★ `usage`, `conversations`,
`remote-control` (`start`, `status`, `stop`, `pair`, `unpair`), `server`, `acp`, `login`, `logout`, `install`, `update`, `changelog`, `mic-serve`, `help`.

### In the session: `/` commands

| Command | What it does |
|---|---|
| ★ `/clear` (`/new`), ★ `/compact`, ★ `/context` | context |
| ★ `/resume` (`/switch`, `/conversation`), `/rename`, `/fork` (`/branch`), `/detach` | conversations |
| ★ `/rewind` (`/undo`) | back in the *conversation*. Use git for the files |
| ★ `/plan`, ★ `/grill-me`, ★ `/goal` | plan; be interviewed; keep going to a goal |
| `/boost`, `/swarm`, `/teamwork`, `/run-workflow` | several agents ([module 7](07-context-and-agents.md)). `/boost` and `/teamwork` need a paid plan |
| `/swarm board` | the message board, live (`Alt+S`) |
| `/browser`, `/schedule`, `/btw` | test in a browser; later; side question |
| ★ `/diff`, ★ `/artifact` | what is changed; approve plans and results |
| ★ `/permissions`, ★ `/hooks`, ★ `/mcp`, ★ `/skills`, `/plugin` (`/plugins`), `/agents`, `/tasks` | set-up and what runs |
| ★ `/learn`, `/agy-customizations`, `/migrate-agent-settings` | make rules of your corrections; help with set-up; from another tool |
| ★ `/remote-control [on\|off]` | on the phone from here on |
| ★ `/model`, `/effort`, `/thinking` | model and depth |
| ★ `/usage` (`/quota`), `/credits` | use |
| `/add-dir`, `/projects`, `/open`, `/copy` | folders and files |
| `/config` (`/settings`), `/keybindings`, `/statusline`, `/title`, `/theme`, `/voice` | looks and input |
| `/antigravity-guide`, `/help`, `/changelog`, `/feedback`, `/credentials` (`/creds`), `/logout`, `/exit` (`/quit`) | |

**Keys:** ★ `Shift+Tab` mode, ★ `Esc` stop, `Ctrl+O` details, `Ctrl+R` review results, `Ctrl+G` editor, `Ctrl+B` twice to the background,
`Alt+J` to the subagent that waits, `Ctrl+K` approve it, `Alt+M` queue or send at once, `!` shell, `@` file, `?` help.

## Gemini CLI

### Starting it: flags

| Flag | What it does |
|---|---|
| ★ `-y`, `--yolo` | accept all actions automatically without confirmation prompts |
| ★ `--approval-mode` | `default` (ask), `auto_edit` (auto-approve edits, ask on shell), `yolo` (never ask), `plan` (read-only) |
| ★ `-p`, `--prompt` | run headless with prompt, exit on finish |
| ★ `-i`, `--prompt-interactive` | run initial prompt and stay interactive |
| ★ `-m`, `--model` | model to use (`/model` shows the current names) |
| ★ `-r`, `--resume <id\|latest>` | resume previous session |
| ★ `-s`, `--sandbox` | run inside sandbox |
| `-w`, `--worktree` | run in an isolated git worktree |
| `--policy <files>` | load policy rule files for fine-grained tool approvals |

Subcommands: `mcp`, `skills` (`skill`), `hooks` (`hook`), `extensions` (`extension`), `models`.

Settings file: `~/.gemini/settings.json`. `general.defaultApprovalMode` takes `default`, `auto_edit` or `plan`; yolo only works as a flag.
