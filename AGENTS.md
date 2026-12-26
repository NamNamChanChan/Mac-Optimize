# Instructions for AI agents

This project makes a Mac use less CPU, memory and battery, through macOS settings only. It is for every Mac user, not for one person or company.
To set up or check a Mac, follow the skill `optimize-mac`: [Claude Code](.claude/skills/optimize-mac/SKILL.md), [Codex](.agents/skills/optimize-mac/SKILL.md),
[DeepSeek Harness](.dsh/skills/optimize-mac/SKILL.md). The text is the same in all three; read only your own.

## Rules

1. **Security comes first.** Read [docs/security-rules.md](docs/security-rules.md) before changing anything. Never make a Mac easier to attack
   to save CPU, memory or battery, even if asked for more speed. If a step could do that, leave it out and say why.
2. **Measure, change, measure again.** Run `scripts/check.sh --save` before and after. Do not promise a saving that was not measured.
3. **Ask before changing or removing anything.** Show what will change first. Never remove an app because it only looks unused.
4. **Never ask for, type or store the Mac password.** Give the command to the person, who runs it in the Terminal app.
5. **Do not ask for Accessibility, Full Disk Access or Screen Recording permission.** Settings a script cannot change are switched by hand.
6. **Every change can be undone.** Use the scripts, which save the old values in `backups/`. Do not type `defaults write` or `pmset` by hand.
7. Write to the person in plain language: what changed, what they must do themselves, and what it costs them.

## When you change this project

- Only macOS settings belong here. Tips for single apps, browsers or editors do not.
- Settings are listed once, in `settings.conf`. The scripts and the skill read them from there; update [docs/settings.md](docs/settings.md) too.
- Check a new tip against Apple's help pages for the macOS version in use. Many tips on the web are out of date.
- Edit the skill in `.claude/skills/optimize-mac/SKILL.md`, and copy it over the ones in `.agents/` and `.dsh/`. The tests check that they are equal.
- Run `tests/test.sh`. It must pass before a commit.
- Keep results of one Mac in `reports/` (not in git). A figure worth sharing goes in [docs/measurements.md](docs/measurements.md), without names, serial numbers or lists of
  somebody's apps.
- The README may be funny. The other pages, the scripts and the skill stay plain and short.
