# The town

**Status:** designed · **Updated:** 2026-12-30 · [GDD](../../design.md)

The whole game happens in one small seaside town of lanes, steps, roofs and one harbour square. It is a tangle with an order to it, like an old European harbour town, and every corner of that tangle is there because it gives the cat a jump, a hide, a view or a fight. The player learns it the way a cat learns a neighbourhood, and each day the seed deals new dogs and new trouble into the same streets. This serves the main rule, "Gameplay goes first", and the pillar "Dying is how you learn".

The maps, the routes, every thing in them and the checks that prove them are in [docs/levels](../../docs/levels/README.md). This note holds the rules every map follows.

## Rules

### Set by the owner

1. Gameplay goes first. Every roof, balcony, box, awning and wall is a surface for platforming or a thing the player uses. Nothing is decoration.
2. The town turns corners. Lanes are narrow, and houses and roofs are many. There is no wide straight street with one thin line of roofs to jump along.
3. There is more than one route to the goal and more than one route home, and the routes cross.
4. There is exactly one large open place, the main square by the sea. It is a challenge to cross, and never a straight line to run past.
5. Screens are roomy. A screen must hold more than two or three jumps of travel, for the cat and for the dogs.
6. The town has "its own charm and beauty of a European seaside town architectural inefficiencies that actually help the fun gameplay": odd corners, steps, arches, houses of different widths and heights.
7. Platforms, enemies and traps are placed on purpose, on the grid, each for a reason that can be said in one line.
8. The world feels like a place with no start and no end, where something to do is always seconds away.

### The grid and the layers

9. Everything sits on the 1 m grid, with standing heights of 2, 4, 6 and 8 (see [movement](../movement/design.md)).
10. Three layers exist everywhere: the ground, where the dogs are; the ledges at 2 and 4, which are the ladder and the road home with the fish; and the roofs at 6 and above.
11. There is a way up from the ground at least every 8 tiles, and a free drop down anywhere.
12. On each layer no stretch longer than 12 tiles is without something to do.
13. If it looks like it can be stood on, it can. Steps never look like lanes.

### Things by kind

14. Every thing in the town belongs to one of eight kinds, and each kind does one thing everywhere. [ASSUMPTION] These are Claude's proposal.

| Kind | Examples | What it does |
|---|---|---|
| Cloth | awnings, washing lines, sails | bounces the cat higher |
| Loose | pots, cans, tiles, crates | can be batted, falls, hits what is under it and makes noise |
| Hollow | boxes, baskets, boat hulls, tall weeds | hides a low cat |
| Narrow | wires, rails, wall tops, pipes | a tightrope: walking holds, running shakes the cat off |
| Machine | a vending machine, a dryer, a winch | switches on, makes noise and pulls dogs to it |
| Smell | fish, bins, the smokehouse | dogs follow it, and it hides the cat's own smell |
| Wet or broken | wet tin, cracked tiles, rotten planks | slides or gives way |
| Opening | cat flaps, gaps in fences, drains | lets a cat through and stops a dog |

[ASSUMPTION] for the owner to approve or change: a crate or barrel that cannot be pushed wears two straps, a loose one wears none, and stacked crates are always strapped.

### Places the story needs

These come from the original design. Where each one stands is in [docs/levels](../../docs/levels/README.md).

15. **Home** is the laundromat: its roof, the fish tin, and the worn hollow where the old cat lies.
16. **Three sleeping places**, each out of the dogs' reach and each reached by a different layer: the big tomcat's wall behind the fish shop, along the ground; the grey cat's high perch by the water, over the roofs; and a third: on the first day the old cat's hollow at home, reached beside him through the pack, and from the second day on the kitten's hole in a wall, through an opening that stops a dog (see [dusk and bonds](../dusk-and-bonds/design.md)). That is four spots on the map, and three are open on any one day. Nothing higher than 1 tile leads down into the big tomcat's wall, so the way to him cannot be done over the roofs.
17. **Three ways out** at the edge of town, seen faded from the first morning: the road, the sea wall above the last awning, and the shutter of the fish shop (see [the end](../the-end/design.md)).
18. **The old cat's round** has three stops in the lower town: the gates, a low wall over the square, and the wet sand by the quay (see [the day](../the-day/design.md)).
19. A gate, door or shutter wears its weight once Tux knows it: after the old cat's first stop, after the tap, or after Tux has put a paw to it and failed. Until then it shows a "?". The three ways out are the exception: their numbers show, faded, from the first morning. Set by the owner: a gate is the only way into the next part of the town, the first one opens to Tux as he is, and what makes him strong enough for the next one lies on his side of it. Three walls of rock run from the hill to the sea, and each has a gate at the top and one on the quay that wear one number: 2 between the Laundry and the Fish Market, 3 between the Laundry and Road End, 4 at the sea spur before the road out. The gate beside the kitten's hole is apart from this: it weighs 6 and is the big tomcat's.

