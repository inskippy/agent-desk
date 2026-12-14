#!/usr/bin/env python3
"""UserPromptSubmit hook: inject log lines added since this session's last prompt.

Also handles the "desk off" / "desk on" toggle for the current session.
"""
import re
import sys
from datetime import date
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import common as c  # noqa: E402

MAX_NEW = 20

OFF = re.compile(r"^\s*desk\s+off\b", re.I)
ON = re.compile(r"^\s*desk\s+on\b", re.I)


def main() -> None:
    if c.disabled():
        return
    data = c.read_input()
    sid = data.get("session_id", "unknown")
    prompt = data.get("prompt", "") or ""
    c.ensure_vault()
    c.register_session(data, touch_only=True)
    flag = c.state_file(sid, "off")

    if OFF.match(prompt):
        flag.touch()
        c.emit("UserPromptSubmit",
               "agent-desk is OFF for this session: do not read or write the vault.",
               "📋 agent-desk off for this session")
        return
    pre, msg = [], ""
    if ON.match(prompt):
        flag.unlink(missing_ok=True)
        pre.append("agent-desk is back ON for this session: follow the protocol again.")
        msg = "📋 agent-desk on"
    elif flag.exists():
        return

    today = date.today()
    lines = c.read_lines(c.log_path(today))
    day, offset = c.load_offset(sid)
    if day != today.isoformat():
        offset = 0  # new day or new session without SessionStart
    new = lines[offset:]
    c.save_offset(sid, today, len(lines))
    if new and any(l.strip() for l in new):
        head = "New agent-desk log entries since your last turn (may include other sessions):"
        if len(new) > MAX_NEW:
            head += f" [{len(new) - MAX_NEW} earlier lines omitted; read today's log if relevant]"
        pre.append(head + "\n" + "\n".join(new[-MAX_NEW:]))
    if pre or msg:
        c.emit("UserPromptSubmit", "\n\n".join(pre), msg)


if __name__ == "__main__":
    try:
        main()
    except Exception as e:  # never block a prompt
        print(f"agent-desk prompt_sync error: {e}", file=sys.stderr)
