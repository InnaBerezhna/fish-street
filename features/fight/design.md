# The fight

**Status:** designed · **Updated:** 2026-12-30 · [GDD](../../design.md)

When one hit is not enough, the street freezes where it is and cats and dogs take turns. Every cat has the same four moves on the same four buttons, in the street and in a fight. The player hunts for each dog's weak point, puts it on its back, goes again, hands the go to another cat and ends with every cat piling on. The player should want to pick fights with dogs, because a fight won opens the way home. This serves the pillars "The fall is the hit" and "Every cat is a whole toy".

The flow is inspired by Persona 5 Royal (weak point, knock-down, another go, handing the go over, the all-in finish, the ambush). Moving freely inside a range comes from Mario + Rabbids, and the timed press comes from Super Mario RPG. Only mechanics are borrowed. No name, look, word or character of those games is used.

The owner asked for this direction on 30 December 2026: the fight "must be Persona 5 royal inspired! very very much!", players should want to "challange the dogs", and "one cat, one button" was a weakness. The rules and numbers below are Claude's proposal for it and have not been played by a person.

## Rules

### How a fight starts

1. In the street, landing on a dog is a hit for the cat's number (see [movement](../movement/design.md)). If that flattens the dog, nothing stops and the cat is thrown back up.
2. If the dog is still standing or on its back after any hit, the street freezes. Every dog within 7 tiles that is not flat joins. Cats in the party join, and one further than 4 tiles from the dog leaps in (see [cats](../cats/design.md)).
3. A fight starts in one of three ways, and the screen names it:
   - **Ambush.** No dog had noticed a cat when a Pounce landed on one. That hit counts as a hit on a weak point, so the dog goes on its back. The cats go first. A Yowl, a Claw or a batted thing never makes an ambush: it starts a face-off. [ASSUMPTION, from the test build: see "Found by a test build" below]
   - **Face-off.** A dog had noticed a cat, and a cat hit first. The cats go first with no bonus.
   - **Caught.** A dog bit a cat in the street. The cat loses a heart. The cats go first, but the bitten cat has no jump on its first turn.

### A cat's turn

4. The sides take turns: all the cats, then all the dogs. One cats' side and the dogs' side after it are a round. On the cats' side the player moves one cat at a time and can switch between cats that still have something left.
5. On its turn a cat has three things, used in any order: its range (6 tiles from where it began the turn, and the tiles it can walk, climb and jump to within them are drawn teal; the last tile stops walking, and only a throw may carry the cat past it), one Pounce, and one paw move (Claw, Bat or Yowl). Movement is the same free running and jumping as in the street. Landing on a dog is a Pounce. [ASSUMPTION] A jump itself is free, so a cat can climb a crate and drop from it in one turn; the owner asked for "something high to drop from".
6. The four moves. The numbers here are Tux's. Each cat has its own in [cats](../cats/design.md).

| Move | Pad | Keys | What it does |
|---|---|---|---|
| Pounce | A to jump, then land on the dog | Space | The hit is the cat's number: whole tiles above the street at the top of the fall. Tux adds his Hit (see [the build](../build/design.md)). A jump that starts in the street is different: it is worth 1 plus Hit and never knocks a dog over, because height is what hits. [ASSUMPTION] |
| Claw | X | J | Hits a dog within 1.2 tiles for 2, plus Tux's Hit, and pushes it 1.5 tiles. |
| Bat | Y | K | Sends a loose thing within 1.2 tiles flying. Off a ledge it lands on the nearest dog within 2 tiles of where it comes down and hits for the height it fell, at least 2. Along the ground it slides up to 5 tiles and hits the first dog for 2. |
| Yowl | B | L | Every dog within 4 tiles takes 1 and turns to face the cat. Every dog within 9 tiles hears it, and those not yet in the fight join on the dogs' next turn. |

7. The turn ends when the player ends it (RB, or E) or when the cat has nothing left. A cat that ends its turn with its Pounce unspent keeps it as a dodge (rule 16). It ends on the middle of its tile.

### What a hit does

