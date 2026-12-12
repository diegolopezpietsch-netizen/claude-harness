# Claude Code harness

Source of truth for my global Claude Code setup. `install.ps1` deploys it into `~/.claude/`; after that the harness
works without this folder. Change things here, never directly in `~/.claude/`, then re-run the installer.

```powershell
powershell -ExecutionPolicy Bypass -File install.ps1          # install / upgrade (backs up what it replaces)
bash tests/test-hooks.sh                                      # hook tests
```

## New PC
1. Install Claude Code and run `claude` once to log in with the same claude.ai account.
2. `winget install Git.Git GitHub.cli`, then `gh auth login` and `gh repo clone diegolopezpietsch-netizen/claude-harness`.
3. In the clone: `powershell -ExecutionPolicy Bypass -File bootstrap.ps1` (installs jq, Node, Python + uv, pandoc,
   LibreOffice if missing, then runs install.ps1 with plugins).
4. Restart Claude Code and the terminal. Optional for code projects: `npm i -g pyright typescript-language-server typescript`.

Everything machine-specific is derived at install time (`%USERPROFILE%`, repo path, git no-reply identity from gh).

## Layout
| Path | Deployed to | What |
|---|---|---|
| `harness/CLAUDE.md` | `~/.claude/CLAUDE.md` | Global working agreement (general only, nothing project-specific) |
| `harness/settings.template.json` | merged into `~/.claude/settings.json` | Model, compaction, permissions, hooks, status line, plugin enablement |
| `harness/hooks/` | `~/.claude/hooks/` | guard-git, usage-guard, precompact, notify, statusline, thresholds in `harness.conf` |
| `harness/skills/` | `~/.claude/skills/` | Core skills (always available, bodies load on demand) |
| `harness/agents/` | `~/.claude/agents/` | Explore (Haiku), checker (Haiku), researcher (Sonnet), reviewer (Opus) |
| `harness/catalog/CATALOG.md` | `~/.claude/catalog/` | Everything available but off: library skills, plugins, MCP servers, CLIs |
| `harness/library/skills/` | `~/.claude/library/skills/` | Dormant skills copied into projects on demand |
| `harness/templates/` | `~/.claude/templates/` | Project scaffolds + `new-project.sh` |
| `research/` | — | Evidence behind every design decision |
| `docs/plans/` | — | Build plans with ledgers |

## How it works
- **Layers:** global CLAUDE.md + core skills (always) -> catalog (read on demand) -> library/plugins/MCP (enabled per
  project in the project's `.claude/`). Projects never leak into the global layer.
- **Models:** Opus 5.5 main session; change effort, not model. Haiku for checkable mechanical subagent work, Sonnet
  for parallel research workers, Opus read-only reviewer. Evidence in `research/`.
- **Sessions:** each project has `STATE.md`, imported by its CLAUDE.md, rewritten at every checkpoint. The status line
  records context size and 5-hour usage; hooks warn at 400K tokens / 75% and force a `/handoff` at 500K / 90%. Then
  `/clear` and continue fresh. Auto-compaction (600K window) is only a safety net.
- **Projects:** `/new-project <name> <code|research|school|venture>` scaffolds `~/Projects/<name>`, proposes a kit from
  the catalog, creates a private GitHub repo.
- **Upkeep:** `/harness-review` monthly: new Anthropic releases, `/usage` data, lessons harvested from projects.

## Credits
Adapted with attribution from obra/superpowers (MIT), mattpocock/skills (MIT), multica-ai/andrej-karpathy-skills,
anthropics/skills and anthropics/claude-plugins-official, plus Anthropic's Claude Code documentation.
