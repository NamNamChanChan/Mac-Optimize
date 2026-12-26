#!/bin/bash
# Show how this Mac is doing: load, memory by app, settings, power and security. Changes nothing.
#   scripts/check.sh              full report (about 15 seconds)
#   scripts/check.sh --save       the same, also saved in reports/ (kept out of git)
#   scripts/check.sh --settings   only the settings, moving pictures and Intel apps (a few seconds)
#   scripts/check.sh --security   only the security part; ends with an error if something is off
set -u
ROOT=$(cd "$(dirname "$0")/.." && pwd); CONF=${CONF:-$ROOT/settings.conf}; PMSET=${PMSET:-pmset}; APPS=${APPS:-/Applications}
CHIP=${CHIP:-$(sysctl -n hw.optional.arm64 2>/dev/null || echo 0)}   # 1 = Apple silicon
WALL=${WALL:-$HOME/Library/Application Support/com.apple.wallpaper/Store/Index.plist}

norm() { case "$1" in true|TRUE|YES) echo 1;; false|FALSE|NO) echo 0;; *) echo "$1";; esac; }
row() { printf '| %s | %s | %s |\n' "$1" "$2" "$3"; }
gb() { awk -v b="$1" 'BEGIN{printf "%.1f GB", b/1073741824}'; }

security() {
  local bad=0 v
  sec() { if [ "$3" = ok ]; then row "$1" "$2" "ok"; else row "$1" "$2" "**FIX: $4**"; bad=1; fi; }
  echo "## Security (must stay on)"; echo; echo "| Protection | State | Result |"; echo "|---|---|---|"
  v=$(csrutil status 2>/dev/null); case "$v" in *enabled*) sec "System Integrity Protection" on ok;; *) sec "System Integrity Protection" off no "turn it back on";; esac
  v=$(spctl --status 2>&1); case "$v" in *enabled*) sec "Gatekeeper (checks new apps)" on ok;; *) sec "Gatekeeper (checks new apps)" off no "turn it back on";; esac
  v=$(fdesetup status 2>/dev/null); case "$v" in *"is On"*) sec "FileVault (disk encryption)" on ok;; *) sec "FileVault (disk encryption)" off no "Privacy & Security > FileVault";; esac
  v=$(/usr/libexec/ApplicationFirewall/socketfilterfw --getglobalstate 2>/dev/null); case "$v" in *enabled*) sec "Firewall" on ok;; *) sec "Firewall" off no "Network > Firewall";; esac
  local k off="" su=/Library/Preferences/com.apple.SoftwareUpdate
  for k in AutomaticCheckEnabled AutomaticDownload CriticalUpdateInstall ConfigDataInstall; do [ "$(defaults read $su $k 2>/dev/null)" = 0 ] && off="$off $k"; done
  if [ -z "$off" ]; then sec "macOS security updates" automatic ok; else sec "macOS security updates" "off:$off" no "General > Software Update"; fi
  off=$( { launchctl print-disabled "gui/$(id -u)"; launchctl print-disabled system; } 2>/dev/null | awk -F'"' 'tolower($2) ~ /updat|keystone/ && /disabled$|=> true/ {print $2}' | sort -u | tr '\n' ' ')
  [ "$(defaults read com.microsoft.autoupdate2 HowToCheck 2>/dev/null)" = Manual ] && off="${off}Microsoft-AutoUpdate=Manual "
  if [ -z "$off" ]; then sec "App updaters" "none turned off" ok; else sec "App updaters" "turned off: $off" no "see docs/security-rules.md"; fi
  v=$(sysadminctl -screenLock status 2>&1 | sed -n 's/.*screenLock //p')
  case "$v" in *immediate*) sec "Password after the screen turns off" immediately ok;;
    *"delay is"*) k=$(echo "$v" | tr -dc 0-9); if [ "${k:-9999}" -le 300 ]; then sec "Password after the screen turns off" "after $k s" ok; else sec "Password after the screen turns off" "after $k s" no "Lock Screen: 5 minutes or less"; fi;;
    *) sec "Password after the screen turns off" "${v:-unknown}" no "Lock Screen: require a password";; esac
  local never=""; for k in "Battery Power" "AC Power"; do [ "$(power "$k" displaysleep)" = 0 ] && never="$never$k "; done
  if [ -z "$never" ]; then sec "Screen turns off when idle" yes ok; else sec "Screen turns off when idle" "never on: $never" no "run scripts/power.sh"; fi
  echo; return $bad
}
power() { $PMSET -g custom 2>/dev/null | awk -v s="$1:" -v k="$2" '/^[A-Z].*:$/{on=($0==s)} on && $1==k {print $2; exit}'; }

