# Movement and the number

**Status:** designed · **Updated:** 2026-12-30 · [GDD](../../design.md)

The cat runs, jumps, sneaks and climbs through a small town of roofs, ledges and lanes, and the player can start playing in seconds. How high the cat stands is its number, and the number is its hit. So getting somewhere high is both the platforming and the attack. This serves the main rule, "Gameplay goes first", and the pillar "The fall is the hit".

The run, the jump and the forgiving timings below were played in a grey-box street on 30 December 2026, and the owner's verdict was "love the movement, a lot of platforming great". The owner also asked for it to be tightened, on a stricter grid. Landing on a dog was almost impossible in that build, because only a button press counted. Rules 12 to 15 fix that and have been checked by scripts only.

## Rules

### Running and jumping

1. The cat runs in any direction on the ground plane. The camera does not turn with it (see [camera](../camera/design.md)).
2. A held jump rises 3 tiles. Letting go of jump early cuts the rise, and a quick tap rises between 0.6 and 0.8 of a tile, depending on when the button is let go (measured in `levels/collide/README.md`). [ASSUMPTION] The cut is applied the way the town walk applies it: on release the rising speed is multiplied by `CUT`, 0.45. The maps and the ways were measured with it. If a tap feels too low in the first hour, try 0.67 and play again. The animal has a short crouch before take off, which the controller triggers. [ASSUMPTION] for the owner to approve or change.
3. A jump pressed up to 0.1 seconds after walking off an edge still counts. A jump pressed up to 0.12 seconds before landing fires on landing.
4. **Claw catch.** A cat that falls up to 0.45 tiles short of a ledge catches the edge and pulls itself up in 0.18 seconds.
5. The cat walks up anything 0.35 tiles high or lower without a jump.
6. **Sneak.** A light push of the stick, or holding LB (Shift), moves the cat at 0.45 of a run. Birds stay put, a wire holds, and dogs smell the cat from half as far.
7. **Cloth bounces.** A jump pressed just as the cat lands on an awning or a washing line rises 4.5 tiles. Tux's Leap is added to every bounce off cloth, and to no other bounce (see [the build](../build/design.md)).
8. A cat can step or drop off any edge with no damage. Falling into the sea starts the morning again.
9. With the big fish in its mouth a cat runs at 0.85 of its speed, jumps 2.3 tiles, cannot catch a ledge and has no moves.

### The grid

10. One tile is one metre. Every platform, wall and lane sits on whole tiles. Heights are whole tiles, and the standard heights are 2 (one jump from the ground), 4 (one jump from a 2), 6 (the roofs) and 8 (lookouts).
11. The jump envelope the levels are built from:

| From | Clean landing | With a claw catch |
|---|---|---|
| A standing jump, straight up | 2 tiles higher | 3 tiles higher |
| A running jump on the flat | a gap of 5 tiles | |
| A running jump down one height step (2 tiles) | a gap of 6 tiles | |
| A bounce off cloth | 4 tiles higher | |

### The number and the landing

12. **Your number** is how far you would fall: the height of your feet above the ground under the spot you would land on, rounded to the nearest whole tile. In a town of terraces the same roof is a 2 over the lane behind it and a 6 over the lane in front. A full jump adds 3 at its top (2.94 measured, which rounds to 3), except from the street: a jump that starts there is worth 1 plus Hit and never knocks a dog over, because height is what hits. [ASSUMPTION] Catnip adds 3 for 12 seconds. Standing numbers on the grid are 2, 4 and 6, and 5, 7 and 9 at the top of a jump from them.
13. **Landing on a dog is the hit.** It counts when the cat is falling, its feet reach the dog's back, and the top of this fall was at least 0.9 tiles above the ground the dog stands on. The hit is the top of the fall minus that ground, rounded to the nearest whole tile. No button is needed.
14. **The pull.** While a cat is falling and a dog it could hit is within 1.8 tiles on the ground plane, the cat is pulled toward the dog at up to 6 tiles a second, unless the stick is pushed away. A cat that was roughly above a walking dog lands on it.
15. A dog that Tux flattens, or puts on its back, throws him back up, and a bigger dog throws him higher: about 6 tiles from a terrier and about 9 from a hound. A jump pressed within 0.12 seconds of the landing adds about 2. Landing on the next dog from there is how a chain is made. Only Tux bounces (see [the cats](../cats/design.md)).
16. Nothing drops through a roof. A dog under an awning cannot be landed on from above it.
17. Claw, Bat and Yowl work in the street exactly as in [the fight](../fight/design.md).

## Numbers

