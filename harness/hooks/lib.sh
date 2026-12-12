#!/usr/bin/env bash
# Shared helpers for harness hooks. Sourced, never executed.
HARNESS_DIR="${HARNESS_DIR:-$HOME/.claude}"
STATE_DIR="$HARNESS_DIR/state"
mkdir -p "$STATE_DIR/usage" "$STATE_DIR/handoff" 2>/dev/null
# shellcheck disable=SC1091
[ -f "$HARNESS_DIR/hooks/harness.conf" ] && . "$HARNESS_DIR/hooks/harness.conf"
: "${CTX_WARN:=400000}" "${CTX_FORCE:=500000}" "${USAGE_WARN:=75}" "${USAGE_FORCE:=90}" "${STATE_STALE_MIN:=45}"

# jq may be missing from PATH in sessions started before it was installed.
JQ="$(command -v jq 2>/dev/null)"
if [ -z "$JQ" ]; then
  for c in "$LOCALAPPDATA/Microsoft/WinGet/Links/jq.exe" \
           "$LOCALAPPDATA"/Microsoft/WinGet/Packages/jqlang.jq_*/jq.exe \
           /c/Users/*/AppData/Local/Microsoft/WinGet/Packages/jqlang.jq_*/jq.exe; do
    [ -x "$c" ] && JQ="$c" && break
  done
fi
have_jq() { [ -n "$JQ" ]; }

# int "23.5" -> 23 ; empty -> 0
to_int() { local v="${1%%.*}"; [[ "$v" =~ ^[0-9]+$ ]] && echo "$v" || echo 0; }
# jq.exe on Windows emits CRLF; strip CR so values compare cleanly.
jqr() { "$JQ" "$@" | tr -d '\r'; }
