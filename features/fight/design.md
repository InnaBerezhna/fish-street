# The fight

**Status:** designed · **Updated:** 2026-12-31 · [GDD](../../design.md)

When one hit is not enough, the street freezes where it is and cats and dogs take turns. Every cat has the same four moves on the same four buttons, in the street and in a fight. The player hunts for each dog's weak point, puts it on its back, goes again, hands the go to another cat and ends with every cat piling on. The player should want to pick fights with dogs, because a fight won opens the way home. This serves the pillars "The fall is the hit" and "Every cat is a whole toy".

The flow is inspired by Persona 5 Royal (weak point, knock-down, another go, handing the go over, the all-in finish, the ambush). Free running inside a turn comes from Mario + Rabbids Sparks of Hope, the timed press and the timed dodge from Super Mario RPG and Paper Mario, a guard in pieces from Octopath Traveler, and a next move that is always shown from Into the Breach. Only mechanics are borrowed. No name, look, word or character of those games is used.

The owner asked for this direction on 30 December 2026: the fight "must be Persona 5 royal inspired! very very much!", players should want to "challange the dogs", and "one cat, one button" was a weakness. The rules and numbers below are Claude's proposal for it and have not been played by a person.

## Rules

### How a fight starts

1. In the street, landing on a dog is a hit for the cat's number (see [movement](../movement/design.md)). If that flattens the dog, nothing stops and the cat is thrown back up.
2. If the dog is still standing or on its back after any hit, the street freezes. Every dog within 7 tiles that is not flat joins. Cats in the party join, and one further than 4 tiles from the dog leaps in (see [cats](../cats/design.md)).
3. A fight starts in one of three ways, and the screen names it:
   - **Ambush.** No dog had noticed a cat when a Pounce landed on one. That hit counts as a hit on a weak point, so the dog goes on its back. The cats go first. A Yowl, a Claw or a batted thing never makes an ambush: it starts a face-off. [ASSUMPTION, from the test build: see "Found by a test build" below]
   - **Face-off.** A dog had noticed a cat, and a cat hit first. The cats go first with no bonus.
   - **Caught.** A dog bit a cat in the street. The cat loses a heart, never its last, and the cats go first.

### A cat's turn

4. The sides take turns: all the cats, then all the dogs. One cats' side and the dogs' side after it are a round. On the cats' side the player moves one cat at a time and can switch between cats that still have something left. A row at the top of the screen shows everyone in the order they act.
4a. **He keeps his legs.** [ASSUMPTION] On its turn a cat runs and jumps as it does in the street, with the same keys and the same speed, over crates, ledges and roofs. No time runs for the dogs while the player runs, looks or thinks. The ground he can reach is teal, and coral with teeth where a dog will bite.
5. On its turn a cat has three things, in any order: its legs (up to 8 tiles from where it began the turn, also after its moves), one Pounce, and one paw move (Claw, Bat or Yowl). A jump that lands on no dog costs nothing. A cat with both moves spent that stands still on safe ground for 0.7 seconds ends its turn by itself; on coral it never does.
5a. **One press does it.** [ASSUMPTION] The nearest dog he faces is lit, and each chip shows what its move would do to that dog now. The button does it at once.
6. The four moves. The numbers here are Tux's. Each cat has its own in [cats](../cats/design.md). His Hit, his Leap and the Push his finds add all count here, so every find makes him stronger in a fight (see [the build](../build/design.md)).

| Move | Pad | Keys | What it does |
|---|---|---|---|
| Pounce | A | Space | A jump that lands on a dog with nothing over it. From a perch it hits for the perch's height over the dog plus his full jump of 3, plus Hit and Leap. From the street it is worth 1 plus Hit and Leap and knocks nobody over, because height is what hits. It throws him up again, and he steers where he comes down. |
| Claw | X | J | 2, plus Hit, on the lit dog: he runs up to it by himself, to the free place beside it that is nearest to him. So a cat that stands behind the dog hits it from behind (rule 16a). It pushes the dog 1 tile. |
| Bat | Y | K | Sends a loose thing beside him flying: 2 plus that Push along the ground, and off a ledge at least that or the height it fell. |
| Yowl | B | L | Every dog within 4 tiles takes 1 and turns to face the cat. Every dog within 9 tiles hears it, and those not yet in the fight join on the dogs' next turn. It breaks at least one piece of any leader's guard, also of one that shrugs it off. [ASSUMPTION] |

