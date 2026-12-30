# The frame-time probe

`probe.gd` plays the real main scene at five moments and prints frame times. It changes nothing in the game.

```
godot --path . --resolution 1920x1080 --script res://game/perf/probe.gd -- moments        # 300 frames at each moment
godot --path . --resolution 1920x1080 --script res://game/perf/probe.gd -- parts last 7   # one part off at a time, from part 7
godot --path . --resolution 1920x1080 --script res://game/perf/probe.gd -- fixes last     # the three fixes, alone and together
godot --headless --path . --script res://game/perf/probe.gd -- scripts last               # script time by file, no window needed
```

The moments are `home`, `lane`, `last`, `fight` and `roofs`. A run ends by itself in under 40 seconds.
Only a strip of the window shows, at the right edge. A covered window is not drawn: the probe leaves those frames out and says how many.
Frame and GPU times from a headless run mean nothing.

## Measured on 30 December 2026

Commit 2ac5af9, an Apple M4 Max, a debug build, V-Sync off, 1920 by about 934 pixels, other programs running. Median milliseconds.

| Moment | Dogs | Frame | GPU |
|---|---|---|---|
| Home | 10 | 4.9 | 2.1 |
| Lane, two dogs near | 10 | 6.9 | 2.3 |
| Last day | 31 | 7.8 to 8.1 | 2.1 |
| Fight with three dogs | 10 | 4.4 | 1.9 |
| Roofs, seed 57's opening | 30 | 8.0 | 2.1 |

On the last day, posing the 34 animals off the screen costs 2.5, the sun's shadows 1.0 and the numbers over the dogs 0.8.
The three fixes tried together took the frame from 8.0 to 3.4, measured once.

Not measured: a mid-range laptop, an exported build, and the ink lines, the ghost silhouettes and the veil switched off in a window.
