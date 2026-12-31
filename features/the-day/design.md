# The day

**Status:** designed · **Updated:** 2026-12-31 · [GDD](../../design.md)

A day is three steps of light and one trip. The light is what the player spends on getting stronger: a find, a cat, or the old cat's round. The trip is across the town to the pack leader and back with the big fish, to the place of the one cat Tux will sleep beside. A day takes five to ten minutes. This serves the pillars "Every dusk goes to one cat and to no other" and "Dying is how you learn".

The trip for the fish was played in a grey-box street. The three steps of light and the old cat's round come from the original design. Joining the two is Claude's work and has not been played.

## Rules

### The morning

1. The day starts at home, where the kitten is and where the tin stands. The tin shows the month: it is full on the first morning and empty on the last day. Every day is played in the same whole town, each one harder than the last (see [regression and the seed](../regression-and-seed/design.md)).
2. The day's leader is seen from the morning, faded, wearing its number, with the big fish in its mouth.

### Three steps of light

3. A day has three steps of light. The sun is the counter, and it moves only when a step is spent.
4. What spends a step:
   - **Taking a find.** Touching it takes it ([ASSUMPTION]). It is loud, like a crash: every dog within 8 tiles comes to that spot (see [the build](../build/design.md)).
   - **A cat's act.** It lends that cat until Tux lies down that night (see [the cats](../cats/design.md)).
   - **A stop of the old cat's round**, on the first day only.
   - **A fight that gets loud.** A fight that reaches its third round is loud, and every dog that hears it comes (see [the fight](../fight/design.md)).
5. Everything else is free: moving, climbing, looking from a lookout, meowing, small fish, milk, catnip, landing on dogs, and any fight that ends within two rounds.
6. After the third step the light turns to dusk. Finds not taken are gone. Cats that were not lent have gone to their places. What is left is the fish and the way home.
7. The big fish can be taken at any time. Taking it ends the light at once, and steps not spent are lost.

### The big fish

8. The leader stands where the day was dealt. Nothing a cat can stand on near the leader is high enough to put it on its back with one drop (see [the dogs](../dogs/design.md)), so the player has to find what adds up to it.
9. The leader drops the big fish when it is flattened. It also puts the fish down while it eats a small fish dropped as bait, and the big fish can be taken then. If nobody takes it, the leader picks it up again.
10. Taking the big fish brings the pack out. Dogs that were not on the street take up rounds across the way home: 3 on the first day, 4 on the second, 5 on the third.
11. Dogs that were flattened earlier in the day stay flat. Every fight won on the way in makes the way home safer.
12. With the big fish Tux is slower than a hound, jumps lower and has no moves (see [movement](../movement/design.md)). Y puts the fish down, and walking onto it picks it up.
13. The day is won by lying down with the fish at one of the three sleeping places. Each place asks for a different way home, and the night is that cat's (see [dusk and bonds](../dusk-and-bonds/design.md)).

### Three ways through a day

14. The game never shows the ways as a list. They are what the town allows:
    - **Over the roofs.** Birds, loose tiles, wet roofs and wires each knock a cat down.
    - **Unseen on the ground.** Sneaking, waiting in hides, reading the dogs' rounds from a lookout, dropping bait.
    - **Through the dogs.** Landing on them, finding weak points, and taking turns when one hit is not enough.
15. Each way can turn into another. A crow drops a roof runner among the dogs. A flattened dog throws Tux back up to the ledges. A flock of pigeons flushed from a roof pulls the dogs below toward the noise.
16. Things on the roofs knock a cat down and never kill. Only dogs and the sea kill.
17. The way Tux spends most of the month is the way the kitten learns to leave by (see [the end](../the-end/design.md)).

### The old cat's round

18. On the first day the old cat walks a round of three stops. He walks one stop for each step of the day's light, in order, whether or not Tux is beside him. A stop Tux spent elsewhere is a stop he did not see.

| Stop | What he shows, once |
|---|---|
| The doors | He walks past every gate, shutter and gap in the lower town. From then on each one wears its weight or its width for the month. |
| The pack | From a wall he looks down at the dogs. Today's pack and its leader are drawn true: their rounds, their weak points, the leader's trait. On the way a terrier goes for him. He puts it on its back and leaves it for the kitten. |
| The print | On the wet sand by the quay he stands over a paw print and taps beside it twice. One of the three faded numbers at the edge of town lights up: the month's mark (see [the build](../build/design.md)). By the next morning the sand is smooth. |