### What is proposed and not yet approved

20. [ASSUMPTION] The town climbs a hill in terraces above the harbour.
21. [ASSUMPTION] Home is the Laundry. The seed deals where the leader stands each day, and it is not the same place two days running.

### Rulings for the layout

- [ASSUMPTION] Ruling 1. A roof is never level with a lane beside it. Every roof costs at least one jump.
- [ASSUMPTION] Ruling 2. No layer runs through a valley unbroken. Every lane and every roof row is cut, each at a different column, and there are north to south alleys.
- [ASSUMPTION] Ruling 3. The quickest way from home to a leader's post is at least 1.4 times the straight line at the median. About 20 seconds is an aim and not a floor.
- [ASSUMPTION] Ruling 4. A dog's round turns at least one corner. No round is a plain east to west line, and two neighbouring rounds are never parallel.
- [ASSUMPTION] Ruling 5. Thing names in the level data (`yard-1`, `fm-4`, the sleeping places, the ways out, the cut-scene marks) stay as they are, because other code finds them by name. A thing may move freely and is not renamed.
- [ASSUMPTION] Ruling 6. Each of these may move inside its place and never out of it: home (the laundromat roof and the old cat's hollow) in the Laundry; the kitten's hole and the road out in Road End; the fish shop with its shutter and the big tomcat's wall behind it in the Fish Market; the grey cat's perch by the water and the sea wall in the Harbour Square.
- [ASSUMPTION] Ruling 7. A leader's post is kept far from the sleeping places (ruling 9 says how far). This is reached by making the ways wind and by moving a leader's post inside its place or onto the rock between two places, never by moving a cat's place. The first day has two posts the seed can deal, and each later day the one behind its new wall until the map has a second, and the dealt post makes one cat near and another far.
- [ASSUMPTION] Ruling 8. A wall that would hide ground the player needs to see is a see-through railing (iron posts and a top rail). It blocks walking like a wall of the same height, a cat jumps onto it and walks it, and a dog sees through it.
- [ASSUMPTION] Ruling 9. A way home with the fish passes if it takes 12 seconds or more, or crosses two different troubles the player has to answer (a dog's line of sight, a jump the fish makes harder, a gate that needs a number). A leader's post is legal if at most one sleeping place fails that test, and that place is the day's near cat. The near cat of the first day is not the near one again. (The two later days may both end near the kitten, because its end of town is the last to open.) The first day has two legal posts for the seed to choose from. A hidden way home exists from every legal post and costs at least a third more than the quick way. The best place for a fight is never given up to meet a number.
- [ASSUMPTION] Ruling 10, rewritten after the owner's ruling in rule 19. Each played day opens one more part of the town. On the first day Tux pushes a 2, and the Fish Market and the Harbour Square are open to him: the old cat's round, that day's leader and all three sleeping places lie there or at home. On the second day a ham lets him push a 12, which opens the kitten's end of Road End, and on the third a second ham lets him push a 22, which opens the way to the mole. That day's leader stands there. On the last day every gate but the kitten's stands open, because the dogs have been through. No find, no scar and not the big tomcat opens a wall before its day (see [the build](../build/design.md)). They wore 3 and 4 before, and the owner found nothing behind them on the first day.
- [ASSUMPTION] Ruling 11, rewritten the same day. Between two parts of the town there are two ways and no third: the low gate on the quay, and the high gate on the top lane. A player who never touches the lower streets can still cross the whole town, and nobody goes over, round or under. Inside a part of the town every spur keeps its three unequal ways: a plain one on the ground that a dog holds, a hard one over the roofs, and a hidden or a wet one.
- [ASSUMPTION] Ruling 12. A gate in a wall is 4 tiles high under solid stone, with its number on both faces and once more, large, on a board over the way through that faces the sea and the camera. The "?" of rule 19 is not built: every gate wears its number from the first morning.
- [ASSUMPTION] for the owner to approve or change. Ruling 13: from the second day, one of the day's own dogs looks across the quick way home with the fish, so the trip home has a choice in it. It is the switch `watch_home` in the deal's rules and it is on: with it, a dog watches that way on the second and third day of every one of 500 months, where before it did on about two days in three. It does not apply on the first day. It is half of the choice: a hidden way home nearly always exists, but it is almost as quick as the watched one, so going unseen costs little. Making the hidden way cost more is the first thing to try (see "The dog that watches the way home" in [docs/levels/deal.md](../../docs/levels/deal.md)).

"Out of a dog's sight" means outside the cone the game gives that kind of dog and not through a wall, taken along its round. [ASSUMPTION] for the owner to approve or change.

## Numbers

| Name | Value | Unit | What to watch in playtests |
|---|---|---|---|
| Way up from the ground | at least every 8 | tiles | |
| Longest stretch with nothing to do | 12 | tiles | |
| Longest straight run on dog ground, at any angle | 16 or less | tiles | Does any lane still feel like a corridor? |
| Lane width | 2 to 6, mostly 3 to 4 | tiles | 2 at a cut, and 6 only where a lane opens into a yard or the square. Wide enough for a dog and a cat to pass? |
| Something to use on each route | every 8 to 12 | tiles | |
| A way home with the fish | 12 or more, or two different troubles (ruling 9) | seconds | A first grey-box town took 6 seconds to the leader and felt far too small. |

## Open questions

- The owner has not yet ruled on the terraced hill (rule 20).
- What a first grey-box of the hill town taught: it was too small, it was still three straight streets joined by steps, steps and lanes looked alike, and the open sea along the whole front drowned careless cats. The maps in docs/levels answer each of these.

### Found while building, in the jam

- Built: the five roof troubles (`game/hazards/`), the three ways' painted numbers, the walls and their gates (`levels/places/`, `game/gates/`), and a hint within 5 tiles of a shut gate.
- Not built: the "?" of rule 19 until Tux knows a weight.
- [ASSUMPTION] A gate shuts again every morning. Once Tux has opened it, the dogs can use it too that day.
- [ASSUMPTION] Wet tin's grip is 0.2. Faster than half a run is a run. A throw goes 1 tile high. The crow strikes within 1 tile of its mark, and within 1 tile of a chimney is cover. A run of 0.2 s on a wire shakes the cat off, 1.2 tiles to the side. A hole in the middle of a roof is 2 deep. A flushed flock stays away until morning. A ready crow waits for a cat in the open.

## The shape and the state of the maps

The town ships as the strip, four places in a row. A fold into two rows was tried twice and lost. A zigzag coast ties the strip on the measures, but it hides more ground and is longer, so it ships as an optional layout. The shape is the first map task of the jam, and it comes after ship 1: play the strip first, and try the coast only if the straight town is felt in play. It is in no ship's list because the strip is checked and ships. [the shape page](../../docs/levels/shape.md) has the numbers.

On the maps as they stand the level checks pass 19 of 20 and the acceptance table passes 12 of 15. [The maps page](../../docs/levels/README.md) has the open problems in full. The three:

- The `sleeps` check is red: from the leader's posts a hidden way home nearly always exists, but it seldom costs more than the quick way. The third red row of the table is the one that needs every check green.
- The longest straight run in the Square is 16.5 tiles against 16. It is allowed, because the Square is the one open place. [ASSUMPTION] for the owner to approve or change.
- One dog post in the Fish Market has only easy perches, traded for hidden ways home.

## History

- 2026-12-30: the owner played it: the gates could be walked round, and nothing raised Push far enough to matter. The walls were shut, the gates became a chain of 2, 3 and 4, and rulings 9 to 12 were rewritten.
- 2026-12-30: the layout rulings written in. A roof is no longer level with the lane behind it, and the ways are made to wind.
- 2026-12-30: designed. Replaces the single straight street of the first grey-box, which the owner turned down as too wide and too straight.
- 2026-12-30: after a cold read. Four sleeping spots, three open on any one day. A weight shows once Tux knows it.
- 2026-12-30: found while building: the roof troubles and painted numbers built.
