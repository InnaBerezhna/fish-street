# The day

**Status:** designed · **Updated:** 2026-12-30 · [GDD](../../design.md)

A day is one trip: across the town to the pack leader, and home again with the big fish. The way in is about getting high and choosing fights. The way home is about being slow, heavy and hunted. One day takes five to ten minutes. This serves the pillars "Gameplay goes first" and "Dying is how you learn".

The shape of the day was played in a grey-box street. The town it now happens in is new (see [the town](../town/design.md)).

## Rules

1. The day starts at home, where the kitten is. The screen says in one line where the leader stands today.
2. Along the way lie small fish, milk, catnip and loose things. A small fish is score and bait. Milk gives one heart back and waits until it is needed. Catnip adds 3 to the cat's number for 12 seconds.
3. The pack leader stands at the place the day was dealt, with the big fish in its mouth. No roof in the town is as high as its number, so the player has to find what adds up to it.
4. The leader drops the big fish when it is flattened. It also puts the fish down while it eats a small fish dropped as bait, and the big fish can be taken then. If nobody takes it, the leader picks it up again.
5. Taking the big fish brings the pack out. Dogs that were not on the street take up rounds across the way home: 3 on the first day, 4 on the second, 5 on the third.
6. Dogs that were flattened earlier in the day stay flat. Every fight won on the way in makes the way home safer.
7. With the big fish the cat is slower than a hound, jumps lower and has no moves (see [movement](../movement/design.md)). Y puts the fish down, and walking onto it picks it up.
8. Stepping onto the home box with the big fish wins the day.
9. There are three ways through a day, and the game never shows them as a list. They are what the town allows:
   - **Over the roofs.** From home to the roof above the leader without touching the ground. Birds, loose tiles, wet roofs and wires each knock a cat down.
   - **Unseen on the ground.** Sneaking, waiting in hides, reading the dogs' rounds from a lookout, dropping bait.
   - **Through the dogs.** Landing on them, finding weak points, and taking turns when one hit is not enough.
10. Each way can turn into another. A crow drops a roof runner among the dogs. A flattened dog throws the cat back up to the ledges. A flock of pigeons flushed from a roof pulls the dogs below toward the noise.
11. Things on the roofs knock a cat down and never kill. Only dogs and the sea kill.

### Roof hazards

| Hazard | What it does | How to get past |
|---|---|---|
| Pigeons | A running cat within 2 tiles makes them burst up. The cat is thrown 2.5 tiles, and the dogs below hear it like a crash. | Sneak past, or flush them on purpose. |
| A crow | Its ring shadow circles a roof. Every 3 to 5 seconds it dives at a cat in the open, 0.8 seconds after its caw. A hit throws the cat 3 tiles. | Move as it dives, or stand by a chimney. |
| Loose tiles | A cracked strip 1.5 tiles wide gives way 0.35 seconds after the cat steps on it. | Run across, or jump it. |
| A wet roof | The cat keeps its speed and can hardly turn or stop. | Stop early, or take another roof. |
| A wire | It holds a walking cat and shakes off a running one. One stretch a day is live: sparks for 1.2 seconds, safe for 1.8. Touching it while it sparks costs a heart. | Walk, and step on as the sparks stop. |

## Numbers

| Name | Value | Unit | What to watch in playtests |
|---|---|---|---|
| Length of a day | 5 to 10 | minutes | Is the first day closer to 5? |
| Leader's number on day 1, 2, 3 | 12, 15, 18 | | |
| Pack on day 1, 2, 3 | 3, 4, 5 | dogs | Is the way home tense and still fair? |
| Milk in the town | 2 | | |
| Catnip | 1 place a day, 12 | seconds | |
| Lookouts | 5 | | Standing still on one for 1 second shows every dog's round within 25 tiles. |

## Edge cases

- The player takes the big fish and dies: the morning starts again, the fish is back with the leader, and the pack's rounds are marked in red.
- The leader is flattened while its fish is on the ground: the fish stays where it is.
- The cat falls into the sea with the fish: the morning starts again.
- Every dog on the way home is already flat: the pack still comes out from the edges of the town.

## Open questions

- [ASSUMPTION] Three days make a run. Whether three is the right length is not known.
- [ASSUMPTION] The big fish is the only goal of a day. A second, optional goal a day would give the roofs and the hides more to offer.
- Is bait too strong? Every dog that finds a dropped fish eats for 4 seconds.
- Should small fish do more than score and bait, for example feed a cat at dusk?

## History

- 2026-12-30: designed from the grey-box street. New: flattened dogs stay flat for the day, so fights pay for the way home.
