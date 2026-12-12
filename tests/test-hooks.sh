#!/usr/bin/env bash
# Feeds sample hook JSON to every hook script and checks exit codes / output. Run: bash tests/test-hooks.sh
H="$(cd "$(dirname "$0")/../harness/hooks" && pwd)"
. "$H/lib.sh"
T="$(mktemp -d)"; export HARNESS_DIR="$T"; mkdir -p "$T/hooks" "$T/state/usage" "$T/state/handoff"; cp "$H/harness.conf" "$T/hooks/"
pass=0; fail=0
ok(){ pass=$((pass+1)); }; bad(){ fail=$((fail+1)); echo "FAIL: $1"; }
guard(){ "$JQ" -n --arg c "$1" '{tool_name:"Bash",tool_input:{command:$c}}' | bash "$H/guard-git.sh" 2>/dev/null; echo $?; }
NL=$'\n'

blocked=(
  "git push --force origin main" "git push -f" "git push origin +main" "git push --mirror"
  "git reset --hard HEAD~1" "git clean -fd" "git branch -D feat" "git checkout -- ." "git checkout ." "git restore ."
  "git stash clear" "cd x && git push --force"
  "git -C /c/x push --force" "git -C repo reset --hard HEAD" "git --no-pager push origin main --force"
  "git checkout HEAD -- ."
  "rm -rf /" "rm -rf ~" "rm -rf \$HOME" "rm -rf \"\$HOME\"" "rm -rf /*" "rm -rf /c/Users/carlo" "rm --recursive --force ~"
  "Remove-Item -Recurse -Force C:\\" "Remove-Item -Path C:\\ -Recurse -Force" "Remove-Item \$HOME -Recurse -Force"
  "mkfs.ext4 /dev/sda1"
)
allowed=(
  "git push origin main" "git push --force-with-lease" "git push --force-with-lease origin feat" "git status"
  "git reset --soft HEAD~1" "git restore --staged ." "git branch -d done" "git checkout -b feat" "git clean -n"
  "git -C repo status" "echo force" "rm -rf node_modules" "rm -rf ./build" "rm -rf ./build/*"
  "git commit -m \"guard: block git push --force and reset\""
  "git push -u origin main${NL}git log -f"
  "git push origin main${NL}rm -f out.log"
  "cat <<EOF > notes.md${NL}git reset --hard${NL}EOF"
  "grep -rn mkfs docs/"
  "Remove-Item -Recurse -Force .\\build"
)
for c in "${blocked[@]}"; do [ "$(guard "$c")" = 2 ] && ok || bad "should block: $c"; done
for c in "${allowed[@]}"; do [ "$(guard "$c")" = 0 ] && ok || bad "should allow: $c"; done

# statusline: full payload
out=$(printf '%s' '{"session_id":"t1","model":{"display_name":"Opus 5.5"},"effort":{"level":"medium"},"context_window":{"total_input_tokens":410000},"rate_limits":{"five_hour":{"used_percentage":50.2,"resets_at":1000},"seven_day":{"used_percentage":10}},"prompt_cache":{"warm":true},"workspace":{"project_dir":"C:/Users/x/Projects/demo"}}' | bash "$H/statusline.sh")
[ "$out" = "demo | Opus 5.5 medium | ctx 410k | 5h 50% | wk 10% | cache warm | handoff soon" ] && ok || bad "statusline: $out"
[ -f "$T/state/usage/t1.json" ] && ok || bad "usage file missing"
# statusline: no rate_limits keeps field positions
out=$(printf '%s' '{"session_id":"t4","model":{"display_name":"Opus 5.5"},"effort":{"level":"high"},"context_window":{"total_input_tokens":1000},"prompt_cache":{"warm":true},"workspace":{"project_dir":"C:/P/demo"}}' | bash "$H/statusline.sh")
[ "$out" = "demo | Opus 5.5 high | ctx 1k | cache warm" ] && ok || bad "statusline partial: $out"
# statusline: weekly only must not land in five_hour
printf '%s' '{"session_id":"t5","context_window":{"total_input_tokens":1},"rate_limits":{"seven_day":{"used_percentage":95}}}' | bash "$H/statusline.sh" >/dev/null
[ "$(jqr -r .five_hour "$T/state/usage/t5.json")" = 0 ] && ok || bad "weekly leaked into five_hour"

