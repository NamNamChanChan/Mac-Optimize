#!/bin/bash
# Energy settings that save battery. Showing them needs no password; changing them asks for the Mac password,
# so run --go yourself in the Terminal app. Never give the password to an AI agent.
#   scripts/power.sh                show the settings now and what is advised
#   scripts/power.sh --go           save the old values in backups/, then change them
#   scripts/power.sh --undo FILE    put the values of a backup back
set -u
ROOT=$(cd "$(dirname "$0")/.." && pwd); BACKUPS=${BACKUPS:-$ROOT/backups}; PMSET=${PMSET:-pmset}; SUDO=${SUDO-sudo}
# source | pmset letter | setting | advised | rule | what.   max = this value or lower, but not 0 (never)
LIST='Battery Power|b|lowpowermode|1|is|Low Power Mode on battery
Battery Power|b|displaysleep|5|max|Screen off on battery, minutes
Battery Power|b|lessbright|1|is|Slightly dim the screen on battery
Battery Power|b|womp|0|is|No waking for network access on battery
AC Power|c|displaysleep|10|max|Screen off on the charger, minutes'
CUSTOM=$($PMSET -g custom 2>/dev/null)
get() { echo "$CUSTOM" | awk -v s="$1:" -v k="$2" '/^[A-Z].*:$/{on=($0==s)} on && $1==k {print $2; exit}'; }
fine() { if [ "$3" = max ]; then [ "$1" -gt 0 ] && [ "$1" -le "$2" ]; else [ "$1" = "$2" ]; fi; }

if [ "${1:-}" = --undo ]; then
  [ -f "${2:-}" ] || { echo "Give a backup file from $BACKUPS"; exit 2; }
  if [ -n "$SUDO" ] && [ ! -t 0 ]; then echo "Run this yourself in the Terminal app: it asks for the Mac password."; exit 1; fi
  while IFS='|' read -r l k v <&3; do
    case "$LIST" in *"|$l|$k|"*) ;; *) echo "REFUSED: $k is not a setting of this script"; continue;; esac
    case "$v" in ''|*[!0-9]*) echo "REFUSED: wrong value for $k"; continue;; esac
    $SUDO $PMSET "-$l" "$k" "$v" && echo "put back: $k = $v"
  done 3< "$2"; exit 0
fi
case "${1:-}" in --go) go=1;; '') go=0;; *) sed -n '2,7p' "$0"; exit 2;; esac
if [ $go = 1 ] && [ -n "$SUDO" ] && [ ! -t 0 ]; then echo "Run this yourself in the Terminal app: it asks for the Mac password."; exit 1; fi

[ $go = 0 ] && { echo "| Power setting | Now | Advised |"; echo "|---|---|---|"; }
file=""
while IFS='|' read -r src l k want rule what <&3; do
  now=$(get "$src" "$k"); [ -n "$now" ] || continue     # this Mac does not have the setting
  if [ $go = 0 ]; then
    show=$now; [ "$rule" = max ] && [ "$now" = 0 ] && show=never
    if fine "$now" "$want" "$rule"; then echo "| $what | $show | ok |"; else echo "| $what | $show | **$want** |"; fi; continue
  fi
  fine "$now" "$want" "$rule" && { echo "already fine: $what"; continue; }
  if [ -z "$file" ]; then mkdir -p "$BACKUPS"; file="$BACKUPS/power_$(date +%Y-%m-%d_%H%M%S).txt"; fi
  echo "$l|$k|$now" >> "$file"
  $SUDO $PMSET "-$l" "$k" "$want" && echo "changed: $what ($now -> $want)"
done 3<<< "$LIST"
[ -n "$file" ] && echo "Undo with: scripts/power.sh --undo \"$file\""
exit 0