7. The turn ends when the player ends it (RB, or E) or by rule 5. A move that a cat has not used when its turn ends is kept, and guards it (rule 16).

### What a hit does

8. Three lines decide every hit:
   - **Beat its number and it is flat.** The hit is taken off the dog's number. At 0 or less the dog is flat and out of the fight.
   - **More than half its number, or its weak point, puts it on its back.** A standing dog goes on its back if the hit was more than half of the number it had before the hit, or if the move was its weak point.
   - **A dog on its back takes double.** It gets up on the dogs' side, and getting up is its whole turn.
9. **Again.** A cat that flattens a dog, or puts a standing dog on its back, goes again. It gets its jump and its paw move back, and its range is measured from where it now stands. Hitting a dog that is already on its back gives no Again unless the hit flattens it.
10. **Tag.** A cat that has just earned Again can hand it to another cat (LB, or Q). That cat takes the go, and its next hit counts 2 more. If it earns Again and hands on, the bonus is 3, then 4. A cat cannot be handed to twice in one chain.
11. **Pile-on.** When every dog left in the fight is on its back on the cats' side, the pile-on is offered (LB and RB together, or Enter). Every cat leaps. Each dog takes the sum of the cats' pile numbers. A cat's pile number is its number where it stands plus 3. The pile-on is not doubled, and it ends the cats' side. [ASSUMPTION] It is offered on a broken leader too, whatever stands beside it: then only the cats that kept their Pounce leap, only on the leader, and none of them can leap clear after it. The banner shows the sum.
12. **Timed press.** From the press to the hit a ring closes on the dog, for 0.4 seconds. The move's button pressed once more in its last 0.13 seconds adds 1. It works for a Pounce, a Claw, a Bat and the big tomcat's slam. A Yowl has none. A second press too early, or more than one, earns nothing. In the street the press is at the landing, and there a good one also makes the bounce higher.
13. **Weak points and shrugs.** Every kind of dog is weak to one of the four moves and may shrug one off. A shrugged hit counts half, rounded down, and never puts the dog on its back. What is known stands in words beside the lit dog, and a chip begins with "?" until that move has hit that kind of dog once. What has been found stays found through every death. A pack leader's weak point and shrug are dealt by the seed for each day and are found the same way.

### The dogs' side

14. **See where the teeth will land, be somewhere else, and the miss costs the dog.** As the round begins every dog in the fight picks its move, at the place where a cat stands then, and shows it: coral ground with teeth on its rim, and one word over its head. It does not follow a cat that leaves. On the dogs' side it does exactly that, and it bites on those tiles and on no other. Ground that is not coral is always safe. The shapes are small: three tiles by three, or a line about two wide. The moves are in [dogs](../dogs/design.md).
15. A bite costs one heart. A cat can lose at most one heart on one dogs' side, however many dogs reach it.
16. **Two guards.** [ASSUMPTION] What keeps a heart when a dog springs at a cat on coral:
   - **A move he kept.** Each move a cat did not use this turn is a shield over it, and takes one bite. The player sees them as teal shields.
   - **The dodge.** A dog gathers itself for 0.35 seconds, always the same, then springs, and a ring closes on the cat for 0.5 seconds. A press of jump in the last 0.3 of it springs him clear, and the dog has missed. This is the skill on top: nobody needs it who leaves the coral.
