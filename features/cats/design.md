# The cats

**Status:** designed · **Updated:** 2026-12-31 · [GDD](../../design.md)

Five cats live in the town, and the story is what happens between them. Three of them fight, and each of those is a whole toy: the same four moves on the same four buttons, with its own version of every one. Each cat also has things it will not do, and those are what break the player's heart at the end. This serves the pillars "Every cat is a whole toy" and "The story is told by what cats do".

The owner set these: "every cat is a toy with its own but same actions", "one cat, one button" is a weakness, and the game is "built around serious themes of human relationships and emotions".

The five cats, their habits and their refusals come from the original story and design. The four-move versions are Claude's proposal and have not been played.

## Rules

### The five

| Cat | Who it is | How the player meets it |
|---|---|---|
| Tux | The player's cat. Grown, but only just. Black and white, with one white front paw. He is the only grown cat in town that still meows, because people fed him once. That is all his past. | |
| The kitten | It has the same white paw. It wants to do everything by itself, and it cries if Tux gets too far ahead. | It is with Tux from the first second. |
| The old cat | The same white paw again. He cannot say a kind sentence, so he shows things once. | He lies in the hollow at home on the first morning, and walks his round that day. |
| The big tomcat | He will not let anyone leave hungry, and he cannot eat alone. | On his wall behind the fish shop, watching instead of eating. |
| The grey cat | She is always half on her way out of town, and she is the only one who checks on everybody. She wears a small bell. | On a high place, with her back turned and one ear turned Tux's way. |

[ASSUMPTION] Every cat has its own coat colour, and no two cats share one, so that two cats never read as one cat at two ages. Tux is black with one white front paw. The kitten is ginger with a pale chin, and its white is the front foot itself, on the same side as Tux's, at all three of its ages. The old cat is ivory with a grey muzzle and smoky grey lower legs, ears and tail tip, so that his one white front paw shows. The grey cat is grey, with a teal collar and her bell. The big tomcat is a dark brown tabby with a cream muzzle and no white paws. The one white front paw is the family's mark: it belongs to Tux, the kitten and the old cat only, and no other cat has a white paw or a white tail tip. The bulldog keeps a coral collar, because coral means danger and a dog is the danger, and no friend wears coral.

1. Each cat is built on a kind of person most families have. The game never says so. It only shows the habits.
2. In the street the player runs as Tux. The kitten lands where Tux lands, a beat late. A jump that is too long for it makes it go round, or wait at the last perch and cry.
3. A cat that walks with Tux follows in its own way: the big tomcat along the ground, the grey cat along the high places. In the street the dogs go for Tux only. The cats beside him are drawn in when a fight starts.
4. Up to three cats fight: Tux and the two who can walk with him.

### The four moves, cat by cat

5. Every cat that fights has Pounce, Claw, Bat and Yowl on the same buttons (see [the fight](../fight/design.md)).

