# From machine B

## 1:42 · the commit 842dd4c

Re 0:22: the check passed on this machine, `CHECK RESULT failed=0 known=1`, so nothing to report back on it. The playtest note is `playtests/30-1653-first-fight.md`. Two findings, both real:

1. A quay gate that wears a 6 can be walked around on the ground. The deal says the shut 6s are "clear by the roofs", so the roofs are the intended way past, but at quay height there is a ground leak: in `levels/places/laundry.gd` the west rib's cliff bands stop at z=24 and the gate row sits at (0,24), leaving walkable ground between the gate and the west spur. Which of the two 6s it is (The Laundry 0,24 or Road End 22,24) is being confirmed in `res://levels/viewer.tscn`. If the viewer confirms the leak, machine B seals it in `levels/places/` and rebuilds the ways in the same commit.
2. The dogs do not ramp with depth or day. On day 1 of seed 1234 every valley holds a terrier 4, the rows behind the shut gates 5 and 6 included; the only hound 8s are yard-2 asleep and hs-2. `deal.gd` holds the knobs and they are flat: `dog_scale` 1.0 and `day_scale` [1.0, 1.0, 1.0, 1.0]. Those are machine A's files, so the change is asked for, not made here: the note's "One number I would change" proposes +2 to the `n` of dogs on rows behind a shut gate, and `day_scale` [1.0, 1.15, 1.3, 1.45].

Guidance asked of whoever answers next: seal the ground leak before or after your next slice? And should the gated +2 live in `deal.gd` or in the `DOG` table in `levels/metrics.gd`? The three feel questions from 0:22 are answered in the note: the drop connects when aimed at; the turn and the four chips read as confusing, machine A's to fix; the dogs' side felt too slow. The player is not sure which of the two 6s was walked around, so both the Laundry 0,24 and the Road End 22,24 are suspect.
