# The build

**Status:** designed · **Updated:** 2026-12-31 · [GDD](../../design.md)

Over a month the player builds a cat and a pack, the way a card player builds a hand: who they slept beside, what the kitten learned, the scar, and three finds in a row. Every piece is taken in place of another, and the deal decides whether the finished build fits this month's end or dies in front of it. This serves the pillars "Every dusk goes to one cat and to no other" and "The deal decides the fit", and the owner's fourth foundation.

The owner's words: every build must "always sacrifice something: one relationship depth over the other, even to the point of losing, one power increase over the other", and it is "a game of BALATRO where user builds his cat and pack as in the card game, but next seed can make this build worse/better fit".

The scar, the finds, their marks and the mark of the month come from the original design, where the sums were checked by script. Fitting the three numbers onto "height is the hit" is Claude's work and has not been played.

## Rules

1. A build is four things, in order of weight: the nights (see [dusk and bonds](../dusk-and-bonds/design.md)), what the kitten has learned, the scar and the finds, and what deaths have written on the town (see [regression and the seed](../regression-and-seed/design.md)).

### Three numbers

2. Tux has three numbers that a month can raise. [ASSUMPTION]

| Number | Starts at | What it does |
|---|---|---|
| Hit | 0 | It is added to every Pounce and every Claw he lands. |
| Leap | 0 | It is added, in tiles, to how high cloth throws him: an awning or a washing line. It does not change his jump, and it does not change how high a dog throws him. |
| Push | 2 | It is the heaviest thing he can send flying with Bat or open with a paw. Pots, cans and tiles weigh 1 or 2. Crates and barrels weigh 4. Gates, doors and shutters wear their weight as a number once Tux knows it (see [the town](../town/design.md)). A gate is pushed with Bat, or by walking into it for half a second, which also works with the big fish in his mouth. [ASSUMPTION] |

3. Each number changes how a month is played. Hit makes Tux a fighter. Leap makes cloth into ladders, so the roofs open up. Push lets him roll crates and barrels like the big tomcat and open gates that dogs cannot.
4. The other cats' numbers are fixed (see [the cats](../cats/design.md)). When a paw is on a gate, the highest Push among Tux and the cats beside him counts.

### The scar

5. The way Tux dies on the opening last day leaves a scar for the whole month: 1 Hit if he died on the road, 1 Leap if he died at the wall, 1 Push if he died at the shutter (see [the end](../the-end/design.md)). If he dies anywhere else on that day, the nearest of the three ways decides.
6. The scar shows on his body: a torn ear from the road, a limp from the wall, a split claw from the shutter. It is the proof that the month ahead has already happened once. A scar counts as 1 and never joins a set.

### Finds

7. Twelve finds exist. A month shows nine of them, three on each of the first three days. The seed deals which ones and where they lie.
8. Each find wears one of three marks: Hit, Leap or Push.
9. Tux keeps three finds. Finds of one mark are worth more together: one adds 1 to its number, two add 4, and three add 7.
10. A find is taken by touching it ([ASSUMPTION]). It costs a step of the day's light, and it is loud: the dogs come to that spot (see [the day](../the-day/design.md)).
11. With three finds kept, taking another means dropping one, and a dropped find is gone.
12. About one find in three is conditional. It wears a small sign and counts only while its condition holds, for example only while no other cat fights beside Tux, or only on a wet day. On some seeds a conditional find is worth nothing. [ASSUMPTION] A find he won a day with counts from then on without its condition: the owner wants the power that won the day to come along.
13. Catnip is one use. It adds 3 to Tux's number for 12 seconds in the street or for two turns in a fight, and it clears fear.

### What the kitten learns

14. The kitten learns a kind of dog by finishing one that a grown cat has left for it (see [the fight](../fight/design.md)). Each kind it has finished is written on it for the month, once that day has reached its dusk. If Tux dies first, the morning starts again and the kitten has not learned it. Only Tux remembers.
15. Teaching has a price that grows with the build: a stronger cat has to hold back more to leave a dog alive, and gives up the pile-on to do it.
16. What the kitten has learned decides what happens if Tux stays (see [the end](../the-end/design.md)).

### The ham

- [ASSUMPTION] The owner asked for "a power up of some sorts to make him stronger and raise the gate", and then: "it is better to have them raised higher and open on next days as a progression? with new powerups gradually achieved by the Tux". The power-up is a ham, one on the second day and one on the third. Each adds 10 to Push, and the two western walls wear 12 and 22.
- [ASSUMPTION] The first day has no ham, and no find and scar of that day reach a 12, so the gate says "not today". The second day's ham hangs in the lower town and opens the wall to the kitten's end, where that day's leader stands. The third day's hangs at the kitten's end and opens the way to the mole, with that day's leader. The seed deals each to one of three spots, at the end of a climb.
- [ASSUMPTION] A ham is eaten by touching it and is as loud as a find. It takes no slot and costs no step of light, because the day cannot be won without it. One that was left hangs there the next day too.
- [ASSUMPTION] An eaten ham stays eaten through a death. The owner lost a 4 that way and asked why it did not save. A find is still lost with the death that follows it.
- [ASSUMPTION] With a Push of 12 he bats crates and barrels, which weigh 4. In the hit of a batted thing a ham counts only 1.
- [ASSUMPTION] On the last day a ham counts for nothing: the food is long gone and he is hungry again. So the table in rule 20 stays as it is, and no way out gets easier. The morning says so in words.
- For the owner: after his first ham Tux is stronger than the big tomcat's 6, so the porch at the kitten's hole opens to Tux alone. The story has the tomcat open it. The story also has the second day's leader under the arcade, and it now always stands behind the western wall.