| | Tux | The big tomcat | The grey cat |
|---|---|---|---|
| In one line | light, chains from dog to dog | heavy, holds the ground, takes the bite | high and far, never where the dogs are |
| Hearts | 3 | 2 | 1 |
| Moving | as in [movement](../movement/design.md) | He never climbs. He steps up 1 tile and no higher. | Her jump rises 4 tiles and carries 8, and she runs along wires. |
| Pounce | His height, plus his Hit. He bounces off a dog he flattens or puts on its back, and can land on another. | A body slam at a dog within 2 tiles: the height he stands at (0 on the ground, 1 on a step) plus 2. He does not jump, so he gets no 3 for a jump. No bounce. In a pile-on he counts 3 on the ground and 4 on a step. A dog he puts on its back stays down one turn longer. | Her height, and she reaches the highest perches in town. After it she springs back up to a perch within 3 tiles. |
| Claw | 2, plus his Hit, and he can keep moving after it. | A shoulder: 3, and the dog slides 3 tiles. A dog that slides into a wall or another dog goes on its back, and so does the dog it hits. | 2, from above: she claws a dog up to 2 tiles under her perch without coming down. |
| Bat | Things up to his Push, which starts at 2: pots, cans, tiles. | Things up to 6. Crates and barrels roll along the ground and hit every dog in a line of 5 tiles for 4. | Small things, from wires and high ledges, where a thing falls furthest. |
| Yowl | A meow. 1 to every dog within 4 tiles, and they turn to face him. | A low growl. Dogs with a number of 4 or less within 4 tiles back off and skip their next move. It deals nothing, and it counts as a Yowl against a weak point or a shrug. | Her bell. One standing dog within 6 tiles follows her for its next two moves and bites nobody. It deals nothing, and it counts as a Yowl against a weak point or a shrug. |
| Unasked | | He takes the first bite aimed at any cat within 3 tiles of him, once on each dogs' side. | |
| It will not | | Start a fight. Climb. Go where he cannot walk back down. | End a turn on the ground if a perch is in reach. Go into a place with one door. |
| It leaves the fight | never: at no hearts the morning starts again | at his second bite | at her first bite |

6. Tux is the one who chains, the big tomcat is the one to hand the go to for a single heavy hit, and the grey cat is the one who is never where the dogs are.
7. The numbers Tux can raise are in [the build](../build/design.md). The other cats' numbers never change. On a gate, the big tomcat's Push is 6 and the grey cat's is 1.
8. A cat that leaves a fight is back the next morning.

### The kitten

9. The kitten takes no turn and has no hearts. Dogs ignore it unless it gets in their way.
10. It copies Tux. Early in the month it hops sideways at a dog to ask it to play. After a lesson it wiggles for far too long before it pounces. By the end it wiggles exactly as long as Tux does.
11. It learns a kind of dog by finishing one that a grown cat has left for it (see [the fight](../fight/design.md)).
12. When Tux is on his last heart, the kitten comes to his side.

### The old cat

13. He does his round once, on the first day, and is gone the next morning (see [the day](../the-day/design.md)).
14. He walks at a sneak's pace along the ground, straight through the dogs, and they leave him alone, because nothing chases a cat that does not run.
15. He does not fight for Tux. When a terrier goes for him he puts it on its back, sits down beside it and washes, looking the other way. He has left it for the kitten.

### Acts

16. An act is reaching the cat. [ASSUMPTION] It happens the moment Tux is within 1.2 tiles of it on its own level, at a run or not, and nobody stands still for it. It spends a step of the day (see [the day](../the-day/design.md)). It lends that cat until Tux lies down that night.

| Cat | The act |
|---|---|
| The old cat | Reach him, and he gets up for his next stop. Walk it beside him, at his pace. |
| The big tomcat | Carry a small fish past the kitten to him. He has it as Tux reaches him. |
| The grey cat | Reach her on her high place, whichever way Tux faces. She keeps her back to him until then, and gets up and comes. |

### A meow among cats

17. A Yowl beside a cat, with no dog near, is answered by that cat as itself. The old cat cuffs Tux. The big tomcat lies down on what Tux was looking at. The grey cat turns one ear and moves one perch further. The kitten bumps Tux too hard and falls over.

### How the story is told

18. No people, now or in memory, and no cause for the empty town. The food people left is running out: the tin at home is full on the first morning and empty on the last day, and hunger is what brings the dogs. The dogs were pets too. One wears a collar.
19. No narrator in play, ever. A cut-scene may carry a narrator's line, off by default, and every cut-scene reads fully without it. [ASSUMPTION] No flashback, no diary and no stated feeling.
20. The cats say about 150 words in a month, counted apart from the interface's hints. No line is over ten words, and none comes before the first death. ("Keep up. I'll show you once." "Which way?" "This way.")
21. Nothing a cat would not do.

## Numbers

The table above owns the cats' numbers. Shared values:

