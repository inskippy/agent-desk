---
description: agent-desk task kickoff. Turns a task into a brief, logs it, then starts work
argument-hint: "<task description>"
---
<!-- agent-desk -->
Task: $ARGUMENTS

1. Pick the next free task ID. Check today's log and `now.md` in `$AGENT_DESK_VAULT` (or `~/agent-desk-vault`) for the highest T# in use, and add 1.
2. Show the brief in 10 lines or fewer:
   - **T#: title** · project `[[slug]]`
   - **Outcome:** what "done" looks like
   - **Inputs:** files, data, links
   - **You decide:** format, structure, tooling, approach
   - **Ask Adam:** scope, numbers that go to people, anything sent externally
   - **Output:** the file path where the deliverable goes
   - **Questions now:** at most 3, or "none"
3. If you listed questions, stop and wait for the answers. Otherwise go to step 4.
4. Append to today's log: `### HH:MM [[slug]] T#` followed by `- Done: briefed: <title>`.
5. Start the work, following the agent-desk protocol: log after each chunk of work, and don't stop to ask.
