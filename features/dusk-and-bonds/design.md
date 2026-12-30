# Dusk and bonds

**Status:** designed · **Updated:** 2026-12-30 · [GDD](../../design.md)

Each of the first three days ends at dusk, when Tux carries the day's fish to one cat's sleeping place and lies down there. That night belongs to that cat and to no other. A cat gives its best only after two nights, there are three dusks and four cats, and so every month ends with somebody missing. This serves the pillar "Every dusk goes to one cat and to no other" and the owner's third and fourth foundations.

The owner's words for it: by putting one in front, "we can't find the same connections with others", and never a "full all happy family of cats".

The dusks, the nights and what each cat gives come from the original design. Carrying the fish to the sleeping place joins them to the day and has not been played.

## Rules

### Where the night goes

1. A month has three dusks: after the first, the second and the third day.
2. There are three sleeping places, each out of the dogs' reach, and each asks for a different way home with the fish:

| Place | Whose it is | The way there |
|---|---|---|
| The wall behind the fish shop | the big tomcat's | Along the ground, through the pack. He never climbs, and neither does the way to him. |
| The high perch by the water | the grey cat's | Over the roofs and across a gap no dog can cross. |
| The hollow, then the hole | On the first day, the old cat's hollow at home. After that, the kitten's hole in a wall. | To the hollow: beside the old cat at his pace, straight through the pack. To the hole: through a gate or an opening that stops a dog. |

3. The choice is made by walking there. Nothing is offered as a list. Tux puts the fish down, lies down, and the day is fixed. It cannot be changed on a later day.
4. Only the cat Tux lies against gets the night.
5. A fight that gets loud at a sleeping place empties it. Its cat has gone for the night, even if it was lent and beside Tux. Tux lies there alone and the night counts for nobody. At the kitten's hole the kitten stays, and the night still does not count.
6. The way to the old cat's hollow asks for no fight. At dusk the old cat waits on the wet sand by the quay, the last stop of his round, whether or not Tux walked it with him. [ASSUMPTION] When Tux comes within 3 tiles of him with the fish, he gets up and walks home, straight through the pack. Beside him and at his pace, no dog gives chase. If Tux breaks into a run or falls more than 3 tiles behind, the pack comes. A fight that gets loud on that walk loses the old cat and his gift.

### What a cat is to Tux

7. There are three depths, and each one is earned:
   - **Lent.** An act by day, which costs a step, makes a cat walk and fight beside Tux until he lies down that night (see [the cats](../cats/design.md)).
   - **One night.** The cat walks and fights beside Tux on every day from then on, the last day included, and its act is not needed again. It does not leave town with him. A night needs no act first: Tux can lie down at any cat's place.
   - **Two nights.** The cat gives its gift. It is the only cat that follows Tux out of town, and it is the one who walks behind the kitten if Tux stays (see [the end](../the-end/design.md)).
8. What the nights give:

| Cat | One night | Two nights |
|---|---|---|
| The old cat | The tap. Tux taps a thing twice and it shows what it is, without a death: a dog's four marks, a leader's trait, a gate's weight, what a find is worth this month. It lasts the month. | He has only the first dusk. |
| The big tomcat | He walks with Tux. | He takes Tux behind the fish shop, where five places are laid and four are untouched. Tux has a fourth heart. |
| The grey cat | She walks with Tux. | She stays in town to the end. |
| The kitten | It is always with Tux. It adds a bottle cap to the row in its hole. | It goes first. A dog left for it is finished at once, on the same side, and never gets up. |

9. The old cat is gone on the first morning after the first dusk, in every month, whatever the player does.
10. The grey cat takes the road out of town at the third dusk, unless she has had two nights or Tux lies at her place that night. Once she has left she is gone for the month.
11. Three dusks, four cats, and the old cat has only the first. A gift takes two of the three dusks. A month that gives one dusk to each of three cats has no gift, and nobody walks behind the kitten.

