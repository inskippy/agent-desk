#!/usr/bin/env bash
# agent-desk installer. Safe to re-run. Backs up settings.json before editing.
set -euo pipefail

SRC="$(cd "$(dirname "$0")" && pwd)"
CLAUDE="$HOME/.claude"
DEST="$CLAUDE/agent-desk"
VAULT="${AGENT_DESK_VAULT:-$HOME/agent-desk-vault}"
# A Python that actually runs (on Windows, `python3` is often a Store stub that only prints an error).
PY="${AGENT_DESK_PYTHON:-}"
if [[ -z "$PY" ]]; then
  for c in python3 python; do "$c" -c '' >/dev/null 2>&1 && { PY="$c"; break; }; done
fi
[[ -n "$PY" ]] && "$PY" -c '' >/dev/null 2>&1 || { echo "✗ no working python3/python found (set AGENT_DESK_PYTHON)"; exit 1; }
# Hook commands must work outside Git Bash too, so use a C:/... path on Windows.
HOOKDIR="$DEST"; command -v cygpath >/dev/null && HOOKDIR="$(cygpath -m "$DEST")"

# 1. Copy hooks, scripts, protocol
mkdir -p "$DEST" "$CLAUDE/commands"
cp -R "$SRC/hooks" "$SRC/scripts" "$SRC/protocol.md" "$DEST/"
echo "✓ files → $DEST"

# 2. Slash commands (never overwrite someone else's command)
for f in "$SRC"/commands/*.md; do
  name="$(basename "$f")"; target="$CLAUDE/commands/$name"
  if [[ -e "$target" ]] && ! grep -q '<!-- agent-desk -->' "$target"; then
    echo "! skipped /${name%.md}: a different command with that name already exists"
  else
    sed "s|python3 ~/|$PY ~/|g" "$f" > "$target"; echo "✓ /${name%.md}"
  fi
done

# 3. Vault
mkdir -p "$VAULT/log" "$VAULT/projects"
if [[ ! -f "$VAULT/now.md" ]]; then
  printf '# now (not yet updated)\n\n## Waiting on Adam\n- (none)\n' > "$VAULT/now.md"
fi
echo "✓ vault → $VAULT"

# 4. Import protocol into global CLAUDE.md
IMPORT="@~/.claude/agent-desk/protocol.md"
touch "$CLAUDE/CLAUDE.md"
if ! grep -qF "$IMPORT" "$CLAUDE/CLAUDE.md"; then
  printf '\n%s\n' "$IMPORT" >> "$CLAUDE/CLAUDE.md"
fi
echo "✓ CLAUDE.md imports protocol"

# 5. Register hooks in settings.json
SETTINGS="$CLAUDE/settings.json"
[[ -f "$SETTINGS" ]] && cp "$SETTINGS" "$SETTINGS.bak.$(date +%Y%m%d%H%M%S)"
"$PY" - "$SETTINGS" "$PY" "$HOOKDIR" <<'EOF'
import json, sys, pathlib
path, py, dest = pathlib.Path(sys.argv[1]), sys.argv[2], sys.argv[3]
s = json.loads(path.read_text()) if path.exists() and path.read_text().strip() else {}
hooks = s.setdefault("hooks", {})
for event, script in (("SessionStart", "session_start.py"), ("UserPromptSubmit", "prompt_sync.py")):
    cmd = f'{py} "{dest}/hooks/{script}"'
    groups = hooks.setdefault(event, [])
    if not any(h.get("command") == cmd for g in groups for h in g.get("hooks", [])):
        groups.append({"hooks": [{"type": "command", "command": cmd}]})
path.write_text(json.dumps(s, indent=2) + "\n")
EOF
echo "✓ hooks registered in $SETTINGS"

cat <<EOF

Done. Test:
  1. Open a new Claude Code session → expect "📋 agent-desk loaded …"
  2. Run /backfill once (≤30 min)
  3. Then: /brief <task> to kick off · /checkpoint to log · /standup to check in
Skip a session: AGENT_DESK=off claude   ·   mid-session: "desk off"
EOF
