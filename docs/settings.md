# macOS settings to turn off

Tested on macOS 27.3. `scripts/check.sh --settings` shows the state of each one on your Mac. The list the scripts use is [`settings.conf`](../settings.conf).
What each effect costs is in [measurements.md](measurements.md).

## 1. Set by the script

`scripts/apply.sh` shows the changes, `scripts/apply.sh --go` makes them, and `--undo` puts them back. No password is needed.

| Setting (all in Desktop & Dock) | Change | Why |
|---|---|---|
| Minimize windows using | Scale effect | About half the graphics energy of the Genie effect |
| Animate opening applications | Off | No bouncing icons to draw |
| Magnification | Off | No redrawing when the pointer passes the Dock |
| Stage Manager | Off | No live previews of other windows |
| Show Widgets on the desktop | Off | Widgets refresh in the background |

## 2. By hand, on every Mac

macOS does not let a script change these.

| Setting | Change | Where |
|---|---|---|
| Wallpaper | A still picture | Wallpaper |
| Screen saver | Never | Lock Screen > Start Screen Saver when inactive. **Only if the screen turns off by itself**, because that is what locks the Mac |
| Reduce transparency | On | Accessibility > Display |
| Auto-play animated images | Off | Accessibility > Motion |
| Use iPhone widgets | Off | Desktop & Dock |
| Login items and background items | Off for apps you do not use, but never for an updater, a VPN, antivirus or company software | General > Login Items & Extensions |

An AI agent, or you in the Terminal app, can open the right page with `open "x-apple.systempreferences:<page>"`. The pages are in `settings.conf`.

## 3. By hand, only if you do not use the feature

| Feature | Where | What you lose |
|---|---|---|
| AirPlay Receiver | General > AirDrop & Handoff | Showing an iPhone screen on the Mac |
| Handoff | General > AirDrop & Handoff | Passing work and copied text between Apple devices |
| Siri | Siri > Turn Off Siri | Siri and Siri AI. The saving is small: 60 to 100 MB of memory on our Mac |
| Notification summaries | Notifications > Summarize Notifications | Short AI summaries |
| Mail summaries | Mail > Settings > Viewing > Summarize Message Previews | Short AI summaries |
| App & Website Activity | Screen Time | The record of time spent in each app. Keep it if limits are set for a child |
| Universal Control | Displays, if the Mac shows it | One keyboard and mouse for a Mac and an iPad |
| Spotlight in folders with very many small files, such as code | Spotlight > Search Privacy | Finding files in those folders. Never add a whole disk, the Applications folder or the home folder |

macOS 27 has no single switch for Apple Intelligence. Each feature has its own, as
[Apple describes](https://support.apple.com/guide/mac-help/mchlb2e44f94/mac). Do not delete its downloaded models by hand.

## 4. Apps made for Intel Macs

`scripts/check.sh --settings` lists them. A Mac with Apple silicon has to translate such an app while it runs. macOS 27 is the last version that
[runs them](https://support.apple.com/en-us/102527).

1. Look on the maker's own site for an Apple silicon version, and check that it really exists before removing anything.
2. Read what the maker says about removing the app. **Some apps lose your data when they are uninstalled.**
3. If there is no such version, keep the app, keep it updated, and ask the maker about macOS 28.

## 5. Two habits

- **Restart once a week.** On our Mac, swap went from 8.4 GB to 1.7 GB. macOS is busy for 10 to 30 minutes afterwards; that is normal.
- **Keep about 30 GB of the disk free.** macOS uses it when memory is full.

## Not worth doing

- **Reduce motion, for speed.** It saved nothing in our tests. It is a good setting for people who dislike movement.
- **"Free up memory" commands and apps.** macOS uses spare memory on purpose, and fills it again.
- **Turning off Spotlight completely.** Apps, Mail and update notices depend on it.
- **Hidden `defaults` tweaks for animation speed.** They do not lower the load, and often stop working after an update.
- **Stopping macOS services** such as `mediaanalysisd`. They finish by themselves. Stopping them for good means turning off System Integrity Protection, which the
  [security rules](security-rules.md) forbid.
