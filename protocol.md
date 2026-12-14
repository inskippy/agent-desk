## Agent desk protocol

A shared vault keeps every Claude Code session in sync. Its path comes from `$AGENT_DESK_VAULT`, or `~/agent-desk-vault` if that's unset.

- `now.md` holds the current state: "Waiting on Adam" plus one short section per active project.
- `log/YYYY-MM-DD.md` is an append-only daily log, written to by every session.
- `projects/<slug>.md` holds project notes. History appears through `[[slug]]` backlinks.

The hooks give you vault context when a session starts, and new log lines from other sessions as they arrive. Use that context. Don't re-read the vault when the hook has already given it to you.

### Rules

1. **Start:** check `now.md` for this project. Follow any `Decided:` items addressed to you.
2. **Decision rights:** you decide format, structure, tooling and approach. Ask Adam only about scope, numbers that go to people, and anything sent outside this machine.
3. **Don't stop to ask.** Log the question under `Need from Adam`, take your best assumption, and keep going. Stop only if every path forward depends on the answer.
4. **Log after each meaningful chunk of work, and when blocked.** Append to today's log in exactly this format:

   ```
   ### HH:MM [[project-slug]] T# sid:<this session's id>
   - Done: <what> → [name](file:///absolute/path)
   - Decided: <choice you made alone>
   - Need from Adam: <one line>
   ```

   Leave out any line that's empty. The project slug is the lowercase folder name unless `now.md` uses a different one.
5. **Navigation first.** Any time you mention work done by another session, give its open command from `sessions.json` in the vault, e.g. `` ↪ `cd "…" && claude --resume <sid>` ``. Any time you mention a file, give a clickable absolute link: `[name](file:///abs/path)`. Adam should never have to hunt through the sidebar.
6. **Deliverables go to files.** Chat replies are 3 lines or fewer, plus a path.
7. **Opt-out:** if Adam says "desk off", stop reading and writing the vault for this session. "desk on" resumes.

Never delete or rewrite old log files. Only `/standup` rewrites `now.md`.