| Name | Value | Unit | What to watch in playtests |
|---|---|---|---|
| Cats that fight | up to 3 | | Is a third cat on screen still readable? |
| Follow distance | 2 to 3 [ASSUMPTION], it was 4 to 8 | tiles | Does a following cat ever block a jump? |
| The kitten follows a jump of | up to 3 | tiles | Does waiting for it ever feel like a chore? |
| Words in a month | about 150 | | |

## Edge cases

- A following cat cannot reach where Tux went: it waits at the last place it could reach. [ASSUMPTION] After 2 seconds further than 16 tiles off, or in the water, it turns up on the ground beside him.
- A cat beside Tux is further than 4 tiles from the dog he hit when a fight starts: it leaps in, and its first turn begins within reach of that dog. A playtest lost a fight to a cat that was streets away: its turn could not be ended.
- A cat beside Tux falls into the sea in a fight: it climbs out where its turn began.
- The big tomcat would have to climb to reach a fight: he stays below and takes his turns from there.
- The grey cat has no perch in reach at the end of her turn: she stays on the ground and can be bitten.
- The kitten is left behind across a gap when a fight starts: it watches from there, and a dog left for it has to be within its reach.

## Open questions

- [ASSUMPTION] The versions of the four moves for the big tomcat and the grey cat. In the original design the tomcat hit by weight and shoved, and the grey cat hit by height and rang a bell that drew one dog away.
- [ASSUMPTION] The grey cat leaves a fight when she herself is bitten. In the original she left at the first bite on anyone.
- Can the player run as another cat in the street? It would make every cat a platforming toy as well. It is not in the first build.
- Is "Tux" the cat's name in the game, or only in these notes?

### Found while building, in the jam

- Built in `game/cats/cats.gd`: the kitten on Tux's trail, the big tomcat on his wall and behind Tux once he has eaten, the old cat's three stops. The big tomcat's turn in a fight is in `game/fight/flow.gd`.
- [ASSUMPTION] Reaching the big tomcat with a small fish lays it down for him, unless the big fish is in Tux's mouth. One put down by hand within 2 tiles of him feeds him too, wherever it lies. He is seen to eat for 0.5 s, and then he is with Tux.
- [ASSUMPTION] The grey cat comes as long as a step of light is left. Until 2026-12-31 the code refused the last one.
- Mismatch with [the story](../../story.md): there the grey cat comes only to a cat that sits near her with his back turned. The owner's word stands in the game: "just on the impact, no need to pause and wait".
- [ASSUMPTION] The old cat's three stops are the last points of the town's three `old` rows.
- [ASSUMPTION] The kitten that cannot follow goes round along the ground once Tux has stood still for 4 seconds on the far side.
- Since built: the grey cat on her high places and her act, the kitten on days 2 and 3 at its new ages, and the old cat's stop can be joined anywhere on the way. A cat that had a night is beside Tux from the morning.
- The grey cat fights since the owner asked for her: her Pounce, her long Claw and her bell are in `game/fight/flow.gd`. Not built: her spring to a perch after a Pounce, and running along wires in a fight.
- Also not built: the kitten's lessons, the cats' answers to a meow.
- [ASSUMPTION] The big tomcat and the grey cat set off when Tux is 3 away and stop at 2, and run half as fast again when he is more than 7 away. A run is over a sneak's pace by 0.5 tiles a second for 0.2 s. A high place is a top 2 over its ground.

## History

- 2026-12-31: every cat answers the moment Tux reaches it, after the owner played it. The three seconds beside the grey cat, the second beside the old cat and the tomcat's long meal are gone.
- 2026-12-30: designed, with the five cats of the original story. The big tomcat has the heavy toy and the grey cat the high one.
- 2026-12-30: every cat has its own coat colour, after the first cut-scene was watched.
- 2026-12-30: after a cold read. The big tomcat's Pounce and pile number as figures, the grey cat's act without a sit button, and what the growl and the bell count as.
- 2026-12-30: found while building: the grey cat, days 2 and 3, and the old cat's stop.
