# Battery: longer per charge, and longer life

Checked against Apple's pages for macOS 27 in December 2026. `scripts/power.sh` shows the first table for your Mac.

## More hours on one charge

| Setting | Advised | How | What it costs |
|---|---|---|---|
| Screen off on battery | 5 minutes or less | `scripts/power.sh --go` | The Mac locks and goes to sleep, so a long job stops |
| Screen off on the charger | 10 minutes or less | `scripts/power.sh --go` | The same. For a long job on the charger, use `caffeinate` (below) |
| Low Power Mode | Only on battery | `scripts/power.sh --go`, or Battery > Energy Mode | Heavy work runs slower on battery. Choose "Automatic" for a day with big builds |
| Slightly dim the display on battery | On | `scripts/power.sh --go` | A slightly darker screen |
| Wake for network access | Never on battery | `scripts/power.sh --go` | Shared printers and music do not wake the Mac |
| Wallpaper still, screen saver never | Yes | Wallpaper, and Lock Screen | Nothing. A moving picture used a third more power ([figures](measurements.md)) |
| Optimize video streaming while on battery | On | Battery > Options | HDR video plays as normal video |
| Keyboard light off after inactivity | 5 to 10 seconds | Keyboard | Nothing |
| Brightness | As low as is comfortable | Brightness keys | The screen is one of the biggest users |
| Bluetooth, drives and accessories not in use | Off or unplugged | | |

**Long jobs on the charger:** `caffeinate -i <command>` keeps the Mac awake until the command ends, and `caffeinate -i -t 7200` for two hours. The
screen still turns off and locks. Without it, the Mac sleeps about a minute after the screen turns off, and the job stops.

To see which app uses the most, click the battery icon in the menu bar, or open Activity Monitor > Energy.

## A battery that lasts more years

A battery ages through heat, through charge cycles, and by staying full. For a Mac that is mostly on the charger:

1. **Set Charge Limit to 80%.** System Settings > Battery > the (i) next to Charging. It needs Apple silicon and macOS 26.4 or later. Before a trip,
   choose "Charge to Full Now" in the battery menu. The Mac still charges to 100% now and then, to measure the battery correctly.
2. **Keep Optimized Battery Charging on** (same page). It is the choice for a Mac that is carried around every day.
3. **Keep it cool.** Not on a bed or in the sun, and not in a closed bag while it works. A MacBook Air has no fan.
4. **Check the health twice a year.** `scripts/check.sh` shows capacity and cycles. "Service Recommended" means it is time for a new battery.

These four are switched by hand, because macOS offers no command for them.

## What we leave alone

`powernap`, `tcpkeepalive`, `standby` and `hibernatemode` appear in many battery tips. Find My and updates use the first two during sleep, and Apple
advises care with the last. The saving is small, so they stay as they are ([security rules](security-rules.md)).

## Sources

Apple: [Charge Limit and Optimized Battery Charging](https://support.apple.com/en-us/102338) ·
[Battery settings](https://support.apple.com/guide/mac-help/mchlfc3b7879/mac) · [Save energy](https://support.apple.com/guide/mac-help/mh35848/mac) ·
[Power Modes](https://support.apple.com/en-us/101613) · [Lock Screen settings](https://support.apple.com/guide/mac-help/mh11784/mac) ·
the manual on the Mac itself (`man pmset`)
