#!/usr/bin/env bash
# Removes agent-desk hooks, import line, and commands. Leaves the vault untouched.
set -euo pipefail
CLAUDE="$HOME/.claude"
# A Python that actually runs (on Windows, `python3` is often a Store stub that only prints an error).
PY="${AGENT_DESK_PYTHON:-}"
if [[ -z "$PY" ]]; then
  for c in python3 python; do "$c" -c '' >/dev/null 2>&1 && { PY="$c"; break; }; done
fi

SETTINGS="$CLAUDE/settings.json"
if [[ -f "$SETTINGS" ]]; then
  cp "$SETTINGS" "$SETTINGS.bak.$(date +%Y%m%d%H%M%S)"
  "$PY" - "$SETTINGS" <<'EOF'
import json, sys, pathlib
p = pathlib.Path(sys.argv[1]); s = json.loads(p.read_text())
for event, groups in list(s.get("hooks", {}).items()):
    for g in groups:
        g["hooks"] = [h for h in g.get("hooks", []) if "agent-desk/hooks" not in h.get("command", "")]
    s["hooks"][event] = [g for g in groups if g.get("hooks")]
    if not s["hooks"][event]: del s["hooks"][event]
p.write_text(json.dumps(s, indent=2) + "\n")
EOF
  echo "✓ hooks removed"
fi

if [[ -f "$CLAUDE/CLAUDE.md" ]]; then
  grep -vF "@~/.claude/agent-desk/protocol.md" "$CLAUDE/CLAUDE.md" > "$CLAUDE/CLAUDE.md.tmp" || true
  mv "$CLAUDE/CLAUDE.md.tmp" "$CLAUDE/CLAUDE.md"
  echo "✓ import removed"
fi

for f in "$CLAUDE"/commands/*.md; do
  [[ -e "$f" ]] && grep -q '<!-- agent-desk -->' "$f" && rm "$f" && echo "✓ removed /$(basename "${f%.md}")"
done
rm -rf "$CLAUDE/agent-desk" "$HOME/.cache/agent-desk"
echo "Vault kept at ${AGENT_DESK_VAULT:-$HOME/agent-desk-vault}"
