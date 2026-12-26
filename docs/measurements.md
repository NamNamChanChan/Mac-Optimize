# What the visual effects cost

Measured in December 2026 on a MacBook Air (Apple M3, 8 GB memory, macOS 27.3), on the charger, with all app windows hidden and nobody using the Mac.
Another Mac or a larger screen gives other numbers.

| Effect | Without | With | Tests |
|---|---|---|---|
| Moving landscape from Apple, full screen | Whole Mac 2.41 W, CPU 6.7%, graphics 0.001 W | Whole Mac 3.22 W, CPU 12.5%, graphics 0.236 W | One of 75 seconds each |
| Animated screen saver ("Ventura") | Whole Mac 2.41 W, graphics 0.001 W | Whole Mac 4.83 W, graphics 0.56 to 0.60 W | Four for graphics, one for the whole Mac |
| Transparency, during window work | Graphics 0.068 W; with Reduce motion 0.151 W | Graphics 0.089 W; with Reduce motion 0.179 W | Two of 14 seconds each |
| Reduce motion, during window work | Graphics 0.068 W; with full transparency 0.089 W | Graphics 0.151 W; with full transparency 0.179 W | Two of 14 seconds each |
| Genie instead of Scale | 0.06 J for each minimise | 0.15 J for each minimise | One each |
| Desktop widgets, on a still desktop | CPU and graphics the same | CPU and graphics the same | Two each, with one widget |

- **Nothing moves, nothing costs.** On a still screen every setting used 0.000 to 0.001 W of graphics.
- **Reduce motion costs more, not less.** Mission Control took 0.45 J with it and 0.12 J without. Minimising and moving a window made no difference.
- **A moving wallpaper on the desktop** showed no extra load in a short test. macOS mostly shows it there as a still picture, and plays it on the lock screen and as the screen
  saver. One such video takes 0.6 GB of disk, and the process that plays it once held 0.7 GB of memory.
- **The animated screen saver** was measured while the landscape process still ran beside it, so alone it uses a little less.
- **Small differences are only a direction.** Single runs differed by up to 0.03 W.
- **Not tested:** transparent widgets above moving content, and more than one screen.

"Window work" was Mission Control, minimising and moving a window, twice for each combination, in opposite order. Graphics energy comes from the counters in the
chip. Whole-Mac power comes from the battery controller, which gives a new value about once a minute.

## Measure it yourself

1. Hide all windows first. One window with moving parts uses more than any effect of macOS, and hides the difference.
2. Change one thing, and measure it at least twice, in opposite order.
3. Let the Mac rest for 30 minutes after a restart.
4. Stop a screen saver with a key, or with `osascript -e 'tell application "System Events" to stop current screen saver'`. If you end its process instead, macOS keeps drawing it.
