---
description: agent-desk one-time setup. Builds now.md and project stubs from the last N days of sessions (default 14)
argument-hint: "[days, default 14]"
---
<!-- agent-desk -->
One-time backfill for agent-desk. Spend 30 minutes at most. A rough result is fine.

N is the number of days: the number in `$ARGUMENTS`, or 14 if there isn't one.

1. Run `python3 ~/.claude/agent-desk/scripts/session_digest.py --days N` and read the output. Don't open the raw `.jsonl` transcripts.
2. For each project that was active in those N days, create `projects/<slug>.md` in the vault, using the lowercase folder name as the slug:

   ```
   # <slug>
   path: <cwd>
   ## Status
   one or two lines
   ## Key decisions so far
   - up to 5 bullets
   ## Open
   - unfinished items
   ```

   If the file already exists, leave it alone.
3. Write `now.md` in the format the /standup command uses. Put real open questions under "Waiting on Adam", or `- (none)` if there are none.
4. Append `### HH:MM backfill` to today's log, followed by `- Done: backfilled N projects → now.md`.
5. Reply in 5 lines or fewer: the projects you found, and anything you couldn't tell from the digest.

Skip projects with no activity in the last N days, and don't summarize history older than that.
