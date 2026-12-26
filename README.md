# 🍎 Mac-Optimize

**Your Mac spends part of its day being pretty. This gives it the day off.**

Out of the box, macOS animates, blurs, bounces, syncs and serves you a slow-motion film of a canyon. Lovely. It also uses processor, memory and battery that you
paid for. This project turns off the fancy bits you will not miss, keeps the ones that protect you, and lets you undo all of it.

No app to install. No "cleaner". No magic. Just macOS settings, checked with real measurements.

## 🎬 The usual suspects

We put a power meter on a MacBook Air M3 and asked every effect to explain itself.

| Suspect | Alibi | Verdict |
|---|---|---|
| 🏞️ Moving wallpaper or screen saver | "I'm relaxing." | **Guilty.** The whole Mac went from 2.4 W to 3.2 W |
| 🌀 Animated screen saver | "I'm *saving* the screen." | **Very guilty.** About 4.8 W, double a resting Mac |
| 🪟 See-through menus and windows | "I'm just glass." | Guilty, small fine. 18 to 31% more graphics energy while windows move |
| 🧞 Genie effect | "But I'm magic!" | Guilty. About twice the energy of the plain effect |
| 🧩 Desktop widgets | "I was asleep, officer." | Not proven. Released, but asked to leave the desktop |
| 🏃 Motion effects | "It wasn't me." | **Innocent!** Turning them off saved nothing. Keep them if you like them |

The full court records are in [docs/measurements.md](docs/measurements.md).

## 🚀 Let an AI agent do it

Download or clone this folder, open it in your agent, and say **"Optimize this Mac"**. Or call the skill by name:

| Agent | Type | Skill |
|---|---|---|
| Claude Code | `/optimize-mac` | [.claude/skills/](.claude/skills/optimize-mac/SKILL.md) |
| Codex | `$optimize-mac` | [.agents/skills/](.agents/skills/optimize-mac/SKILL.md) |
| DeepSeek Harness (`dsh`) | `/optimize-mac` | [.dsh/skills/](.dsh/skills/optimize-mac/SKILL.md) |
| Deep Code, Codewhale (DeepSeek-TUI) and others that read `.agents/skills` | pick `optimize-mac` in the skill list | [.agents/skills/](.agents/skills/optimize-mac/SKILL.md) |

It measures first, shows you every change, waits for your yes, and measures again. It never asks for your password. If it does, it is not our skill.

## 🛠️ Or do it yourself, like a legend

Open the Terminal app in this folder:

```
scripts/check.sh          # health check; looks, does not touch
scripts/apply.sh          # shows what would change; add --go to do it
scripts/power.sh          # battery settings; add --go to do it (macOS asks for your password)
```

A few switches only obey human fingers. They are in [docs/settings.md](docs/settings.md), and take about five minutes and half a coffee.

**Changed your mind?** `--go` saves your old settings and prints the command that puts them back.

## 🛡️ What we will never do for speed

Turn off updates, encryption, the firewall, the screen lock or any other protection. A fast Mac that belongs to somebody else is not an upgrade.
The [security rules](docs/security-rules.md) beat every tip, including ours.

## 🤔 Fair questions

**Will my Mac look ugly?** A little flatter. Think pancake, not pavement.

**Will it be twice as fast?** No, and be careful with anyone who says so. It will do less for nothing, which shows most in battery time and heat.

**What helps most?** Honestly? A restart once a week. On our test Mac it cut the swap (disk space that stands in for memory) from 8.4 GB to 1.7 GB. Then the still wallpaper.

**Which Macs?** Tested on macOS 27.3 with an Apple M3. On other versions a switch may have moved; `scripts/check.sh` shows what your Mac has.

## 🗺️ What lives where

| Place | What is in it |
|---|---|
| [docs/settings.md](docs/settings.md) | Every setting, where it is, and why |
| [docs/battery.md](docs/battery.md) | More hours today, more years in total |
| [docs/measurements.md](docs/measurements.md) | What we measured, and how |
| [docs/security-rules.md](docs/security-rules.md) | The red lines |
| [settings.conf](settings.conf), [scripts/](scripts/), [tests/](tests/) | The list, the scripts that use it, and the tests that keep them honest |

Reports and backups stay on your Mac, out of git. Found a setting that costs more than it gives? Measure it, and send it in. Bonus points for a good alibi.

## 📜 Licence

[MIT](LICENSE). Use it, change it, share it. It comes without a warranty, but with an undo button.
