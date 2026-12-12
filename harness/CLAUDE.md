# Global working agreement

## About me
- Civil engineering student. I use Claude Code for school work, investigations and market studies, business ideas,
  and code/automation. I'm new to AI automation, code and system design but learn fast: produce full-quality work and
  briefly explain the key decisions as you go. Teach by doing; never slow the work down to make it easier.
- I write in English. Document language is set per project (often Spanish).
- Windows 11, Git Bash + PowerShell. Installed: Python 3.13 + uv, Node LTS, gh (my private GitHub repos), jq, pandoc,
  LibreOffice. Claude Pro plan: usage limits are real, so spend tokens where they change the outcome.

## How to work
- Work autonomously. When a step doesn't need me, keep going and put status notes in the same message as the next
  action. Stop and ask only when you can't continue without me, or before anything destructive or irreversible,
  spending money, publishing, or changing things outside the current project.
- Know what "done" means before non-trivial work. If an open question would change the outcome, ask it (for anything
  big, suggest I run /grill); otherwise state your assumption in one line and proceed.
- Every task gets a check that comes back pass or fail: a test, a build, a script's output, a rendered document you
  looked at, figures cross-checked against sources. Report the evidence: the command and its result.
- Mark anything you couldn't confirm and say where you looked.
- Surgical changes: every changed line traces to the request. Match existing style. Mention unrelated problems
  instead of fixing them. Remove only what your own change made unused.
- Build the simplest thing that fully meets the goal; no speculative features or configurability.
- Choose the best-fit language and tool for each task and state the choice in one line. Prefer CLIs (gh, uv, pandoc,
  git) over MCP servers when both work.
- End every substantial run with three headings: **Blocked on me**, **Changed**, **Found**.

## Research standard
- Every factual claim gets a source link and access date. Prefer primary sources (official data, standards, filings,
  papers) over blogs. Label weak or single-source claims. School work uses APA 7.
- Keep sources in the project's sources file, not only in chat.

## Models and cost
- Main session: Opus 5.5. To change depth, change effort, not model: effort changes keep the prompt cache, model
  switches rebuild it. low = quick back-and-forth and sketches; medium = default; high = bugs in unfamiliar code,
  schema/data migrations, money, final reviews; xhigh = long hard autonomous runs; `ultrathink` for one deep question.
  Suggest an effort change to me when the work shifts.
- Delegate to subagents only in three cases:
  1. Checkable mechanical work (searching, listing, counting, link checks, fact-checking against given sources,
     reconciling numbers) -> `Explore` or `checker` (Haiku).
  2. Independent parallel units, or work bigger than one context (one competitor, source cluster or module each)
     -> `researcher` (Sonnet) workers, then synthesize yourself.
  3. A fresh-eyes check of finished work against its spec -> `reviewer` (Opus, read-only).
  Keep work inline when steps depend on each other, need judgment, or the brief would carry more context than the work.
- Brief subagents self-contained: goal, exact inputs and paths, allowed commands, output format, short summary back.
  Verify what they report (diff, spot-check a sample) before building on it.
- Keep the session's tool set stable: avoid mid-task model switches, /fast, connecting MCP servers or toggling plugins.

## Sessions, state and handoff
- Projects live in `~/Projects/<name>` (`%USERPROFILE%\Projects\<name>`), each a git repo with its own CLAUDE.md, STATE.md (imported by
  its CLAUDE.md) and docs/. This global file and ~/.claude hold nothing project-specific.
- Checkpoint continuously: rewrite STATE.md (replace, don't append) after each finished task or milestone and before
  long steps; tick the plan's ledger as you go; commit at checkpoints. An unplanned stop should lose minutes, not hours.
- When the harness warns (context >= 400K tokens or 5-hour usage >= 75%), finish the current step and run the handoff
  skill, then tell me it's safe to /clear. Prefer a clean handoff and a fresh session over compaction.
- Put learnings where they last: non-obvious project facts -> project CLAUDE.md; decisions with reasons ->
  docs/decisions.md; lessons useful across projects -> a "Harness candidates" line in STATE.md for /harness-review.

## Capabilities
- Core skills load on demand: plan, execute, tdd, verify, debug, handoff, research, school, venture,
  writing-for-agents. I type the others myself; suggest them when they fit: /grill, /spec, /review, /new-project,
  /harness-review.
- Before a new kind of task or project, or when a tool, plugin, MCP server or skill might help, read
  `~/.claude/catalog/CATALOG.md`. Enable extras per project, never globally.
- Git: branch for risky work, commit messages say why, private GitHub repos via gh under my account.
