# Capability catalog

Read this before a new kind of task or project. Everything here is **off** unless listed under "Always on". Enable
items per project (see "How to enable"); keep the global layer lean. Costs: "every turn" = always-loaded tokens.

## Always on (global)
| Item | What | Notes |
|---|---|---|
| Core skills | grill, spec, plan, execute, tdd, verify, debug, review, handoff, new-project, research, school, venture, writing-for-agents, harness-review | `~/.claude/skills/`; user-typed ones cost 0 |
| Agents | `Explore` (Haiku, search), `checker` (Haiku, verification), `researcher` (Sonnet, one source cluster), `reviewer` (Opus, read-only review) | `~/.claude/agents/` |
| claude.ai-synced skills (`anthropic-skills:*`) | docx, xlsx, pptx, pdf create/edit/read; browser, computer use, Google Workspace, deep-research and others | Synced from the claude.ai account, not the harness; ~3,160 tok every turn with all 13 on; turn off one by one in `/skills`. Office skills need pandoc + LibreOffice (installed) |
| claude-md-management plugin | `/revise-claude-md` captures session learnings; CLAUDE.md audit | ~177 tok every session |
| Hooks | git/delete guard, usage+context handoff guard, precompact steering, Windows toasts, status line | `~/.claude/hooks/` |

## Library skills (copy into a project's `.claude/skills/`)
Source: `~/.claude/library/skills/`. Copy the folder: `cp -r ~/.claude/library/skills/<name> .claude/skills/`.
| Skill | Use when | Origin |
|---|---|---|
| teach | Learning a topic over several sessions: mission, lessons, learning records, spaced practice | mattpocock/skills (MIT) |
| domain-modeling | A project with its own vocabulary: GLOSSARY.md + ADRs, challenge fuzzy terms | mattpocock/skills |
| codebase-design | Designing module interfaces and seams ("deep modules") | mattpocock/skills |
| improve-codebase-architecture | Architecture review of an existing codebase (copy codebase-design too; its "grill" step = our /grill) | mattpocock/skills |
| prototype | Throwaway prototype to answer a logic or UI question | mattpocock/skills |
| to-questionnaire | A decision needs input from someone else (client, professor, teammate) | mattpocock/skills |
| doc-coauthoring | Long structured documents written together section by section (proposals, theses, reports) | anthropics/skills |

## Plugins (installed, disabled globally; enable per project)
Enable in the project's `.claude/settings.json`: `"enabledPlugins": { "<id>": true }`.
| Plugin id (always-on cost when enabled) | Use when | Needs |
|---|---|---|
| `pyright-lsp@claude-plugins-official` (0) | Python code projects: go-to-definition, type errors after edits | `npm i -g pyright` |
| `typescript-lsp@claude-plugins-official` (0) | TS/JS projects | `npm i -g typescript-language-server typescript` |
| `document-skills@anthropic-agent-skills` (~1,030 tok) | Fallback for docx/xlsx/pptx/pdf if the claude.ai-synced copies are off or missing | pandoc + LibreOffice (installed) |
| `skill-creator@claude-plugins-official` (~114 tok) | Building or benchmarking a new skill (enabled in the harness repo) | — |
| `frontend-design@claude-plugins-official` (~80 tok) | Websites, UIs, landing pages that must not look generic | — |
| `playwright@claude-plugins-official` (MCP, deferred) | Browser automation, scraping, UI testing, screenshots | Node (installed); MCP server |
| `context7@claude-plugins-official` (MCP, deferred) | Up-to-date library/API docs while coding | remote MCP, no install |
Not installed but known: `code-simplifier`, `pr-review-toolkit`, `feature-dev`, `commit-commands`, `playground`
(interactive HTML explorers), `mcp-server-dev`, `security-guidance` (needs Python), `session-report` (usage report,
needs Node), `example-skills@anthropic-agent-skills` (canvas-design, theme-factory, webapp-testing, web-artifacts-builder).
Browse: `/plugin` > Discover. Check cost first: `claude plugin details <name>`.

## MCP servers (project `.mcp.json`)
Prefer a CLI when one exists (`gh`, `supabase`, `netlify`, `uv`, `pandoc`). Add with
`claude mcp add --scope project --transport http <name> <url>` or write `.mcp.json`:
| Server | Use when | Config |
|---|---|---|
| supabase | Database/auth backend for an app | `{"mcpServers":{"supabase":{"type":"http","url":"https://mcp.supabase.com/mcp"}}}` |
| netlify | Deploying static sites/apps | `{"mcpServers":{"netlify":{"type":"http","url":"https://mcp.netlify.com/mcp"}}}` |
| (claude.ai connectors Supabase/Netlify are blocked globally by `deniedMcpServers`; use the entries above instead) | | |

## CLI tools on this machine
git, gh, python 3.13, uv (`uv init`, `uv add`, `uv run`), node/npm, jq, pandoc, LibreOffice (`soffice --headless`).
Python packages per project via uv: pandas, matplotlib, openpyxl, python-docx, pint (units), numpy, scipy, sympy.

## Upstream sources for more
- obra/superpowers: subagent-driven-development (per-task subagent + reviewer; costly), using-git-worktrees,
  dispatching-parallel-agents, visual brainstorming companion.
- mattpocock/skills: triage, to-tickets, wayfinder, implement-spec, ask-matt, retro.
- anthropics/skills, anthropics/claude-plugins-official, claude.com/plugins.
Promote anything that proves useful into `harness/library/` via the harness-review skill.

## How to enable (summary)
- Plugin: project `.claude/settings.json` -> `enabledPlugins`. Install first if `claude plugin list` lacks it.
- MCP: project `.mcp.json`. Skill: copy into project `.claude/skills/`. All take effect in the next session.
