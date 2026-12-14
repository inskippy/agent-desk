"""Shared helpers for agent-desk hooks. Standard library only."""
import json
import os
import sys
import time
from datetime import date, timedelta
from pathlib import Path

VAULT = Path(os.environ.get("AGENT_DESK_VAULT", "~/agent-desk-vault")).expanduser()
STATE = Path(os.environ.get("AGENT_DESK_STATE", "~/.cache/agent-desk")).expanduser()


def disabled() -> bool:
    return os.environ.get("AGENT_DESK", "").lower() in {"off", "0", "false", "no"}


def read_input() -> dict:
    try:
        # Claude Code sends UTF-8; Windows would otherwise decode it as cp1252.
        return json.loads(sys.stdin.buffer.read().decode("utf-8"))
    except Exception:
        return {}


def log_path(d: date) -> Path:
    return VAULT / "log" / f"{d.isoformat()}.md"


def read_lines(p: Path) -> list:
    try:
        return p.read_text(encoding="utf-8").splitlines()
    except FileNotFoundError:
        return []


def ensure_vault() -> None:
    (VAULT / "log").mkdir(parents=True, exist_ok=True)
    (VAULT / "projects").mkdir(parents=True, exist_ok=True)
    STATE.mkdir(parents=True, exist_ok=True)


def state_file(session_id: str, suffix: str) -> Path:
    safe = "".join(c for c in session_id if c.isalnum() or c in "-_") or "unknown"
    return STATE / f"{safe}.{suffix}"


def save_offset(session_id: str, day: date, lines: int) -> None:
    state_file(session_id, "json").write_text(
        json.dumps({"day": day.isoformat(), "lines": lines}), encoding="utf-8"
    )


def load_offset(session_id: str):
    try:
        data = json.loads(state_file(session_id, "json").read_text(encoding="utf-8"))
        return data.get("day"), int(data.get("lines", 0))
    except Exception:
        return None, 0


def prune_state(days: int = 7) -> None:
    cutoff = time.time() - days * 86400
    for f in STATE.glob("*"):
        try:
            if f.stat().st_mtime < cutoff:
                f.unlink()
        except OSError:
            pass


def waiting_count(now_lines: list) -> int:
    """Count bullets under the '## Waiting on Adam' heading in now.md."""
    count, inside = 0, False
    for line in now_lines:
        if line.startswith("## "):
            inside = line.strip().lower().startswith("## waiting on adam")
            continue
        if inside and line.lstrip().startswith(("- ", "* ")) and "(none)" not in line:
            count += 1
    return count


SESSIONS = VAULT / "sessions.json"
# How to open a session. Override with AGENT_DESK_SESSION_LINK, e.g. a web URL
# template for cloud sessions. Placeholders: {sid} {cwd}
LINK_TEMPLATE = os.environ.get("AGENT_DESK_SESSION_LINK", 'cd "{cwd}" && claude --resume {sid}')


def session_link(sid: str, cwd: str) -> str:
    return LINK_TEMPLATE.format(sid=sid, cwd=cwd or "~")


def register_session(data: dict, touch_only: bool = False) -> None:
    """Keep a registry of sessions: id → cwd, link, first/last seen, last prompt."""
    sid = data.get("session_id")
    if not sid:
        return
    try:
        reg = json.loads(SESSIONS.read_text(encoding="utf-8"))
    except Exception:
        reg = {}
    now = time.strftime("%Y-%m-%d %H:%M")
    entry = reg.get(sid)
    if entry is None:
        if touch_only and not data.get("cwd"):
            return
        cwd = data.get("cwd", "")
        entry = {"cwd": cwd, "project": Path(cwd).name.lower() if cwd else "",
                 "first_seen": now, "link": session_link(sid, cwd)}
    entry["last_seen"] = now
    p = (data.get("prompt") or "").strip()
    if p:
        entry["last_prompt"] = " ".join(p.split())[:120]
    reg[sid] = entry
    # keep the 200 most recently seen sessions
    reg = dict(sorted(reg.items(), key=lambda kv: kv[1].get("last_seen", ""))[-200:])
    tmp = SESSIONS.with_suffix(".tmp")
    tmp.write_text(json.dumps(reg, indent=1), encoding="utf-8")
    tmp.replace(SESSIONS)


def emit(event: str, context: str = "", message: str = "") -> None:
    out = {}
    if message:
        out["systemMessage"] = message
    if context:
        out["hookSpecificOutput"] = {"hookEventName": event, "additionalContext": context}
    if out:
        print(json.dumps(out))


def yesterday(d: date) -> date:
    return d - timedelta(days=1)
