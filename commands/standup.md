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
   - Append `### HH:MM standup` to today's log as a marker. If you nudged a parked project (below), write `### HH:MM standup · nudged [[slug]]` instead.
   - Reply with one line: "now.md updated · N decisions logged".

### Project ages

For each project, **last touched** is the date of the newest log entry whose heading has its `[[slug]]`. Find it with grep over `log/*.md`. If a project has no log entries, keep the date from its existing `Last touched:` line.

- **Active:** touched in the last 7 days. Full section.
- **Parked:** 8–60 days. One line under `## Parked`.
- **Archived:** more than 60 days. Just its link on the single `Archived:` line at the end.

Every project appears in exactly one tier. Before writing a section, check `## Parked` and the `Archived:` line for its slug. A project that has been touched again moves back to Active **and is removed from its old tier**. Never create a second entry for the same slug.

**Nudge:** if no `standup · nudged` marker appears in the last 7 days of logs, add one parked project as the last Decide item (it counts toward the 3): `[[slug]] parked Nd: keep / resume / archive?`. Skip any slug with a `nudged [[slug]]` marker in the last 30 days. Of the rest, pick the one with an unanswered `Need from Adam`, or else the one parked longest. Adam's answer: keep → it stays Parked (the 30-day skip covers it); resume → put it in Active with a `↪`; archive → move it to the Archived line now.

`now.md` format:

```
# now (updated YYYY-MM-DD HH:MM)

## Waiting on Adam
- [[project]] T#: question · ↪ `<open command>`     (or "- (none)")

## [[project-slug]]
- Last touched: YYYY-MM-DD (Nd)
- Status: one line
- Next: one line
- Open: T# task names

## Parked
- [[project-slug]] · last touched YYYY-MM-DD (Nd) · next: one line

Archived: [[slug]] · [[slug]]
```

Nothing is deleted. Archived projects keep their history in the logs and `projects/<slug>.md`, and come back the moment a session logs to them again.
