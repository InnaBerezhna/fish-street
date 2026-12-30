# Regression and the seed

**Status:** designed · **Updated:** 2026-12-30 · [GDD](../../design.md)

The cat always wakes on this morning again. A death is paid for with time and bought back with knowledge: the town now shows what the cat learned. Each run is dealt from a seed like a hand of cards, so the same town asks a new question every day, and a day can be one that this cat, with these nights behind it, cannot win yet. This serves the pillar "Dying is how you learn".

The owner's words: regression "is not a gimmick, it is a mechanic", the game must keep cornering the player so that "the death is a payment for coming back stronger", and the balance should be like a seeded card game: "random but skillful and sometimes hard to beat, but still enjoyable".

## Rules

### Dying

1. When Tux loses his last heart, or falls into the sea, the same morning starts again. Nights already slept stay.
2. The town shows what the cat learned: white dots for the round of every dog it met, red dots for where the pack walks once the fish is taken, a red mark where it died, a mark on every bird, loose tile and live wire it met, and every weak point, shrug and trait it found.
3. There are no lives. The cat can die as often as the player needs.
4. A return the player chooses (holding the "morning again" button) costs something small: Tux wakes with one heart greyed out for that morning. [ASSUMPTION]
5. After every death the screen shows how far the cat is from getting the fish home today, as a chance, for example "less than 5%".

### The month

6. A run is three played days of one month: thirty days before the end, fifteen days before, and the last day.
7. The game opens on the last day with a cat that knows nothing, and that cat dies. The town then runs backwards for a few seconds and stops thirty days earlier. Only this first death goes back a month.
8. **Staying.** After any death on the last day the screen offers "again" and "stay". Staying cannot be undone and ends the run: the cat carries the fish away from home, the pack follows the fish, and the kitten walks out of town. Who walks with it depends on the nights (see [the story](../../story.md)).

### The seed

9. One seed deals a whole run. The same seed always gives the same three days.
10. The buildings never change. The seed deals, for each day: which dogs stand where and how they walk, where the leader stands and its weak point, shrug and trait, where loose things, small fish, milk and catnip are, which roofs have pigeons, crows, loose tiles and wet tin, which wire is live, and whether an easy-looking fish is a trap.
11. Every dealt day must be winnable by at least one of the three ways, and no single way wins every day. The level checks prove the first half for every seed they try (see [balance](../../docs/balance.md)).
12. The first five minutes of the first day are always dealt gently: one terrier that a jump from a box flattens, then a fight that can be won from the ground, then a hound with its weak point in plain sight.
13. A new run uses a new seed. The seed is shown on the end card and can be typed in to play the same run again.

### The score

14. The score is how many mornings the run took, and 3 is a perfect run. Small fish brought home are counted beside it.
15. The end card also says how the run was won: time on roofs, on ledges and on the ground, fights and the longest chain, times seen, times knocked off a roof, bait used.

## Numbers

| Name | Value | Unit | What to watch in playtests |
|---|---|---|---|
| Days in a run | 3 | | |
| Perfect score | 3 | mornings | |
| Chosen return | 1 heart greyed for that morning | | Does it stop players from restarting on every small mistake? |
| Chance bands | less than 50, 20, 5 and 1 | percent | Placeholder. How is the chance worked out? |
| Gentle start | 5 | minutes | |

## Edge cases

- The player dies before meeting any dog: the morning starts again with nothing marked.
- The player types a seed: the run is marked as a chosen seed on the end card.
- The game is closed in the middle of a morning: it resumes at the start of that morning with every mark kept.

## Open questions

- [ASSUMPTION] Weak points found on a kind of dog stay known in later runs too, since the player knows them anyway. A leader's dealt marks are only known within their run.
- How is the chance on the death screen worked out? A first version could count which of the three ways are still open with the cat's hearts and party.
- Is a daily seed that everyone plays wanted?
- Does the opening death play in every run, or only in the first?

## History

- 2026-12-30: designed from the grey-box street and the story frame. New: the seed also deals each leader's weak point, shrug and trait, and the first five minutes are always gentle.
