#!/usr/bin/env bash
# PreToolUse (Bash|PowerShell): block irreversible git/file commands. Exit 2 = deny, stderr goes to Claude.
# Fails open: any parsing problem exits 0. Checks run per command segment, with quoted text and heredoc
# bodies removed first, so commit messages and docs that mention dangerous commands are not blocked.
. "$(dirname "$0")/lib.sh"
input=$(cat)
if have_jq; then cmd=$(printf '%s' "$input" | jqr -r '.tool_input.command // empty' 2>/dev/null)
else cmd=$(printf '%s' "$input" | sed -n 's/.*"command"[[:space:]]*:[[:space:]]*"\(.*\)".*/\1/p'); fi
[ -z "$cmd" ] && exit 0

block() {
  echo "Blocked by harness guard: $1. This is irreversible. If the user explicitly wants it, tell them the exact command and ask them to run it themselves with '! <command>'." >&2
  exit 2
}

# 1. Drop heredoc bodies. 2. Unquote home/root targets so they stay visible. 3. Blank remaining quoted strings.
clean=$(printf '%s\n' "$cmd" | awk '
  skip { if ($0 ~ "^[[:space:]]*" delim "[[:space:]]*$") skip=0; next }
  { print }
  match($0, /<<-?[[:space:]]*["'\'']?[A-Za-z_][A-Za-z0-9_]*["'\'']?/) {
    d=substr($0, RSTART, RLENGTH); gsub(/<<-?[[:space:]]*|["'\'']/, "", d); delim=d; skip=1 }')
clean=$(printf '%s' "$clean" | sed -E \
  -e "s/[\"']([~]|[~]\/|\\\$HOME|\\\$\{HOME\}|\\\$env:USERPROFILE|\/|\/\*|[A-Za-z]:[\\\\\/]?)[\"']/ \1 /g" \
  -e "s/\"([^\"\\\\]|\\\\.)*\"/Q/g" -e "s/'[^']*'/Q/g")

S='[[:space:]]'; E='([[:space:];&|)]|$)'
G="(^|[[:space:];&|(])git(${S}+(-C|-c|--git-dir|--work-tree|--namespace)${S}+[^[:space:]]+|${S}+--?[a-zA-Z][-a-zA-Z]*(=[^[:space:]]+)?)*${S}+"
HOMEISH='(/|/\*|~|~/|~/\*|\$HOME|\$HOME/|\$HOME/\*|\$\{HOME\}|/c|/c/|/c/\*|/c/[Uu]sers/[^/[:space:]]+/?|[A-Za-z]:[\\/]?|[A-Za-z]:[\\/][Uu]sers[\\/][^\\/[:space:]]+[\\/]?|\$env:USERPROFILE|\*)'

while IFS= read -r seg; do
  [ -z "${seg// }" ] && continue
  s=" $seg "
  [[ "$s" =~ ${G}push${S}([^[:space:]]+${S})*(--force|-f|--mirror)${E} ]] && block "force/mirror push"
  [[ "$s" =~ ${G}push${S}([^[:space:]]+${S})*\+[^[:space:]] ]] && block "force push (+refspec)"
  [[ "$s" =~ ${G}reset${S}([^[:space:]]+${S})*--hard ]] && block "git reset --hard"
  [[ "$s" =~ ${G}clean${S}([^[:space:]]+${S})*-[a-zA-Z]*f ]] && block "git clean -f"
  [[ "$s" =~ ${G}branch${S}([^[:space:]]+${S})*(-D|--delete${S}+--force|--force${S}+--delete)${E} ]] && block "force branch delete (-D)"
  [[ "$s" =~ ${G}checkout${S}+([^[:space:]-][^[:space:]]*${S}+)?(--${S}+)?\.${E} ]] && block "git checkout . (discards all changes)"
  [[ "$s" =~ ${G}restore${S}([^[:space:]]+${S})*\.${E} ]] && [[ ! "$s" =~ --staged ]] && block "git restore . (discards all changes)"
  [[ "$s" =~ ${G}stash${S}+(clear|drop)${E} ]] && block "git stash clear/drop"
  if [[ "$s" =~ (^|[[:space:]])rm${S} ]] && [[ "$s" =~ ${S}(-[a-zA-Z]*[rR][a-zA-Z]*|--recursive)${E} ]] \
     && [[ "$s" =~ ${S}${HOMEISH}${E} ]]; then block "recursive delete of a root/home path"; fi
  if [[ "$s" =~ [Rr]emove-[Ii]tem|(^|[[:space:]])(ri|rd|rmdir|del)${S} ]] && [[ "$s" =~ ${S}-[Rr]ecurse ]] \
     && [[ "$s" =~ ${S}(-[Pp]ath${S}+|-[Ll]iteral[Pp]ath${S}+)?${HOMEISH}${E} ]]; then block "recursive delete of a root/home path"; fi
  [[ "$s" =~ ^${S}*(sudo${S}+)?(Format-Volume|diskpart|mkfs(\.[a-z0-9]+)?)${E} ]] && block "disk formatting"
done < <(printf '%s\n' "$clean" | tr ';&|' '\n\n\n')
exit 0
