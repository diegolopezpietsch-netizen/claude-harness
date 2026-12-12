---
name: writing-for-agents
description: How to write or edit CLAUDE.md files, skills, subagent prompts and rules so they stay short, triggerable and effective.
---
# Writing for agents

Condensed from Anthropic's Claude Code docs and mattpocock/skills `writing-for-agents` (MIT).

## What goes where
- CLAUDE.md: only what Claude can't find by reading the project or would re-dig every session (commands, gotchas,
  decisions, conventions that differ from defaults). Under 200 lines; a project's is usually under 60.
- Skill: a procedure or body of knowledge needed sometimes. Side-effect workflows get `disable-model-invocation: true`.
- Path-scoped rule (`.claude/rules/*.md` with `paths:`): rules for one part of the tree.
- Hook or deny rule: anything that must always or never happen. Instructions are followed nearly always, hooks always.
- Subagent: isolated, checkable side work; restrict `tools` and pick the cheapest `model` that does it right.

## Writing rules
- State the target behaviour positively ("write one-line comments"), not the forbidden one.
- Plain words. No IMPORTANT/ALL CAPS, no "think hard": effort is the lever. A line Claude keeps missing means the file
  is too long or the rule belongs in a hook.
- Each meaning in one place. Delete lines the model already follows by default (test: does it change behaviour?).
- Leading words: one precise, well-known term beats a paragraph ("tracer bullet", "red", "surgical").
- Every step ends on a checkable completion criterion.

## Skills
- `description`: front-load the trigger words, one per distinct case, under ~300 characters. It's the only part
  always in context (listing truncates at 1,536 chars).
- `SKILL.md` under ~200 lines; push detail into sibling files referenced by name ("for the template, read X.md").
- Most important instructions first: after compaction only the first ~5K tokens of an invoked skill return.
- After writing one, check `/plugin` > Stats or `/context` for its cost.
