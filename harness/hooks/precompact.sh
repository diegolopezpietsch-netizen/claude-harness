#!/usr/bin/env bash
# PreCompact: compaction is the fallback, not the plan. Steer the summary to keep what a handoff would keep.
cat <<'MSG'
Compaction instructions (harness): preserve verbatim the current task goal, its "done means" checklist, the exact next
step, open questions and blockers, decisions made this session with their reasons, file paths being edited, and the
last verification command with its result. Drop exploratory reads and superseded attempts. After compaction, the first
action is to rewrite STATE.md from this summary, then suggest the user run the handoff skill and /clear.
MSG
exit 0
