---
description: agent-desk log entry. Appends what this session did, decided, and needs
argument-hint: "[optional note]"
---
<!-- agent-desk -->
Append an agent-desk log entry for this session. Write it to today's log, `log/YYYY-MM-DD.md` in `$AGENT_DESK_VAULT` (or `~/agent-desk-vault` if that's unset). Create the file if it doesn't exist.

Cover only what's new since this session's last entry. Use exactly this format, and leave out any line that's empty:

```
### HH:MM [[project-slug]] T# sid:<this session's id>
- Done: <what> → [name](file:///absolute/path)
- Decided: <choice made without Adam>
- Need from Adam: <one line>
```

- The project slug is the lowercase folder name, unless `now.md` already uses a different slug for this project.
- Use the T# from this session's brief, or `T?` if there is none.
- Extra note from Adam: $ARGUMENTS

Reply with one line: the entry's heading.
