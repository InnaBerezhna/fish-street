# Fish Street: the design on one page

**Version:** 0.1 · **Updated:** 2026-12-30 · [Features](#feature-index) · [Decisions](#decisions) · [Change log](#change-log)

"Fish Street" is a working title.

## Summary

You are a young cat in a sunny seaside town that the people have left. Every day you cross the town over roofs, ledges and lanes, take a big fish from the leader of a hungry dog pack, and carry it home to a kitten. Your strength is how high you are standing when you drop on a dog, and when one drop is not enough the street freezes into a turn-based fight where every cat in your party is a whole toy. The dogs kill you often, and you always wake on the same morning knowing a little more. A run is three days dealt from one seed, and it ends with the kitten leaving town, alone or not, depending on who you slept beside.

| | |
|---|---|
| Genre and camera | A platformer and a turn-based fight in one place, with stealth as a third way. A raised 3D view into a small town, like a diorama, with the sea behind the viewer. |
| Audience | Older kids and adults. It must not be easy for kids only. |
| Platforms and input | Desktop first. A controller and a keyboard both play the whole game. [ASSUMPTION] |
| Session | A day takes 5 to 10 minutes. A run of three days takes about 30 to 45 minutes. [ASSUMPTION] |
| Engine | Godot 4.8, GDScript only, for the game, its tests and its tools. |
| Scope | Built in a two-day game jam from this prepared design, then polished. Small on purpose: one town, three days, a handful of rules, a new deal every run. |
| References | Super Mario Bros. Wonder for platforming that teaches by play. Persona 5 Royal for the flow of a turn-based fight and the ambush. Mario + Rabbids and Super Mario RPG for platforming and turns blended in one place. Balatro for size and for a seeded deal that is random and still skilful. The open map of The Legend of Zelda: Breath of the Wild for a place with no start and no end. Only ways of building are borrowed. No look, name, character, level or word is copied from any game. |

## Pillars

1. **Gameplay goes first.** Every place, thing, picture and sound is there because the player does something with it. Before anything is added, say what the player does with it. This rules out decoration.
2. **The fall is the hit.** A cat's strength is how high it stands, so the platforming is the attack and a fight happens in the street where the hit landed. This rules out a separate battle screen and separate battle statistics.
3. **Every cat is a whole toy.** Each cat has the same four moves on the same four buttons, with its own version of each, and a fight flows from a weak point to another go, to handing the go over, to everyone piling on. This rules out a helper with one button.
4. **Dying is how you learn.** A death starts the same morning again with what the cat learned marked on the town, and the seed can deal a day this cat cannot win yet. This rules out lives, and it rules out danger that cannot be read and learned.
5. **You cannot keep everyone.** A run has two nights and more places to sleep than that. Who you slept beside is your build and your ending. This rules out a run that ends with everything.

## Core loop

```
get high -> drop on a dog -> if it is not enough, fight in turns where you stand
   -> a fight won makes the way home safer -> take the big fish -> carry it home, slow and hunted
   -> sleep in one place -> a harder day dealt into the same town -> die, wake, know more
```

- **Seconds:** run, jump, sneak, land on a dog ([movement](features/movement/design.md)); Pounce, Claw, Bat, Yowl ([the fight](features/fight/design.md)).
- **Minutes:** a fight, a roof hazard, a hide and a patrol, the leader, the way home with the pack out ([the day](features/the-day/design.md), [the town](features/town/design.md)).
- **A run and between runs:** three days, two nights ([dusk and bonds](features/dusk-and-bonds/design.md)), deaths that teach and a new seed each run ([regression and the seed](features/regression-and-seed/design.md)), and the story they add up to ([the story](story.md)).

## Feature index

| Feature | Status | Scope | Summary | Docs |
|---|---|---|---|---|
| Movement and the number | designed | MVP | Run, jump, sneak and catch ledges on a 1 m grid; your height is your number; landing on a dog is the hit | [design](features/movement/design.md) |
| The fight | designed | MVP | The street freezes; four moves on four buttons; weak point, on its back, again, tag, pile-on | [design](features/fight/design.md) |
| The cats | designed | MVP | Tux and Grey, each with its own version of the four moves; a third cat later | [design](features/cats/design.md) |
| The dogs | designed | MVP | Five kinds, each with a number, a weak point and a shown next move; the leader's trait is dealt by the seed | [design](features/dogs/design.md) |
| The town | designed | MVP | One small seaside town of lanes, steps, roofs and one square, on three layers, where everything is used | [design](features/town/design.md) |
| The day | designed | MVP | Cross the town, take the big fish from the leader, carry it home through the pack | [design](features/the-day/design.md) |
| The camera | designed | MVP | A raised view with the sea behind the viewer that follows and never has to be steered | [design](features/camera/design.md) |
| Regression and the seed | designed | MVP | A death starts the same morning with what was learned marked; one seed deals three days | [design](features/regression-and-seed/design.md) |
| Dusk and bonds | designed | MVP | Sleep in one place after each day; each place gives one thing; two nights, more places | [design](features/dusk-and-bonds/design.md) |
| The look | designed | MVP | Ink and marigold: two tones, halftone dots, ink line, coral for danger only, all in code | [design](features/look/design.md) |
| Feel | designed | MVP | Three tiers of feedback from one place; shake, hit-stop and pops that never block input | [design](features/feel/design.md) |
| The interface | designed | MVP | Everything on the town itself; four fight chips; plays fully on a controller | [design](features/interface/design.md) |
| Sound and music | idea | later | A sunny picture with an uneasy sound; music that follows a fight's chain | no note yet |

Beside the feature notes: [the story](story.md), [the maps and routes](docs/levels/README.md), [the balance](docs/balance.md), [the look's targets and code notes](docs/look-two/README.md), [the Godot technology list](docs/tech.md) and [the bar the game is held to](docs/quality-bar.md).

## Milestones

1. **M1, the toy:** movement on the grid, landing on a dog, one fight against a terrier and a hound, Tux in the look · done when: a new player flattens a terrier in the first minute and wins a fight in the first five, with a controller alone.
2. **M2, a day:** the first places of the town, the leader, the big fish, the pack and the way home, the morning again with marks · done when: the first day can be won by each of the three ways and a scripted player proves it.
3. **M3, a run:** three days from one seed, the dusk and the nights, Grey with his four moves, the end card · done when: the same seed gives the same run twice and a run can be finished.
4. **M4, the game:** the feel tiers, sound and music, the menus, the opening death and the month running backwards, staying · done when: someone who has never seen it plays a whole run without help.

## Direction

- **Tone and story.** A real story about care and what it costs, told with almost no words, through what the cats do. It is sunny, and it is sad underneath. The town has no people and gives no reason. The full telling is in [the story](story.md).
- **Art.** Look two, ink and marigold, made in code. What exists is a prototype of the look, and it has to become a polished game ([the look](features/look/design.md)).
- **Sound.** The picture is bright and the sound is uneasy. Not designed yet.
- **Feel.** A hit, a reward and a failure each answer at once and in proportion ([feel](features/feel/design.md)).
- **Size.** If a rule can be removed and the game is still itself, remove it. Judge every addition by whether a small card game would have room for it.
- **The bar.** The platforming is held to Super Mario Bros. Wonder, the fight and the ambush to Persona 5 Royal, and the blend of the two to Mario + Rabbids and Super Mario RPG. What that means in practice is in [the bar](docs/quality-bar.md).
- **Accessibility.** Shake, flashing and camera motion can each be turned down. Colour is never the only signal. Text that carries play is large.

## Game-level acceptance

- A first-time player is moving within 10 seconds of starting and has flattened the first terrier within the first minute, after reading at most one line.
- A first-time player wins a fight within the first five minutes.
- Most players win the first day in one to three mornings.
- The same seed always gives the same run.
- Every screen and every action works with a controller alone.
- The game holds 60 frames a second on a mid-range laptop.

## Decisions

"Owner" is the person who leads the project. Decisions by the owner are settled. Everything else in the notes that is marked [ASSUMPTION] is a proposal.

| ID | Date | Decision | Alternatives considered | Why | Affects |
|---|---|---|---|---|---|
| D-001 | 2026-12-28 | The fall is the hit. A fall that flattens a dog is a stomp and nothing stops; otherwise the street freezes into turns in the same place. | A separate battle screen | The owner: a fight is what platforming becomes when one jump is not enough. | movement, the fight |
| D-002 | 2026-12-28 | No limit of lives. The cat can die as often as the player needs, and the way out is to stay. | Nine lives | The owner: regression is the mechanic, and a count would fight it. | regression and the seed |
| D-003 | 2026-12-28 | Bonds are the build. A run never ends with every cat close. | A party that only grows | The owner: putting one first costs the others. | dusk and bonds, the cats |
| D-004 | 2026-12-29 | Gameplay goes first, in every design, place, picture and placement. | | The owner's main rule. | everything |
| D-005 | 2026-12-29 | Godot 4.8 and GDScript only. | Other engines, other languages for tools | The owner's rule. | everything |
| D-006 | 2026-12-29 | The town turns corners, has several routes there and back, roomy screens and one main square by the sea. Everything in it is a surface or a tool. | One long straight street | The owner turned the straight street down as too wide and too straight. | the town |
| D-007 | 2026-12-30 | The look is look two, ink and marigold, made in code. | A painted look | The owner: the painted look reads as AI pictures and is harder to build in a jam. | the look |
| D-008 | 2026-12-30 | The fight is strongly inspired by the flow of Persona 5 Royal, and players should want to challenge the dogs. | The one-action fight of the first grey-box | The owner called that fight very weak. | the fight, the dogs |
| D-009 | 2026-12-30 | Every cat is a toy with its own version of the same actions. One cat with one button is out. | Helpers with one action each | The owner's rule. | the cats, the fight |
| D-010 | 2026-12-30 | The platforming is kept and tightened: a stricter grid, and platforms, enemies and traps placed on purpose. | | The owner liked the movement and asked for this. | movement, the town |
| D-011 | 2026-12-30 | The balance is like a seeded card game: random and still skilful, sometimes hard to beat, gentle in the first minutes, growing step by step. | | The owner's rule. | regression and the seed, balance |
| D-012 | 2026-12-30 | The game is built from scratch in this repository. No prototype code is carried in. What earlier grey-boxes proved is carried as numbers in these notes. | Starting from prototype code | The owner asked that no prototype be put in this folder and left the rest to Claude. | everything |
| D-013 | 2026-12-30 | Procedural character animation and sprite stacking are both part of the look's code. | | The owner's rule. | the look |

## Open questions

**To settle before or while building.** These are the blanks.

1. The name of the game.
2. The town as terraces up a hill, with the sea always behind the camera: approve it, or change it ([the town](features/town/design.md), [the camera](features/camera/design.md)).
3. The fight as written tonight: the four moves, weak points, the dodge and the numbers have not been played by a person ([the fight](features/fight/design.md)).
4. Who the third cat is, and whether it is in the jam build ([the cats](features/cats/design.md)).
5. Whether the player can switch which cat they run as in the street.
6. Whether three days and two nights are the right length.
7. How many words the game uses, and whether cats ever speak.
8. The sound, and who makes the music.
9. Which milestone is the goal for the two jam days.
10. Desktop only, or the web as well.

**Assumptions to confirm:** every line marked [ASSUMPTION] in the feature notes. The checker lists them.

**Risks:**

- Is the new fight fun? Find out with the first milestone, before any level work.
- Does the blend hold, or does the game feel like two games? Watch whether players choose to drop on dogs when they could walk past.
- Can two days build a town? The maps and their checks are prepared so that the jam places pieces and does not design them.
- Does a look made only of code look finished? Judge the diorama scene in the look code at game size, at noon and at dusk.

## Change log

**0.1 (2026-12-30):** first version for the jam, from two grey-box builds and the owner's rulings.
