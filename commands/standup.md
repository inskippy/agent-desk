---
description: agent-desk check-in. Reads the vault, gives you 3 sections, records your decisions
---
<!-- agent-desk -->
Run the agent-desk standup. The vault is `$AGENT_DESK_VAULT`, or `~/agent-desk-vault` if that's unset.

1. Read `now.md`. Then read the log entries written since the last `### HH:MM standup` marker, which may be in yesterday's log or today's. If there's no marker, read the last 2 days of logs.
2. Output exactly this, in 15 lines or fewer, with no preamble:

   **Shipped:** one line per item, with a clickable `[name](file:///abs/path)` link
   **Decide:** numbered, 3 items at most, the most important first. Each one reads `[[project]] T#: question → my recommendation`, with this on the next line: `` ↪ `<open command>` ``
   **At risk:** stalled (no log entry for 24 hours or more), blocked, or due soon, each with its `↪` open command. Write "nothing" if there's none.

   Open commands: take the `sid:` from the log heading and look it up in `sessions.json` in the vault (use its `link` field). If an item has no sid, write `↪ (no session recorded)`.
   Adam can answer in this thread or jump into the session itself. Both work.

   If more than 3 decisions are open, list the extra ones in one line under "Also open".
3. Wait for Adam's answers. Short answers are fine, like "1 yes, 2 Fri, 3 your call".
4. Then:
   - Append each answer to today's log as `### HH:MM [[project]] T#` followed by `- Decided: <answer> (Adam)`.
   - Rewrite `now.md` in the format below, keeping it under 80 lines.
   - Append `### HH:MM standup` to today's log as a marker.
   - Reply with one line: "now.md updated · N decisions logged".

`now.md` format:

```
# now (updated YYYY-MM-DD HH:MM)

## Waiting on Adam
- [[project]] T#: question · ↪ `<open command>`     (or "- (none)")

## [[project-slug]]
- Status: one line
- Next: one line
- Open: T# task names
```

Drop a project's section once it has gone 14 days without a log entry. Its history stays available through backlinks.