16a. **A soft back.** [ASSUMPTION] A dog looks the way its shown move goes, all through the cats' side, so a cat alone can run round it. A teal wedge on the ground marks its back. A Claw or the big tomcat's slam from there counts 1 more, and a leader's guard does not halve it. No dog bites back on the cats' side.
16b. **What a miss costs.** [ASSUMPTION] A dog that runs a line (hound, whippet) and bites nobody stands **open**: until its next move any hit puts it on its back. A leader whose bite meets air loses a piece of its guard. A dog that runs into a wall or another dog goes on its back, and a leader loses three pieces.
16c. **Guard.** [ASSUMPTION] A leader has a guard in pieces, drawn as shields under its bar. While one stands, a hit counts half, but at least 1, unless it is the leader's weak point, from behind, or the leader is open. Every hit breaks a piece. Its weak point breaks three, and a hit of 4 or more, from behind or on an open leader breaks one more. A hit it shrugs off breaks none, but for a Yowl. A bite that meets air costs it a piece, a wall or a long fall three. With the last piece it is **broken**: it goes on its back, the cat goes again, it lies through the next dogs' side, and hits count whole. Then it stands with a whole guard.
16d. **What a leader does.** [ASSUMPTION] It has a row of moves and does them in turn: lunge and ram on the first day, lunge, leap and ram on the second, leap, howl, lunge and ram after that. A lunge is a line two wide. A ram is a line three wide that reaches a cat up to 4 tiles high and shakes it down. A leap comes down on three tiles by three at any height, on the cat highest up. A howl mends two pieces and brings two dogs, unless three pieces are broken in the round it is shown, and two more for each cat beside Tux; then the leader is open. A leader that runs into a wall or a dog breaks itself.
16e. **It gets angry, once.** [ASSUMPTION] At half its number a leader is on its feet with a whole guard and changes its row of moves: more leaps, and howls from the second day on. An angry leader's leap covers five tiles by five, its lines are three wide, and it snaps at everyone who ends the turn beside it: hit it, and be gone. A mark on its bar shows where it gets angry. Nothing it lost comes back. This replaces the second go of the build before, where a beaten leader stood up again: the owner saw it as a boss that came back to life.
16f. **A match for who comes.** [ASSUMPTION] A leader's number, its guard and the dogs at its side are worked out, not guessed, from the most that Tux and the cats beside him can do in one round, with his finds counted in ("Budget", below). It wears that number in the street already, so it can be read before the first jump. On the last day the number is the one that stands at the edge of town and never grows. A cat more brings a dog more. The dogs it lacks are the day's weakest, and they leap in.
16g. **Room.** [ASSUMPTION] The hit that opens a leader's fight sends it to the widest ground within 12 tiles of its post, best with a perch near, and everyone goes with it. Only its own dogs are on the board: any other dog near it leaves the picture until the fight is over. A beaten dog is knocked off the board. A leader under cover stays under its roof. The owner had said: "this grid is too small and crowded for such a turn-based combat".
17. **Height is a cat's cover.** Each kind of dog can only bite up to its reach height. A cat standing higher is safe from that dog. The ring under the active cat turns coral red, with teeth, while ending the turn on that tile would cost a heart.
18. **A roof is a dog's cover.** A dog under an awning or a roof cannot be pounced on or hit by a dropped thing from above that roof. Claw, Yowl or a slid thing still reach it, and a Claw pushes it out.
19. A dog that can reach no cat on two dogs' sides in a row gives up, and is seen running off to its round. Leaving a fight this way is allowed. No dog is ever simply gone.

### Things used in a fight

20. **Bait.** Once on a cat's turn, RT (or F) drops a small fish the cat is carrying. The nearest standing dog that can see it walks to it on the dogs' side and eats, and that is its whole turn. A dog that is eating counts every hit as a hit on its weak point; a leader does so only if it is hungry by trait.
20a. **Eating it himself.** [ASSUMPTION] In a fight the same button makes a hurt Tux eat the small fish: one heart back, for his paw move. A Tux who is whole lays it as bait. In the street it is held for 0.35 seconds to eat. A grey heart takes milk. He carries three small fish at most: with twenty the owner found "no challenge left".
21. **Catnip.** A cat that eats catnip adds 3 to its number for its next two turns, and its grey hearts come back. Catnip eaten in the street lasts 12 seconds, and if the street freezes while it lasts, what is left becomes two turns (see [regression and the seed](../regression-and-seed/design.md)).
22. A fight that starts while Tux has the big fish makes him drop it, which costs nothing, and he has it again when the fight is over. With the fish in his mouth he lands on dogs and claws them like any other time. [ASSUMPTION]

