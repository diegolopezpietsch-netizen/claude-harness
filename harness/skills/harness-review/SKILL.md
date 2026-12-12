---
name: harness-review
description: Monthly review and upgrade of the global Claude Code harness against new Anthropic releases, usage data and lessons from projects.
disable-model-invocation: true
---
# Harness review

The harness source repo path is in `~/.claude/harness-source.txt` (GitHub fallback: the user's private
`claude-harness` repo; clone it if the folder is gone). All changes happen there, then `install.ps1` deploys them.

## 1. Collect evidence
- `claude --version`; read https://code.claude.com/docs/en/changelog and /whats-new since the date in the repo's
  CHANGELOG.md; Anthropic model, pricing and "optimizing for cost and intelligence" pages for model changes.
- Ask the user to run `/usage` (7-day view), `/plugin` > Stats (skill usage and context cost) and `/doctor prompt-audit` and paste or summarize results.
- Harvest "Harness candidates" lines from every `~/Projects/*/STATE.md` and lessons in project CLAUDE.md files that
  apply across projects.

## 2. Propose
A table: change, evidence (link or data), expected effect on quality or usage, risk. Include deletions: rules the
models now follow by default, skills nobody used, hooks that misfire. Re-check the model playbook (efforts,
delegation cases, thresholds) against current Anthropic numbers.

## 3. Apply (after the user approves each item)
Edit the repo, add a CHANGELOG entry and bump the version in `VERSION`, run `bash tests/test-hooks.sh`, commit, run
`powershell -ExecutionPolicy Bypass -File install.ps1`, and push. Promoted project skills go to `harness/library/skills/`
plus a catalog line, not into the always-on core, unless they're needed in most sessions.
