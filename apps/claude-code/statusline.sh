#!/bin/bash
input=$(cat)

model=$(echo "$input" | jq -r '.model.display_name')
effort=$(echo "$input" | jq -r '.effort.level // empty')
used=$(echo "$input" | jq -r '.context_window.used_percentage // empty')
five_hour=$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage // empty')
seven_day=$(echo "$input" | jq -r '.rate_limits.seven_day.used_percentage // empty')
five_hour_reset=$(echo "$input" | jq -r '.rate_limits.five_hour.resets_at // empty')
seven_day_reset=$(echo "$input" | jq -r '.rate_limits.seven_day.resets_at // empty')
cwd=$(echo "$input" | jq -r '.cwd')

BOLD='\033[1m'
GREEN='\033[32m'
YELLOW='\033[33m'
RED='\033[31m'
GRAY='\033[90m'
RESET='\033[0m'

make_bar() {
  local pct=$1
  local width=8
  local filled=$(( pct * width / 100 ))
  local bar=""
  local i=0
  if [ "$pct" -ge 90 ]; then bar_color="$RED"
  elif [ "$pct" -ge 70 ]; then bar_color="$YELLOW"
  else bar_color="$GREEN"; fi
  while [ $i -lt $filled ]; do bar="${bar}▓"; i=$((i+1)); done
  while [ $i -lt $width ]; do bar="${bar}░"; i=$((i+1)); done
  echo "${bar_color}${bar}${RESET}"
}

# Render a "[bar] N%" meter from a possibly-empty percentage. Keeps the bar
# shape so the layout never shifts, but a missing value renders a dim empty bar
# with "--%" so no-data is visually distinct from a real 0%.
make_meter() {
  local raw=$1
  if [ -z "$raw" ]; then
    echo "${GRAY}░░░░░░░░ --%${RESET}"
  else
    local pct
    pct=$(printf '%.0f' "$raw")
    echo "$(make_bar "$pct") ${pct}%"
  fi
}

# Format seconds-until-reset as compact "Xh Ym" / "Xd Yh" / "Xm"
format_reset() {
  local target=$1
  local now
  now=$(date +%s)
  local diff=$(( target - now ))
  if [ "$diff" -le 0 ]; then
    echo "now"
    return
  fi
  local days=$(( diff / 86400 ))
  local hours=$(( (diff % 86400) / 3600 ))
  local mins=$(( (diff % 3600) / 60 ))
  if [ "$days" -gt 0 ]; then
    echo "${days}d${hours}h"
  elif [ "$hours" -gt 0 ]; then
    echo "${hours}h${mins}m"
  else
    echo "${mins}m"
  fi
}

# Line 1: model (effort) | Context [bar] N% | 5H [bar] N% | 7D [bar] N%
if [ -n "$effort" ]; then
  line1="${BOLD}${model}${RESET} (${effort})"
else
  line1="${BOLD}${model}${RESET}"
fi

# Always render the context meter (shows "--%" when unavailable)
line1="${line1} | Context $(make_meter "$used")"

# Always render the 5H meter (shows "--%" when unavailable)
segment="5H $(make_meter "$five_hour")"
if [ -n "$five_hour_reset" ]; then
  segment="${segment} ($(format_reset "$five_hour_reset"))"
fi
line1="${line1} | ${segment}"

# Always render the 7D meter (shows "--%" when unavailable)
segment="7D $(make_meter "$seven_day")"
if [ -n "$seven_day_reset" ]; then
  segment="${segment} ($(format_reset "$seven_day_reset"))"
fi
line1="${line1} | ${segment}"

# Line 2: <branch>: <cwd> (branch omitted when not in a git repo)
echo -e "${line1}"
branch=$(git -C "$cwd" branch --show-current 2>/dev/null)
if [ -n "$branch" ]; then
  echo -e "${branch}: ${cwd}"
else
  echo -e "${cwd}"
fi
