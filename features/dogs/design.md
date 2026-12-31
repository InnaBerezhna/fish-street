# The dogs

**Status:** designed · **Updated:** 2026-12-30 · [GDD](../../design.md)

Dogs are the walls, the locks and the bosses of the town. Each kind wears its number over its head, has one weak point to find, and shows what it will do next. A dog that has been understood once is understood for good, which is what a cat that lives the month again would know. This serves the pillars "The fall is the hit" and "Dying is how you learn".

The first grey-box street had three kinds of dog (terrier, hound, leader) and its numbers were played. Weak points, shrugs, shown moves, the two new kinds and the leader's traits are Claude's proposal and have not been played.

## Rules

### In the street

1. Every dog has a number over its head. The number is how hard a hit it takes to flatten it.
2. Dogs see what is low and in front of them. A soft yellow shape on the ground shows where. A cat at 1.3 tiles up or higher is not seen.
3. A dog notices a low cat within 1.6 tiles whichever way it faces, and within 0.8 tiles if the cat is sneaking or standing still.

"Out of a dog's sight" means outside the cone the game gives that kind of dog and not through a wall, taken along its round. [ASSUMPTION] for the owner to approve or change.
4. A dog that notices a cat shows "!" for 0.45 seconds and then chases. It crouches for 0.35 seconds before it bites. A bite costs a heart and starts a fight as Caught.
5. A dog that loses the cat for 7 seconds walks back to its round.
6. Dogs come to noise: a crash is heard within 8 tiles and a Yowl within 9.
7. A dog does not see a low cat inside a hide. A dog that comes within smell still finds it.
8. A dog that sees a dropped small fish, or comes within 3 tiles of it, walks over and eats for 4 seconds and looks at nothing else.
9. When the big fish is taken, the pack comes out: dogs that were not on the street take up rounds across the way home.

### The kinds

| Dog | Number | Weak to | Shrugs off | It can bite a cat | Its move in a fight |
|---|---|---|---|---|---|
| Terrier | 4 | Yowl | nothing | on the ground | **Snap.** It jumps at the place where the cat stood as the round began and bites three tiles by three there. With nobody in reach it only comes nearer. |
| Hound | 8 | Bat | nothing | on the ground or on a low box (up to 2.5 tiles) | **Charge.** A line of 7 tiles, two wide, through the place where a cat stood. It runs that line even if the cat has left, and stands open when it bites nobody. Another dog on the line: both go on their backs. A wall at the end: the hound goes on its back. |
| Whippet | 6 | Pounce | Claw | on the ground | **Dash.** A line like the hound's, at the cat on the ground that is furthest from the others. It stands open when it bites nobody. |
| Bulldog | 10 | Claw | Yowl | on the ground, within 2 tiles of its post | **Guard.** It does not chase. It snaps at a cat that began the round near its post, and else it waits. It likes to stand under an awning or in a doorway, where nothing can drop on it. |
| Leader | 12, 15, 18 on the three days; 20 on the last day | dealt by the seed | dealt by the seed | on the ground or on a low box | **Lunge, ram, leap, howl**, in a row of its own (the fight's rule 16d). A ram shakes a cat off something low: it falls to the ground and loses no heart. It holds the big fish and drops it when it is flattened. |

10. Each of the four common kinds is the lesson for one move: the terrier for Yowl, the hound for Bat, the whippet for Pounce, the bulldog for Claw.
11. The first day has terriers and hounds. The whippet arrives on the second day and the bulldog on the third. [ASSUMPTION]

[ASSUMPTION] Day 1 has two dogs in each valley and each day adds one (2, 3, 4, and 5 on the last day). A valley is one of the town's four places, counted with the dogs that live in it. The numbers are what the deal fills each valley up to, and two things go over them. On day 1 the home valley holds the same three gentle dogs in every month, two terriers and a sleeping hound, so the quick ground way from home meets about three dogs that day. And a find's watcher or the day's new kind of dog can put one or two more in a valley (see "The numbers" in [the deal's page](../../docs/levels/deal.md)). On day 1 the first dog on the quick ground way from the laundromat is a terrier that walks, with a ledge of height 2 or more within three tiles of its round (see [regression and the seed](../regression-and-seed/design.md)).

### The leader's trait

12. Each day's leader has one trait, dealt by the seed from a short list. Once the player has met it, the trait is known through deaths. Its word shows under the number on the dog being aimed at, in a fight, and while the look button is held; at rest only the number shows. [ASSUMPTION]

| Trait | What it changes |
|---|---|
| Collared | The first hit on it each turn counts half. |
| Never alone | A hound sleeps beside it and wakes when the leader is hit. |
| Under cover | It stands under the street lamp's hood or an awning, and has to be drawn out. |
| Light sleeper | It turns to face any noise within 12 tiles at once, so it is rarely ambushed. It changes nothing once a fight has started. |
| Hungry | It walks to a dropped fish from twice as far, and in the street it eats in half the time. In a fight eating is still its whole turn. |
| Old | It gets up from its back only on every second turn, and its number is 2 higher. |

