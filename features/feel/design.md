# Feel

**Status:** designed · **Updated:** 2026-12-30 · [GDD](../../design.md)

Every action that matters answers back at once, in proportion to how much it matters. A footstep is nearly silent, a landing on a dog stops the world for a blink, and "AGAIN" and the pile-on are the loudest things in the game. The player should be able to tell what happened with the sound off and with shake and flashing turned down. This serves the pillars "The fall is the hit" and "Every cat is a whole toy".

Nothing here has been played. The tiers follow common practice for game feel and are a starting point.

## Rules

1. Every piece of feedback hangs on a real event that the game announces (landed, hit, flat, on its back, again, bitten, picked up). Nothing polls.
2. Each event has one tier, and each tier is one bundle fired from one place, so the whole game stays in proportion:

| Tier | Shake | Hit-stop | Particles | Extra | Events |
|---|---|---|---|---|---|
| Small | 0.1 to 0.2 | none | 0 to 4 | a tick | footstep on tin, small fish picked up, a mark revealed, a chip chosen |
| Medium | 0.3 to 0.5 | 0.04 to 0.06 s | 6 to 12 | flash, number pop | a landing, a Claw, a thing batted, a bite, a claw catch, a cloth bounce, a dog on its back |
| Large | 0.7 to 1.0 | 0.10 to 0.15 s | 20 to 40 | flash, zoom, big number | a dog flat, AGAIN, a Tag, the pile-on, a hound's crash, the leader flat, a death |

3. Shake is written to the camera's own offset from a value that decays in real time. It never moves anything that collides.
4. One place owns the speed of time. Overlapping stops share one deadline, and a stop never speeds up time that was already slowed.
5. Everything that moves is eased. Pops overshoot, settling eases out, and only a wind-up eases in.
6. Squash and stretch live on the look layer, never on the body that collides (see [look](../look/design.md)).
7. Feedback never blocks input. Stops stay under 0.15 seconds and a press made during a stop still counts.
8. Three switches ship from the start: shake strength from 0 to 100 percent, reduce flashing, reduce camera motion. With all three down, every outcome still reads.
9. No more than three large bright flashes in any second.
10. A chain builds: each AGAIN in one chain is a little louder and higher than the last, and the pile-on ends it.

## Numbers

| Name | Value | Unit | What to watch in playtests |
|---|---|---|---|
| Shake decay | 1.2 | per second, real time | |
| Longest hit-stop | 0.15 | seconds | Does a chain of three hits feel like lag? |
| Default shake strength | 70 | percent | |
| Number pop | 0.18 | seconds, overshooting | |

## Edge cases

- Two hits land 30 milliseconds apart: one stop, lasting to the later deadline.
- The morning starts again in the middle of an effect: time is back at full speed and the camera is at rest.
- The game is paused during a stop: the stop ends when the pause ends.

## Open questions

- [ASSUMPTION] Controller rumble follows the same three tiers.
- Does landing on a dog need a brief slow-down in the air before the hit, so the player can enjoy it?

### Found while building, in the jam

- Built in `game/feel/feel.gd`: the small and medium tiers (shake, hit-stop, number pop) and the shake, flashing and camera motion switches, set from the pause card. Not built: the large tier (its zoom, big number and death effect), controller rumble and the limit of three flashes in any second.
- Mismatch with rule 2: AGAIN and a dog flat are Large in the table and get the top of Medium in the code (shake 0.5, stop 0.06 s).
- [ASSUMPTION] Shake 1.0 moves the camera 0.4 m. A fall of 0.5 or lower is a step and has no landing effect.
- [ASSUMPTION] Shake and stop, inside each tier: small 0.1 and no stop; a hit, a landing and a bite 0.3 and 0.04 s; a dog on its back 0.4 and 0.05 s; a dog flat and AGAIN 0.5 and 0.06 s.

## History

- 2026-12-30: designed.
- 2026-12-30: found while building: the small and medium tiers built.