### The mark of the month

17. The end stands still. The three ways out wear their numbers from the first morning: the leader on the road 20, the sea wall 9, the shutter 7. Every find is a plain gain against a wall the player can see.
18. The seed names one of the three ways as the month's mark. If Tux holds two or more finds of that way's mark after the last dusk, that way's number is higher on the last day: the wall 11, the shutter 9, the leader 24. So in that month the marked way wants the whole row, and a whole row still opens it. The mark catches the player who did not read the print and built a scar and a pair for that way.
19. Only the old cat's third stop on the first day shows the mark (see [the day](../the-day/design.md)). Deaths buy knowledge of today. The print in the sand is the only knowledge of the end.
20. What opens each way on the last day:

| Way | Not marked | Marked |
|---|---|---|
| The wall, 9: a bounce of 4.5 plus Leap | Leap 5: a Leap scar and two Leap finds, or three Leap finds | Leap 7: three Leap finds |
| The shutter, 7: Push of 2 plus finds | Push 7: a Push scar and two Push finds, or three Push finds | Push 9: three Push finds |
| The leader, 20 | a fight a strong Hit build can win: two Hit finds and the big tomcat, or three Hit finds | a fight that wants everything: three Hit finds and a scar or a cat |

21. No set of three finds opens two ways, and no cat's number opens the wall or the shutter on the last day. A cat opens gates on the days before.

### How the deal makes a build fit or fail

22. The seed decides, and the player finds out by playing: which way is marked; each day's leader, with its weak point, its shrug and its trait; which nine finds appear, and which conditions hold; and where each find lies, because a find by the quay on a day the grey cat sits there costs a step she could have had.
23. The scar is chosen before the print can be read. So about one month in three has to change its plan after the first day.

## Numbers

| Name | Value | Unit | What to watch in playtests |
|---|---|---|---|
| Finds in the game, shown in a month, kept | 12, 9, 3 | | |
| Worth of one, two, three of a mark | 1, 4, 7 | | Does a mixed row ever beat a set? It should not at the end, and it may on the days before. |
| Scar | 1 | | |
| Tux at the start | Hit 0, Leap 0, Push 2 | | |
| A ham | 10 on a gate or a crate, 1 in a hit | Push | Does eating it feel like a power-up? |
| The three walls | 2, 12, 22 | Push | Does a 12 on the first day read as "later"? |
| Cloth bounce | 4.5 plus Leap | tiles | Does Leap 4 make the roofs too easy? |
| The ways out | leader 20, wall 9, shutter 7 | | |
| The marked way | leader 24, wall 11, shutter 9 | | The leader's 24 is a first guess for the balance work. |
| Conditional finds | about 1 in 3 | | |
| Catnip | 3, for 12 seconds or 2 turns | | |

The twelve finds, with their marks and conditions, are listed in [the balance](../../docs/balance.md).

## Edge cases

- Tux holds two Hit finds and one Leap find: Hit 4 and Leap 1.
- A conditional find's condition stops holding in the middle of a fight: it stops counting from the next hit.
- Tux drops a find to take another of the same mark: the count does not change.
- The mark is the road and Tux holds two Hit finds: the leader is 24, whether or not the player saw the print.
- Tux has a Leap of 4 and bounces off a terrier: he is thrown the same height as without it. Leap counts on cloth only.

## Open questions

- [ASSUMPTION] Hit, Leap and Push sit on top of the current toy as written in rule 2. In the original design they were a cat's whole strength.
- [ASSUMPTION] The road has no single sum that opens it, because the fight has weak points and turns. The balance work has to set the last leader so that the table in rule 20 is true.
- [ASSUMPTION] The order of the three finds does not matter. The original counted neighbours in a row.
- Do finds need to do more than add to a number? A find that changed a rule would make the tenth month more different from the first.
- Should the player see a find's mark from far away, before paying the step?

### Found while building, in the jam

- Built in `game/build/build.gd` and joined in `game/main.gd`: the three numbers, the scar, three finds worth 1, 4 and 7, their conditions, the noise and the step a find costs, and the slots on screen. The mark of the month shows nowhere in play.
- Mismatch with rules 18 and 20: a marked way never gets higher. `build.marked` is not called, so the road wears 20, the wall 9 and the shutter 7 in every month.
- Mismatch with rule 11: with three finds kept the oldest goes, and the player is not asked. [ASSUMPTION] It is the oldest.
- Built: the ham (`game/day/day.gd`, `game/build/build.gd`), and rule 2's other way to push a gate: walking into it for half a second, also with the big fish.
- Catnip's sums are written and no catnip is in the town. Bat at the shutter tries it with Push 2 plus finds and scar; the shutter does not move.
- [ASSUMPTION] "Tux's number" for catnip is Hit only. Turns of catnip left over end with the fight. A find he holds counts for the mark whether or not its condition holds.

## History

- 2026-12-31: the hams became the power-ups of the second and third day, 10 each, and the western gates wear 12 and 22 (they were 3 and 4, and the first day found nothing behind them).
- 2026-12-31: a find and a ham are taken on touch, with no second of standing still.
- 2026-12-30: designed, from the original design's build. The three numbers were fitted onto the current movement and fight.
- 2026-12-30: after a cold read. Leap counts on cloth only, so that a row of Leap finds cannot open the road as well as the wall. A lesson is kept once its day reaches dusk. A death away from the three ways takes the nearest one for its scar.
- 2026-12-30: found while building: the finds and the scar joined.
- 2026-12-30: the ham added, after the owner found that nothing made Tux strong enough for a gate.
