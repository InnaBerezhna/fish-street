# Dusk and bonds

**Status:** designed · **Updated:** 2026-12-30 · [GDD](../../design.md)

After a day is won the light turns and the dogs leave the streets near home. The player walks to one place and sleeps there. Each place gives one thing for tomorrow, there are more places than nights, and so every run ends with something missing. Who the player slept beside is the build, and it is also how the story ends. This serves the pillar "You cannot keep everyone".

The owner's words for this: by putting one in front, "we can't find the same connections with others", and never "full all happy family of cats".

## Rules

1. Dusk comes after the first day and after the second. A run has two nights.
2. Nothing is offered as a list. The player walks to a place and presses RB (E) to sleep there.
3. What a night gives:

| Where | The first night there | A second night there |
|---|---|---|
| Beside Grey, on his ledge | He starts tomorrow at Tux's side, and the Tag bonus with him starts at 3. | Once in each fight he takes a bite that was meant for Tux, if he is within 3 tiles. |
| Beside the kitten, in the home box | Tux wakes with one more heart. | One more heart again. |
| Out in the street, alone | Tomorrow every dog's round, every roof hazard and the leader's weak point, shrug and trait are marked from the first morning. | The pack's rounds for the way home are marked too, and catnip lasts 6 seconds longer. |
| Beside the calico (later) | She starts tomorrow at Tux's side. | [ASSUMPTION] She teaches Tux her Claw: he claws the first dog that bites him. |

4. The three first places feed the three ways through a day: Grey helps in fights, the kitten's heart pays for the roofs, and a night alone is what a sneaking cat needs to know.
5. A cat Tux never slept beside can still join for a day if Tux walks up to it, with no night bonus.
6. Between two played days many days pass in a few seconds on screen, and the town changes: the kitten is bigger, the dogs are thinner and there are more of them.
7. Where the player slept decides who leaves town at the end (see [the story](../../story.md)).

## Numbers

| Name | Value | Unit | What to watch in playtests |
|---|---|---|---|
| Nights in a run | 2 | | |
| Places to sleep | 3, and 4 with the calico | | Are the nights worth about the same? |
| Kitten's heart | 1 a night | hearts | |
| Tag bonus after a night beside Grey | starts at 3 | hit | |

## Edge cases

- The player presses sleep away from any place: nothing happens, and a hint shows the nearest place.
- Grey lost his last heart today: he is still on his ledge at dusk.
- The player quits at dusk: the run resumes at dusk.

## Open questions

- [ASSUMPTION] A second night in the same place adds a second, different thing.
- Should the player see what a place gives before sleeping there, or find out in the morning?
- Does dusk need something to do besides walking to a place?

## History

- 2026-12-30: designed from the grey-box street. New: a night alone also shows the leader's weak point, and a second night beside Grey makes him take a bite for Tux.