### How a fight ends

23. A fight ends when no dog is left in it, or when Tux has no hearts. Tux at no hearts starts the morning again (see [regression and the seed](../regression-and-seed/design.md)). Another cat at no hearts leaves the day and is back the next morning.
23a. **A pack follows its leader.** [ASSUMPTION] With its leader flat, a fight is won: every dog still standing is seen running off over the walls, and every cat has all its hearts back but the grey ones. The way home begins whole.
23b. **A month is lost only in a fight.** [ASSUMPTION] A bite in the street opens a fight, and it never takes the last heart. The owner's run had ended on a bite on the way home that nobody could have answered. The last heart in a fight has its own beat: the camera holds on Tux and the dog, the banner names it, and the morning card says who it was.
24. Flattened dogs stay flat until the next morning. Each one drops a small fish.
25. A short card shows the turns taken, the biggest hit, the longest chain and the hearts lost.

### The kitten and the light

26. **Left for the kitten.** A dog that is on its back with 2 or less left when the cats' side ends is the kitten's. The kitten wiggles, pounces and finishes it, and that kind of dog is written on the kitten for the month (see [the build](../build/design.md)). The pile-on would flatten such a dog, so teaching the kitten means not taking the pile-on.
27. After the kitten's two nights it does not wait for the side to end. It finishes the dog the moment it is left (see [dusk and bonds](../dusk-and-bonds/design.md)).
28. **Loud.** A fight that reaches its third round is loud. [ASSUMPTION] With a leader it is the sixth: that fight is meant to last. It spends a step of the day's light, and every dog within 9 tiles joins on the dogs' next side (see [the day](../the-day/design.md)). A loud fight at a sleeping place empties that place.

## Numbers

| Name | Value | Unit | What to watch in playtests |
|---|---|---|---|
| Join radius | 7 | tiles | Do fights pull in too many dogs in a tight lane? |
| He runs, per turn | 8, from where it began | tiles | Is there always somewhere to be? |
| Pounces per turn | 1 | | Is one enough, with every jump free? |
| Paw moves per turn | 1 | | |
| Claw | 2, push 1 | hit, tiles | Is Claw ever the best choice without a weak point? |
| Yowl | 1, radius 4, heard at 9 | hit, tiles | Is pulling more dogs in a real price? |
| Bat off a ledge | height fallen, at least 2 | hit | Are there enough loose things near each fight? |
| Bat along the ground | 2 plus the Push of finds, slides 5 | hit, tiles | |
| On its back at | more than half its number, or its weak point | | Does the half rule make height matter enough? |
| On its back | double | | Does a set-up feel worth a turn? |
| Tag bonus | 2, then 3, then 4 | hit | |
| Pile number | number plus 3, per cat | hit | Does the pile-on end most fights it starts? |
| Timed press | 1, within 0.13 | hit, seconds | Can a new player hit the window half the time? |
| A dog gathers itself, then springs | 0.35, then 0.5 | seconds | Can a player learn it in one fight? |
| The dodge | the last 0.3 of the spring, and up to 3 tiles away | seconds | Is it a thrill, or does everybody wait for it on coral? |
| A kept move | takes 1 bite | | Does a player who is hurt keep one? |
| Teeth: snap and leap; an angry leap; a line; a ram | 3 by 3; 5 by 5; 2 wide; 3 wide | tiles | Is the way out always seen at once? |
| Dogs at a leader's side | 0, 1, 2 on the three days, 1 on the last; 1 more for each cat beside Tux, and 1 for two finds of one mark | | Is the third day too much on a short quay? |
| A leader's number and guard | see "Budget" | | Do players count the shields? |
| It gets angry at | half its number, once | | Do they see it coming? |
| From behind | 1 more | hit | Does a player walk round a dog without being told? |
| A howl | mends 2, brings 2; stopped by 3, and 2 more for each cat beside Tux | pieces, dogs | Is it the round everybody hits hardest? |
| Small fish carried | 3 | | |
| Dogs give up after | 2 | dogs' sides | |
| Hearts | Tux 3, or 4 with the big tomcat's gift; others in [cats](../cats/design.md) | | How many fights can a day hold? |
| Left for the kitten | on its back with 2 or less | | Can a strong cat still leave a dog? It should get harder as Tux gets stronger. |
| A fight is loud | at its third round, with a leader at its sixth [ASSUMPTION] | | Do players plan fights to end in two rounds? |

