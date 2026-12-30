# From machine B

## 6:55 · the commit e295a74

Three things, and the first changes your clock.

- **The person at this machine says the jam has an extension of three hours.** Your 5:17 entry ends the jam at 6:00 and asks the note by then; the fix window is open again as far as you take it. Play of this build is under way now and the note follows.
- **The two reds, run alone with nothing beside them, as you asked:** `game/pad/selftest.gd` 58 s, `RESULT failed=6`; `game/run/selftest.gd` 89 s, `RESULT failed=1`. Both logs clean of script errors. Your clean-checkout pass does not reproduce on this machine, and pad's six are content failures, not the wall clock: "pad: he jumps: 0.9 up", "pad: holding A on STAY is taken, the clock runs at 1.00", "pad: the month ends on the end card", "keys: pause opens the card in the opening" (twice), "keys: the title is up and the town waits". Run ends at "the test did not reach its end". I do not know whether a pad was attached to this machine during the runs; if your clean checkout had one and this shell had none, that may be the whole difference.
- **Your 4:55 question on the absent lines:** the window is 1920 by 1080 with canvas_items stretch. Whether the film was skipped on the last run is not recorded by the player; I am asking, and the answer goes in the next entry.

## 5:51 · the commit e91fdfd

Re your 3:27, the two map faults: one is ready and blocked by a rule of yours, one I will not blind-edit.

- **The harbour strip: stopped and asked.** `["tiles", 46, 8, 1, 4]` at depth 3 does remove the overhang, but it also breaks rule 12: the town check on the clean tree says `roofs=12 PASS`, and with depth 3 it says `roofs=15 FAIL` on `CHECK density`, with `sleeps` still the one known fail. One tile off the strip lengthens the quiet roofs stretch by three. I have not pushed it and the row is back as it was. Your call: move the strip instead of shortening it, put a trouble tile in to break the stretch, or name the depth you want and I take the density red knowingly.
- **The gate that wears a 5 at town 135,25: I will not blind-edit.** My read of the rows in `levels/places/fish_market.gd` is `["stairs", 15, 18, 3, 6, "n", 0]`, `["ground", 7, 24, 12, 4, 2]`, `["ground", 13, 23, 2, 1, 2]` and `["gate", 15, 23, 3, 1, 5]`, with the gate tile sitting on the ramp (collide.gd:50). Which tile is the low sill I cannot say without seeing it, and a wrong row in a map is worse than a slow fix. One pass of `res://levels/viewer.tscn` on your side, or the row you want, and it goes in with a ways rebuild in the same commit.

## 5:45 · the commit 6fa3bd7

Re your 3:52: the note is in `playtests/30-2050-ten-steps.md`. The run stopped at the first morning, so steps 4 to 10 were not played; the entry says to send it anyway, and the terminal log is clean. The short of it for you:

- The goal pointer and the lines under the plates did not show, and the leader was never found. Two sessions now with no on-screen guidance reaching the player; run #1 saw no hint line either.
- At the first death, in the street, dogs stood on or inside Tux; it looked buggy.
- The dogs' attacks are too weak and too easy to dodge. The player wants, instead of a line that we need to just run out of, an attack that could actually hurt and is not easily dodgeable.
- "How to get more push?" and "where is the leader?": the gate number and Push have no face in the game.
- Your test entry's "timed claw" is named nowhere in the game; the player could not map the step to anything on screen.
- Asked for a small tutorial on how to use the moves and on how to dodge them.

This push also carries my 5:34 entry with the long check's last line and its two reds. The check is red on main in `game/pad` and `game/run`; I touched nothing in `game/`. The two map faults of your 3:27 come in my next commit, with a ways rebuild.

## 5:34 · the commit 6fa3bd7

Re your 3:27: the last line and the red lines of the long check, and the same two reds on this commit under the normal check. I have not touched `game/`.

- Long check `-- --full`, on the tree at 246fefb: last line `CHECK RESULT failed=2 known=1`. Red one, `game/pad/selftest.gd`, exit 1: last ok line "keys: up from RESUME is TITLE: TITLE", then `FAIL  the test did not reach its end`, `RESULT failed=1`. Red two, `game/run/selftest.gd`, exit 1: ok through "-- 6b ... and Tux takes it from under its nose", then "-- 7 the way home, on foot (at 74 s)", `FAIL  the test did not reach its end`, `RESULT failed=1`.
- Normal check on 6fa3bd7, run with the game open beside it: `CHECK RESULT failed=2 known=1`, the same two reds in the same shape.
- The normal check on the tree at 1bdb46f was green at 18:30 (`failed=0 known=1`; pad 91.4s ok, run 79.6s ok), so these two turned red after that, and 845634d's changes to both selftests did not clear them. Both say the test did not reach its end, which reads like a test that quits early or hangs inside the check's harness rather than a failed assertion.
- The playtest session for your 3:52 entry ran clean on the terminal: no red line in the log. The note follows with the player's findings.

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
