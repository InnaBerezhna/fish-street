# The cats

**Status:** designed · **Updated:** 2026-12-30 · [GDD](../../design.md)

Every cat is a whole toy. Each one has the same four moves on the same four buttons, and each has its own version of every move, so learning a new cat means learning four new answers to the same four questions. Which cats stand beside Tux is decided by where the player slept. This serves the pillars "Every cat is a whole toy" and "You cannot keep everyone".

The owner set this on 30 December 2026: "every cat is a toy with its own but same actions", and "one cat, one button" was a weakness. The versions and numbers below are Claude's proposal.

## Rules

1. All cats share the same movement (see [movement](../movement/design.md)) unless the table below says otherwise.
2. All cats have Pounce, Claw, Bat and Yowl on the same buttons (see [the fight](../fight/design.md)). A cat differs only in the numbers and in one twist per move.
3. Tux is the player's cat in the street. Other cats in the party follow along the high places and are steered by the player on their own turns in a fight.
4. A cat joins the party when Tux walks up to it in the street, or starts the day beside Tux after a night slept beside it (see [dusk and bonds](../dusk-and-bonds/design.md)).
5. A cat that loses its last heart leaves the day and is back the next morning. Tux at no hearts starts the morning again.

### The four moves, cat by cat

| | Tux | Grey | The calico (later) |
|---|---|---|---|
| In one line | light, chains from dog to dog | heavy, one hit that stays | tough, holds the ground |
| Hearts | 3 | 2 | 4 |
| Pounce | His number is his height. He bounces off a dog he flattens or puts on its back, and can land on another. | His height plus 2. No bounce. A dog he puts on its back stays down one turn longer. | Her height. Every other dog within 2 tiles of where she lands takes 1. |
| Claw | 2, and he can keep moving after it. | 3, and the dog slides 3 tiles. A dog that slides into a wall or another dog goes on its back, and so does the dog it hits. | 2, and until her next turn she claws the first dog that bites her for 2. |
| Bat | Small loose things: pots, cans, tiles. | Heavy things too: crates and barrels roll along the ground and hit every dog in a line of 5 tiles for 4. | She throws a thing she is carrying up to 6 tiles for 3. |
| Yowl | A sharp hiss. 1 to every dog within 4 tiles, and they turn to face him. | A low growl. Dogs with a number of 4 or less that hear it within 4 tiles back off and skip their next move. | A long call. Every cat's next hit counts 1 more. |

6. Tux is the only cat who bounces, so he is the one who chains. Grey is the one to hand the go to for a single big hit. The calico is the one who can stand on the ground among dogs.

### Who they are

| Cat | Look | Where it is found |
|---|---|---|
| Tux | Black coat, cream chest, muzzle, paws and tail tip. A notch torn out of his right ear. | The player's cat. |
| Grey | A grey tabby, a little bigger than Tux, with a bandage on one front leg. | On a high ledge, watching. He comes along if Tux walks up to him. |
| The kitten | Cream and orange, a bit more than half of Tux. | In the home box. It does not fight. It is the one the fish is for. |
| The calico | Broad, older, three colours. | [ASSUMPTION] On the ground in the market, where dogs walk around her. |

## Numbers

The table above owns the cats' numbers. Shared values:

| Name | Value | Unit | What to watch in playtests |
|---|---|---|---|
| Cats in a party | up to 3 | | Is a third cat on screen still readable? |
| Follow distance | 4 to 8 | tiles | Does a following cat ever block a jump? |

## Edge cases

- A following cat cannot reach where Tux went: it waits at the last perch it could reach and joins a fight from there.
- A cat in the party is out of the fight's 7 tiles when it starts: it joins on its first turn by moving in.
- Grey pins a dog and is then bitten off it: the dog gets up as normal.

## Open questions

- [ASSUMPTION] The first build has Tux and Grey. The calico is the third cat and comes later.
- [ASSUMPTION] The kitten never fights.
- Can the player switch which cat they run as in the street? It would make every cat a platforming toy as well (Grey breaks loose tiles and pushes crates, Tux crosses wires). It is not in the first build.
- Who is the third cat? The calico is a placeholder from an early concept picture.
- Do the cats ever speak, and how much?

## History

- 2026-12-30: designed. Before this, Grey had one action (a tagged hit).
