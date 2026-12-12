#!/usr/bin/env bash
# Scaffold a project: new-project.sh <name> <code|research|school|venture> <doc-language> "<one-line description>"
set -euo pipefail
name="${1:?name}"; type="${2:?type}"; lang="${3:-English}"; desc="${4:-}"
here="$(cd "$(dirname "$0")" && pwd)"; tpl="$here/project"
[ -d "$tpl/$type" ] || { echo "unknown type: $type (code|research|school|venture)" >&2; exit 1; }
[[ "$name" =~ ^[A-Za-z0-9._-]+$ ]] || { echo "name must be letters, digits, . _ -" >&2; exit 1; }
base="${PROJECTS_DIR:-$HOME/Projects}"; dest="$base/$name"
if [ -e "$dest" ] && [ -n "$(ls -A "$dest" 2>/dev/null)" ]; then echo "exists and not empty: $dest" >&2; exit 1; fi
mkdir -p "$dest"
cp -r "$tpl/common/." "$dest/"
cp -r "$tpl/$type/." "$dest/"
{ echo; cat "$dest/TYPE.md"; } >> "$dest/CLAUDE.md"; rm -f "$dest/TYPE.md"
today="$(date +%Y-%m-%d)"
esc() { printf '%s' "$1" | sed -e 's/[\/&|]/\\&/g'; }
for f in "$dest/CLAUDE.md" "$dest/STATE.md"; do
  sed -i "s|{{NAME}}|$(esc "$name")|g; s|{{TYPE}}|$type|g; s|{{LANG}}|$(esc "$lang")|g; s|{{DATE}}|$today|g; s|{{DESCRIPTION}}|$(esc "$desc")|g" "$f"
done
cd "$dest"
git init -q -b main
git add -A
if git config user.name >/dev/null && git config user.email >/dev/null; then
  git commit -q -m "scaffold: $type project $name"
else
  echo "warning: git has no user identity; files staged but not committed (run gh auth login, then install.ps1)" >&2
fi
echo "$dest"
