---
name: execute
description: Carry out a written plan task by task with a ledger, checks, checkpoints and one final fresh-eyes review.
---
# Execute

Run the plan yourself in this session. Adapted from obra/superpowers `executing-plans` (MIT).

## Setup
- Read the plan and its spec once. If the ledger already has ticked tasks, trust the ledger and `git log` over your
  memory and resume at the first unticked task.
- On `main`/`master` in a code repo, create a branch first unless the user said to work on main.

## Loop (no check-ins between tasks)
1. Read the task fully, including its Interfaces and Check.
2. Do the steps in order. Code: tdd skill. Bugs: debug skill.
   A `mechanical` task with an exact brief and a checkable result (bulk edits, conversions, data cleaning, file
   generation from a template) may go to a `general-purpose` subagent with `model: haiku`; inspect its diff and run
   the task's check yourself. `standard` and `judgment` tasks stay with you.
3. Compare every check against real output. If the plan is wrong, make the smallest change that satisfies the spec
   and record `Ruling: <what> — <why> — <cost if wrong>` under Rulings. A deviation without a ruling is a secret decision.
4. Commit, tick the ledger, and rewrite STATE.md in the same step. Redirect long outputs to a file and read the tail.

Stop only for: an irreversible or destructive action, something security-sensitive, a side effect outside the project
(push to shared branch, publish, payment, email), or a plan so broken every path is a guess.

## Finish
- Run every check in the plan's closing sections.
- Dispatch the `reviewer` agent with the spec path, plan path, the diff range or output files, the Review focus list,
  and the Rulings. Fix critical and important findings test-first; list minor ones as deferred.
- Final message: Blocked on me / Changed / Found, plus "Rulings I made" and "Deferred minors".
