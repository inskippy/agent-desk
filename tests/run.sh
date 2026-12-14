#!/usr/bin/env bash
# End-to-end test: install into a throwaway home, run the hooks and /backfill's
# digest command the way Claude Code would, then uninstall. Usage: bash tests/run.sh
set -uo pipefail
SRC="$(cd "$(dirname "$0")/.." && pwd)"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
export HOME="$T"
# Python on Windows resolves ~ from USERPROFILE, not HOME.
command -v cygpath >/dev/null && export USERPROFILE="$(cygpath -w "$T")"
unset AGENT_DESK AGENT_DESK_VAULT AGENT_DESK_STATE
fails=0
ok()   { echo "  ok   $1"; }
fail() { echo "  FAIL $1"; fails=$((fails+1)); }
check() { if eval "$2"; then ok "$1"; else fail "$1"; fi; }

echo "checkout"
# CRLF breaks bash outside Git Bash (WSL, macOS, Linux): `set: pipefail\r`.
check "scripts have LF line endings" '[[ $(cat "$SRC"/*.sh "$SRC"/tests/*.sh "$SRC"/hooks/*.py | tr -dc "\r" | wc -c) -eq 0 ]]'

echo "install"
bash "$SRC/install.sh" > "$T/install.out" 2>&1; rc=$?
check "install.sh exits 0" '[[ $rc -eq 0 ]]' || cat "$T/install.out"
S="$T/.claude/settings.json"
check "settings.json written" '[[ -f "$S" ]]'

hook_cmd() {  # print the registered command for an event
  python -c 'import json,sys
s=json.load(open(sys.argv[1],encoding="utf-8"))
print(s["hooks"][sys.argv[2]][0]["hooks"][0]["command"])' "$S" "$1" 2>/dev/null \
  || python3 -c 'import json,sys
s=json.load(open(sys.argv[1],encoding="utf-8"))
print(s["hooks"][sys.argv[2]][0]["hooks"][0]["command"])' "$S" "$1" 2>/dev/null
}

echo "hooks"
# "ā" is UTF-8 C4 81; 0x81 is undefined in cp1252, so a non-UTF-8 stdin fails here.
IN='{"session_id":"test-sid","cwd":"/tmp/proj","prompt":"fix → ā thing"}'
SS="$(hook_cmd SessionStart)"
out="$(printf '%s' "$IN" | bash -c "$SS" 2>"$T/err")"
check "SessionStart prints the 📋 line" '[[ "$out" == *"agent-desk loaded"* ]]' || cat "$T/err"
# The desktop app doesn't render systemMessage, so the line must also reach Claude to repeat.
check "SessionStart asks Claude to show the 📋 line" \
  '[[ "$(printf "%s" "$out" | PYTHONIOENCODING=utf-8 python -c "import json,sys;print(json.loads(sys.stdin.buffer.read().decode())[\"hookSpecificOutput\"][\"additionalContext\"])" 2>/dev/null)" == *"agent-desk loaded"* ]]'
check "SessionStart registers the session" 'grep -q "test-sid" "$T/agent-desk-vault/sessions.json" 2>/dev/null'

PS="$(hook_cmd UserPromptSubmit)"
printf '%s' "$IN" | bash -c "$PS" 2>"$T/err" >/dev/null
check "UserPromptSubmit keeps a non-ASCII prompt intact" \
  '[[ "$(PYTHONIOENCODING=utf-8 python -c "import json,sys;print(json.load(open(sys.argv[1],encoding=\"utf-8\"))[\"test-sid\"][\"last_prompt\"])" "$T/agent-desk-vault/sessions.json" 2>/dev/null)" == "fix → ā thing" ]]'

echo "/backfill"
mkdir -p "$T/.claude/projects/p"
printf '%s\n' '{"type":"user","cwd":"/tmp/proj","message":{"content":"arrows → and ✓ marks"}}' \
  > "$T/.claude/projects/p/s.jsonl"
printf '%s\n' '{"type":"user","cwd":"/tmp/old","message":{"content":"from twenty days ago"}}' \
  > "$T/.claude/projects/p/old.jsonl"
touch -d "20 days ago" "$T/.claude/projects/p/old.jsonl"
# /backfill 30 → the agent substitutes N=30 into the command.
BF="$(grep -o '`[^`]*session_digest.py[^`]*`' "$T/.claude/commands/backfill.md" | tr -d '`' | sed 's/--days N/--days 30/')"
bash -c "$BF" > "$T/bf.out" 2>"$T/err"; rc=$?
check "backfill digest command runs" '[[ $rc -eq 0 && -n "$BF" ]]' || cat "$T/err"
check "backfill digest keeps non-ASCII text" 'grep -q "arrows → and ✓" "$T/bf.out"'
check "/backfill 30 reaches a 20-day-old session" 'grep -q "from twenty days ago" "$T/bf.out"'
check "/backfill takes a days argument" 'grep -q "argument-hint" "$T/.claude/commands/backfill.md"'

echo "uninstall"
bash "$SRC/uninstall.sh" > "$T/un.out" 2>&1; rc=$?
check "uninstall.sh exits 0" '[[ $rc -eq 0 ]]' || cat "$T/un.out"
check "hooks removed" '! grep -q "agent-desk/hooks" "$S"'

echo; [[ $fails -eq 0 ]] && echo "PASS" || { echo "$fails FAILED"; exit 1; }
