#!/bin/bash
# Claude Code status line, styled after my lualine, in Claude Code's dark theme colours.
# Reads the session JSON on stdin; see https://code.claude.com/docs/en/statusline

# Show the permission mode (auto/plan/accept/bypass) block.
SHOW_MODE=false

export LC_ALL=en_US.UTF-8
input=$(cat)

IFS=$'\x1f' read -r vim cwd model effort transcript added removed ctx five_hour cost < <(
  jq -r '[
    .vim.mode // "",
    .workspace.current_dir // .cwd,
    .model.display_name,
    .effort.level // "",
    .transcript_path // "",
    .cost.total_lines_added // 0,
    .cost.total_lines_removed // 0,
    (.context_window.used_percentage // 0 | floor),
    (.rate_limits.five_hour.used_percentage // "" | if . == "" then . else floor end),
    (.cost.total_cost_usd // 0)
  ] | map(tostring) | join("\u001f")' <<<"$input"
)

# Permission mode isn't in the JSON; take the latest one recorded in the transcript.
# Same for the /color session colour.
perm="" session=""
if [ -f "$transcript" ]; then
  [ "$SHOW_MODE" = true ] && perm=$(tail -n 400 "$transcript" | grep -o '"permissionMode":"[^"]*"' | tail -n 1 | cut -d'"' -f4)
  session=$(grep -o '"agentColor":"[^"]*"' "$transcript" | tail -n 1 | cut -d'"' -f4)
fi

fg() { printf '\033[38;2;%sm' "$1"; }
bg() { printf '\033[48;2;%sm' "$1"; }
reset=$'\033[0m'

dark="30;30;30"
claude="215;119;87"
success="78;186;101"
error="255;107;128"
warning="255;193;7"
plan_mode="72;150;140"
auto_accept="175;135;255"

# /color session colours.
case "$session" in
  red) accent="220;38;38" ;;
  blue) accent="106;155;204" ;;
  green|olive) accent="22;163;74" ;;
  yellow) accent="202;138;4" ;;
  purple|violet) accent="130;125;189" ;;
  pink) accent="196;102;134" ;;
  cyan|teal) accent="8;145;178" ;;
  orange) accent=$claude ;;
  *) accent="153;153;153" ;;
esac
# Darken by a flat 20% of the brightest channel so the hue survives tmux's 256-colour rounding.
IFS=';' read -r r g b <<<"$accent"
d=$(( (r > g ? (r > b ? r : b) : (g > b ? g : b)) / 5 ))
accent_dark="$(( r > d ? r - d : 0 ));$(( g > d ? g - d : 0 ));$(( b > d ? b - d : 0 ))"

case "$vim" in
  INSERT) mode="I" mode_colour=$success ;;
  VISUAL) mode="V" mode_colour=$auto_accept ;;
  "VISUAL LINE") mode="VL" mode_colour=$auto_accept ;;
  NORMAL) mode="N" mode_colour=$claude ;;
  *) mode="" mode_colour=$claude ;;
esac

# Powerline segments: "bg|fg|text" triples, joined with  on the left and  on the right
# (thin / between blocks of the same colour).
left_segments() {
  local prev="" seg b f t
  for seg in "$@"; do
    IFS='|' read -r b f t <<<"$seg"
    if [ "$prev" = "$b" ]; then printf '%s%s' "$(fg "$dark")" ""
    elif [ -n "$prev" ]; then printf '%s%s' "$(fg "$prev")$(bg "$b")" ""
    fi
    printf '%s %s ' "$(bg "$b")$(fg "$f")" "$t"
    prev=$b
  done
  printf '%s%s%s' "$reset$(fg "$prev")" "" "$reset"
}

right_segments() {
  local prev="" seg b f t
  for seg in "$@"; do
    IFS='|' read -r b f t <<<"$seg"
    if [ "$prev" = "$b" ]; then printf '%s%s' "$(fg "$dark")" ""
    else printf '%s%s' "$([ -n "$prev" ] && bg "$prev")$(fg "$b")" ""
    fi
    printf '%s %s ' "$(bg "$b")$(fg "$f")" "$t"
    prev=$b
  done
  printf '%s' "$reset"
}

segs=()
[ -n "$mode" ] && segs+=("$mode_colour|$dark|$mode")
case "$perm" in
  auto) segs+=("$warning|$dark|⏵⏵ auto") ;;
  plan) segs+=("$plan_mode|$dark|⏸ plan") ;;
  acceptEdits) segs+=("$auto_accept|$dark|⏵⏵ accept") ;;
  bypassPermissions) segs+=("$error|$dark|⏵⏵ bypass") ;;
esac
branch=$(git -C "$cwd" branch --show-current 2>/dev/null)
[ -n "$branch" ] && segs+=("$accent_dark|$dark| $branch")
dir=$(basename "$cwd")
segs+=("$accent|$dark|$dir")

left=$(left_segments "${segs[@]}")
middle="$(fg "$accent")$model${effort:+ · $effort}$reset"

if [ "$added" != 0 ] || [ "$removed" != 0 ]; then
  middle+="  $(fg "$success")+$added $(fg "$error")-$removed$reset"
fi

if [ "$ctx" -ge 80 ]; then ctx_colour=$error
elif [ "$ctx" -ge 50 ]; then ctx_colour=$warning
else ctx_colour=$accent
fi

cost_seg="$accent_dark|$dark|$(printf '$%.2f' "$cost")"
ctx_seg="$ctx_colour|$dark|ctx $ctx%"
right=$(right_segments "$ctx_seg" "$cost_seg")
[ -n "$five_hour" ] && right_full=$(right_segments "$accent|$dark|5h $five_hour%" "$ctx_seg" "$cost_seg")

visible() { local s; s=$(printf '%s' "$1" | sed $'s/\033\\[[0-9;]*m//g'); echo "${#s}"; }
width=$(( ${COLUMNS:-120} - 4 ))
l=$(visible "$left") m=$(visible "$middle") r=$(visible "$right")

# When narrow, drop the middle first, then the 5h block.
if [ -n "$right_full" ] && [ $(( l + m + $(visible "$right_full") + 2 )) -le "$width" ]; then
  right=$right_full r=$(visible "$right")
fi
if [ $(( l + m + r + 2 )) -gt "$width" ]; then
  middle="" m=0
  if [ -n "$right_full" ] && [ $(( l + $(visible "$right_full") + 1 )) -le "$width" ]; then
    right=$right_full r=$(visible "$right")
  fi
fi

pad_left=$(( (width - m) / 2 - l ))
[ "$pad_left" -lt 1 ] && pad_left=1
pad_right=$(( width - l - pad_left - m - r ))
[ "$pad_right" -lt 1 ] && pad_right=1

printf '%s%*s%s%*s%s\n' "$left" "$pad_left" "" "$middle" "$pad_right" "" "$right"
