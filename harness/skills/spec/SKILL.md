---
name: spec
description: Write the agreed design from the conversation into a spec file with a testable done-means checklist. No new interview.
disable-model-invocation: true
---
# Spec

Synthesize what the conversation already settled into `docs/specs/YYYY-MM-DD-<topic>.md`. Ask nothing new unless a
gap would change what gets built; then ask only that.

## Template
```markdown
# <Title>
Date: <YYYY-MM-DD> · Status: draft | approved

## Intent
Who it's for, the problem, why now. (2-5 lines)

## Done means
- [ ] <observable, checkable outcome> -> checked by <command / document / source / person>
(Every item names its check. "Works well" is not an item.)

## Goals / Non-goals / Anti-goals

## Constraints
Exact values: versions, deadlines, word counts, budget, formats, language, citation style, rubric items.

## Approach
The chosen approach, plus one line each on the alternatives considered and why they lost.

## Decisions
- <decision> — <reason> (user / Claude's call)

## Open questions
## Out of scope
```

## Rules
- Mark which decisions were the user's and which were your calls, so they can check yours.
- Constraints copy exact values verbatim; the plan and reviewer rely on them.
- Commit only this file: `git add -- "<path>" && git commit -m "spec: <topic>" -- "<path>"`.
- Ask the user to approve the spec, then offer the plan skill.
