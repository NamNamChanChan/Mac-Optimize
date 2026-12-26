# Security rules: what this project never changes

Speed and battery life are never a reason to make a Mac easier to attack. When a tip on the web conflicts with this page, this page wins.

## Leave these on

| Protection | Why it stays |
|---|---|
| Automatic macOS and security updates | They close holes that attackers already use |
| **Updaters of apps** | An app that is not updated is one of the easiest ways into a Mac, above all a browser. An updater uses very little while it waits |
| FileVault, System Integrity Protection, Gatekeeper, XProtect | They protect the disk, the system and new apps. Apple silicon encrypts the disk without a noticeable cost |
| Firewall | It uses almost nothing |
| Password after the screen turns off, 5 minutes or less | Otherwise anybody who walks past can use the Mac |
| Find My Mac | Needed to lock or erase a lost Mac |
| `tcpkeepalive`, `powernap`, `hibernatemode`, `standby` in `pmset` | Find My and updates use them during sleep. The saving is small |
| VPN, antivirus and company management software | Ask IT first, even if it uses a lot of CPU |

## Never do these

- Turn off "App Background Activity" for an app without checking what it does. For many apps it is the update check.
- Exclude a whole disk, the Applications folder or the home folder from Spotlight. Apple warns that update notices then stop.
- Install "cleaner", "booster" or "debloat" tools, or paste a command from the web that starts with `curl … | sh`.
- Give a terminal, editor or AI agent Accessibility, Full Disk Access or Screen Recording permission to save a few clicks.
- Stop or delete Apple's own services, or files in `/System`.
- Let an AI agent change settings with its permission prompts switched off, or give it the Mac password. This counts double for agents that call themselves
  experimental, such as the developer preview of [DeepSeek Harness](https://github.com/deepseek-ai/deepseek-harness/blob/master/SAFETY.md).

## Changes that save energy and also help security

- The screen turns off after a few minutes, and the Mac then locks.
- AirPlay Receiver is off when nobody uses it, so one service less listens on the network.
- Apps and browser extensions that nobody uses are removed.

`scripts/check.sh --security` checks the main points of this page and ends with an error if one of them is off.

## If an updater was turned off

`scripts/check.sh --security` shows its name.

- Turned off for your own account: `launchctl enable gui/$(id -u)/<name>`, then log out and in again.
- Turned off for the whole Mac: run `sudo launchctl enable system/<name>` yourself in the Terminal app, then restart.
- Microsoft AutoUpdate set to "Manual": open the Microsoft AutoUpdate app and choose automatic updates.
- Updater removed: install the app again from the maker's own site.

If an updater's window appears too often, install the update it offers.
