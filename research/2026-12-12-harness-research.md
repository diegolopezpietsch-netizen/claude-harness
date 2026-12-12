# Harness research — 2026-12-12

Claude Code v2.1.346, Opus 5.5, Pro plan, Windows 11, git present, NO node / NO python.
Sources read in full: obra/superpowers (v7.1.0, 2026-12-11), anthropics/claude-plugins-official,
multica-ai/andrej-karpathy-skills, mattpocock/skills, code.claude.com docs (best-practices, costs,
prompt-caching, model-config, memory, advisor), claude.dev "Getting the most out of Opus 5.5".

## Anthropic's own guidance (primary, highest weight)
- CLAUDE.md < 200 lines; only what Claude can't find by reading the repo or would re-dig every session.
  Test: "could it find this by reading the code? would it actually look?" both yes -> leave out.
- STOP doing (official "what you can stop doing"): IMPORTANT/ALL CAPS (causes over-application),
  "think hard/step by step/be thorough" (effort is the lever; `ultrathink` still works for one turn),
  "don't be lazy / loop until done", describing architecture/file layout, subagents "for better answers"
  or "to protect context" (1M window now; subagents cost tokens and re-gather context).
- `be ambitious` still useful: states scope.
- Opus 5.5: give whole task + explicit "done means" + when to stop and ask. Add stop rules to CLAUDE.md.
  Keep task list in a file (survives compaction). End runs with "Blocked on me / Changed / Found".
  Research: "mark what you couldn't confirm and where you looked".
- Deterministic vs non-deterministic: must-always/never -> hook, deny rule. Preferences -> CLAUDE.md.
  Keep enforced set small. Stop hook (exit 2) to enforce checks. Deny rules hold even in bypass mode.
- Give a check to run (test, build exit code, screenshot). Ask for evidence (command + output).
- Review with fresh subagent against SPEC, "skip style" (reviewers always find something).
- Interview me until you could write the spec -> SPEC.md -> fresh session to build.
- `/clear` between unrelated tasks (free). `/compact` is itself a big request. `/rewind` keeps cache.
- After two failed corrections: /clear + better prompt.
- Personal prefs: ~/.claude/CLAUDE.md and ~/.claude/rules/ (user-level). CLAUDE.local.md for personal per-project.
- `/doctor prompt-audit` audits instruction files for old-model advice. `/usage` gives breakdown + `f` to fix.
  `/skill-doctor` shows skill context cost. `/insights` usage-pattern report.

## Cost / cache mechanics (Pro subscription)
- Main conversation: 1h cache TTL within plan. Subagents, compaction, workflows: 5 min.
- Subagent first request does NOT read parent cache (different prefix). Forks DO (inherit prefix).
- Cache breakers: model switch, fast mode toggle, MCP connect (unless deferred), plugin w/ MCP, bare tool deny,
  compaction, upgrade. opusplan = model switch on every plan-mode toggle.
- Cache-safe: effort change on Opus/Sonnet/Haiku 5.5 (subscription), editing CLAUDE.md mid-session
  (not reloaded until /clear), permission mode, skills invocation, /rewind, /advisor toggle.
- Default: Opus 5.5, effort medium. Effort: low|medium|high|xhigh|max. max = session-only, overthinks ordinary tasks.
- Haiku: only for mechanical subagent work (collect files, check links). "Cheapen mechanics, never judgment" (superpowers strict-cost spec).
- Advisor tool (experimental): stronger model consulted at decision points. Advisor must rank >= main.
  Sonnet main + Opus advisor = cheaper than Opus throughout. Opus main can only take Opus/Fable advisor.
- Fable 5.2 may bill to usage credits on Pro.
- Background token drains: /loop, goal check-ins, background command check-ins, idle compaction, prompt suggestions.
- Agent teams ~7x tokens. Workflows spawn many agents. Not for Pro by default.
- CLI tools (gh) more context-efficient than MCP. MCP tools are deferred by default.

## Repo verdicts
- superpowers: excellent process content (brainstorming sizing, TDD, verification-before-completion, writing-plans
  w/ Global Constraints + Interfaces + Review Focus, executing-plans "Native" inline mode w/ ledger + one final
  fresh reviewer = cheapest). BUT: SessionStart hook injects using-superpowers on startup|clear|compact
  ("1% chance -> MUST invoke", EXTREMELY-IMPORTANT) = always-on context + exactly the emphasis style Anthropic says to drop.
  Heavy: worktrees, sdd scripts, visual companion server (needs node).
- karpathy: 4 principles (think before coding, simplicity, surgical changes, goal-driven verification). Valid
  but largely default behavior now; "if unclear stop and ask" conflicts with Opus 5.5 long-run stop rules. Keep the
  surgical-diff test ("every changed line traces to the request") and plan->verify format.