### The dusk frame

12. When Tux lies down, the view pulls back to the whole street for five seconds, with no input. The dogs hunt below. Nobody sleeps: eyes are open and ears turn. The cats who walk with Tux lie against him. Each of the others is at its own evening with one thing turned his way. The place of a cat that has gone is empty. Only the cat he lies against purrs, and the purr is felt in the controller.
13. Then about ten days run past in five seconds, with no input: the shadows sweep, the tin goes down, the dogs are thinner and there are more of them, the kitten is bigger. Those days are lived beside the cat Tux lay against. After the first dusk they are lived without the old cat.

### The ten days, a longer version (proposed, not approved)

On 30 December 2026 the owner asked whether each dusk could be followed by a scene of 30 to 60 seconds, made in the engine by code, as the glue between played days. Rule 13 is that glue at five seconds, and it ships first. This is how a longer one would work. All of it is an [ASSUMPTION] until the owner has watched one.

14. The ten days are a string of short beats on the same street, with the same animals and nothing new drawn. The sun crosses once for each day. A beat is one thing a cat or a dog does, and it lasts 2 to 4 seconds.
15. The beats are chosen by what the player did, so no two months show the same days:

| What the month holds | The beat |
|---|---|
| The cat Tux lay against | That cat's habit, with Tux beside it. |
| A second night with that cat | Its gift is shown here. The big tomcat takes Tux behind the fish shop, where five places are laid and four are untouched. |
| A cat who got no night | It is seen once, at its own evening, with one thing turned Tux's way, and further off than the time before. |
| The old cat, after the first dusk | The hollow at home, empty. |
| The kitten | It misses a jump early in the ten days and makes it at the end. |
| The town | The tin goes down, the dogs are thinner, one more dog joins the round, and the next leader's number rises over its head. |

16. No words, no narrator and no label, as everywhere in the game (see [the cats](../cats/design.md)). The purr carries over from the dusk frame and the tune comes back in under it (see [sound](../sound/design.md)).
17. From the second time on it can be skipped by holding a button. A return after a death never shows it: the morning starts at once.
18. What the player does with it: reads what the night bought and what it cost, before the next morning asks for the next choice.

## Numbers

| Name | Value | Unit | What to watch in playtests |
|---|---|---|---|
| Dusks in a month | 3 | | |
| Sleeping places | 3 | | Is each way home a different kind of play? |
| The dusk frame | 5 | seconds | |
| Days running past | 5 | seconds | |
| The ten days, longer version | 15 to 25, in 5 to 7 beats | seconds | The owner suggested 30 to 60. A month has three of them and months are replayed. Watch one and decide. |
| The tomcat's gift | a fourth heart | | |

## Edge cases

- Tux lies down at the grey cat's perch on a day she was scared off by the pack: she is not there, and the night counts for nobody.
- Tux reaches a sleeping place without the fish: he cannot lie down. The fish is the meal that is shared.
- The big tomcat was lent today and Tux carries the fish to the kitten's hole: the tomcat walks home by himself. He is too big for the hole.
- The grey cat has had one night and Tux sleeps elsewhere on the third dusk: she leaves, and the frame shows her on the road.
- The player wants to undo a dusk: it cannot be done. A return is only possible before lying down.

## Open questions

- [ASSUMPTION] The fish is carried to the sleeping place, so the choice of a cat is also the choice of a way home. In the original design the leader stood in front of the place Tux chose.
- Does the grey cat need a gift of her own at two nights, as the tomcat has the fourth heart?
- Should the player see what a night gives before lying down, or find out in the morning?

## History

- 2026-12-30: designed, from the original design's nights.
- 2026-12-30: after a cold read. One night makes a cat walk beside Tux by day, and only two nights make it leave town with him. A lent cat stays until Tux lies down. The old cat waits by the quay at dusk.
- 2026-12-30: a longer version of the ten days proposed, after the owner asked for scenes between the played days.