13. The leader's number rises through the month because the food is running out and the pack is hungrier: 12, 15 and 18 on the three days, and 20 on the last day, or 24 if the road is the month's mark and Tux holds two or more Hit finds (see [the build](../build/design.md)). The last leader has a weak point and a shrug like any leader, and no trait. [ASSUMPTION]
14. On the last day no leader holds a fish. The whole pack stands on the road out with its leader (see [the end](../the-end/design.md)).
15. Dogs hunt grown cats. They pay the kitten no attention unless it gets in their way.
16. **No leader falls to one long drop.** Nothing a cat can stand on or bounce from near a leader is high enough for a full jump from it to put the leader on its back: at most 2 tiles over a 12, 4 over a 15 and 5 over an 18. On the last day nothing stands over the leader at all. This is the original design's cap on perches. The three figures are scaled to these numbers and have not been played. [ASSUMPTION]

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
- A dog on its back when the dogs give up and the fight ends: it stays down for 3 seconds in the street and then gets up.
- A hound's charge leaves the land: it falls into the sea and is flat.
- A leader with "Under cover" is pushed out by a Claw: it can be pounced on until it walks back.

## Open questions

- [ASSUMPTION] Whippet and bulldog are new and unplayed. Their names are working names.
- [ASSUMPTION] Six leader traits. The list should stay short enough to learn in a few runs.
- The table of kinds has no run speed and no bite distance for any dog (the sight cones are in the level data's measures), and no reach in a fight for the terrier, the whippet and the leader. These come with the level work's measures.
- Do dogs need more than one move each in a fight? One shown move per kind keeps the fight readable, and the mix of kinds makes the puzzle.
- One dog wears a collar, because the dogs were pets too. Which one, and does it matter in play?

### Found while building, in the jam

- [ASSUMPTION] Rule 9, and "the pack follows" in the list of what Ship 1 must do: a dog that came out for the big fish smells it from 14 tiles, at any height, on a cat that runs. It comes under him at its run, as near as the lanes go, and waits there. Seven seconds after he sneaks, stands still or is out of reach it goes back to its round. From the story: "nothing chases a cat that does not run". It notices and bites by rules 2 to 4 only, so a roof is still safe and whatever knocks him off it is not. A bot's roof way home with the fish had met nothing.

- [ASSUMPTION] A dog's teeth are a small shape at the place where a cat stood as the round began, and not a ring round the dog: three tiles by three, or a line. A cat runs 8 tiles in its turn, so there is always somewhere to be. Two dogs that snap at one cat land beside each other, not on the same tiles. Before it, coral covered up to nine tenths of the ground.
- [ASSUMPTION] A leader's moves take turns: a **ram** three tiles wide, a **lunge** along a line of 7 tiles that a wall ends with the leader on its back, a **leap** at the cat highest up, and a **howl**. It stops at the sea's edge. Which day has which, its guard, its call and its anger at half its number are the fight's rules 16c to 16f. The numbers in the table above are the least a leader has: more cats and more finds raise them, but not on the last day.
- [ASSUMPTION] While Tux walks with the old cat, a dog on its round stands still and lets the two pass when they are within 3 tiles.
- Built in `game/dogs/`: sight, smell, hearing, rounds, bait, the pack, and the leader's traits: light sleeper, hungry, under cover and never alone in the street, collared and old in `game/rules/`. A dog runs to a noise, looks round for 7 s and goes back. A chase aims ahead of a running cat.
- [ASSUMPTION] The hound beside a leader that is never alone lies on the next tile and is a plain 8. A collar does not halve a pile-on.
- The trait's word stands on the aimed leader's line in a fight, beside its weak point.
- [ASSUMPTION] A dog that notices barks, and waking calm dogs within 8 tiles run to where it stands; a sleeping dog sleeps on. In the opening the hunting pack does not bark. Beside the old cat at his pace no dog notices or chases, by day too, once the game sets `pack.calm`. A boat on trestles is a hide.
- Not built: the trait's word while the look button is held, the bulldog's guard (it chases like the others), and a sight shape cut at walls.
- Speeds, which this note does not give: the terrier 6.8, the hound 8.2 and the leader 6.0 tiles a second, up from 5.6, 7.4 and 4.4, because a playtest found the dogs too slow. The code's holds. [ASSUMPTION] Tux runs 7.5.
- The leader of a marked road is 20 in play, not the 24 of rule 13.
- [ASSUMPTION] A chase aims at most 0.5 s ahead and runs on 1 s the way a lost cat went. A dog looks 7 s where a noise was. A dog that slept goes back to sleep. Smell goes through a wall. A noise's radius counts height too. The pack appears at the start of its rounds. A dog's eye is 0.6 up.

## History

- 2026-12-31: a dog in a fight bites a small shape where a cat stood, and a miss costs it ([the fight](../fight/design.md), rules 14 to 16b). The rings are gone.
- 2026-12-30: designed. Terrier, hound and leader carried over from the grey-box street; weak points, shrugs, shown moves, whippet, bulldog and traits added.
- 2026-12-30: after a cold read. The original design's cap on perches over a leader is back, as rule 16. The last leader is 24 only when the road is the mark and Tux holds two Hit finds.
- 2026-12-30: found while building: noise, chase and faster speeds in code.
