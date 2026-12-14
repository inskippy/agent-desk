# agent-desk

Every Claude Code session shares one state vault. You check in twice a day instead of babysitting each session.

## Install (2 min)

```bash
git clone <your-repo-url> agent-desk && cd agent-desk && ./install.sh
```

You need Python 3, on macOS, Linux or WSL. If your machine's command is `python` rather than `python3`, use `AGENT_DESK_PYTHON=python ./install.sh`.

## Daily use

1. **Kickoff:** `/brief <task>` creates a brief with an ID and decision rights, logs it, and starts the work.
2. **Work:** sessions log on their own. Run `/checkpoint` to force an entry.
3. **Check-in, 2× a day:** `/standup` shows what shipped, up to 3 decisions, and what's at risk. Answer in one line.

First time only: run `/backfill`. It builds `now.md` from your last 14 days of sessions.

## What happens behind the scenes

| When | What |
|---|---|
| A new session starts | Injects `now.md` plus the tail of today's and yesterday's logs, and shows `📋 agent-desk loaded · N waiting on you` |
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