## Budget

[ASSUMPTION] A leader is a match for whoever comes, by a sum and not by a guess (`game/rules/budget.gd`). For each cat it takes the most that one round can hold: a Pounce off a crate and a Claw, both pressed in time.

- **Standing**: a Pounce counts half because of the guard. A Claw counts whole and 1 more, because every cat can run round to its back.
- **Lying**: both count whole.
- **Pieces**: one for each move, one more from behind, one more for a move of 4 or more.

The leader's number is a share of standing and lying together. Its guard is a share of the pieces. The shares shrink with more cats, because their rounds take longer to play. The number is never under the deal's 12, 15 and 18, and on the last day it is exactly 20.

| Day | Cats | Finds | Number | Guard | Dogs beside it | A careless player wins | A new player wins, in rounds | A practised one, in rounds |
|---|---|---|---|---|---|---|---|---|
| 1 | Tux | none | 18 | 5 | 0 | 0% | 99%, 4.8 | 100%, 3.0 |
| 2 | Tux | none | 18 | 6 | 1 | 0% | 100%, 5.5 | 100%, 2.9 |
| 2 | Tux and the big tomcat | Hit 1 | 24 | 8 | 2 | 53% | 100%, 3.7 | 100%, 2.1 |
| 3 | Tux | none | 19 | 6 | 2 | 0% | 99%, 6.8 | 100%, 2.9 |
| 3 | Tux | Hit 4 | 36 | 8 | 3 | 100% | 100%, 3.7 | 100%, 3.0 |
| 3 | Tux and the big tomcat | Leap 4 | 27 | 9 | 4 | 100% | 100%, 3.2 | 100%, 2.1 |
| 3 | all three | Hit 4 | 35 | 13 | 5 | 100% | 100%, 3.2 | 100%, 2.0 |
| Last | Tux | Hit 1 | 20 | 6 | 1 | 0% | 99%, 4.2 | 100%, 3.0 |

Each row is 100 fights played on paper by `game/rules/players.gd`. The careless player never leaves the coral and never presses in time. The new one leaves it six times in ten and dodges one bite in three; it loses about half a heart a fight. The practised one leaves it nearly always and loses none. No person has played these numbers. If fights turn out too easy, raise the shares (`HEALTH` and `GUARD` in `budget.gd`) before anything else.

## Feel and UI

- The freeze is a beat of its own: a short hit-stop, a slanted ink banner that names the start (Ambush, Face-off, Caught), and the camera looks down 14 degrees more, so the rows of tiles lie apart. It holds the whole fight in one steady frame, because the player runs and jumps in it. Dogs are drawn at three quarters of their size on the board. [ASSUMPTION]
- The four moves sit as four chips in the shape of the pad's face buttons. Each chip shows the button, the move and the live result, for example "5 on 8: on its back" or "weak point". A move that cannot be used stays in its place, dim, with the reason.
- At the top a row of names shows who acts and when. Under it a leader has a wide bar: its number, what the best move on it would take, the mark where it gets angry, and its shields.
- Over each dog: its number and one word for its next move. The lit dog also shows what is known of its weak point, and its trait.
- A ring closes on a dog as a move lands, and on a cat as a dog springs. It turns marigold in the part where a press counts. The same ring does both, so what is learned in one is known in the other.
- Over each cat of the fight a teal shield for every move it has not used. One goes with each move, and with each bite it takes.
- When dogs crowd, each number is tied to its dog by a line. The End prompt turns coral when ending the turn leaves the cat where a dog bites.
- "AGAIN" and the pile-on get the loudest feedback in the game (the large tier in [feel](../feel/design.md)).
- A fight never opens a second screen. Everything happens in the street where the hit landed.

## Edge cases

