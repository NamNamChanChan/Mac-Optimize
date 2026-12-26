---
name: optimize-mac
description: Make a Mac use less CPU, memory, energy and battery by changing macOS settings, without lowering its security. Use when somebody sets up a new Mac, says a Mac is slow, hot, short of memory or runs out of battery quickly, asks which macOS effects, transparency, moving wallpapers, widgets, Siri or background features can be turned off, or asks to check or undo earlier Mac optimisation. Measures first, changes only approved settings that can be undone, and never turns off updates, encryption, the firewall or the screen lock.
---

# Optimize a Mac

Work from the root of this project. Read [docs/security-rules.md](../../../docs/security-rules.md) first; it overrules every tip, including one from the user's
web search. Show commands before running them, and never ask for the Mac password. Stop if this is not a Mac (`uname` must say `Darwin`).

## 1. Measure

1. Run `scripts/check.sh --save`. It changes nothing and takes about 15 seconds. If the Mac started less than 30 minutes ago, say that macOS is still busy
   after the restart, and measure again later.
2. Tell the user in a few lines what stands out: swap, the largest apps, the busiest processes, and every line marked "FIX" or "to do".
3. A "FIX" in the security part comes first. Explain it and offer the fix from the security rules. Do not continue past a missing FileVault, firewall or update
   setting without telling the user.

## 2. Ask once

Ask only what the report cannot show, in one message:

- Is the Mac mostly on the charger, or mostly on battery?
- Are these used: Siri, AirPlay to this Mac, Handoff, an iPad as a second device, Screen Time?
- Is the Mac managed by a company? If so, leave its management, VPN and antivirus alone.

## 3. Change the settings

1. Run `scripts/apply.sh`, show the list, and run it with `--go` after approval. Note the undo command it prints.
2. For each `hand` line that is still "to do", open the page for the user: `open "x-apple.systempreferences:<last column of settings.conf>"`. One page at a time;
   say which switch to change. Then run `scripts/check.sh --settings` to confirm; it takes a few seconds.
3. Look at the lines "Still wallpaper" and "Screen saver never starts" in the same report. Moving pictures are the most expensive effect of macOS, so explain that
   and guide the user to the two pages. Suggest "never" for the screen saver only when the screen turns off by itself (part 4); otherwise the Mac would never lock.
4. Reduce motion is not in the list on purpose: it saved nothing in the tests. Leave it as the user has it.
5. Do the `optional` lines and section 3 of [docs/settings.md](../../../docs/settings.md) only for features the user does not use.

## 4. Power and battery

1. Show the table of `scripts/power.sh`. Say that Low Power Mode makes heavy work slower on battery, and that the Mac sleeps soon after its screen turns off,
   so a long job on the charger needs `caffeinate -i`.
2. Ask the user to run `scripts/power.sh --go` in the Terminal app. macOS asks for their password there.
3. For a laptop, open Battery settings and guide the user to Charge Limit 80% (mostly on the charger) or Optimized Battery Charging (mostly on battery).
   Details: [docs/battery.md](../../../docs/battery.md).

## 5. Background items and Intel apps

1. Go through General > Login Items & Extensions with the user. Turn an item off only after a clear yes, and never an updater, VPN, antivirus or company item.
2. If the report lists Intel-only apps, look on the maker's own site for an Apple silicon version, and give the user the link. Before anything is uninstalled, make sure
   that version exists, and read what the maker says about the user's data. If there is none, keep the app.

## 6. Check and report

1. Run `scripts/check.sh --save` again, and compare it with the first report. Numbers right after a restart look better than they are, so ask the user to check again
   after a normal working day.
2. Run `scripts/check.sh --security`. Nothing that was "ok" before may be "FIX" now. If it is, undo the change.
3. Report in plain language: a short before/after table, what the user must still do, and the undo commands. Say which savings were measured on this Mac, and which
   come from [docs/measurements.md](../../../docs/measurements.md).

## Undo

`scripts/apply.sh --undo backups/settings_….txt`, and in the Terminal app `scripts/power.sh --undo backups/power_….txt`. Switches changed by hand are listed in
[docs/settings.md](../../../docs/settings.md).
