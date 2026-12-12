---
name: plan
description: Turn an approved spec or clear multi-step request into an implementation plan with a progress ledger. Use before multi-step code, research or document work.
---
# Plan

Write `docs/plans/YYYY-MM-DD-<topic>.md` for an executor who has never seen this project. Adapted from
obra/superpowers `writing-plans` (MIT). The plan holds the decisions an executor can't make alone; it is not the work.

## Header
```markdown
# <Title> plan
Spec: <path>  ·  Goal: <one sentence>  ·  Approach: <2-3 sentences>
## Global constraints
<one line each, exact values copied from the spec>
## Review focus
<up to 5 inputs or failure modes the spec implies but no task's check exercises; add a check for each to its task>
## Ledger
- [ ] Task 1: <name>
- [ ] Task 2: <name>
## Rulings
```

## Tasks
Each task is the smallest unit with its own check that a reviewer could accept or reject on its own. Fold setup and
config into the task that needs it.
```markdown
### Task N: <name>
Files: create / modify / output paths
Interfaces: consumes <exact names/types/sections from earlier tasks>; produces <what later tasks rely on>
Tier: mechanical | standard | judgment   (see the execute skill for what each tier may delegate)
Steps:
1. <one action with a checkable result>
Check: `<command>` -> expected <output>   (or: document renders, figures match source X, rubric item Y covered)
```
- Code tasks follow the tdd skill: failing test, watch it fail, minimal code, watch it pass, commit.
- Research and document tasks name their check too: sources cross-checked, totals reconcile, rendered PDF inspected.

## Self-review before handing over
1. Every spec requirement maps to a task. 2. No step says "TBD", "handle edge cases" or "add tests" without naming
them. 3. Names and interfaces match across tasks. 4. Review focus has its checks. 5. The plan is shorter than the work.
Fix inline, commit the plan, then recommend: execute inline (default, cheapest) or with per-task subagents (only when
tasks are independent and a review per task is worth the extra usage).
