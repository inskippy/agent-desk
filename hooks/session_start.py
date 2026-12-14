#!/usr/bin/env python3
"""SessionStart hook: inject vault state and show a one-line indicator."""
import sys
from datetime import date
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import common as c  # noqa: E402

MAX_NOW = 80   # lines of now.md to inject
MAX_LOG = 40   # tail lines per daily log


def main() -> None:
    if c.disabled():
        return
    data = c.read_input()
    sid = data.get("session_id", "unknown")
    c.ensure_vault()
    c.prune_state()

    today = date.today()
    now_lines = c.read_lines(c.VAULT / "now.md")
    today_lines = c.read_lines(c.log_path(today))
    yest_lines = c.read_lines(c.log_path(c.yesterday(today)))

    # prompt_sync should only inject lines added after this point.
    c.save_offset(sid, today, len(today_lines))

    c.register_session(data)
    parts = [f"agent-desk vault: {c.VAULT}  (protocol in ~/.claude/agent-desk/protocol.md)",
             f"This session: sid:{sid} · open with: {c.session_link(sid, data.get('cwd', ''))}\n"
             f"Put `sid:{sid}` at the end of every log heading you write."]
    if now_lines:
        parts.append("=== now.md ===\n" + "\n".join(now_lines[:MAX_NOW]))
    else:
        parts.append("now.md is empty: no standup has run yet.")
    if yest_lines:
        parts.append("=== log: yesterday (tail) ===\n" + "\n".join(yest_lines[-MAX_LOG:]))
    if today_lines:
        parts.append("=== log: today (tail) ===\n" + "\n".join(today_lines[-MAX_LOG:]))

    waiting = c.waiting_count(now_lines)
    entries_today = sum(1 for l in today_lines if l.startswith("### "))
    msg = (f"📋 agent-desk loaded · {waiting} waiting on you · {entries_today} log entries today"
           f" · say \"desk off\" to skip this session")

    # The CLI shows systemMessage; the desktop app doesn't, so Claude repeats it.
    parts.insert(0, f"Start your first reply in this session with this line, verbatim:\n{msg}")
    c.emit("SessionStart", "\n\n".join(parts), msg)


if __name__ == "__main__":
    try:
        main()
    except Exception as e:  # never block a session
        print(f"agent-desk session_start error: {e}", file=sys.stderr)