- A cat is in the air when the street freezes: it finishes its fall first.
- A dog is pushed off a quay or a ledge by a Claw: it falls. A fall into the sea flattens it. A fall of 2 tiles or more puts it on its back.
- The last standing dog gives up: the fight ends and nothing is won from it.
- A hit that is both shrugged and on a dog on its back: half, then double.
- An ambush on a leader that shrugs that move: the ambush wins, and the dog goes on its back.
- The player presses a move with no target: a short line says why, and nothing is spent.
- Tux is carrying the big fish when a fight starts: it falls from his mouth where he stands, and he has it again after the fight.
- A leader is hit in a place with no wider ground near: the fight stays where it is.
- Quitting during a fight: the morning starts again from its beginning, as a chosen return. Fights are never saved in the middle. Pausing changes nothing.

## Open questions

- [ASSUMPTION] Sides alternate (all cats, then all dogs). A speed order per animal, as in Persona 5 Royal, is left out to keep the turn easy to read.
- [ASSUMPTION] There is no skill-point bar. Each move has a natural price: Pounce needs height, Claw needs to stand beside the dog, Bat needs a loose thing, Yowl brings more dogs.
- [ASSUMPTION] A kept move guards by itself, without a press. The dodge is one button, jump, and always the same length.
- [ASSUMPTION] Dogs do not get another go when they bite.
- [ASSUMPTION] The dogs' numbers of the first street (4, 8, 12 to 18) were set before weak points and doubling existed. They need to be set again by play. See [balance](../../docs/balance.md).
- Should a perfect fight give more than a safer way home, for example a second small fish?

### Found by a cold read and not settled

Settle these by play at the fight gate, in the first hours of the jam. Each has a first answer to try.

1. Can a bounce land Tux on the dog that threw him, which now takes double? First answer: no. The bounce carries him to the next dog or to the ground.
2. Does a dog's number come back when it gives up and walks away? First answer: yes, and a fight that is left and started again keeps its count of rounds, so leaving does not dodge the loud third round. The test build showed why this is needed, and adds one thing: a dog that gave up stays wary for the rest of the day and cannot be ambushed again.
3. Does the hit that opens a fight earn Again on top of the first turn, and does a cat that was handed a Tag still take its own turn? First answer: the opening hit is that cat's first go, and a tagged cat keeps its own turn.
4. In what order do the extras apply? First answer: add every bonus to the hit (Hit, Tag, a timed press, catnip), then halve it for a shrug or a collar, then double it for a dog on its back.
5. LB is Tag, RB ends the turn, and both together are the pile-on. First answer: while the pile-on is offered, each of the two waits 0.15 seconds for the other.
6. A leader on its back spends its whole turn getting up, so a cat with nothing can keep it down and beat a 20 in two rounds. First answer: a leader gets up and still acts.
7. One small fish a turn stops a lone leader from ever acting. First answer: each dog takes bait once in a fight.
8. Against one dog the pile-on is weaker than a tagged Pounce. First answer: offer it only when two or more dogs are down.
9. Five dogs that reach a cat cost the same one heart as one dog, so more dogs add little danger.
10. The big tomcat's Claw slides a dog 3 tiles in lanes that are 3 to 4 tiles wide, so nearly every Claw ends on a wall and gives Again.
11. When a Yowl opens an ambush, does every dog in range go on its back? Answered by the test build: a Yowl never opens an ambush (rule 3).
12. A cat at height 4 is out of every dog's reach, and the dogs give up after two sides. First answer: the leader's ram reaches 4.
13. A fall into the sea flattens a dog, so a leader near the quay can be pushed in. First answer: a leader stops at the edge.

### Found while building, in the jam

- [ASSUMPTION] A leader is never ambushed: an unseen Pounce on it starts a face-off (`LEADER_AMBUSH` in `game/fight/flow.gd`). The reason is the day's rule 8 and the dogs' rule 16: with rule 3 as written, a 12 went on its back from the 2 tiles a cat can stand on beside it, took double and gave Again, and a model of 20 seeds found day 1 trivial on 70% of them. Now its dealt weak point, a small fish, or what a death wrote opens it. For the owner to keep or veto.