apps() { # memory by app, from the same figure Activity Monitor shows
  { ps -axo pid=,comm= | sed 's/^ */P /'; top -l 1 -n 2000 -stats pid,mem | awk 'x{print "M",$1,$2} /^PID/{x=1}'; } | awk '
    $1=="P"{p=$2; $1="";$2=""; sub(/^ +/,""); n=$0
      if (n ~ /WebKit/) n="Safari and web pages"; else if (match(n,/\/[^\/]+\.app\//)) n=substr(n,RSTART+1,RLENGTH-6); else sub(/.*\//,"",n); name[p]=n; next}
    {m=$3; gsub(/[+-]/,"",m); u=substr(m,length(m)); v=m+0; if(u=="K")v/=1024; else if(u=="G")v*=1024; else if(u=="B")v/=1048576; t=($2 in name)?name[$2]:"other"; s[t]+=v; all+=v}
    END{printf "TOTAL|%.1f\n",all/1024; for(i in s) printf "%s|%.0f\n",i,s[i]}' | sort -t'|' -k2 -rn; }

pictures() { # moving wallpaper and screen saver: they keep the graphics chip busy all the time they are shown
  local n
  if [ ! -r "$WALL" ]; then row "Still wallpaper" hand "not found; look in System Settings > Wallpaper"
  elif plutil -convert xml1 -o - "$WALL" 2>/dev/null | grep -q 'wallpaper\.choice\.aerials'; then row "Still wallpaper" hand "to do: Wallpaper (a moving one is chosen for the desktop or the screen saver)"
  else row "Still wallpaper" hand ok; fi
  n=${SAVER-$(defaults -currentHost read com.apple.screensaver idleTime 2>/dev/null)}
  if [ "$n" = 0 ]; then row "Screen saver never starts" hand ok
  else row "Screen saver never starts" hand "to do: Lock Screen > Start Screen Saver when inactive (the screen turns off instead)"; fi
}
intel() { # apps without a version for Apple silicon; macOS has to translate them
  local a x kind found=""
  [ "$CHIP" = 1 ] || { row "No Intel-only apps" apps ok; return; }
  for a in "$APPS"/*.app "$APPS"/*/*.app; do
    x=$(defaults read "$a/Contents/Info" CFBundleExecutable 2>/dev/null) || continue
    kind=$(file -b "$a/Contents/MacOS/$x" 2>/dev/null)
    case "$kind" in *arm64*) ;; *x86_64*) found="$found, $(basename "$a" .app)";; esac
  done
  if [ -z "$found" ]; then row "No Intel-only apps" apps ok; else row "No Intel-only apps" apps "look for an Apple silicon version: ${found#, }"; fi
}
settings() {
  echo "## Settings"; echo; echo "| Setting | How | Result |"; echo "|---|---|---|"
  local how dom key type want what where page now
  while IFS='|' read -r how dom key type want what where page; do
    case "$how" in ''|\#*) continue;; esac
    now=$(defaults read "$dom" "$key" 2>/dev/null) || now=""
    if [ "$(norm "$now")" = "$(norm "$want")" ]; then row "$what" "$how" ok
    elif [ "$how" = auto ]; then row "$what" "$how" "to do: scripts/apply.sh"
    elif [ "$how" = optional ]; then row "$what" "$how" "on; if not used: $where"
    else row "$what" "$how" "to do: $where"; fi
  done < "$CONF"
  pictures; intel
}

report() {
  local T used; T=$(mktemp -d)
  batt() { sed -n -E "s/.*$1\" : \"?([^\",]*).*/\1/p" "$T/batt" | head -1; }   # from the data, so it works in every language
  apps > "$T/apps" & top -l 2 -s 5 -n 8 -o power -stats command,cpu,power > "$T/top" & system_profiler -json SPPowerDataType > "$T/batt" 2>/dev/null & wait
  echo "# Mac check, $(date '+%Y-%m-%d %H:%M')"; echo
  echo "- $(sysctl -n machdep.cpu.brand_string), $(gb "$(sysctl -n hw.memsize)") memory, macOS $(sw_vers -productVersion)"
  echo "- Running for:$(uptime | sed -E 's/.*up(.*), [0-9]+ users?.*/\1/')"; echo
  echo "## Load now"; echo; echo "| What | Now | Good |"; echo "|---|---|---|"
  used=$(sysctl -n vm.swapusage | sed -E 's/.*used = ([0-9.]+)M.*/\1/')
  row "Swap used (disk standing in for memory)" "$(awk -v u="$used" 'BEGIN{printf "%.1f GB",u/1024}')" "under 2 GB"
  row "Memory all programs ask for" "$(awk -F'|' '/^TOTAL/{print $2}' "$T/apps") GB" "below 1.5 x the memory"
  row "Free memory" "$(memory_pressure 2>/dev/null | awk '/free percentage/{print $NF}')" "above 30%"
  row "CPU idle" "$(awk '/^CPU usage/{v=$7} END{print v}' "$T/top")" "above 70% when nothing runs"
  row "Free disk" "$(df -g /System/Volumes/Data | awk 'NR==2{print $4}') GB" "above 30 GB"
  echo; echo "## Memory by app"; echo; echo "| App | MB |"; echo "|---|---:|"
  grep -v '^TOTAL' "$T/apps" | head -8 | awk -F'|' '{printf "| %s | %s |\n",$1,$2}'
  echo; echo "## Energy by process (100 = one CPU core)"; echo; echo "| Process | CPU % | Energy |"; echo "|---|---:|---:|"
  awk '/^COMMAND/{n=0} {r[n++]=$0} END{for(i=1;i<n;i++) if(r[i]!=""){c=split(r[i],a," "); p=a[1]; for(j=2;j<=c-2;j++)p=p" "a[j]; printf "| %s | %s | %s |\n",p,a[c-1],a[c]}}' "$T/top" | head -6
  echo; settings
  echo; echo "## Battery and power"; echo
  if grep -q cycle_count "$T/batt"; then
    echo "- Battery: $(batt maximum_capacity) of its first capacity, $(batt cycle_count) cycles, condition $(batt 'battery_health')"
    echo "- Charge now: $($PMSET -g batt | grep -oE '[0-9]+%' | head -1). Check the charge limit by hand: Battery > Charging > (i)"
  else echo "- No battery (desktop Mac)"; fi
  echo; "$ROOT/scripts/power.sh" | sed -n '/^|/p'; echo
  rm -rf "$T"
}

case "${1:-}" in
  --security) security;;
  --settings) settings;;
  --save) mkdir -p "$ROOT/reports"; f="$ROOT/reports/$(date +%Y-%m-%d_%H%M).md"; { report; security; } | tee "$f"; echo "Saved: $f";;
  '') report; security || true;;
  *) sed -n '2,6p' "$0"; exit 2;;
esac
