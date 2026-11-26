#!/bin/bash
# Claude Code status line, styled after my lualine (tokyonight moon).
# Reads the session JSON on stdin; see https://code.claude.com/docs/en/statusline

input=$(cat)

IFS=$'\x1f' read -r vim cwd model effort transcript added removed ctx five_hour < <(
  jq -r '[
    .vim.mode // "",
    .workspace.current_dir // .cwd,
    .model.display_name,
    .effort.level // "",
    .transcript_path // "",
    .cost.total_lines_added // 0,
    .cost.total_lines_removed // 0,
    (.context_window.used_percentage // 0 | floor),
    (.rate_limits.five_hour.used_percentage // "" | if . == "" then . else floor end)
  ] | map(tostring) | join("\u001f")' <<<"$input"
)

# Permission mode isn't in the JSON; take the latest one recorded in the transcript.
perm=""
if [ -f "$transcript" ]; then
  perm=$(tail -n 400 "$transcript" | grep -o '"permissionMode":"[^"]*"' | tail -n 1 | cut -d'"' -f4)
fi

fg() { printf '\033[38;2;%sm' "$1"; }
bg() { printf '\033[48;2;%sm' "$1"; }
reset=$'\033[0m'

dark="34;36;54"
blue="130;170;255"
green="195;232;141"
magenta="192;153;255"
yellow="255;199;119"
cyan="134;225;252"
red="255;117;127"
grey="130;139;184"
surface="59;66;97"

block() { printf '%s%s %s %s' "$(bg "$1")" "$(fg "$2")" "$3" "$reset"; }

out=""

case "$vim" in
  NORMAL) out+=$(block "$blue" "$dark" "N") ;;
  INSERT) out+=$(block "$green" "$dark" "I") ;;
  VISUAL) out+=$(block "$magenta" "$dark" "V") ;;
  "VISUAL LINE") out+=$(block "$magenta" "$dark" "VL") ;;
esac

case "$perm" in
  auto) out+=$(block "$yellow" "$dark" "AUTO") ;;
  plan) out+=$(block "$cyan" "$dark" "PLAN") ;;
  acceptEdits) out+=$(block "$green" "$dark" "EDIT") ;;
  bypassPermissions) out+=$(block "$red" "$dark" "YOLO") ;;
esac

branch=$(git -C "$cwd" branch --show-current 2>/dev/null)
[ -n "$branch" ] && out+=$(block "$surface" "$blue" " $branch")

root=$(git -C "$cwd" rev-parse --show-toplevel 2>/dev/null || echo "$cwd")
dir=$(basename "$root")
[ "$cwd" != "$root" ] && dir+="/${cwd#"$root"/}"
out+=" $(fg "$grey")$dir · $model${effort:+ · $effort}$reset"

if [ "$added" != 0 ] || [ "$removed" != 0 ]; then
  out+="  $(fg "$green")+$added $(fg "$red")-$removed$reset"
fi

if [ "$ctx" -ge 80 ]; then ctx_colour=$red
elif [ "$ctx" -ge 50 ]; then ctx_colour=$yellow
else ctx_colour=$grey
fi
out+="  $(fg "$ctx_colour")ctx $ctx%$reset"

[ -n "$five_hour" ] && out+="  $(fg "$grey")5h $five_hour%$reset"

printf '%s\n' "$out"