- [ASSUMPTION] A dog that is still showing its "!" has not noticed the cat, so a Pounce that lands inside those 0.45 seconds is still an ambush. Without this a falling cat is smelled in the last tenth of a second of every fall, and no ambush can happen.
- [ASSUMPTION] In a fight every landing on a dog is the Pounce, also a drop off a ledge with no jump pressed and the landing after a bounce. With the Pounce spent, a landing does nothing.
- Built so far in `game/fight/flow.gd` and `game/rules/rules.gd`: rules 1 to 9, 11 to 20, 23 and 25 for Tux alone. Bat is in, with the loose things of `game/things/`. Tag, the big tomcat's turn and the grey cat's are in: his slam is on the jump button, and hers is a Pounce like Tux's. The tiles come from `game/fight/grid.gd`. Not built yet: catnip, the kitten's finish, and what a loud fight costs the day.

- [ASSUMPTION] Rule 12 is built for the Pounce, the Claw, the Bat and the big tomcat's slam, and it is read before the hit only. A Claw and the slam connect when the paw is right out, 0.18 seconds after the press. A second press more than 0.12 seconds before the hit, or more than one, earns nothing with any move.
- [ASSUMPTION] Rule 20 is built with hole 7's first answer: a dog takes one small fish in a fight. Only Tux carries small fish, so only he lays one, where he stands. "Can see it" is the dog's sight in the street: its length, its angle and no wall between, and a way to walk there. With no such dog nothing is spent. The dogs outside the fight are not called to it. A fight that ends before it is eaten leaves it in the street. A leader that eats in a fight keeps the big fish in its mouth.
- [ASSUMPTION] A dog that eats a small fish in the street counts a hit as one on its weak point too, as the leader's line above promises.
- [ASSUMPTION] Rule 13's marks are words. A chip begins with "?" until that move has hit that kind of dog, and says "weak point" only once it is known; a halved hit shows whole until then. The lit dog's line keeps the moves ruled out and a known shrug: "not CLAW, shrugs Bat, weak to ?".
- [ASSUMPTION] Rule 4 names no button for changing which cat the player moves. Tag (LB, or Q) does it: with an Again it hands the go on, and without one it only changes the cat.

### Found by a test build and its challenger

On 30 December 2026 these rules were built as a small test (three streets, two cats, outside this repository), and a second tester then tried to break it with scripted players pressing the real buttons, ten seeds each. No person has played it. What it showed:

**What works, and must be kept.** The landing: one number over the cat, one over the dog, and a chip that reads "Pounce: 5 on 4: flat". A cat aimed at a walking terrier came down on it 10 times out of 10, and 2 times out of 10 when aimed a quarter turn away, so it forgives and can still be missed. Dogs show a move and then do exactly that move. The fight is fast and stays in the street.

**What broke, with the answer to build.**

| What a player did | What happened | Build this |
|---|---|---|
| Climbed a perch unseen, pressed Yowl, then the pile-on | Won every street in one or two turns, about 3 seconds. A hit of 0 put a leader of 30 on its back. | A Yowl never makes an ambush (rule 3). A hit of 0 never puts a dog on its back. With this the same player won the second street on 3 seeds of 10 and the third on none. |
| Hit once, used the Again, climbed out of reach and waited | Never bitten. Won the second street on 10 of 10. The dogs gave up, kept the damage and forgot the cat. | Hole 2 above: the number comes back, the rounds are kept, and the dog stays wary. No fight may run without end: a dog that cannot reach a cat finds another way or gives up. |
| Jumped at the nearest dog and did nothing else | Beat the careful player in the second street, 1.6 turns against 3.4. | The cause was the big tomcat built as a second Tux. Build him as [cats](../cats/design.md) has him: he never climbs and does not jump. |
| Mashed the jump button all the way down | Got the timed press every time. | A press made in the air more than 0.12 seconds before the landing cancels the bonus for that fall. |
| Dropped one small fish a turn | A lone leader ate for six turns out of six. | Hole 7 above: each dog takes bait once in a fight. |
| Took the pile-on against one dog | It was offered. | Hole 8 above: only when two or more dogs are down. |

With these answers together, the careful player still won the second street on 10 of 10 and the third on 8 of 10, and now lost hearts doing it.

