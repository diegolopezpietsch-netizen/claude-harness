#!/usr/bin/env bash
# UserPromptSubmit + Stop: warn at thresholds, force one handoff at hard thresholds.
# Usage numbers come from the file statusline.sh writes. Arg 1: "prompt" or "stop". Fails open (exit 0).
. "$(dirname "$0")/lib.sh"
mode="${1:-prompt}"
input=$(cat)
have_jq || exit 0
sid=$(printf '%s' "$input" | jqr -r '.session_id // empty' 2>/dev/null)
cwd=$(printf '%s' "$input" | jqr -r '.cwd // empty' 2>/dev/null)
active=$(printf '%s' "$input" | jqr -r '.stop_hook_active // false' 2>/dev/null)
f="$STATE_DIR/usage/$sid.json"
[ -n "$sid" ] && [ -f "$f" ] || exit 0
ctx=$(to_int "$(jqr -r '.ctx // 0' "$f")"); fh=$(to_int "$(jqr -r '.five_hour // 0' "$f")")
win=$(to_int "$(jqr -r '.five_hour_resets_at // 0' "$f")")
reason=""
[ "$ctx" -ge "$CTX_WARN" ] && reason="context is ${ctx} tokens (warn ${CTX_WARN})"
[ "$fh" -ge "$USAGE_WARN" ] && reason="${reason:+$reason; }5-hour usage is ${fh}% (warn ${USAGE_WARN}%)"

if [ "$mode" = "prompt" ]; then
  [ -z "$reason" ] && exit 0
  msg="Harness: $reason. Finish the current step, checkpoint, then run the handoff skill so the next session starts fresh."
  jqr -n --arg m "$msg" '{hookSpecificOutput:{hookEventName:"UserPromptSubmit",additionalContext:$m}}'
  exit 0
fi

# stop mode
find "$STATE_DIR/usage" "$STATE_DIR/handoff" -type f -mtime +7 -delete 2>/dev/null
[ "$active" = "true" ] && exit 0
# One forced handoff per trigger: per session for context, per 5-hour window for usage
# (a fresh session after /clear still sees high usage until the window resets).
marker=""
if [ "$ctx" -ge "$CTX_FORCE" ]; then marker="$STATE_DIR/handoff/ctx-$sid.done"
elif [ "$fh" -ge "$USAGE_FORCE" ]; then marker="$STATE_DIR/handoff/usage-window-${win}.done"; fi
if [ -n "$marker" ] && [ ! -f "$marker" ]; then
  touch "$marker"
  jqr -n --arg r "Harness hard threshold reached ($reason). Before ending this turn, run the handoff skill: rewrite STATE.md, record decisions and learnings, commit, and tell the user it is safe to /clear." \
    '{decision:"block",reason:$r}'
  exit 0
fi
# Stale checkpoint nudge (non-blocking, once per STATE.md version): old STATE.md while files changed after it.
st="$cwd/STATE.md"
if [ -f "$st" ] && git -C "$cwd" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  mt=$(stat -c %Y "$st" 2>/dev/null || echo 0); age=$(( ( $(date +%s) - mt ) / 60 ))
  nudge="$STATE_DIR/handoff/stale-$sid-$mt.done"
  if [ "$age" -ge "$STATE_STALE_MIN" ] && [ ! -f "$nudge" ] \
     && [ -n "$(git -C "$cwd" status --porcelain -- . ':!STATE.md' 2>/dev/null | head -1)" ]; then
    touch "$nudge"
    jqr -n --arg m "Harness: STATE.md is ${age} min old and there are uncommitted changes. Checkpoint STATE.md at the next natural break." \
      '{hookSpecificOutput:{hookEventName:"Stop",additionalContext:$m}}'
  fi
fi
exit 0