- mattpocock: lean, mostly `disable-model-invocation: true` (zero context until typed). grilling (design-tree
  frontier rounds w/ recommended answers; facts are Claude's job, decisions are user's), handoff (doc w/ timestamp,
  suggested skills, reference artifacts don't duplicate), tdd (seams agreed up front, vertical slices, anti-patterns),
  writing-for-agents (positive phrasing, prune no-ops, single source of truth, leading words), git-guardrails hook.
- official plugins worth considering: claude-md-management (revise-claude-md), skill-creator, frontend-design,
  code-simplifier, LSP plugins per language (cut file reads), context7 (remote MCP, no node), playwright (needs node).
  Python/node-dependent (unusable now): hookify, security-guidance, session-report, receipts.

## Model playbook research (Q4 deep dive)
Prices $/MTok in/out: Opus 5.5 4/20 (cache read 0.20), Sonnet 5.5 2/10 (0.10), Haiku 5.5 0.10/0.50 (0.01)
but Haiku x5 on any request whose prompt > 100K tokens (cache reads count). Fable 5.2 8/40 (usage credits on Pro).
Anthropic "optimizing for cost and intelligence" (official, internal benchmarks):
- SWE-bench Pro: Sonnet5.5 high 87.6% $0.11 | Opus5.5 low 87.4% $0.12 | Opus medium 92.8% $0.22 |
  Opus high 95.3% $0.29 | Opus xhigh 96.7% $0.74 | Fable5.2 high 96.3% $1.39.
  => Opus-low ~= Sonnet-high. Effort change is cache-safe on 5.5/subscription; model switch is not.
- GPQA: Haiku 85% vs 91% Opus/Sonnet at ~1/20 Opus cost per correct answer.
- DeepResearch Bench II: Opus not measurably ahead of Sonnet (Opus +2.4 pts at 1.5x cost); Fable no gain.
- Delegation wins only for (1) routine work w/ long cost tail + checkable outputs, (2) work larger than one context.
  Loses for one dependent chain or work that fits one context -> orchestrator alone at lower effort wins.
- Opus orchestrator + Sonnet subagents (defect search, > one context) = Opus alone quality, ~1/3 less cost.
- Haiku subagents added to Opus medium on coding: -32% cost, -4 pts pass rate (~= just lowering effort).
- Advisor: weak/negative in measurements (executors rarely consult; +1.7 pts at 2.1x cost). Opus main only accepts Opus/Fable advisor. Skip.
- "Compare on cost per completed task; failures bill too. Compare on the hardest tenth of tasks."
Independent own-task test (agentcrew, 87 runs): Haiku 5.5 matched Sonnet/Opus on all 7 checkable tasks
(fact-check, red-team copy, dead links, CSV counting, planted bugs, reconciliation, filing to-dos) at ~1/25 cost;
FAILED exhaustive extraction (got 45-85 of ~100 items). Needs allowed commands spelled out.
Rules: checkable -> Haiku; complete extraction/writing/file-editing -> Sonnet; security/final review/money -> Opus.
Subagent facts: built-in Explore/Plan/general-purpose inherit parent model (Opus!). Override by defining a user
agent named `Explore` with model: haiku. web-fetch & claude-code-guide already Haiku. Non-fork subagents load full
CLAUDE.md hierarchy (omitClaudeMd: true to skip). Forks inherit parent cache+model. Subagent TTL 5m.

## Handoff + modularity research (round 3)
- Statusline stdin JSON has rate_limits.five_hour.used_percentage / seven_day.used_percentage / resets_at (Pro only,
  after first response), context_window.total_input_tokens / used_percentage (of auto-compact window), prompt_cache.
  Hooks do NOT receive usage %. => statusline writes a per-session usage file; hooks read it.
- Hooks: SessionStart matchers startup|resume|clear|compact|fork, stdout/additionalContext injected. PreCompact
  manual|auto: exit 2 BLOCKS compaction; stdout = summary instructions. Stop: {"decision":"block","reason"} keeps
  working (8-block cap). UserPromptSubmit: additionalContext. Notification matchers incl. permission_prompt, idle_prompt.
  Windows: "shell":"powershell" field on command hooks.
- Compaction: auto at ~367K on 1M models (`auto`=400K window). `autoCompactWindow` setting / `/autocompact`.
  `idleCompaction:false` stops idle compaction (1h TTL, >200K idle sessions). Project-root CLAUDE.md (+ its @imports)
  re-read after compaction and on /clear -> `@STATE.md` import in project CLAUDE.md = deterministic state reload.
- Community handoff patterns: state file is REWRITTEN not appended; keep state separate from learnings (different
  lifetimes); budget ~150-250 lines; reference artifacts instead of duplicating; timestamp + "verify before trusting".
- Plugins: scopes user (~/.claude/settings.json enabledPlugins), project (.claude/settings.json), local
  (.claude/settings.local.json); precedence local > project > user. `claude plugin install X --scope project`,
  `claude plugin disable X --scope user`. `claude plugin details <name>` shows always-on token cost.
  Plugin skills/agents/hooks toggles keep cache; plugin MCP follows MCP rules.
- Skills: personal ~/.claude/skills beats project .claude/skills on name clash. Description listing truncated at 1,536
  chars each. disable-model-invocation:true => zero context. skillOverrides {"name":"on|name-only|user-invocable-only|off"}
  per project (not for plugin skills). After compaction each invoked skill keeps first 5K tokens, 25K total.
  `/skill-doctor` shows per-skill cost.
