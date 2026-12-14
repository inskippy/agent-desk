# agent-desk

Every Claude Code session shares one state vault. You check in twice a day instead of babysitting each session.

## How it fits together

```mermaid
flowchart LR
    you(["You<br/>/standup 2× a day"])

    subgraph sessions["Claude Code sessions (any folder)"]
        A["Session A<br/>sid:3f2a · T1"]
        B["Session B<br/>sid:9c1e · T2"]
    end

    subgraph claude["~/.claude"]
        md["CLAUDE.md<br/>@imports protocol.md"]
        hs["settings.json<br/>SessionStart + UserPromptSubmit hooks"]
        cmd["commands/<br/>/brief /checkpoint /standup /backfill"]
    end

    subgraph vault["~/agent-desk-vault"]
        now["now.md<br/>current state + Waiting on Adam"]
        log["log/YYYY-MM-DD.md<br/>append-only, every entry has sid:"]
        reg["sessions.json<br/>sid → folder + resume command"]
        proj["projects/slug.md"]
    end

    md -.->|"rules: decision rights, log format"| A & B
    hs -->|"on start: inject now.md + recent log"| A & B
    hs -->|"every prompt: inject other sessions' new lines"| A & B
    hs -->|register| reg
    A & B -->|append entries| log
    you -->|/standup| cmd
    cmd -->|"reads log + sessions.json, rewrites"| now
    now -->|"Decide items + resume commands"| you
    log --- proj
```

Sessions never talk to each other directly. They all write to the same log, and the hooks feed each session what the others wrote.

## Install (2 min)

```bash
git clone https://github.com/inskippy/agent-desk.git && cd agent-desk && bash install.sh
```

You need Python 3 and bash: macOS, Linux, WSL, or Git Bash on Windows. The installer uses whichever of `python3`/`python` actually runs; override with `AGENT_DESK_PYTHON=...`. It's safe to re-run, and it backs up `settings.json` before editing it.

Test: `bash tests/run.sh` installs into a throwaway home, runs the hooks the way Claude Code does, and uninstalls. It should print `PASS`.

**Already-open sessions don't pick it up.** Hooks and the `CLAUDE.md` import load when a session starts. Start a new session, or resume an existing one (resuming counts as a start).

### Setting up a new machine with Claude

Paste this into a Claude Code session on that machine:

> Set up agent-desk from https://github.com/inskippy/agent-desk. Follow its README's "Setting up a new machine with Claude" steps and report each result.

Claude, do these in order and report each result:

1. Clone the repo, or `git pull` it if it's already cloned.
2. Run `bash tests/run.sh`. It must print `PASS`. If it doesn't, stop and report which checks failed.
3. Run `bash install.sh`.
4. Check that `~/.claude/settings.json` has `SessionStart` and `UserPromptSubmit` hooks that point at `~/.claude/agent-desk/hooks/`. On a work machine, also check for managed settings: `/Library/Application Support/ClaudeCode/managed-settings.json` (macOS), `/etc/claude-code/managed-settings.json` (Linux), or `C:\Program Files\ClaudeCode\managed-settings.json` (Windows). If it sets `allowManagedHooksOnly` or `disableAllHooks` to `true`, user hooks won't run. Say so; the `CLAUDE.md` import still works.
5. Tell the user to open a **new** session, send any message, and look for `📋 agent-desk loaded · …`. The CLI shows it as a system line. The desktop app doesn't show hook messages, so Claude starts its first reply with it instead. If it doesn't appear, the hooks were blocked or failed; check step 4.
6. Suggest running `/backfill` once in that new session.

## Daily use

1. **Kickoff:** `/brief <task>` creates a brief with an ID and decision rights, logs it, and starts the work.
2. **Work:** sessions log on their own. Run `/checkpoint` to force an entry.
3. **Check-in, 2× a day:** `/standup` shows what shipped, up to 3 decisions, and what's at risk. Answer in one line.

First time only: run `/backfill`. It builds `now.md` from your last 14 days of sessions; `/backfill 30` looks back 30 days instead.

## What happens behind the scenes

| When | What |
|---|---|
| A new session starts | Injects `now.md` plus the tail of today's and yesterday's logs, and shows `📋 agent-desk loaded · N waiting on you` (CLI: as a system line; desktop app: as the start of Claude's first reply) |
| Every prompt | Injects log lines that other sessions have added since your last prompt |
| Always | `~/.claude/CLAUDE.md` imports `protocol.md`: the decision rights and logging format |

## Opting out

- **For one session:** `AGENT_DESK=off claude`
- **Mid-session:** say `desk off`. Say `desk on` to resume.
- **Everywhere:** `./uninstall.sh`. The vault is kept.

## Vault (`~/agent-desk-vault`; set `AGENT_DESK_VAULT` to change it)

```
now.md              current state, rewritten by /standup
log/YYYY-MM-DD.md   append-only daily log
projects/<slug>.md  project notes; [[slug]] backlinks give the history
sessions.json       session registry: id → folder, open command, last seen, last prompt
```

## Jumping to sessions

Every log entry carries `sid:<id>`. `/standup` puts an open command next to each item that needs you:

```
1. [[kira]] T1: threshold 0.8 or 0.9? → 0.9
   ↪ `cd "/Users/adam/kira" && claude --resume 3f2a…`
```

Local Claude Code sessions don't have web URLs, so the resume command is the handle. To use a different handle, such as cloud session URLs, set a template: `export AGENT_DESK_SESSION_LINK='https://…/{sid}'`. `sessions.json` is also the data a future web UI would render as buttons.

You can open the vault folder in Obsidian to browse backlinks.

## Limits

- Claude Code only: the desktop app's local Code sessions and the CLI. Cloud sessions, chat and other app modes don't read this setup.
- A session only sees what other sessions have logged. Unlogged work is invisible to it.
- Managed (company) settings may block user hooks. If they do, the CLAUDE.md import still carries the protocol, but nothing gets injected automatically.
