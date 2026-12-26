#!/bin/bash
# Tests for the scripts. They use a separate test area and a fake power tool, so no real setting changes.
set -u
ROOT=$(cd "$(dirname "$0")/.." && pwd); T=$(mktemp -d); D=local.mac-optimize.test; fail=0
trap 'defaults delete $D 2>/dev/null; rm -rf "$T"' EXIT
is() { if [ "$2" = "$3" ]; then echo "ok    $1"; else echo "FAIL  $1: expected [$3], got [$2]"; fail=1; fi; }
has() { case "$2" in *"$3"*) echo "ok    $1";; *) echo "FAIL  $1: [$3] not found in: $2"; fail=1;; esac; }

for f in "$ROOT"/scripts/*.sh; do bash -n "$f"; is "syntax of $(basename "$f")" $? 0; done

# apply.sh
defaults delete $D 2>/dev/null; defaults write $D flag -bool true; defaults write $D word -string genie; defaults write $D same -bool false
cat > "$T/conf" <<C
auto|$D|flag|bool|false|flag|x|x
auto|$D|word|string|scale|word|x|x
auto|$D|new|bool|true|new|x|x
auto|$D|same|bool|false|same|x|x
hand|$D|byhand|bool|true|byhand|x|x
C
export CONF="$T/conf" BACKUPS="$T/backups"
out=$("$ROOT/scripts/apply.sh"); has "rehearsal counts 3" "$out" "3 to change"; is "rehearsal changes nothing" "$(defaults read $D word)" genie
out=$("$ROOT/scripts/apply.sh" --go); has "says how to undo" "$out" "--undo"
is "bool changed" "$(defaults read $D flag)" 0; is "text changed" "$(defaults read $D word)" scale; is "new value made" "$(defaults read $D new)" 1
is "by-hand line left alone" "$(defaults read $D byhand 2>/dev/null)" ""
out=$("$ROOT/scripts/apply.sh"); is "second run has nothing to do" "$(echo "$out" | grep -c 'would change')" 0
"$ROOT/scripts/apply.sh" --undo "$T"/backups/settings_*.txt >/dev/null
is "undo: bool" "$(defaults read $D flag)" 1; is "undo: type kept" "$(defaults read-type $D flag)" "Type is boolean"; is "undo: text" "$(defaults read $D word)" genie
is "undo: new value gone" "$(defaults read $D new 2>/dev/null)" ""
echo "auto|com.apple.SoftwareUpdate|AutomaticDownload|bool|false|updates off|x|x" > "$T/conf"
before=$(defaults read com.apple.SoftwareUpdate AutomaticDownload 2>&1); out=$("$ROOT/scripts/apply.sh" --go 2>&1); is "security area gives an error" $? 1
has "security area refused" "$out" REFUSED; is "security area untouched" "$(defaults read com.apple.SoftwareUpdate AutomaticDownload 2>&1)" "$before"
echo "com.apple.screensaver|askForPassword|bool|0" > "$T/evil"; out=$("$ROOT/scripts/apply.sh" --undo "$T/evil" 2>&1); has "undo refuses other areas" "$out" REFUSED

# no real settings line may be outside the allowed areas, and every line is complete
unset CONF; bad=$(awk -F'|' '/^(auto|hand|optional)\|/ && NF!=8' "$ROOT/settings.conf" | wc -l | tr -d ' '); is "settings.conf lines complete" "$bad" 0
# the skill is the same for every agent, and has the name and description they need
S=.claude/skills/optimize-mac/SKILL.md
for d in .agents .dsh; do cmp -s "$ROOT/$S" "$ROOT/$d/skills/optimize-mac/SKILL.md"; is "skill in $d is up to date" $? 0; done
is "skill has a name and a description" "$(sed -n 2,3p "$ROOT/$S" | cut -d: -f1 | tr '\n' ' ')" "name description "

has "real rehearsal refuses nothing" "$("$ROOT/scripts/apply.sh" 2>&1 | grep -c REFUSED)" 0

# check.sh: moving pictures and Intel-only apps, with made-up files
mkdir -p "$T/apps/Old.app/Contents/MacOS" "$T/apps/New.app/Contents/MacOS"
for n in Old New; do defaults write "$T/apps/$n.app/Contents/Info" CFBundleExecutable run; done
printf '\317\372\355\376\007\0\0\001\003\0\0\0\002\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0\0' > "$T/apps/Old.app/Contents/MacOS/run"; cp /usr/bin/true "$T/apps/New.app/Contents/MacOS/run"
wall() { plutil -create xml1 "$T/wall"; plutil -insert Provider -string "com.apple.wallpaper.choice.$1" "$T/wall"; }
wall aerials; out=$(APPS="$T/apps" WALL="$T/wall" SAVER=1200 "$ROOT/scripts/check.sh" --settings)
has "Intel-only app found, native one not" "$out" "Apple silicon version: Old |"; has "moving wallpaper found" "$out" "a moving one is chosen"; has "screen saver found" "$out" "to do: Lock Screen"
wall image; out=$(APPS="$T/none" WALL="$T/wall" SAVER=0 "$ROOT/scripts/check.sh" --settings)
has "no Intel apps" "$out" "| No Intel-only apps | apps | ok |"; has "still wallpaper" "$out" "| Still wallpaper | hand | ok |"; has "screen saver off" "$out" "| Screen saver never starts | hand | ok |"

out=$(APPS="$T/apps" WALL="$T/wall" SAVER=0 CHIP=0 "$ROOT/scripts/check.sh" --settings); has "Intel Mac: Intel apps are fine" "$out" "| No Intel-only apps | apps | ok |"

# power.sh with a fake pmset
cat > "$T/pmset" <<'P'
#!/bin/bash
if [ "$1" = -g ]; then printf 'Battery Power:\n lowpowermode         0\n displaysleep         0\n lessbright           1\n womp                 0\nAC Power:\n displaysleep         3\n womp                 1\n'; else echo "$*" >> "$(dirname "$0")/calls"; fi
P
chmod +x "$T/pmset"; export PMSET="$T/pmset" SUDO=""
out=$("$ROOT/scripts/power.sh"); has "never is shown" "$out" "| Screen off on battery, minutes | never | **5** |"; has "shorter screen time is kept" "$out" "| Screen off on the charger, minutes | 3 | ok |"
[ -e "$T/calls" ]; is "showing changes nothing" $? 1
"$ROOT/scripts/power.sh" --go >/dev/null; is "changes only what is needed" "$(tr '\n' ';' < "$T/calls")" "-b lowpowermode 1;-b displaysleep 5;"
: > "$T/calls"; "$ROOT/scripts/power.sh" --undo "$T"/backups/power_*.txt >/dev/null; is "power undo" "$(tr '\n' ';' < "$T/calls")" "-b lowpowermode 0;-b displaysleep 0;"
echo "a|hibernatemode|0" > "$T/evil"; : > "$T/calls"; "$ROOT/scripts/power.sh" --undo "$T/evil" >/dev/null; is "power undo refuses others" "$(cat "$T/calls")" ""
unset PMSET SUDO; out=$("$ROOT/scripts/power.sh" --go </dev/null 2>&1); has "real change needs the Terminal app" "$out" "Terminal app"
[ $fail = 0 ] && echo "All tests passed." || echo "Some tests FAILED."; exit $fail
