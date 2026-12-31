# The end

**Status:** designed · **Updated:** 2026-12-30 · [GDD](../../design.md)

The last day is the day the game opened on, played again by a cat who has lived the month. Three ways out of town have stood at its edge since the first morning, and each one leaves somebody behind. If none of them opens, the player can stay, and then the month's last question is what the kitten learned. This serves the pillars "Every dusk goes to one cat and to no other" and "The story is told by what cats do", and the owner's third and fourth foundations.

The three ways out, who each one leaves, staying and the last frame come from the original design. The numbers on the wall and the road were refitted to the current play by Claude and have not been played.

## Rules

1. The last day is the same town a month later. The tin at home is empty. No leader holds a fish. The whole pack stands on the road out.
2. Nothing more can be gained on the last day: no finds, no acts, no steps of light.
3. Three ways out stand at the edge of town from the first morning, faded, each wearing its number:

| Way | It wears | What passes it | Who cannot follow |
|---|---|---|---|
| The road | 20, the last leader's number | Flattening the leader where it stands on the open road. Nothing stands above it there, so no drop is higher than a jump. | Nobody. The pack runs with its leader and the road stays open for every cat. |
| The wall | 9: the sea wall stands 9 tiles above the last awning | A bounce off that awning that throws Tux 9 tiles or more: 4.5 plus his Leap. | The big tomcat. He never goes where he cannot walk back down. |
| The shutter | 7: the weight of the fish shop's shutter | A Push of 7 or more. Only Tux's own Push counts here. | The grey cat. She never goes into a place with one door. |

4. A tie passes, everywhere.
5. The month's mark can make one of the three higher. "Marked" in these notes means that the way is the month's mark and that Tux holds two or more finds of its mark after the last dusk (see [the build](../build/design.md)).
6. The kitten waits at the corner for Tux to go first, and it will not leave while he is there. It follows him through any way. The cat that had two nights follows too, unless the table says it cannot. A cat that had one night fights beside Tux on the last day and stays behind when he goes.
7. On the last day the cats with Tux and the kitten are on the ground with him. A turn that Tux spends out of reach is a turn in which the dogs go for someone else.
8. A death on the last day starts the last day again. A mark on the last leader that Tux finds for the first time is written like any other. Nothing else is left to learn, so every other death there is a blank (see [regression and the seed](../regression-and-seed/design.md)).

### Staying

9. Every return screen on the last day offers "again" and "stay". "Stay" has to be held, and it cannot be undone. It ends the month.
10. The last day then plays once more without Tux, for 40 to 60 seconds, with no input. [ASSUMPTION]
11. The dogs hunt grown cats and pay a kitten no attention unless it gets in their way. The kitten leaves by the way it saw Tux take most often during the month: over the roofs, along the ground, or through the dogs.
12. On that way it meets the kinds of dog the seed put there. It gets past a kind it has finished. A kind it has not finished stops it, and it goes back to the corner and sits.
13. If no way had more than 40 percent of Tux's time, it sits at the corner. [ASSUMPTION]
14. Behind the kitten walks the cat that had two nights, or nobody.

### The last frame

15. Every ending is shown the same way: the dusk frame, the whole street from far back, with no label and no narrator. It shows who is on the road out and who is not: the big tomcat on the quay, the grey cat's bell outside the shutter, the hollow where the old cat lay.
16. After the frame, a card gives the seed, the strip of receipts, who walked out, and one line for each cat who did not, taken from that cat's own rule. Then a new month can be dealt.

### The opening

17. Every month opens on this same last day, before anything has been built: four minutes the first time and one minute after that. The player sees the three ways out, chooses one, and dies there. The way they chose is their scar. The opening cannot be won: every way is too much for a cat with nothing, and the day ends only when Tux dies. If he dies away from all three, the nearest one is his scar.
18. The opening shows this month's last leader, so the player has seen what the month ends against before they choose.

## Numbers

