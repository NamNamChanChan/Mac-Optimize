#!/bin/bash
# Set the "auto" lines of settings.conf for the current user. Needs no password.
#   scripts/apply.sh                    show what would change
#   scripts/apply.sh --go               save the old values in backups/, then change them
#   scripts/apply.sh --undo FILE        put the values of a backup back
set -u
ROOT=$(cd "$(dirname "$0")/.." && pwd); CONF=${CONF:-$ROOT/settings.conf}; BACKUPS=${BACKUPS:-$ROOT/backups}
# Only these areas may be changed. Adding one needs a review against docs/security-rules.md.
ALLOWED=" com.apple.dock com.apple.WindowManager local.mac-optimize.test "

norm() { case "$1" in true|TRUE|YES) echo 1;; false|FALSE|NO) echo 0;; *) echo "$1";; esac; }
allowed() { case "$ALLOWED" in *" $1 "*) return 0;; *) echo "REFUSED: $1 is not on the list of allowed areas" >&2; return 1;; esac; }
restart_dock() { [ "$1" = 1 ] && killall Dock 2>/dev/null; return 0; }

if [ "${1:-}" = --undo ]; then
  [ -f "${2:-}" ] || { echo "Give a backup file from $BACKUPS"; exit 2; }
  dock=0; bad=0
  while IFS='|' read -r dom key type old; do
    [ -n "$dom" ] || continue
    allowed "$dom" || { bad=1; continue; }
    # "defaults write -bool" needs the words true and false; it turns 1 into false
    if [ "$type" = bool ]; then case "$(norm "$old")" in 1) old=true;; *) old=false;; esac; fi
    if [ "$type" = unset ]; then defaults delete "$dom" "$key" 2>/dev/null; echo "put back: $dom $key = macOS default"
    else defaults write "$dom" "$key" "-$type" "$old" && echo "put back: $dom $key = $old"; fi
    [ "$dom" = com.apple.dock ] && dock=1
  done < "$2"
  restart_dock $dock; exit $bad
fi
case "${1:-}" in --go) go=1;; '') go=0;; *) sed -n '2,5p' "$0"; exit 2;; esac

bad=0; todo=0; dock=0; file=""
while IFS='|' read -r how dom key type want what _; do
  [ "$how" = auto ] || continue
  allowed "$dom" || { bad=1; continue; }
  if now=$(defaults read "$dom" "$key" 2>/dev/null); then
    old=$(defaults read-type "$dom" "$key" | awk '{print $NF}'); case "$old" in boolean) old=bool;; integer) old=int;; esac
  else now="macOS default"; old=unset; fi
  if [ "$(norm "$now")" = "$(norm "$want")" ]; then echo "already set: $what"; continue; fi
  todo=$((todo+1))
  if [ $go = 0 ]; then echo "would change: $what ($now -> $want)"; continue; fi
  if [ -z "$file" ]; then mkdir -p "$BACKUPS"; file="$BACKUPS/settings_$(date +%Y-%m-%d_%H%M%S).txt"; fi
  if [ $old = unset ]; then echo "$dom|$key|unset|" >> "$file"; else echo "$dom|$key|$old|$now" >> "$file"; fi
  defaults write "$dom" "$key" "-$type" "$want"
  if [ "$(norm "$(defaults read "$dom" "$key" 2>/dev/null)")" = "$(norm "$want")" ]; then echo "changed: $what"; else echo "FAILED: $what"; bad=1; fi
  [ "$dom" = com.apple.dock ] && dock=1
done < "$CONF"
restart_dock $dock
if [ $go = 0 ]; then [ $todo -gt 0 ] && echo "$todo to change. Run again with --go."; else [ -n "$file" ] && echo "Undo with: scripts/apply.sh --undo \"$file\""; fi
exit $bad
