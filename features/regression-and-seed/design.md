# Regression and the seed

**Status:** designed · **Updated:** 2026-12-30 · [GDD](../../design.md)

Tux dies on the last day and wakes a month earlier. From then on every death puts him back on that morning, and what the death taught him is written on the town. A death is paid for with the day and bought back with knowledge. Each month is dealt from a seed like a hand of cards, so a month can be one that this cat, with these nights and these finds, cannot get out of. This serves the pillars "Dying is how you learn" and "The deal decides the fit", and the owner's second foundation.

The owner's words: regression "is not a gimmick, it is a mechanic", the game must keep cornering the player so that "the death is a payment for coming back stronger", and the balance should be like a seeded card game: "random but skillful and sometimes hard to beat, but still enjoyable".

## Rules

### The month

1. A run is one month with four played days: thirty days left, twenty days left, ten days left, and the last day. Between them are three dusks. With the opening, the month is five stages: the opening last day, the days with thirty, twenty and ten days left, and the last day again. All five happen in the same whole town. Its layout never changes, because what the player learns in one life has to stay true in the next. Each stage is harder than the one before, and one seed deals what stands in the town.
2. The game opens on the last day with a cat that has nothing, and that cat dies (see [the end](../the-end/design.md)). The town then runs backwards through the whole month, inside the cut-scene "A month back" (see [the cut-scenes](../cutscenes/design.md)): the shadows sweep back, the tin fills, the kitten shrinks. It stops thirty days earlier. Only this death goes back a month.
3. The regression is real, and the game shows it without a word: Tux wakes on the first morning with the scar of a death that has not happened yet, and the kitten sniffs at it. He already knows where the last leader will stand.

### Dying

4. When Tux loses his last heart, or falls into the sea, the same morning starts again, whole: the steps, the finds and the dogs are as they were. Nights already slept stay.
5. There are no lives. The cat can die as often as the player needs.
6. A death writes what Tux learned on the town, and the marks stay for the month: white dots for the round of every dog he met, coral diamonds for where the pack walks once the fish is taken, a red mark where he died, a mark on every bird, loose tile and live wire he met, and every weak point, shrug and trait he found.
7. Every return adds one receipt to a strip along the edge of the screen. A receipt is one line that says what the death bought, for example "the hound at the well turns left".
8. A return that bought nothing new is a blank receipt, and a blank costs: Tux wakes with one heart grey for that morning. This is fear. [ASSUMPTION] It never greys more than one, however many blanks came in a row: the owner stood before a leader with a single heart, and a death here teaches and takes no toll. Milk brings the grey heart back, and so does catnip.
9. The player can choose to return by holding the "morning again" button. On screen Tux walks out to the nearest dogs and sits still. A death he chooses teaches nothing, so a chosen return is always a blank.
10. The return screen shows one reading: the chance that this cat, as built today, gets out on the last day. It reads 90%, 50%, 25%, "less than 5%" or "less than 1%". It is worked out from the numbers the player can see, so a mark nobody has seen is not in it. Nothing is random once the seed is dealt, so the reading is a distance: how far Tux's numbers are from the nearest of the three ways. For the wall it is 9 minus his best bounce off cloth, in whole tiles. For the shutter it is 7 minus his Push. For the road it is the number of pieces still missing from the nearest set in the table of [the build](../build/design.md). There: 90%. One short: 50%. Two short: 25%. Three short: "less than 5%". Further: "less than 1%". On the last day nothing more can be gained, so anything short reads "less than 1%".

### Staying

11. On the last day the return screen also offers "stay". It ends the month and cannot be undone (see [the end](../the-end/design.md)).

### The seed

12. One seed deals a whole month. The same seed always gives the same month.
13. The buildings never change. For each day the seed deals: which dogs stand where and how they walk; where the leader stands and its weak point, shrug and trait; where the loose things, small fish, milk and catnip are; which roofs have pigeons, crows, loose tiles and wet tin; which wire is live; where the grey cat sits; and whether an easy-looking fish is a trap.
    - [ASSUMPTION] Day 1 has two dogs and one roof trouble in each valley, and each day adds one more of each: 2, 3, 4, and 5 on the last day. On day 1 the first dog on the quick ground way from the laundromat is a terrier that walks, with a ledge of height 2 or more within three tiles of its round. The reason is the balance model: with three dogs a valley a new player died on 41 percent of day 1 mornings, against a target of 10 to 25 percent, and the owner asked for first minutes that are enjoyable and a difficulty that rises gradually.
14. For the month the seed deals: which nine of the twelve finds appear and where; which conditions hold; the last leader; the kinds of dog on each way out; and the mark (see [the build](../build/design.md)).
15. Every dealt day can be won by at least one of the three ways, and no single way wins every day. Every month lets at least one build out, and no build gets out of every month. The level checks and the balance runs prove this for the seeds they try (see [balance](../../docs/balance.md)).
16. The first five minutes of the first day are always dealt gently: one walking terrier that a jump from a ledge flattens, then a second terrier for a fight that can be won from the ground, then a sleeping hound with its weak point in plain sight. The deal gives the home valley these three dogs on day 1 of every month, over the two that every other valley has.
17. A new month uses a new seed. The seed is shown on the end card and can be typed in to play the same month again.