19. Walking a stop means staying within 3 tiles of him at his pace. If Tux breaks into a run, the stop is lost and the step is still spent.

### Small things

20. A small fish is score and bait, and it is what the big tomcat's act needs. Milk gives one heart back, a grey one too, and waits until it is needed. [ASSUMPTION] A small fish held in the button is eaten and gives one heart back, but not a grey one; Tux carries three at most. Catnip adds 3 to Tux's number for 12 seconds.

### Roof hazards

| Hazard | What it does | How to get past |
|---|---|---|
| Pigeons | A running cat within 2 tiles makes them burst up. The cat is thrown 2.5 tiles, and the dogs below hear it like a crash. | Sneak past, or flush them on purpose. |
| A crow | Its ring shadow circles a roof. Every 3 to 5 seconds it dives at a cat in the open, 0.8 seconds after its caw. A hit throws the cat 3 tiles. | Move as it dives, or stand by a chimney. |
| Loose tiles | A cracked strip 1.5 tiles wide gives way 0.35 seconds after the cat steps on it. | Run across, or jump it. |
| A wet roof | The cat keeps its speed and can hardly turn or stop. | Stop early, or take another roof. |
| A wire | It holds a walking cat and shakes off a running one. One stretch a day is live: sparks for 1.2 seconds, safe for 1.8. Touching it while it sparks costs a heart, and never the last one. | Walk, and step on as the sparks stop. |

## Numbers

| Name | Value | Unit | What to watch in playtests |
|---|---|---|---|
| Length of a day | 5 to 10 | minutes | Is the first day closer to 5? |
| Steps of light | 3 | a day | Does the player feel each one being spent? |
| A fight gets loud | at its third round | | Do players rush fights to keep the light? They should. |
| Finds shown | 3 | a day | |
| Leader's number on day 1, 2, 3 | 12, 15, 18 | | |
| Pack on day 1, 2, 3 | 3, 4, 5 | dogs | Is the way home tense and still fair? |
| The old cat's stops | 3 | | |
| Milk in the town | 4, one to a place | | |
| Catnip | 1 place a day, 12 | seconds | |
| Lookouts | 5 | | Standing still on one for 1 second shows every dog's round within 25 tiles. |

## Edge cases

- Tux dies at any point in the day: the morning starts again, whole. The steps, the finds and the fish are back where they were, and every dog stands again. What he learned is written on the town.
- Tux takes the big fish with two steps unspent: the light goes, the finds fade, and the old cat walks his last two stops alone.
- The leader is flattened before the third step and the fish lies on the ground: the light lasts until Tux picks the fish up.
- A fight gets loud when no step is left: nothing more is spent, and the dogs that hear it still come.
- A find is taken during a fight: it spends a step and the fight is loud at once.
- Tux falls into the sea with the fish: the morning starts again.
- Every dog on the way home is already flat: the pack still comes out from the edges of the town.

## Open questions

- [ASSUMPTION] Taking the big fish ends the light. In the original design the leader stood in front of the sleeping place at dusk and there was no fish to carry.
- [ASSUMPTION] The old cat walks one stop for each step, so every step spent elsewhere on the first day is a stop missed.
- Is three steps the right number? Three finds, three cats and three stops all compete for them on the first day.
- Is bait too strong? Every dog that finds a dropped fish eats for 4 seconds.

### Found while building, in the jam