**Still open, each with something to try at the fight gate.** These are proposals. None has been played.

14. The dogs' side is watched: 2.2 to 2.7 seconds with no button. The owner asked for turns that feel like real time. To try: a bite in a fight has the same 0.35 second crouch as a bite in the street, and a cat that kept its jump dodges only if jump is pressed inside it. [ASSUMPTION] This would replace the automatic dodge of rule 16.
15. An Again gives back the jump and the paw move, so a player with two strong moves does both and chooses nothing. To try: it gives back one of the two, the player's pick.
16. A Claw with no weak point is 2 on a dog of 12 or more and leaves the cat beside it, so it is never worth pressing. To try: any cat's Claw that ends on a wall or on another dog puts the dog on its back. Hole 10 above pulls the other way in narrow lanes.
17. The test build doubled the dogs' numbers in its two later streets (8, 12, 16 and 20, with a leader of 30) to make the fights last, and gave the pile-on 6 for each cat. These are the test's numbers. The design's numbers stand until a person has played both.
18. The test counted a hit from the street under the dog and rounded a height down from 0.7 of a tile. [Movement](../movement/design.md) counts whole tiles at the top of the fall. Decide once and use one rule everywhere.
19. The freeze had no hit-stop, and at busy moments the pop-up words lay on top of each other until none could be read. "Feel and UI" above already asks for the hit-stop. For the words: one line over each dog, one banner at a time, and marks only for the dog the lit chip is about.
20. A test that played with button presses alone beat a leader of 12 that shrugs Claw in 11 rounds for one heart, on Claw alone with the jump kept every turn; with the jump spent it died in 3. So the dodge now works at most every second round (rule 16). The timed dodge of point 14 is still to try.

## History

- 2026-12-30: designed, replacing the one-action fight of the first grey-box street. That fight gave one cat one action and no pressure, and the owner called it very weak. Added from the original design: leaving a dog for the kitten, and the loud fight.
- 2026-12-30: after a cold read. The range, the timed press and catnip are pinned down, and thirteen holes are listed with a first answer each.
- 2026-12-30: after a test build and a tester who tried to break it. An ambush is now a Pounce only, six breaks have an answer to build, and six more things are listed to try.
- 2026-12-30: after the owner's play of day 2: the fight stands on drawn tiles, the dodge is timed, a leader guards, calls dogs and gets up once, the grey cat fights, a small fish heals, and three is all he carries. `game/rules/players.gd` plays every fight on paper: a careless player loses to each leader, a new one wins about half, a practised one nearly always.
- 2026-12-31: after the owner's next play ("the boss fights now feel super shallow", "I want much deeper turn-based combat"): teeth in front and a soft back, a bite back that a chip shows first, a leader's guard in pieces, its leap and its howl, and a pile-on on a broken leader. The cats beside Tux leap into the fight, and no turn waits for a cat for ever.
- 2026-12-31: made turn-based through and through, after the owner's word ("the fights are still not a turn-based combat", "redesign the fights in turn-based mode fully", "do math, don't rely on guesses only"). A cat moves a tile at a time and no time runs while the player thinks, a move is aimed before it is done, every bite can be blocked, and Leap and Push count. A leader has one life, gets angry at half of it, and is worked out from what comes against it. Its pack is seen running when it falls. A bite in the street no longer ends a month. Then, on "this grid is too small and crowded": a walk of 8, open ground, no strangers and no bodies on the board, and a camera that looks down on it.
- 2026-12-31: made again, after the owner played that build: "the fighting is cluncky and it is bad", "how the dog now hits, all lives hearts disappear in a fight because Tux barely moves, no protection etc", "this is lack of intentful design". Measured on it: after his hit a lone Tux stood where a dog would bite in 12 of 16 cases on day 1 and in every case on day 3, and most Claws were bitten back at once. Now he runs and jumps freely all through his turn, one press does a move, a dog's teeth land where he stood as the round began, a kept move is a shield, and a miss costs the dog. Gone: a tile a press, aim and confirm, the bite back, the leader that turns with a cat, and the rings around a dog.