8. Three lines decide every hit:
   - **Beat its number and it is flat.** The hit is taken off the dog's number. At 0 or less the dog is flat and out of the fight.
   - **More than half its number, or its weak point, puts it on its back.** A standing dog goes on its back if the hit was more than half of the number it had before the hit, or if the move was its weak point.
   - **A dog on its back takes double.** It gets up on the dogs' side, and getting up is its whole turn.
9. **Again.** A cat that flattens a dog, or puts a standing dog on its back, goes again. It gets its jump and its paw move back, and its range is measured from where it now stands. Hitting a dog that is already on its back gives no Again unless the hit flattens it.
10. **Tag.** A cat that has just earned Again can hand it to another cat (LB, or Q). That cat takes the go, and its next hit counts 2 more. If it earns Again and hands on, the bonus is 3, then 4. A cat cannot be handed to twice in one chain.
11. **Pile-on.** When every dog left in the fight is on its back on the cats' side, the pile-on is offered (LB and RB together, or Enter). Every cat leaps. Each dog takes the sum of the cats' pile numbers. A cat's pile number is its number where it stands plus 3. The pile-on is not doubled, and it ends the cats' side. [ASSUMPTION] It is offered on a broken leader too, whatever stands beside it: then only the cats that kept their Pounce leap, only on the leader, and none of them has a dodge left. The banner shows the sum.
12. **Timed press.** Pressing the move's button again within 0.12 seconds of the moment the hit connects adds 1 to it: the landing of a Pounce, the swipe of a Claw, the moment a batted thing strikes. A Yowl has no timed press. For a Pounce the button is jump, and a good press also makes the bounce higher.
13. **Weak points and shrugs.** Every kind of dog is weak to one of the four moves and may shrug one off. A shrugged hit counts half, rounded down, and never puts the dog on its back. Four small marks over a dog stand for the four moves, shown on the dog being aimed at. A mark shows "?" until that move has hit that kind of dog once. After that it shows a star for a weak point, a bar for a shrug, or nothing. Marks that have been found stay found through every death. A pack leader's weak point and shrug are dealt by the seed for each day and are found the same way.

### The dogs' side

14. At the start of the cats' side every dog in the fight shows its next move as coral tiles with teeth on their rim, and one word over its head. On the dogs' side each dog does exactly that move, and it bites on those tiles and on no other. A tile that is not coral is always safe. The moves are in [dogs](../dogs/design.md).
15. A bite costs one heart. A cat can lose at most one heart on one dogs' side, however many dogs reach it.
16. **Dodge.** A cat that ended its turn with its Pounce unspent can jump clear of a bite. The dog gathers itself, then it springs, and jump has to be pressed within 0.45 seconds of the spring. In time, the cat loses no heart, lands 3 tiles from that dog, and the dog is **open**: until its next move any hit puts it on its back. Too early or too late, the bite lands. [ASSUMPTION] The jump stays the cat's, so good timing clears every dog in a row. A leader never gathers itself for the same time twice.
16a. **Teeth in front, a soft back.** [ASSUMPTION] A dog faces the cat its shown move goes for, and turns to any cat that hits it or yowls at it. A teal wedge on the ground marks its back. A Claw or the big tomcat's slam from there counts 1 more. A Claw from anywhere else that leaves it more than half of what it had is answered at once: the dog bites back, and a kept jump is the dodge, as in rule 16, though it opens nobody. The chip says BITES first. A dog bites back once a round, and a cat loses at most one heart to that. Nobody bites back at a Pounce, a Bat, a Yowl, the big tomcat, or a cat above the dog's reach.
16b. **A leader watches.** [ASSUMPTION] A leader turns with the cat it watches, so that cat never finds its back. It watches the cat it goes for, then the last one that hit it. A second cat has its back, and then the first.
16c. **Guard.** [ASSUMPTION] A leader has a guard of 5, 6 and 7 pieces on the three days, 7 on the last, and 3 more for each cat beside Tux, drawn as shields under its number. While one stands, hits count half, rounded down, but for its weak point, from behind, and while it is open. Every hit breaks a piece. Its weak point breaks three, and a hit of 4 or more, from behind or on an open leader breaks one more. A hit it shrugs off breaks none. A bite that meets air costs it a piece, a wall or a long fall three. With the last piece it is **broken**: it goes on its back, the cat goes again, it lies through the next dogs' side, and hits count whole. Then it stands with a whole guard.
16d. **What a leader does.** [ASSUMPTION] It has a row of moves and does them in turn: lunge and ram on the first day, lunge, leap and ram on the second, leap, howl, lunge and ram after that. A leap comes down on three tiles by three at any height, on the cat highest up. A howl mends two pieces and brings two dogs, unless two pieces are broken in the round it is shown; then the leader is open. A leader that runs into a wall or a dog breaks itself.
16e. **The leader's call and its second go.** [ASSUMPTION] A leader has one dog at its side on the second day and two on the third, and one more for each cat beside Tux. It calls the weakest dogs of the day that are missing, and they leap in. On those two days it bites into the big fish when it is first beaten down, and stands again with half its number, and 8 more for each cat beside Tux.
17. **Height is a cat's cover.** Each kind of dog can only bite up to its reach height. A cat standing higher is safe from that dog. The ring under the active cat turns coral red, with teeth, while ending the turn on that tile would cost a heart.
18. **A roof is a dog's cover.** A dog under an awning or a roof cannot be pounced on or hit by a dropped thing from above that roof. Claw, Yowl or a slid thing still reach it, and a Claw pushes it out.
19. A dog that can reach no cat on two dogs' sides in a row gives up and walks back to its round. Leaving a fight this way is allowed.

