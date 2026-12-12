#!/usr/bin/env bash
# Status line: project | model effort | context | 5h/week usage | cache. Also records usage for usage-guard.sh.
. "$(dirname "$0")/lib.sh"
input=$(cat)
if ! have_jq; then echo "claude (install jq for full status line)"; exit 0; fi
# \x1f separator: unlike tabs, it is not whitespace for `read`, so empty fields keep their position.
IFS=$'\x1f' read -r sid model effort ctx fh fhr wk warm proj < <(printf '%s' "$input" | jqr -r '[
  (.session_id // "nosession"), (.model.display_name // "?"), (.effort.level // "-"),
  (.context_window.total_input_tokens // 0), (.rate_limits.five_hour.used_percentage // ""),
  (.rate_limits.five_hour.resets_at // ""), (.rate_limits.seven_day.used_percentage // ""),
  ((.prompt_cache.warm // "") | tostring), (.workspace.project_dir // .cwd // "")]
  | map(tostring) | join("\u001f")' 2>/dev/null)
ctx_i=$(to_int "$ctx"); fh_i=$(to_int "$fh"); wk_i=$(to_int "$wk"); fhr_i=$(to_int "$fhr")
printf '{"ctx":%s,"five_hour":%s,"five_hour_resets_at":%s,"seven_day":%s,"ts":%s}\n' \
  "$ctx_i" "$fh_i" "$fhr_i" "$wk_i" "$(date +%s)" > "$STATE_DIR/usage/$sid.json" 2>/dev/null
name="${proj//\\//}"; name="${name##*/}"
flag=""
if [ "$ctx_i" -ge "$CTX_FORCE" ] || [ "$fh_i" -ge "$USAGE_FORCE" ]; then flag=" | HANDOFF NOW"
elif [ "$ctx_i" -ge "$CTX_WARN" ] || [ "$fh_i" -ge "$USAGE_WARN" ]; then flag=" | handoff soon"; fi
cache=""; [ "$warm" = "true" ] && cache=" | cache warm"; [ "$warm" = "false" ] && cache=" | cache cold"
use=""; [ -n "$fh" ] && use=" | 5h ${fh_i}%"; [ -n "$wk" ] && use="${use} | wk ${wk_i}%"
echo "${name:-~} | ${model} ${effort} | ctx $((ctx_i/1000))k${use}${cache}${flag}"
