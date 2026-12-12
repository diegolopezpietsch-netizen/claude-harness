---
name: handoff
description: End-of-session handoff so the next fresh session continues instantly. Use when the harness warns about context or usage, at the end of a work block, or when the user asks.
---
# Handoff

Goal: after `/clear`, a new session reads CLAUDE.md (which imports STATE.md) and continues with no explanation from the user.

## Steps
1. **Rewrite STATE.md** at the project root (replace the whole file, 120 lines max):
   ```markdown
   # STATE  ·  updated <YYYY-MM-DD HH:MM>  ·  verify before trusting: branches, files and services may have moved on
   ## Goal
   <one line> · Spec: <path> · Plan: <path> (ledger: task N of M)
   ## Done means
   <the checklist, or a pointer to the spec section>
   ## Status
   <what is finished and verified; what is half-done and exactly where>
   ## Next step
   <the exact next action: file, command, task number>
   ## Blocked on user / open questions
   ## Files in play
   ## Last verification
   `<command>` -> <result>
   ## Next session: skills to load / commands to suggest
   <e.g. skills: execute, tdd · suggest: /review>
   ```
   Reference specs, plans, commits and sources by path; never copy them into STATE.md.
2. **Promote learnings** (only non-obvious, likely to recur): gotchas and commands -> project CLAUDE.md; decisions
   with reasons -> `docs/decisions.md`; anything useful across projects -> one line in STATE.md under
   "Harness candidates" for /harness-review.
3. **Tick the plan ledger** and record any rulings.
4. **Commit**: check `git status` first (nothing secret, no large generated files), then
   `git add -A && git commit -m "handoff: <one-line status>"` (in a git project).
5. Tell the user: "Handoff done. Safe to /clear." Give the one-line status. Nothing else is needed to resume.

Outside a project folder, write the handoff to `~/.claude/state/handoff/<YYYY-MM-DD>-<topic>.md` and give its path.