| Name | Value | Unit | What to watch in playtests |
|---|---|---|---|
| Run speed | 7.5 | tiles per second | |
| Ground acceleration | 60 | tiles per second squared | Does a turn feel instant? |
| Air acceleration | 40 | tiles per second squared | Can a jump be steered onto a dog? |
| Gravity, rising | 32 | tiles per second squared | |
| Gravity, falling | 1.5 times rising | | Does the fall feel heavy without feeling fast? |
| Full jump | 3 (2.94 measured) | tiles | |
| A tap jump | about 0.75 | tiles | [ASSUMPTION] for the owner to approve or change |
| Running jump on the flat | 5.9 | tiles | |
| Late jump off an edge | 0.1 | seconds | |
| Early jump before landing | 0.12 | seconds | |
| Claw catch | 0.45 short, within 0.35 of the edge, 0.18 to pull up | tiles, tiles, seconds | |
| Step height | 0.35 | tiles | |
| Sneak | 0.45 of a run | | |
| Cloth bounce | 4.5 | tiles | |
| With the big fish | 0.85 speed, jump 2.3 | | Is the way home a different problem from the way in? |
| Landing on a dog | within 0.9, from at least 0.9 up | tiles | Do 9 of 10 honest tries connect? |
| Pull toward a dog | within 1.8, up to 6 per second | tiles | Does it ever grab a cat that wanted to pass? |
| Thrown up by a dog | terrier about 6, hound about 9, leader about 11; about 2 more with a timed press | tiles | Is a chain of two dogs within reach of a new player? |
| Cat's half width | 0.28 | tiles | |

## Feel and UI

- A round shadow sits straight under the cat at all times. In a raised 3D view it is the only honest way to judge a landing.
- The dog a falling cat will land on shows a ring: green for flat, amber for on its back, cream for not enough. Coral stays for danger alone.
- The animal's squash, stretch, bracing and blinks come from the look layer, which only watches the body and never changes its speed or timing (see [look](../look/design.md)).
- Landing never locks the controls.

## Edge cases

- Two dogs are in reach of the pull: the cat goes to the nearer one and does not change its mind in the air.
- A cat lands on a dog while carrying the big fish: it slides off and nothing is hit.
- A catch is tried on a ledge with a dog on it: the cat still pulls up.
- A bounce is pressed late on cloth: a normal jump.

## Open questions

- [ASSUMPTION] Tightening to try first, each one small: a short hang at the top of a jump, a nudge round a corner the head clips by less than a quarter tile, and a faster stop on the ground.
- [ASSUMPTION] The first street used ledges 3.5 tiles high. The grid moves them to 4 so that every standing number is even. This has not been played.
- Should the cat be able to climb a drainpipe or a tree trunk without jumping?
- [ASSUMPTION] The heights a dog throws Tux come from the grey-box, where a bounce was the only way to chain. With the fight's "Again" they may be too generous. The balance work sets them.
- The other cats' jumps are in [the cats](../cats/design.md). Should the kitten's jump grow over the month?
- [ASSUMPTION] A dog's back is 0.9 tiles over its feet for every kind (`BACK` in `game/cat/cat.gd`). No note gave a height, and nobody has judged it by eye. The landing counts within 0.9 tiles on the ground plane, as the numbers say.
- [ASSUMPTION] The timed press on a landing is read before the landing only: jump pressed once, within 0.12 seconds before the feet reach the dog. A press just after the landing does not count yet.

### Found while building, in the jam

- New since the block in History: the roof troubles of [the day](../the-day/design.md) throw the cat and hold its run during the throw, and wet tin lowers its grip to 0.2. Dogs run faster now ([the dogs](../dogs/design.md)): a terrier 6.8 and a hound 8.2 against Tux's 7.5.
- The controls in [the interface](../interface/design.md) put the big fish down on Y; the game lays it down on the bait button (RT, or F). Mismatch for [the day](../the-day/design.md), rule 12.

## History

- 2026-12-30: built in `game/cat/cat.gd` with the numbers of `levels/metrics.gd`. Not built yet: the step up of rule 5 beyond the stairs' ramps, the catnip of rule 12, and refusing a rock top as floor.

- 2026-12-30: designed from the grey-box street. Landing on a dog now counts by itself, the dive button is gone, and heights move to a grid of 2, 4, 6 and 8.
- 2026-12-30: after a cold read. A cat's number is the fall to the ground under the landing spot, rounded to the nearest tile. Leap counts on cloth only.
- 2026-12-30: found while building: what the roof troubles and faster dogs changed.
