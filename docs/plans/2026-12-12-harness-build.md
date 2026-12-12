# Harness v1 build plan

**Goal:** install a lean, modular global Claude Code harness into `~/.claude/` from this repo, reproducible via `install.ps1`.
**Spec:** the approved design in this session (summarized in `README.md`); evidence in `research/2026-12-12-harness-research.md`.

## Global constraints
- Windows 11, Git Bash for hooks/statusline (fast), PowerShell only for toasts. Hooks must not need node/python.
- jq path may not be on PATH in old sessions: scripts resolve jq via `command -v jq` then WinGet package path.
- Global layer holds nothing project-specific. Harness must work after this repo folder is deleted.
- Thresholds: context warn 400K / force 500K; 5h usage warn 75% / force 90%; autoCompactWindow 600000.
- install.ps1 never deletes user keys: merges settings.json, backs up replaced files to `~/.claude/backups/harness-<ts>/`.
- English for harness text. Positive phrasing, no ALL-CAPS emphasis, no "think hard".

## Ledger
- [x] 1. Repo skeleton, README, CHANGELOG, plan
- [x] 2. Hooks: guard-git, statusline, usage-guard (prompt+stop), precompact, notify — each tested with sample JSON
- [x] 3. settings.json template + merge logic
- [x] 4. Global CLAUDE.md
- [x] 5. Core skills
- [x] 6. Agents (Explore-haiku, checker, researcher, reviewer)
- [x] 7. Catalog + library
- [x] 8. Project templates + /new-project
- [x] 9. install.ps1 (+ plugin install/disable) — run it, verify
- [x] 10. Tests script all green; fresh-eyes review; fix; commit; push to private GitHub (after gh auth)

## Rulings
- Ruling: guard-git rewritten with regexes in variables after a sed edit produced a syntax error (exit 2 = blocks all) — readability — none.
- Ruling: harness repo gets its own project CLAUDE.md/STATE.md and enables skill-creator per project — dogfooding the design — none.
- Ruling: verification pass deferred to a fresh session at xhigh (this session passed 400K context) — harness's own handoff rule — none.
- Ruling: reviewer findings 1-6 all fixed (guard rewritten per-segment with quote/heredoc stripping and git global options; statusline \x1f separator; usage force per 5h window; install.ps1 manifest + hook-preserving merge + plugin exit codes; reviewer drops Agent tool) — 62/62 tests — residual: Bash in reviewer is prompt-enforced.