### Things used in a fight

20. **Bait.** Once on a cat's turn, RT (or F) drops a small fish the cat is carrying. The nearest standing dog that can see it walks to it on the dogs' side and eats, and that is its whole turn. A dog that is eating counts every hit as a hit on its weak point; a leader does so only if it is hungry by trait.
20a. **Eating it himself.** [ASSUMPTION] Held for 0.35 seconds, the same button makes Tux eat the small fish: one heart back. In a fight that is his paw move. A grey heart takes milk. He carries three small fish at most: with twenty the owner found "no challenge left".
21. **Catnip.** A cat that eats catnip adds 3 to its number for its next two turns, and its grey hearts come back. Catnip eaten in the street lasts 12 seconds, and if the street freezes while it lasts, what is left becomes two turns (see [regression and the seed](../regression-and-seed/design.md)).
22. A fight that starts while Tux has the big fish makes him drop it, which costs nothing, and he has it again when the fight is over. With the fish in his mouth he lands on dogs and claws them like any other time. [ASSUMPTION]

### How a fight ends

23. A fight ends when no dog is left in it, or when Tux has no hearts. Tux at no hearts starts the morning again (see [regression and the seed](../regression-and-seed/design.md)). Another cat at no hearts leaves the day and is back the next morning.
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
| Range per turn | 6 | tiles | Can a cat reach a perch and a dog in one turn in most places? |
| Pounces per turn | 1 | | Is one enough, with every jump free? |
| Paw moves per turn | 1 | | |
| Claw | 2, push 1.5 | hit, tiles | Is Claw ever the best choice without a weak point? |
| Yowl | 1, radius 4, heard at 9 | hit, tiles | Is pulling more dogs in a real price? |
| Bat off a ledge | height fallen, at least 2 | hit | Are there enough loose things near each fight? |
| Bat along the ground | 2, slides 5 | hit, tiles | |
| On its back at | more than half its number, or its weak point | | Does the half rule make height matter enough? |
| On its back | double | | Does a set-up feel worth a turn? |
| Tag bonus | 2, then 3, then 4 | hit | |
| Pile number | number plus 3, per cat | hit | Does the pile-on end most fights it starts? |
| Timed press | 1, within 0.12 | hit, seconds | Can a new player hit the window half the time? |
| Dodge | 3; 0.45 to press | tiles; seconds | Does keeping the Pounce feel like a choice? Can a new player dodge two bites in five? |
| A dog gathers itself | terrier 0.35, whippet 0.25, hound 0.15, bulldog 0.5, leader 0.25 to 0.6 | seconds | |
| Dogs at a leader's side | 0, 1, 2 on the three days | | Is the third day too much on a short quay? |
| A leader's second go | half its number, on days 2 and 3, and 8 for each cat beside Tux | | |
| A leader's guard | 5, 6, 7 on the three days, 7 on the last, 3 more for each cat beside Tux | pieces | Do players count the shields? |
| From behind | 1 more | hit | Does a player walk round a dog without being told? |
| A howl | mends 2, brings 2; stopped by 2 | pieces, dogs | Is it the round everybody hits hardest? |
| Small fish carried | 3 | | |
| Dogs give up after | 2 | dogs' sides | |
| Hearts | Tux 3, or 4 with the big tomcat's gift; others in [cats](../cats/design.md) | | How many fights can a day hold? |
| Left for the kitten | on its back with 2 or less | | Can a strong cat still leave a dog? It should get harder as Tux gets stronger. |
| A fight is loud | at its third round, with a leader at its sixth [ASSUMPTION] | | Do players plan fights to end in two rounds? |

