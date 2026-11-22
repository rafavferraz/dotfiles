#!/usr/bin/env bash
# Claude Code status line — requires jq
# Colors: Gruvbox Dark (matching starship theme)

input=$(cat)

# Gruvbox bright ANSI escape colors (matches starship rendered look)
yellow='\033[38;2;250;189;47m'    # #fabd2f — directory
aqua='\033[38;2;142;192;124m'     # #8ec07c — git branch
blue='\033[38;2;69;133;136m'      # #458588 — model
orange='\033[38;2;254;128;25m'    # #fe8019 — context ramp (mid-high)
green='\033[38;2;184;187;38m'     # #b8bb26 — context ramp (ok)
red='\033[38;2;251;73;52m'        # #fb4934 — context ramp (critical)
fg='\033[38;2;235;219;178m'       # #ebdbb2 — token counts
dim='\033[38;2;146;131;116m'      # #928374 — separators
reset='\033[0m'

# JSON field extraction helpers (uses jq for reliability with nested objects)
jq_str() { echo "$input" | jq -r "$1 // empty" 2>/dev/null; }
jq_num() { echo "$input" | jq -r "$1 // empty" 2>/dev/null; }

# Current working directory (shorten $HOME to ~)
cwd=$(jq_str '.cwd')
[ -z "$cwd" ] && cwd=$(jq_str '.workspace.current_dir')
[ -z "$cwd" ] && cwd=$(pwd)
# Shorten path: ~/code/projects/lagrange -> ~/c/p/lagrange
short_cwd="${cwd/#$HOME/~}"
short_cwd=$(echo "$short_cwd" | awk -F'/' '{
  n = NF
  for (i = 1; i < n; i++) {
    seg = $i
    if (seg == "~") printf "~/"
    else printf "%s/", substr(seg, 1, 1)
  }
  printf "%s", $n
}')

# Git branch (skip optional locks to avoid stalling)
git_branch=""
if [ -n "$cwd" ] && git -C "$cwd" rev-parse --git-dir >/dev/null 2>&1; then
  branch=$(git -C "$cwd" -c gc.auto=0 symbolic-ref --short HEAD 2>/dev/null \
           || git -C "$cwd" -c gc.auto=0 rev-parse --short HEAD 2>/dev/null)
  if [ -n "$branch" ]; then
    # Dirty status
    dirty=""
    if ! git -C "$cwd" -c gc.auto=0 diff --quiet HEAD -- 2>/dev/null; then
      dirty="*"
    fi

    # Ahead/behind
    ab=""
    counts=$(git -C "$cwd" -c gc.auto=0 rev-list --left-right --count HEAD...@{upstream} 2>/dev/null)
    if [ -n "$counts" ]; then
      ahead=$(echo "$counts" | awk '{print $1}')
      behind=$(echo "$counts" | awk '{print $2}')
      [ "$ahead" -gt 0 ] 2>/dev/null && ab="${ab}↑${ahead}"
      [ "$behind" -gt 0 ] 2>/dev/null && ab="${ab}↓${behind}"
      [ -n "$ab" ] && ab=" ${ab}"
    fi

    git_branch=" (${branch}${dirty}${ab})"

    # Stash count
    stash_count=$(git -C "$cwd" -c gc.auto=0 stash list 2>/dev/null | wc -l | tr -d ' ')
    [ "${stash_count:-0}" -gt 0 ] 2>/dev/null && git_branch="${git_branch} ⚑${stash_count}"
  fi
fi

# Model name — shorten "Claude Sonnet 4.6 (200k context)" → "Sonnet 4.6"
model=$(jq_str '.model.display_name' | sed 's/^[Cc]laude //; s/ (.*$//' | xargs)

# Reasoning effort level — only emitted for models that expose it.
effort=$(jq_str '.effort.level')

# Fill gauge for the context and usage segments: "$1"=percent, "$2"=color
# for the filled cells (▓); empty cells (░) are always dim grey. One cell is
# 20%, so a fill under 10% rounds to an empty gauge.
BAR_W=5
bar() {
  echo "$1 $BAR_W" | awk -v f="$2" -v d="$dim" '{
    filled = int($1 * $2 / 100 + 0.5)
    if (filled > $2) filled = $2
    printf "%s", f
    for (i = 0; i < filled; i++) printf "\xe2\x96\x93"      # ▓
    printf "%s", d
    for (i = filled; i < $2; i++) printf "\xe2\x96\x91"     # ░
  }'
}