| Name | Value | Unit | What to watch in playtests |
|---|---|---|---|
| The road | 20, or 24 when marked | the leader's number | How often does a fight build get out? |
| The wall | 9, or 11 when marked | tiles above the awning | |
| The shutter | 7, or 9 when marked | weight | |
| The day without Tux | 40 to 60 | seconds | Does the player watch all of it? |
| The opening | 4 minutes the first time, 1 after | | |
| A first-timer gets out | about 1 month in 10 | | |
| A practised player gets out | about 1 month in 2 | | |

## Edge cases

- Tux crosses the wall and the big tomcat had two nights: the tomcat stays on the quay and is in the last frame.
- Tux lifts the shutter and the grey cat had two nights: it comes down with her outside.
- Tux flattens the leader with both cats fighting beside him: the road stays open for everyone. The cat that had two nights walks out with Tux and the kitten. The other cat is not trapped, and it is not with him. This is the hardest month to build.
- The player holds "stay" and the kitten has finished no dog: it sits at the corner. This is the worst ending, and the card says which lesson was missing.
- The player quits on the last day: the month resumes at the start of the last day.

## Open questions

- [ASSUMPTION] The wall is a height to bounce up. In the original it was a gap of 10 to leap.
- [ASSUMPTION] "The way Tux took most often" is counted from the time he spent on the roofs, on the ground and in fights over the month.
- [ASSUMPTION] Only the cat with two nights leaves with Tux. The original design says that a cat with one night "walks with you from then on" and that cats with Tux follow him out. The original story says that with one dusk each "nobody is close enough to follow you". These notes follow the story and the owner's rule that no month ends with every cat close. The owner should confirm it.
- Should "stay" be offered before the last day?
- Should the kitten's last walk be playable, with one button?

### Found while building, in the jam

- Rule 16 on the end card (`why()` in `game/main.gd`): a cat's own rule is its line only when that cat had the two nights and the way out is the one it will not take. A cat that stayed because it had fewer nights reads "The big tomcat had fewer than two of your nights." [ASSUMPTION] the words.

- Built: the three ways out and their numbers (`game/end/ways.gd`), the opening's scar from the nearest way, the last day with nothing to gain, the leader's fall opening the road, and the end card with who walked out. "The day without you" is built in `game/stay/` and not joined: the morning card's "stay" does nothing yet.
- Built since: the last frame of rule 15. Not built: the kitten waiting at the corner (rule 6), the card's receipts of how the month was played, and the marked numbers of rule 5.
- Mismatch with rule 17 and the Numbers: the opening has no four minute first time. From 15 s the noise brings the pack: every dog but the leader comes for Tux wherever he is, at a run of 9, springs onto a roof or over a gate where no lane goes in an arc of at most 2 s, stops at its own place on a ring 0.95 of its bite from him, and bites, with two bites at least 0.8 s apart. The opening is seen 1.5 times wider, so the dogs round home are on screen, and the film's first caption says what killed him: the dogs or the sea. It was 40 s until the owner walked about, saw no dog and fell into the sea. He dies by those bites and by no clock, and the kitten is shown alone for 2.5 s before the month runs back. [ASSUMPTION] All these numbers, the caption's words, and that a dog springs onto a roof at all: on the played days no dog does.
- [ASSUMPTION] A way is "nearest" within 20 tiles; the opening always names one. A way's number floats 2 over its ground, and the wall's hangs over the last awning.
- [ASSUMPTION] In the day without you, 8 s of the way to the corner show at each end, the way's dogs stand 1, 4 and 8 tiles out of the corner, and the kitten turns round 2 tiles beside the last leader. Ledges count in the whole of Tux's time and are no way of their own.
- [ASSUMPTION] All three of the kitten's ways lead over the corner and out by the road.

## History

- 2026-12-31: the last frame (rule 15) first shows the cats that leave from near by, walking out against the evening sky, and then pulls back to the town with the quay and Tux's roof in it. Before, a month in which nobody stayed ended on a bare hill wall and sky. The distances are [ASSUMPTION] (`NEAR`, `ROOF_FAR`, `CLOSE` in `game/end/dusk.gd`).
- 2026-12-30: designed, from the original design's ending.
- 2026-12-30: after a cold read. Only the cat with two nights leaves with Tux. "Marked" is defined once. The opening cannot be won.
- 2026-12-30: found while building: the ways out, the end card and stay built.