## Feel and UI

- The freeze is a beat of its own: a short hit-stop, a slanted ink banner that names the start (Ambush, Face-off, Caught), and the camera moves about 15 percent closer.
- The four moves sit as four chips in the shape of the pad's face buttons. Each chip shows the button, the move and the live result, for example "5 on 8: on its back" or "weak point". A move that cannot be used has no chip.
- Over each dog: its number and one word for its next move. The dog being aimed at also shows its four marks.
- When dogs crowd, each number is tied to its dog by a line. The End prompt turns coral when ending the turn leaves the cat on a dog's line. The steps to LOUD show only if the game has the LOUD rule, and the rule itself stays (rule 28). [ASSUMPTION] for the owner to approve or change.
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
- Quitting during a fight: the morning starts again from its beginning, as a chosen return. Fights are never saved in the middle. Pausing changes nothing.

## Open questions

- [ASSUMPTION] Sides alternate (all cats, then all dogs). A speed order per animal, as in Persona 5 Royal, is left out to keep the turn easy to read.
- [ASSUMPTION] There is no skill-point bar. Each move has a natural price: Pounce needs height, Claw needs to stand beside the dog, Bat needs a loose thing, Yowl brings more dogs.
- [ASSUMPTION] The dodge takes the place of a guard button.
- [ASSUMPTION] Dogs do not get another go when they bite. If fights turn out too easy, the first change to try is that a bitten cat has no jump on its next turn.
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
- [ASSUMPTION] The turn does not end by itself when the jump and the paw move are spent, because the range is still the cat's to use. The player ends it.
- Built so far in `game/fight/flow.gd` and `game/rules/rules.gd`: rules 1 to 9, 11 to 20, 23 and 25 for Tux alone. Bat is in, with the loose things of `game/things/`. Tag, the big tomcat's turn and the grey cat's are in: his slam is on the jump button, and hers is a Pounce like Tux's. The tiles come from `game/fight/grid.gd`. Not built yet: catnip, the kitten's finish, and what a loud fight costs the day.

- [ASSUMPTION] Rule 12 is built for the Pounce, the Claw, the Bat and the big tomcat's slam, and it is read before the hit only. A Claw and the slam connect when the paw is right out, 0.18 seconds after the press. A second press more than 0.12 seconds before the hit, or more than one, earns nothing with any move.
- [ASSUMPTION] Rule 20 is built with hole 7's first answer: a dog takes one small fish in a fight. Only Tux carries small fish, so only he lays one, where he stands. "Can see it" is the dog's sight in the street: its length, its angle and no wall between, and a way to walk there. With no such dog nothing is spent. The dogs outside the fight are not called to it. A fight that ends before it is eaten leaves it in the street. A leader that eats in a fight keeps the big fish in its mouth.
- [ASSUMPTION] A dog that eats a small fish in the street counts a hit as one on its weak point too, as the leader's line above promises.
- [ASSUMPTION] Rule 13's marks are words. A chip begins with "?" until that move has hit that kind of dog, and says "weak point" only once it is known; a halved hit shows whole until then. The aimed dog's line keeps the moves ruled out and a known shrug: "not CLAW, shrugs Bat, weak to ?".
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
