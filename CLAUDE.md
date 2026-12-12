# claude-harness (project)
Source repo of the global Claude Code harness. Spec: `docs/specs/2026-12-12-harness-design.md`. Evidence: `research/`.

@STATE.md

## Commands
- Install / upgrade: `powershell -ExecutionPolicy Bypass -File install.ps1` (add `-SkipPlugins` to skip plugin step)
- Hook tests: `bash tests/test-hooks.sh`
- Installed copy lives in `~/.claude/`; compare with `diff -r -x synced -x .trash harness/skills ~/.claude/skills`
  (Claude Code's skill sync owns `synced/` and `.trash/`)

## Conventions and gotchas
- Edit files here, then re-run install.ps1. Never edit harness-managed files in `~/.claude/` directly (install
  overwrites them); your own keys in `settings.json` survive the merge.
- `.sh` files must stay LF (`.gitattributes`); a CRLF hook fails with exit 2 and blocks every Bash call.
- jq.exe prints CRLF: hooks read it through `jqr` (lib.sh), which strips `\r`.
- A bash syntax error in guard-git.sh exits 2 = blocks all commands. Always `bash -n` and run the tests after edits.
- notify.ps1 swallows all errors (exit 0 always): after editing it, test by piping JSON into the installed copy and
  checking the toast appears on screen. Call .NET methods directly; PS 5.1 can't `&`-invoke a stored method.
- `deniedMcpServers` merges across all settings scopes; it can't be undone per project.
- Global changes cost every session: measure with `claude plugin details <name>`, `/context`, `/plugin` > Stats
  (was `/skill-doctor`).
- claude.ai-synced skills (`anthropic-skills:*`, `~/.claude/skills/synced/`) also load every session (~3,160 tok
  with all 13 on; measured 2026-12-12). Turn them off one by one in `/skills`; a deleted copy re-downloads.