- Rule 18, the second stop, is built (`_stop_walked()` in `game/main.gd`): kept up with to the low wall, the old cat's look draws today's dogs true. The rounds of every dog of the day and of the pack stand on the town, and the leader's weak point and shrug are known without a death. A death that day takes none of it back. Not built: the terrier that goes for him, the leader's trait, and the first and third stops, which show nothing yet.
- [ASSUMPTION] The old cat gets up the moment Tux reaches him, within 1.2 tiles and at a run or not, for his first two stops, with no light spent first (`TOUCH`, `ASK_STOPS` in `game/cats/cats.gd`). A cat that walked to the gate with him has to step away and come back, or push the gate: he would open it himself otherwise. Rule 18 has him walk only as the light is spent, so a player who went to him first found him asleep all day. The light still sends him, alone, as rule 18 says.
- [ASSUMPTION] The second and the third day begin with a ham: it opens the wall that today's leader stands behind, is loud and costs no step (see [the build](../build/design.md)). Until it is eaten the goal line and the arrow lead to the ham and not to the leader. The first of the day's three finds lies behind that wall too.
- [ASSUMPTION] The old cat's first stop is the gate that wears a 2, on the home side. If it is still shut when he leaves for his second stop, he opens it himself.
- [ASSUMPTION] The first stop costs no light, walked or lost (`FIRST_STOP_FREE` in `game/main.gd`), because it shows nothing until a gate wears its "?". Rule 4 says a stop spends a step: for the owner to keep or veto.

- [ASSUMPTION] The goal line (`game/main.gd`, `_goal()`) is one short thing to do: "KEEP UP WITH THE OLD CAT", "EAT THE HAM", "STEAL THE BIG FISH", "GRAB THE BIG FISH", "TAKE THE FISH TO THE GREY CAT". With the big fish it names the cat whose place is nearest, and every sleeping place that is open that day has a pointer, the nearest one large. Against the dusk note's "nothing is offered as a list": three pointers at once, for the owner to keep or veto. A second line shows only when he stands near a gate, a cat, a way out, a find or the leader. All words are the owner's to change.
- [ASSUMPTION] The first time in a day that Tux comes within 10 tiles of the leader, the street stands still for 1.3 s and the view goes to it with its number (`_meet()`). It does not come back on the same morning after a death.

- Built in `game/day/day.gd` and joined in `game/main.gd`: rules 3 to 13 for day 1. Catnip is not built.
- [ASSUMPTION] Everything that lies in the street is taken on touch, a find and a ham too: running over a find in a chase spends its step, and a ham costs none. The owner: "all the powerups and animals like cats etc should interact just on the impact". What Tux laid down himself, and the big fish that falls beside him, he has to step away from first. A sleeping place whose cat is away takes the big fish as he steps on its tile.
- [ASSUMPTION] The bait button also lays the big fish down. No note names a button for it.
- [ASSUMPTION] Where a day begins, after the owner saw that "day one and day two both start at the same location like nothing has happened": the first day beside the old cat, where "A month back" leaves them, and the second and third where Tux lay down the night before. After the old cat's night it is his first stop, where the kitten walks his round. When Tux could not open the gates between that place and home with his Push, and on the last day, it is home. The dogs near him stay calm until he has walked 2.5 tiles.
- [ASSUMPTION] The kitten's milk lies in the porch behind its gate all month, and only a Push of 6 opens that gate.
- [ASSUMPTION] A find is lost with the death that follows it: the morning starts again and the find lies where it lay.
- Since built: the five roof hazards (`game/hazards/`), the dusk frame and the month, so each dusk starts the next morning. Still not built: catnip, lookouts showing the rounds. Small fish are not kept from one day to the next ([ASSUMPTION]).
- The old cat's stop can be joined anywhere on the way, the moment Tux is within 3 tiles of him and not running. A stop lost by running still spends its step, as rule 19 says. [ASSUMPTION] A cat that leaves him within 2 seconds has only run past him: it loses nothing, and can join again (`JOIN_T`).
- [ASSUMPTION] Tux stands on a thing within 0.6 of its tile's middle. The big fish lies 0.9 from the leader's feet.
- Mismatch with rule 12: the big fish is put down with the bait button, not Y. The hazards' guesses are in [the town](../town/design.md).

## History

- 2026-12-31: each later day opens a new part of the town with a ham, and its leader and first find are there.
- 2026-12-31: finds, hams, empty sleeping places and the old cat all answer to a touch, after the owner played it. The second of standing still is gone.
- 2026-12-31: the leader has an entrance, dusk and each film melt into the next picture, and the goal line is one short thing to do. The owner: "the seams make them feel like tech demo".
- 2026-12-30: designed from the grey-box street, then rewritten around the original design's three steps of light, the old cat's round and the way home to one cat's place.
- 2026-12-30: after a cold read. The print is on the sand by the quay and lights one of the three numbers. A find is as loud as a crash. A live wire never takes the last heart.
- 2026-12-30: found while building: the hazards, the dusk frame and the month.
