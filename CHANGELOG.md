# Changelog

## 1.1.0 — 2026-12-12
From the first `/doctor prompt-audit` and the plugin Stats tab (formerly `/skill-doctor`).
- document-skills plugin disabled globally; claude.ai-synced copies of docx/pdf/pptx/xlsx cover it (spec Q24).
  Catalog now lists synced skills and their cost; the plugin moved to per-project fallbacks.
- reviewer: renders go to a temp directory outside the project (ended a contradiction with "never create files").
- tdd: states its seams and continues instead of asking (ended a conflict with execute's no-check-in loop).
- researcher: numeric word cap replaced by "findings and gaps only".
- Toast hook fixed (PowerShell 5.1 could not `&`-invoke a stored .NET method; every toast failed silently).
- `/skill-doctor` references point to `/plugin` > Stats.

## 1.0.0 — 2026-12-12
First harness. Research: `research/2026-12-12-harness-research.md`.
- Global CLAUDE.md: autonomous working agreement, evidence-before-claims, research standard (APA 7), model playbook
  (Opus 5.5, effort ladder, three delegation cases), continuous STATE.md checkpoints and handoff.
- Core skills: grill, spec, plan, execute, tdd, verify, debug, review, handoff, new-project, research, school,
  venture, writing-for-agents, harness-review.
- Agents: Explore (Haiku override of built-in), checker (Haiku), researcher (Sonnet), reviewer (Opus, read-only).
- Hooks: git/delete guard, usage+context handoff guard (warn 400K ctx / 75% 5h; force 500K / 90%), precompact
  steering, Windows toasts, status line. autoCompactWindow 600K, idleCompaction off, autoContinueAtUsageLimit off.
- Catalog + dormant library (teach, domain-modeling, codebase-design, improve-codebase-architecture, prototype,
  to-questionnaire, doc-coauthoring). Plugins installed, enabled per project except document-skills and
  claude-md-management.
- Project templates (code, research, school, venture) + new-project.sh.