# usage-guard: prompt warns at 410k
o=$(printf '{"session_id":"t1","cwd":"%s"}' "$T" | bash "$H/usage-guard.sh" prompt)
[[ "$o" == *additionalContext*"410000"* ]] && ok || bad "prompt warn: $o"
# stop: not forced at 410k/50%
o=$(printf '{"session_id":"t1","cwd":"%s"}' "$T" | bash "$H/usage-guard.sh" stop)
[[ "$o" != *'"decision"'* ]] && ok || bad "stop should not force: $o"
# context force: once per session
printf '{"ctx":510000,"five_hour":10,"five_hour_resets_at":5,"seven_day":1,"ts":0}' > "$T/state/usage/c1.json"
o1=$(printf '{"session_id":"c1","cwd":"%s"}' "$T" | bash "$H/usage-guard.sh" stop)
o2=$(printf '{"session_id":"c1","cwd":"%s"}' "$T" | bash "$H/usage-guard.sh" stop)
[[ "$o1" == *block* && "$o2" != *block* ]] && ok || bad "ctx force once: $o1 | $o2"
# usage force: once per 5h window across sessions
for s in w1 w2; do printf '{"ctx":1000,"five_hour":95,"five_hour_resets_at":777,"seven_day":1,"ts":0}' > "$T/state/usage/$s.json"; done
o1=$(printf '{"session_id":"w1","cwd":"%s"}' "$T" | bash "$H/usage-guard.sh" stop)
o2=$(printf '{"session_id":"w2","cwd":"%s"}' "$T" | bash "$H/usage-guard.sh" stop)
[[ "$o1" == *block* && "$o2" != *block* ]] && ok || bad "window marker: $o1 | $o2"
# stop_hook_active never blocks
printf '{"ctx":999999,"five_hour":99,"five_hour_resets_at":888,"seven_day":1,"ts":0}' > "$T/state/usage/a1.json"
o=$(printf '{"session_id":"a1","cwd":"%s","stop_hook_active":true}' "$T" | bash "$H/usage-guard.sh" stop)
[[ "$o" != *block* ]] && ok || bad "stop_hook_active blocked: $o"
# quiet below thresholds
printf '{"ctx":1000,"five_hour":5,"seven_day":1,"ts":0}' > "$T/state/usage/t3.json"
o=$(printf '{"session_id":"t3","cwd":"%s"}' "$T" | bash "$H/usage-guard.sh" prompt)
[ -z "$o" ] && ok || bad "should be quiet: $o"
# fail open on garbage input
echo "not json" | bash "$H/guard-git.sh" 2>/dev/null; [ $? = 0 ] && ok || bad "guard garbage"
echo "not json" | bash "$H/usage-guard.sh" stop >/dev/null 2>&1; [ $? = 0 ] && ok || bad "usage-guard garbage"
: | bash "$H/statusline.sh" >/dev/null 2>&1; [ $? = 0 ] && ok || bad "statusline empty"

# precompact prints instructions; notify.ps1 runs (toast itself is a manual check)
bash "$H/precompact.sh" </dev/null | grep -q "STATE.md" && ok || bad "precompact"
printf '{"message":"harness test toast","cwd":"C:/x/demo"}' | powershell -NoProfile -ExecutionPolicy Bypass -File "$H/notify.ps1" && ok || bad "notify"
rm -rf "$T"
echo "hooks: $pass passed, $fail failed"; [ "$fail" = 0 ]
