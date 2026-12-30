# Fish Street: the design on one page

**Version:** 0.4 · **Updated:** 2026-12-30 · [Features](#feature-index) · [Decisions](#decisions) · [Change log](#change-log)

## Summary

You are a young cat in a sunny seaside town that the people have left. The food is running out and the dogs are hungry. On the last day the dogs kill you, and you wake up a month earlier with the scar of that death. You live the month again: each day you cross the town over roofs, ledges and lanes, take the day's big fish from the leader of the dog pack, and carry it to the one cat you will sleep beside that night. Your hit is how high you are standing when you drop on a dog, and when one drop is not enough the street freezes into a turn-based fight in which every cat beside you is a whole toy. On the last day you find out whether the cats you kept, the things you took and the things you learned are enough to get out of town with the kitten. They never get everyone out.

| | |
|---|---|
| Genre and camera | A story-driven roguelike: a platformer and a turn-based fight in one place, with stealth as a third way. A raised 3D view into a small town, like a diorama, with the sea behind the viewer. |
| Audience | Older kids and adults. It must not be easy for kids only. |
| Platforms and input | Desktop first. A controller and a keyboard both play the whole game. [ASSUMPTION] |
| Session | A day takes 5 to 10 minutes. A month takes about 25 minutes without a death and about 40 for a first-timer. [ASSUMPTION] |
| Engine | Godot 4.8, GDScript only, for the game, its tests and its tools. |
| Scope | Built from this prepared design, starting with a four-hour game jam, then polished. One town, one month, five cats, a handful of rules, a new deal every run. |
| References | Super Mario Bros. Wonder for platforming that teaches by play. Persona 5 Royal for the flow of a turn-based fight and the ambush. Mario + Rabbids and Super Mario RPG for platforming and turns blended in one place. Balatro for size and for a seeded build that fits one deal and fails the next. The open map of The Legend of Zelda: Breath of the Wild for a place with no start and no end. Only ways of building are borrowed. No look, name, character, level or word is copied from any game. |

## Foundations

The owner lays the game on these five. They are in the owner's words, with the spelling tidied. Every design choice, document and review is checked against them, and where anything else in these notes disagrees with them, they win.

1. "it is a story-focused gameplay-addictive (addicting because it feels so well made, interesting and fun to play with great performance and enjoyable) rogue-like game"
2. "regression is a key mechanic and main story element"
3. "it is fun, but built around serious themes of human relationships and emotions - it hits heavy every time user plays it"
4. "regression allows user to try all the game, but end of each round / each build / always sacrifice something: one relationship depth over the other, even to the point of losing, one power increase over the other, or a relationship, one route leads to ambush another one to a bad end etc... all is a game of BALATRO where user 'builds his cat and pack' as in the card game, but next seed can make this build worse/better fit for the specific run/stage"
5. "the game must be fun and well game-level and game design must be the floor! Game of the year 2027 is the ceiling!"

The main rule that comes with them: **gameplay goes first.** In any design, place, picture or placement, choose what plays better, and before adding anything say what the player does with it.

## Pillars

Each pillar is how the game keeps a foundation, and each one rules something out.

1. **The fall is the hit.** A cat's strength is how high it stands, so the platforming is the attack and a fight happens in the street where the hit landed. This rules out a separate battle screen.
2. **Every cat is a whole toy.** Each cat that fights has the same four moves on the same four buttons, with its own version of each. This rules out a helper with one button.
3. **Dying is how you learn.** A death puts you back on that morning with one fact written on the town. This rules out lives, and it rules out danger that cannot be read and learned.
4. **Every dusk goes to one cat and to no other.** Three dusks, four cats, three finds in your row, three ways out. Each choice closes another, and nobody ends the month with everyone. This rules out a run that ends with everything.
5. **The deal decides the fit.** One seed deals the month: the dogs, the leaders, the finds and which way out is the trap. A build that walks out of one month dies in the next. This rules out one best build.
6. **The story is told by what cats do.** No narrator in play, ever. A cut-scene may carry a narrator's line, off by default, and every cut-scene reads fully without it. [ASSUMPTION] No people, no stated feeling. A cat's character is in its moves, its habits and where it sleeps. This rules out cutscenes that explain.

## Core loop

```
a minute:  get high -> drop on a dog -> if it is not enough, fight in turns where you stand
a day:     three steps of light (a find, a cat, or trouble) -> take the big fish from the leader
           -> carry it to one cat's sleeping place -> that night is that cat's
a month:   die on the last day -> wake a month back with a scar -> three days, three dusks
           -> the last day again: get out one of three ways with who you kept,
              or stay so that the kitten gets out
           -> a new month, dealt differently
```

- **Seconds:** run, jump, sneak, land on a dog ([movement](features/movement/design.md)); Pounce, Claw, Bat, Yowl ([the fight](features/fight/design.md)).
- **Minutes:** a day in the town: what to spend its three steps on, how to get the fish, whose place to carry it to ([the day](features/the-day/design.md), [the town](features/town/design.md)).
- **A run:** the month, five stages in one town that never changes its layout, each harder than the last ([regression and the seed](features/regression-and-seed/design.md)). Who you slept beside ([dusk and bonds](features/dusk-and-bonds/design.md)), what you built ([the build](features/build/design.md)), what your deaths taught you ([regression and the seed](features/regression-and-seed/design.md)), and how it ends ([the end](features/the-end/design.md)).
- **Between runs:** a new seed, a new deal, and the same five cats. The telling is in [the story](story.md).

## Feature index

| Feature | Status | Scope | Summary | Docs |
|---|---|---|---|---|
| Movement and the number | designed | MVP | Run, jump, sneak and catch ledges on a 1 m grid; your height is your number; landing on a dog is the hit | [design](features/movement/design.md) |
| The fight | designed | MVP | The street freezes; four moves on four buttons; weak point, on its back, again, tag, pile-on; leaving a dog for the kitten | [design](features/fight/design.md) |
| The cats | designed | MVP | Tux, the kitten, the old cat, the big tomcat and the grey cat: who they are, how each one fights and what each one will not do | [design](features/cats/design.md) |
| The dogs | designed | MVP | Five kinds, each with a number, a weak point and a shown next move; each day's leader is dealt by the seed | [design](features/dogs/design.md) |
| The town | designed | MVP | One small seaside town of lanes, steps, roofs and one square, on three layers, where everything is used | [design](features/town/design.md) |
| The day | designed | MVP | Three steps of light, the big fish, and the way home to one cat's place | [design](features/the-day/design.md) |
| Dusk and bonds | designed | MVP | Three dusks, each to one cat; lent, one night, two nights; what each cat gives | [design](features/dusk-and-bonds/design.md) |
| The build | designed | MVP | The scar, three finds in a row, what the kitten has learned, and how the seed makes a build fit or fail | [design](features/build/design.md) |
| Regression and the seed | designed | MVP | The month lived again; a death writes a fact and costs the day; no lives; one seed deals everything | [design](features/regression-and-seed/design.md) |
| The end | designed | MVP | The last day: three ways out, who each one leaves behind, staying, and the last frame | [design](features/the-end/design.md) |
| The cut-scenes | designed | MVP | A scene of 30 to 60 seconds joins each played day to the next: the month running back, the ten days nobody plays, who has gone, who walks out | [design](features/cutscenes/design.md) |
| The camera | designed | MVP | A raised view with the sea behind the viewer that follows and never has to be steered | [design](features/camera/design.md) |
| The look | designed | MVP | Ink and marigold: two flat tones, ink line, coral for danger only, all in code | [design](features/look/design.md) |
| Feel | designed | MVP | Three tiers of feedback from one place; shake, hit-stop and pops that never block input | [design](features/feel/design.md) |
| The interface | designed | MVP | Everything on the town itself; four fight chips; the light of the day; the strip of receipts | [design](features/interface/design.md) |
| Sound and music | designed | MVP | A sunny picture with an uneasy sound; effects made in code; one tune in several states; no voices | [design](features/sound/design.md) |

Beside the feature notes: [the story](story.md), [the maps and routes](docs/levels/README.md), [the balance](docs/balance.md), [the look's targets and code notes](docs/look-two/README.md), [the Godot technology list](docs/tech.md) and [the bar the game is held to](docs/quality-bar.md).

## Milestones

Build in this order. Each milestone is playable, and each later one makes the earlier ones mean more.

1. **M1, the toy:** movement on the grid, landing on a dog, the four-move fight against a terrier and a hound, Tux and the big tomcat in the look · done when: a new player flattens a terrier in the first minute and wins a fight in the first five, with a controller alone.
2. **M2, a day:** part of the town, the three steps of light, one find, one cat's act, the leader and the big fish, the pack, the way home to a sleeping place, a death that writes a fact · done when: the first day can be won by each of the three ways and lost in a way that teaches.
3. **M3, the month:** the opening death and the scar, three days and three dusks, all five cats with their acts and nights, the kitten's lessons, the three finds and their neighbours, the seed · done when: the same seed gives the same month twice and two different builds reach the last day.
4. **M4, the end:** the last day, the three ways out and who each leaves behind, the mark, staying, the last frame, the feel tiers, sound · done when: someone who has never seen it plays a whole month without help and can say who they lost and why.

## Direction

- **Story.** A story about care and what it costs, told with almost no words through what the cats do. It is sunny, and it is sad underneath. The town has no people and gives no reason. The telling is in [the story](story.md), and the rules for telling it are in [the cats](features/cats/design.md).
- **Art.** Look two, ink and marigold, made in code. What exists is a prototype of the look, and it has to become a polished game ([the look](features/look/design.md)).
- **Sound.** The picture is bright and the sound is uneasy. Effects are made in code, the music is one tune in several states, and the cats have no voices ([sound](features/sound/design.md)).
- **Feel.** A hit, a reward and a failure each answer at once and in proportion ([feel](features/feel/design.md)).
- **Size.** If a rule can be removed and the game is still itself, remove it. Judge every addition by whether a small card game would have room for it.
- **The bar.** The platforming is held to Super Mario Bros. Wonder, the fight and the ambush to Persona 5 Royal, and the blend of the two to Mario + Rabbids and Super Mario RPG. What that means in practice is in [the bar](docs/quality-bar.md).
- **Accessibility.** Shake, flashing and camera motion can each be turned down. Colour is never the only signal. Text that carries play is large.

## Game-level acceptance

- A first-time player is moving within 10 seconds of starting and has flattened the first terrier within the first minute, with no words on the screen.
- A first-time player wins a fight within the first five minutes.
- Every death either writes a new fact or costs something, and the player can say which.
- At every dusk the player can say what they gave up.
- No build gets out on every seed, and every seed lets some build out.
- The same seed always gives the same month.
- Every screen and every action works with a controller alone.
- The game holds 60 frames a second on a mid-range laptop.

## Decisions

"Owner" is the person who leads the project. Decisions by the owner are settled. Everything in the notes that is marked [ASSUMPTION] is a proposal that nobody has played.

| ID | Date | Decision | Alternatives considered | Why | Affects |
|---|---|---|---|---|---|
| D-001 | 2026-12-28 | The fall is the hit. A fall that flattens a dog is a stomp and nothing stops; otherwise the street freezes into turns in the same place. | A separate battle screen | The owner: a fight is what platforming becomes when one jump is not enough. | movement, the fight |
| D-002 | 2026-12-28 | No limit of lives. The cat can die as often as the player needs, and the way out is to stay. | Nine lives | The owner: regression is the mechanic, and a count would fight it. | regression and the seed, the end |
| D-003 | 2026-12-28 | Bonds are the build. A choice made at a dusk cannot be changed on a later day, and a run never ends with every cat close. | A party that only grows | The owner: putting one first costs the others. | dusk and bonds, the cats |
| D-004 | 2026-12-28 | Every cat who fights is a teammate with the same buttons as the player's cat. | One cat per button | The owner asked for a party in the manner of Persona. | the cats, the fight |
| D-005 | 2026-12-28 | An empty town with no people and hungry dogs, with no cause given. It is the setting and never the subject. | Explaining the disaster | The owner's rule. | the story, the town |
| D-006 | 2026-12-29 | Gameplay goes first, in every design, place, picture and placement. | | The owner's main rule. | everything |
| D-007 | 2026-12-29 | Godot 4.8 and GDScript only. | Other engines, other languages for tools | The owner's rule. | everything |
| D-008 | 2026-12-29 | The town turns corners, has several routes there and back, roomy screens and one main square by the sea. Everything in it is a surface or a tool. | One long straight street | The owner turned the straight street down as too wide and too straight. | the town |
| D-009 | 2026-12-30 | The look is look two, ink and marigold, made in code. | A painted look | The owner: the painted look reads as AI pictures and is harder to build in a jam. | the look |
| D-010 | 2026-12-30 | The fight is strongly inspired by the flow of Persona 5 Royal, and players should want to challenge the dogs. | The one-action fight of the first grey-box | The owner called that fight very weak. | the fight, the dogs |
| D-011 | 2026-12-30 | Every cat is a toy with its own version of the same actions. One cat with one button is out. | Helpers with one action each | The owner's rule. | the cats, the fight |
| D-012 | 2026-12-30 | The platforming is kept and tightened: a stricter grid, and platforms, enemies and traps placed on purpose. | | The owner liked the movement and asked for this. | movement, the town |
| D-013 | 2026-12-30 | The five foundations above. The original story and design (the month, the five cats, the scar, the finds, the three ways out, the kitten that learns, staying) are carried out in full. | The thinner three-day version made for a grey-box | The owner: "I lay my game on these." | everything |
| D-014 | 2026-12-30 | The game is built from scratch in this repository. No prototype code is carried in. What earlier grey-boxes proved is carried as numbers in these notes. | Starting from prototype code | The owner asked that no prototype be put in this folder and left the rest to Claude. | everything |
| D-015 | 2026-12-30 | Procedural character animation and sprite stacking are both part of the look's code. | | The owner's rule. | the look |
| D-016 | 2026-12-30 | The game has music and sound effects and no voice acting. Music can be made with a local music tool on the owner's machine. | Voice acting | The owner's ruling. | sound |
| D-017 | 2026-12-30 | The jam ends with a finished, playable game. | A demo of parts | The owner: "the game jam must result in a ready game". | everything |
| D-018 | 2026-12-30 | Only the cat with two nights leaves town with Tux. A cat with one night walks and fights beside him by day and stays behind. [ASSUMPTION, for the owner to confirm] | One night is enough to follow him out, as the original design's rules read | The original story and the owner's rule that no month ends with every cat close. | dusk and bonds, the end |
| D-019 | 2026-12-30 | Leap counts on cloth only, never on a bounce off a dog. | Leap on every bounce | With Leap on dogs, a row of Leap finds opened the road as well as the wall. | the build, movement |
| D-020 | 2026-12-30 | No leader falls to one long drop: the original design's cap on perches over a leader is kept, scaled to these numbers. | Any roof may stand over a leader | Without it one drop and a jump beat most leaders, and weak points, Tag and the other cats stop mattering. | the dogs, the town, the day |
| D-021 | 2026-12-30 | A cut-scene of 30 to 60 seconds joins each played day to the next. Set by the owner: "the cut-scenes are the core delivery of the story too". | Ten days shown in five seconds | The story between the played days had nowhere to be told. | the cut-scenes, dusk and bonds, regression and the seed, the interface, sound |
| D-022 | 2026-12-30 | No halftone dots in shade or in shadows. Set by the owner: "the shades with dots annoy and look bad". | Two tones with halftone dots between them | On walls and shadows the dots read as noise. | the look, the camera |

How the original design was joined with the newer play is Claude's work and has not been ruled on. The joins are marked [ASSUMPTION] where they are made: a cat's three numbers became bonuses on top of "height is the hit" ([the build](features/build/design.md)), the day gained the big fish and its way home ([the day](features/the-day/design.md)), and the one street became a town ([the town](features/town/design.md)).

## Open questions

**To settle before or while building.** These are the blanks.

1. Settled: the game is called Fish Street.
2. The joins listed above: approve them or change them.
3. The fight as written: the four moves, weak points, the dodge and the numbers have not been played by a person ([the fight](features/fight/design.md)).
4. The town as terraces up a hill, with the sea always behind the camera ([the town](features/town/design.md), [the camera](features/camera/design.md)).
5. Whether the player can run as another cat in the street.
6. How many words the cats say. The first rule was about 150 words in a month and no line over ten.
7. Whether the first music tracks are good enough to keep ([sound](features/sound/design.md)).
8. Which milestone is the goal for the four-hour jam. [ASSUMPTION] M1 and M2, which `JAM.md` calls Ship 1.
9. Desktop only, or the web as well.
10. A narrator in the cut-scenes, or none ([the cut-scenes](features/cutscenes/design.md)). It is off by default and they are written to work without one. [ASSUMPTION]
11. Only the cat with two nights leaves town with Tux (decision D-018). Confirm it or change it.

**Assumptions to confirm:** every line marked [ASSUMPTION] in the feature notes. The checker lists them.

**Risks:**

- Is the fight fun? Find out with the first milestone, before any level work.
- Does the blend hold, or does the game feel like two games? Watch whether players choose to drop on dogs when they could walk past.
- Is the whole month too big for a jam? The milestones are ordered so that stopping after any of them leaves a game.
- Does the tenth month still pull? It depends on the finds changing how a month is played, and on the deal making last month's build wrong.
- Does a look made only of code look finished? Judge the diorama scene in the look code at game size, at noon and at dusk.

## Change log

**0.4 (2026-12-30):** the cut-scenes added as a feature, set by the owner (D-021). Halftone dots removed from shade and shadows, by the owner (D-022).

**0.3 (2026-12-30):** a reader who knew nothing of the game read every note twice. Contradictions fixed, three rulings added (D-018 to D-020), and the holes left in the fight listed in its note with a first answer each.

**0.2 (2026-12-30):** the foundations added, and the original month, cast, build and ending restored: four played days and three dusks, five cats, the scar and the finds, the three ways out, the kitten's lessons, staying.

**0.1 (2026-12-30):** first version for the jam, from two grey-box builds and the owner's rulings.
