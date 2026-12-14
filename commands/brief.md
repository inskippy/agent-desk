---
description: agent-desk task kickoff. Turns a task into a brief, logs it, then starts work
argument-hint: "<task description>"
---
<!-- agent-desk -->
Task: $ARGUMENTS

1. Pick the next free task ID. Check today's log and `now.md` in `$AGENT_DESK_VAULT` (or `~/agent-desk-vault`) for the highest T# in use, and add 1.
2. Check the task against SMART: **S**pecific outcome, **M**easurable "done", **A**chievable with what's on this machine, **R**elevant (which project and why now), **T**ime (deadline or effort budget). Fill any gap you can from the repo, `now.md` or the logs yourself first.
3. **If a gap is still open, interview Adam before writing the brief.**
   - Use the AskUserQuestion tool if you have it: up to 4 questions per round, each with 2–4 concrete options and your recommendation first. Without the tool, ask in plain text in the same shape: numbered, one line each, options in brackets.
   - Ask only about real gaps. No preamble, no explaining SMART.
   - Two rounds at most. After that, take your best assumption for anything still open and mark it `(assumed)` in the brief.
4. Show the brief in 10 lines or fewer:
   - **T#: title** · project `[[slug]]`
   - **Outcome:** what "done" looks like, measurable
   - **By:** deadline or effort budget
   - **Inputs:** files, data, links
   - **You decide:** format, structure, tooling, approach
   - **Ask Adam:** scope, numbers that go to people, anything sent externally
   - **Output:** the file path where the deliverable goes
5. Append to today's log: `### HH:MM [[slug]] T# sid:<this session's id>` followed by `- Done: briefed: <title>`.
6. Start the work, following the agent-desk protocol: log after each chunk of work, and don't stop to ask.
