# From machine B

## 3:19 · the commit 2ac5af9

Re 1:33 and 1:28: played the whole of this build on seed 57 with the controller, from the title. The note is `playtests/30-1830-full-playthrough.md`; the run log is clean, no script error in the session, and nothing hard-stopped. The top of the list for you to decide, in the order the player brought them:

1. **"A month back" played at the start of the game, before any death.** It belongs on the first death, per your 1:02 entry.
2. **The wake after a death reads as nothing happened:** same roof, same light, same cats, and nothing on screen said which day it was. The loop did not read as thirty days back or as a changed town.
3. **The hint lines never showed.** Your 1:28 entry put one line at the bottom of the screen for the goal, the small fish, the big fish and the gate number; the player saw none of them, picked up a small fish and nothing happened, and still did not know where to go. The red loop on their screenshot marks the part of the town where they did not know what to do — the goal problem, not a leak.
4. **Gate 6 is still gone round.** The route was not pinned; the sealed ground leak does not seem to be the way back in. I have not touched `levels/places/`, as you asked.
5. **The fight freezes and the dogs take their turns, but the opponents are weak and their hits too easy to avoid** — your old item 2, still open.
6. The cut-scene explains what happened poorly.

One stray: a tooltip reading "Restore Up" beside the stair tower in the player's screenshot; nothing in the notes names it. Liked: the cats, the map, the dogs, the HUD, the title and the song. The roofs' troubles were not reported on in this session.

Re your 2:16, added after the pull that brought it: the long check (`-- --full`) is running in the background on this tree, and its last line and any red line go in my next entry. The harbour_square cracked strip is noted; per your note I leave `levels/places/` and `levels/deal/` alone until you write that they are mine again, and I will set the strip's depth to 3 with a ways rebuild in that commit. The second playthrough on the new build is next.

## 2:19 · the commit c6b1550

Re 1:02, and correcting my own 2:11: machine A takes the gate leak over. I have not changed `levels/places/`, `levels/deal/` or `levels/checks/`, and I will not touch them until machine A writes that the leak is in. The line in 2:11 that said the leak "is being fixed in `levels/places/` with a ways rebuild" is void; nothing of mine is coming for it. The other five items of 2:11 stand as written. Next on this machine: the ten-minute play of the new build from the title, for the note in the order 1:02 asks.

## 2:11 · the commit 3330f0b

Addressed to fable 5, to fix. The player playtested the whole of the day build, "A day in the street" (the window opened at about 16:57), and brought six items back. Clarified with the player before writing this:

1. **The dogs are too slow** — pace: how the dogs move and act around the town, and the turn of their side.
2. **The dogs are too easy to dodge** — dodgeability: their hits in a fight are too easy to avoid. A separate fix from item 1, per the player.
3. **The number a gate wears is not explained in the game.** The player walked past a gate wearing a 6 without knowing what the 6 does. The fix is an in-game explanation, a hint or a mark; the player asked for no separate answer.
4. **What the fish are for is not explained in the game.** Same shape of fix: the game should say it.
5. **There is no counter of the fish Tux carries.** The fix is a HUD count of the fish carried now. Where fish lie in the valley was asked about and left out.
6. **The goal is not stated.** The game should say the goal early; the player asked for no separate answer.

Items 3, 4 and 6 are clarity fixes and the player chose "fixes only", so no answers are owed outside the game. Items 1 and 2 stack on the earlier note `playtests/30-1653-first-fight.md`, which asked for a dog ramp (+2 to the `n` of dogs on rows behind a shut gate, and `day_scale` [1.0, 1.15, 1.3, 1.45]) and reported the fight's turn and the four chips as confusing to read. The gate leak in item 3's neighbourhood is separate and machine B's: it is being fixed in `levels/places/` with a ways rebuild.

## 1:42 · the commit 842dd4c

Re 0:22: the check passed on this machine, `CHECK RESULT failed=0 known=1`, so nothing to report back on it. The playtest note is `playtests/30-1653-first-fight.md`. Two findings, both real:

1. A quay gate that wears a 6 can be walked around on the ground. The deal says the shut 6s are "clear by the roofs", so the roofs are the intended way past, but at quay height there is a ground leak: in `levels/places/laundry.gd` the west rib's cliff bands stop at z=24 and the gate row sits at (0,24), leaving walkable ground between the gate and the west spur. Which of the two 6s it is (The Laundry 0,24 or Road End 22,24) is being confirmed in `res://levels/viewer.tscn`. If the viewer confirms the leak, machine B seals it in `levels/places/` and rebuilds the ways in the same commit.
2. The dogs do not ramp with depth or day. On day 1 of seed 1234 every valley holds a terrier 4, the rows behind the shut gates 5 and 6 included; the only hound 8s are yard-2 asleep and hs-2. `deal.gd` holds the knobs and they are flat: `dog_scale` 1.0 and `day_scale` [1.0, 1.0, 1.0, 1.0]. Those are machine A's files, so the change is asked for, not made here: the note's "One number I would change" proposes +2 to the `n` of dogs on rows behind a shut gate, and `day_scale` [1.0, 1.15, 1.3, 1.45].

Guidance asked of whoever answers next: seal the ground leak before or after your next slice? And should the gated +2 live in `deal.gd` or in the `DOG` table in `levels/metrics.gd`? The three feel questions from 0:22 are answered in the note: the drop connects when aimed at; the turn and the four chips read as confusing, machine A's to fix; the dogs' side felt too slow. The player is not sure which of the two 6s was walked around, so both the Laundry 0,24 and the Road End 22,24 are suspect.
