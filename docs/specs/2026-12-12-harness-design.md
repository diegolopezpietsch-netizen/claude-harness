# Global Claude Code harness — design spec
Date: 2026-12-12 · Status: approved by user (grill rounds Q1–Q23 in session b70f1ca4)

## Intent
One global, modular Claude Code harness for every kind of work on this machine (school, investigations and market
studies, business ideas, code/automation), tuned for Opus 5.5 on a Claude Pro ($20) plan. Each project gets its own
CLAUDE.md; the global layer never mixes with project specifics. The repo is the source; the installed harness works
without it.

## Done means
- [ ] `install.ps1` installs into `~/.claude/` idempotently, backs up replaced files, merges settings without losing
      user keys -> run twice, diff settings, check backups
- [ ] Global CLAUDE.md < 200 lines, general only, follows Anthropic's current guidance (no caps emphasis, no
      "think hard", stop rules, evidence, effort ladder) -> read + `/doctor prompt-audit`
- [ ] Core skills present and triggerable; user-only skills cost 0 context -> skills listing / `/skill-doctor`
- [ ] Hooks pass `bash tests/test-hooks.sh`, and fire live: guard blocks force-push in Bash and PowerShell tools,
      status line shows usage, prompt warning at thresholds, stop forces one handoff, toast on idle
- [ ] Explore runs on Haiku; checker Haiku; researcher Sonnet; reviewer Opus read-only -> `/agents`
- [ ] `/new-project` creates a working project (CLAUDE.md importing STATE.md, docs/, git, private GitHub repo, kit)
- [ ] Plugins installed; only claude-md-management enabled globally; others enabled per project (see Q24)
- [x] Repo committed and pushed to a private GitHub repo `claude-harness`

## Decisions (user)
- Q1 Uses: school (civil engineering), business ideas, investigations, market studies, AI automation. Global harness.
- Q2 Build our own modular skills from all sources; global knows every capability (catalog) without loading it.
- Q3 Bypass permissions during setup only; afterwards auto mode (`permissions.defaultMode: auto`).
- Q4 Model playbook from research: Opus 5.5 main, change effort not model; Haiku for checkable mechanical subagent
  work; Sonnet for parallel/oversized research units; Opus read-only reviewer; no advisor/opusplan by default.
- Q5 Autonomous; stop only for destructive/irreversible/outside-project/money/publish or true blockers.
- Q6 Installed Node LTS, gh, jq; Q9 Python 3.13 + uv; plus pandoc and LibreOffice for document skills.
- Q7 Projects in `C:\Users\carlo\Projects\<name>`; harness source = this repo with install script.
- Q8 Per project: CLAUDE.md, STATE.md, docs/specs, docs/plans (ledger), docs/decisions.md.
- Q10 Chat in English; document language per project (often Spanish).
- Q11 School: produce and teach at the same time; never trade productivity for an easier learning route.
- Q12 Project types: code, research, school, venture. Q13 Every project is git + private GitHub repo (user's account).
- Q14 Sources with links and access dates; APA 7. Q15 Status line. Q16 Monthly `/harness-review`.
- Q17 Windows toast notifications. Q18 No auto-continue at usage limit; instead continuous STATE.md checkpoints and
  a full handoff before limits; avoid compaction (allowed as fallback).
- Q19 Plugins/MCP/skills enabled per project without bloating others; verify plugin scoping is the best mechanism.
- Q20 Best-fit language per task. Q21 claude.ai Supabase/Netlify connectors off globally; enable per project.
- Q22 autoCompactWindow 600K; warn at 400K context or 75% 5-hour usage; force handoff at 500K or 90%.
- Q23 Project lessons are promoted into the harness only with user approval per item.
- Q24 (v1.1.0, after first launch) document-skills plugin off globally: claude.ai sync already loads the same
  docx/pdf/pptx/xlsx skills (complete, slightly newer), so both cost ~2,100 tok/turn as duplicates. The plugin stays
  installed as a per-project fallback. deep-research (synced) kept beside the harness research skill.

## Claude's calls (check these)
- Hooks in Git Bash + jq (fast); toasts in PowerShell. jq resolved from WinGet path if not on PATH.
- Usage numbers reach hooks via a file written by the status line (hooks can't read rate limits).
- Project CLAUDE.md imports `@STATE.md` so state reloads deterministically on new session, /clear and /compact.
- `idleCompaction: false`; `autoMemoryEnabled: true`.
- Reviewer agent: file-writing tools and Agent removed; Bash kept for tests, read-only by instruction only.
- Guard blocks (per command segment, quoted text and heredoc bodies ignored, git global options like -C handled): force/mirror push, reset --hard, clean -f, branch -D, checkout ., restore ., stash clear/drop,
  recursive delete of root/home/`*`, disk formatting. Normal push allowed.
- Deny rules for .env/keys/ssh/credentials. claude.ai connectors blocked via `deniedMcpServers` (merges across scopes,
  so per-project use goes through a project `.mcp.json` server with a different name).
- Library = upstream MIT skills copied dormant (teach, domain-modeling, codebase-design,
  improve-codebase-architecture, prototype, to-questionnaire, doc-coauthoring).
- Git identity = GitHub no-reply address (set by install.ps1 after `gh auth login`).

## Out of scope (v1)
Agent teams, workflows, cloud scheduled tasks, Fable usage, sandboxing.
