#!/usr/bin/env python3
"""Print a compact digest of recent Claude Code sessions, grouped by project.

Used by /backfill so the agent reads a small digest, not raw transcripts.

usage: session_digest.py [--days 14] [--per-session 12] [--chars 300]
"""
import argparse
import json
import sys
import time
from collections import defaultdict
from pathlib import Path

ROOT = Path("~/.claude/projects").expanduser()


def text_of(content) -> str:
    if isinstance(content, str):
        return content
    if isinstance(content, list):
        return " ".join(b.get("text", "") for b in content
                        if isinstance(b, dict) and b.get("type") == "text")
    return ""


def digest(path: Path, per_session: int, chars: int):
    msgs, cwd = [], None
    with path.open(encoding="utf-8", errors="replace") as f:
        for line in f:
            try:
                rec = json.loads(line)
            except json.JSONDecodeError:
                continue
            cwd = cwd or rec.get("cwd")
            role = rec.get("type")
            if role not in ("user", "assistant"):
                continue
            t = text_of((rec.get("message") or {}).get("content")).strip()
            if not t or t.startswith("<"):  # skip hook/system injections
                continue
            msgs.append(f"{role[0].upper()}: {' '.join(t.split())[:chars]}")
    return cwd, msgs[-per_session:]


def main() -> None:
    sys.stdout.reconfigure(encoding="utf-8")  # Windows pipes default to cp1252
    ap = argparse.ArgumentParser()
    ap.add_argument("--days", type=int, default=14)
    ap.add_argument("--per-session", type=int, default=12)
    ap.add_argument("--chars", type=int, default=300)
    a = ap.parse_args()

    cutoff = time.time() - a.days * 86400
    by_project = defaultdict(list)
    for f in sorted(ROOT.glob("*/*.jsonl"), key=lambda p: p.stat().st_mtime):
        if f.stat().st_mtime < cutoff:
            continue
        cwd, msgs = digest(f, a.per_session, a.chars)
        if msgs:
            when = time.strftime("%Y-%m-%d %H:%M", time.localtime(f.stat().st_mtime))
            by_project[cwd or f.parent.name].append((when, msgs))

    if not by_project:
        print(f"No sessions in the last {a.days} days under {ROOT}")
        return
    for proj, sessions in by_project.items():
        print(f"\n######## PROJECT: {proj}  ({len(sessions)} sessions)")
        for when, msgs in sessions[-5:]:  # last 5 sessions per project
            print(f"\n--- session {when}")
            print("\n".join(msgs))


if __name__ == "__main__":
    main()
