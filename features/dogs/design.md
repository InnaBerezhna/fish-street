# The dogs

**Status:** designed · **Updated:** 2026-12-30 · [GDD](../../design.md)

Dogs are the walls, the locks and the bosses of the town. Each kind wears its number over its head, has one weak point to find, and shows what it will do next. A dog that has been understood once is understood for good, which is what a cat that lives the month again would know. This serves the pillars "The fall is the hit" and "Dying is how you learn".

The first grey-box street had three kinds of dog (terrier, hound, leader) and its numbers were played. Weak points, shrugs, shown moves, the two new kinds and the leader's traits are Claude's proposal and have not been played.

## Rules

### In the street

1. Every dog has a number over its head. The number is how hard a hit it takes to flatten it.
2. Dogs see what is low and in front of them. A soft yellow shape on the ground shows where. A cat at 1.3 tiles up or higher is not seen.
3. A dog notices a low cat within 1.6 tiles whichever way it faces, and within 0.8 tiles if the cat is sneaking or standing still.
4. A dog that notices a cat shows "!" for 0.45 seconds and then chases. It crouches for 0.35 seconds before it bites. A bite costs a heart and starts a fight as Caught.
5. A dog that loses the cat for 7 seconds walks back to its round.
6. Dogs come to noise: a crash is heard within 8 tiles and a Yowl within 9.
7. A dog does not see a low cat inside a hide. A dog that comes within smell still finds it.
8. A dog that sees a dropped small fish, or comes within 3 tiles of it, walks over and eats for 4 seconds and looks at nothing else.
9. When the big fish is taken, the pack comes out: dogs that were not on the street take up rounds across the way home.

### The kinds

| Dog | Number | Weak to | Shrugs off | It can bite a cat | Its move in a fight |
|---|---|---|---|---|---|
| Terrier | 4 | Yowl | nothing | on the ground | **Chase.** A ring shows its reach. It runs to the nearest cat on the ground inside the ring and bites. If it can reach nobody, it yaps one more dog in, once. |
| Hound | 8 | Bat | nothing | on the ground or on a low box (up to 2.5 tiles) | **Charge.** An arrow about 7 tiles long runs from the hound through the cat it picked. It runs that line even if the cat has left. A cat on the line is bitten. Another dog on the line: both go on their backs. A wall at the end: the hound goes on its back. |
| Whippet | 6 | Pounce | Claw | on the ground | **Run down.** A long ring. It goes for the cat on the ground that is furthest from the other cats. It is faster than a cat carrying the big fish. |
| Bulldog | 10 | Claw | Yowl | on the ground, within 2 tiles of its post | **Guard.** It does not chase. It bites whatever ends its turn within 2 tiles. It likes to stand under an awning or in a doorway, where nothing can drop on it. |
| Leader | 12, 15, 18 on the three days; 20 on the last day | dealt by the seed | dealt by the seed | on the ground or on a low box | **Ram.** It bites a cat on the ground in reach. If the cat it wants stands on something low, it rams that thing: the cat is shaken off to the ground, loses no heart, and has no jump on its next turn. It holds the big fish and drops it when it is flattened. |

10. Each of the four common kinds is the lesson for one move: the terrier for Yowl, the hound for Bat, the whippet for Pounce, the bulldog for Claw.
11. The first day has terriers and hounds. The whippet arrives on the second day and the bulldog on the third. [ASSUMPTION]

### The leader's trait

12. Each day's leader has one trait, dealt by the seed from a short list. The trait is shown as a word under its number once the player has met it, and stays shown through deaths.

| Trait | What it changes |
|---|---|
| Collared | The first hit on it each turn counts half. |
| Never alone | A hound sleeps beside it and wakes when the leader is hit. |
| Under cover | It stands under the street lamp's hood or an awning, and has to be drawn out. |
| Light sleeper | It turns to face any noise within 12 tiles at once. |
| Hungry | It walks to a dropped fish from twice as far, and eats in half the time. |
| Old | It gets up from its back only on every second turn, and its number is 2 higher. |

13. The leader's number rises through the month because the food is running out and the pack is hungrier: 12, 15 and 18 on the three days, and 20 on the last day, or 24 if the road is the month's mark (see [the build](../build/design.md)).
14. On the last day no leader holds a fish. The whole pack stands on the road out with its leader (see [the end](../the-end/design.md)).
15. Dogs hunt grown cats. They pay the kitten no attention unless it gets in their way.

## Numbers

The table of kinds owns the dogs' numbers, weak points, shrugs and reach. Shared values:

| Name | Value | Unit | What to watch in playtests |
|---|---|---|---|
| Sight height | 1.3 | tiles | Is "dogs do not look up" clear within the first minute? |
| Smell | 1.6, and 0.8 for a sneaking or still cat | tiles | |
| Alert | 0.45 | seconds | Is there time to jump away? |
| Crouch before a bite | 0.35 | seconds | |
| Gives up the chase after | 7 | seconds | |
| Speed on a round | 0.55 of its run | | |
| Hears a crash at | 8 | tiles | |
| Eats for | 4 | seconds | Is bait too strong? |
| Pack on day 1, 2, 3 | 3, 4, 5 | dogs | |
| Size on screen | terrier twice as long as Tux, leader three and a half times | | Dogs must look clearly bigger than cats. |

## Edge cases

- Two dogs want the same dropped fish: both walk over and both eat.
- A dog on its back when the fight ends: it stays down for 3 seconds in the street and then gets up.
- A hound's charge leaves the land: it falls into the sea and is flat.
- A leader with "Under cover" is pushed out by a Claw: it can be pounced on until it walks back.

## Open questions

- [ASSUMPTION] Whippet and bulldog are new and unplayed. Their names are working names.
- [ASSUMPTION] Six leader traits. The list should stay short enough to learn in a few runs.
- Do dogs need more than one move each in a fight? One shown move per kind keeps the fight readable, and the mix of kinds makes the puzzle.
- One dog wears a collar, because the dogs were pets too. Which one, and does it matter in play?

## History

- 2026-12-30: designed. Terrier, hound and leader carried over from the grey-box street; weak points, shrugs, shown moves, whippet, bulldog and traits added.