### Between months

18. Nothing the cat has carries over: the scar, the nights, the finds and the kitten's lessons all start again.
19. What the player knows carries over, and the game does not pretend otherwise: a weak point found on a kind of dog stays drawn in later months. A leader's dealt marks, the finds and the mark of the month are new each time. [ASSUMPTION]

### The end card

20. The end card shows who walked out, the strip of receipts, the number of mornings the month took (4 is a month without a death), the small fish brought home, and how the month was played: time on roofs, on ledges and on the ground, fights and the longest chain, times seen, times knocked off a roof, bait used.

## Numbers

| Name | Value | Unit | What to watch in playtests |
|---|---|---|---|
| Played days in a month | 4 | | |
| Dusks | 3 | | |
| A month without a death | 4 | mornings | |
| A blank receipt | 1 heart grey for that morning | | Does it stop players from restarting on every small mistake? |
| Chance bands | 90, 50, 25, less than 5, less than 1 | percent | Does the reading change what players do next? |
| Gentle start | 5 | minutes | |
| The town running backwards | 12 to 15 | seconds | Inside the cut-scene "A month back". |

## Edge cases

- The player dies before meeting any dog: the morning starts again with a blank receipt.
- Tux dies on the first day after the old cat has shown him something: what was shown stays written on the town, the lit number included.
- The player types a seed: the month is marked as a chosen seed on the end card.
- The game is closed in the middle of a day: it resumes at the start of that morning with every mark kept. It counts as a chosen return, so the receipt is blank. Otherwise closing the game would do for free what a chosen return charges for. [ASSUMPTION]
- A death on the last day: it is always a blank, because nothing is left to learn. One heart is grey while "stay" waits on the screen.
- Tux dies after lying down at dusk: this cannot happen. The dusk frame takes no input and nothing hunts him there.

## Open questions

- The five bands of the chance reading are the original design's placeholders. Set them again on played months.
- Tux can walk the old cat's round, see the print, die, and play the first morning again with all three steps and the mark still lit. The price is one death. Is the print too cheap that way?
- Is a daily seed that everyone plays wanted?
- The opening last day takes one minute from the second month on. Can it be skipped?
- [ASSUMPTION] Blanks in a row still grey one heart and no more.

### Found while building, in the jam

- Built in `game/month/month.gd`: rules 7 to 10 for day 1. A receipt is written for the first new thing in this order: a weak point, a shrug, the round of the dog that killed, another dog's round, a new kind of dog. [ASSUMPTION]
- [ASSUMPTION] A dog within 10 tiles of Tux counts as watched, so its round can be written.
- Built in `game/main.gd`, `_trick()`, from the story's "a leader kills you with a trick you did not know. Each time the game writes the trick down": when the day's leader kills Tux, the receipt names one thing about it he had not found, its weak point first and then its shrug, and the mark over the leader shows it from then on. Not on the last day. [ASSUMPTION] One thing for each death.
- Built in `game/main.gd`, `_write()`: rule 6 in part. Every morning the town shows a cross where a dog killed him, for the whole month and from the opening's death on; cream dots along the round of every dog he watched before a death that day; and coral diamonds along the pack's rounds once a death came after the fish was taken. Not built: marks on birds, tiles and wires.
- The chance reading shows on the return screen and counts no finds yet, so it reads "less than 5%" on day 1.
- [ASSUMPTION] The opening's death is receipt 1, from the story's "The first death gave you the month": "the torn ear: every hit counts 1 more", "the limp: every awning throws 1 higher" or "the split claw: every push counts 1 more" (`SCAR_LINES` in `game/month/month.gd`). It greys no heart.
- A death's receipt names what killed him first: a new weak point or shrug of the kind of dog that bit last goes before any other kind's, so a leader's kill names that leader.
- The chance is worked out for the day being played, so the first morning of the last day already reads "less than 1%" for a cat that is short.
- The reading also stands under the goal line in the street, with the three numbers of the ways out and the number of Tux's that answers each ("ROAD 20: HIT · SEA WALL 9: LEAP · SHUTTER 7: PUSH"), from every morning and after every find and act (`_numbers()` in `game/main.gd`). A player who never died never saw it, and took the fish without a find or a cat. [ASSUMPTION]

## History

- 2026-12-30: designed from the grey-box street, then rewritten for the original design's month: four played days, receipts, fear, the chance reading, and a seed that deals the finds and the mark.
- 2026-12-30: after a cold read. The chance reading is a distance, as in the original design. Closing the game in the middle of a day counts as a chosen return.
- 2026-12-30: the town running backwards is part of the cut-scene "A month back".