# Token count → "70k", "432k", "1M", "1.5M".
fmt_tokens() {
  echo "$1" | awk '{
    if ($1 >= 1000000) { v = $1 / 1000000; if (v == int(v)) printf "%dM", v; else printf "%.1fM", v }
    else if ($1 >= 1000) printf "%dk", $1 / 1000
    else printf "%d", $1
  }'
}

# Tokens in / cumulative out. `context_window.total_output_tokens` is only
# the most recent API response's output (not a session total), so it jumps
# around turn to turn. Sum output_tokens across every assistant turn in the
# transcript instead (deduping repeated log lines by message id).
in_tokens=$(jq_num '.context_window.total_input_tokens')
transcript_path=$(jq_str '.transcript_path')
out_tokens=""
if [ -n "$transcript_path" ] && [ -f "$transcript_path" ]; then
  out_tokens=$(jq -n '
    [inputs | select(.type == "assistant") | {id: .message.id, out: (.message.usage.output_tokens // 0)}]
    | (reduce .[] as $x ({}; .[$x.id] = $x.out))
    | [.[]] | add // 0
  ' "$transcript_path" 2>/dev/null)
fi
tok_str=""
if [ -n "$in_tokens" ] || [ -n "$out_tokens" ]; then
  tok_str="${dim}in↑${reset} ${fg}$(fmt_tokens "${in_tokens:-0}")${reset} ${dim}out↓${reset} ${fg}$(fmt_tokens "${out_tokens:-0}")${reset}"
fi

# Context usage — fill gauge + used/window tokens. Carries the green → yellow
# → orange → red ramp as the window fills up.
used_pct=$(jq_num '.context_window.used_percentage')
window_size=$(jq_num '.context_window.context_window_size')

if [ -n "$used_pct" ]; then
  pct_int=$(echo "$used_pct" | awk '{ printf "%.0f", $1 }')
  if   [ "$pct_int" -ge 85 ]; then ctx_color="$red"
  elif [ "$pct_int" -ge 70 ]; then ctx_color="$orange"
  elif [ "$pct_int" -ge 50 ]; then ctx_color="$yellow"
  else ctx_color="$green"
  fi
  ctx_str="$(bar "$pct_int" "$ctx_color")${reset}"
  if [ -n "$window_size" ] && [ "$window_size" -gt 0 ] 2>/dev/null; then
    used_tokens=$(echo "$used_pct $window_size" | awk '{ printf "%.0f", $2 * $1 / 100 }')
    ctx_str="${ctx_str} ${dim}$(fmt_tokens "$used_tokens")/$(fmt_tokens "$window_size")${reset}"
  fi
else
  ctx_str="$(bar 0 "$dim")${reset}"
fi

# Usage limits — the 7-day window (present only for subscription
# plans, and only once the window has started). Fill gauge in the context
# colour ramp, the used percent, then the time until the window resets.
ramp() {
  if   [ "$1" -ge 85 ]; then printf '%s' "$red"
  elif [ "$1" -ge 70 ]; then printf '%s' "$orange"
  elif [ "$1" -ge 50 ]; then printf '%s' "$yellow"
  else printf '%s' "$green"
  fi
}
fmt_left() {
  local secs=$(( $1 - $(date +%s) ))
  [ "$secs" -lt 0 ] && secs=0
  if   [ "$secs" -ge 86400 ]; then printf '%dd%dh' $((secs / 86400)) $((secs % 86400 / 3600))
  elif [ "$secs" -ge 3600 ];  then printf '%dh%02dm' $((secs / 3600)) $((secs % 3600 / 60))
  else printf '%dm' $((secs / 60))
  fi
}
limits_str=""
week_pct=$(jq_num '.rate_limits.seven_day.used_percentage')
if [ -n "$week_pct" ]; then
  week_pct=$(echo "$week_pct" | awk '{ printf "%.0f", $1 }')
  limits_str="$(bar "$week_pct" "$(ramp "$week_pct")")${reset} ${dim}${week_pct}%${reset}"
  week_reset=$(jq_num '.rate_limits.seven_day.resets_at')
  [ -n "$week_reset" ] && limits_str+=" ${dim}· $(fmt_left "${week_reset%.*}")${reset}"
fi

# Assemble with Gruvbox colors
out=""
out+="${yellow}${short_cwd}${reset}"
out+="${aqua}${git_branch}${reset}"
[ -n "$model" ] && out+=" ${blue}${model}${reset}"
[ -n "$effort" ] && out+=" ${dim}${effort}${reset}"
[ -n "$tok_str" ] && out+="  ${tok_str}"
out+="  ${ctx_str}"
[ -n "$limits_str" ] && out+="  ${limits_str}"

printf '%b' "$out"
