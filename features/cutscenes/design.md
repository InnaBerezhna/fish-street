# The cut-scenes

**Status:** designed · **Updated:** 2026-12-30 · [GDD](../../design.md)

A cut-scene of 30 to 60 seconds joins each played day to the next. The engine plays it in the town itself, with the same animals, and the player watches. The cut-scenes carry the parts of the story that nobody plays: the month running back, the ten days between two played days, who has gone, and who walks out at the end. They serve foundations 1 to 3 in [the design](../../design.md).

The owner asked for them on 30 December 2026 and approved them that night: "the cut-scenes are the core delivery of the story too". What each one shows comes from [the story](../../story.md). The lengths, the beats, the ranks and the rule about words are Claude's proposal. No cut-scene has been watched by a person yet.

## What the player does with a cut-scene

1. Reads what the night bought and what it cost. The gift of the cat Tux lay against is shown working once, and a cat who got no night is shown further away than the time before.
2. Sees tomorrow before it starts. The beat before the last finds the next day's leader where it will stand, its number rises over it, and the count of days left is shown.
3. Rests. A cut-scene follows the hardest minute of a day, the walk home through the pack with the fish.
4. Skips it by holding a button.

## Rules

### What a cut-scene is

1. A cut-scene is played by the game's own town, animals, camera and light. Nothing is a recorded film and nothing new is drawn for it. So it shows this month's seed, this Tux's scar and this player's choices.
2. A cut-scene is a list of beats. A beat is one thing that one animal does, held for 3 to 6 seconds, with one camera move.
3. Each beat has a condition taken from the month: who Tux lay against, how many nights each cat has had, who has left, what the kitten has finished, the scar. A beat whose condition is false is left out. Two months that went differently show different cut-scenes. Two of these facts can be empty: Tux lay against nobody when a loud fight emptied the sleeping place, and the kitten learned no way when no way had most of Tux's time. The scripts have a beat for each.
4. Each beat has a rank from 1 to 3. The rank 1 beats are the cut-scene, and they alone run for at least 30 seconds in every month, with one exception: in "The second ten days", a month with a night for nobody and nothing finished has 25 seconds of rank 1 and passes 30 with its rank 2 beats. If time is short, rank 3 beats go first and rank 2 beats next. A cut-scene is never removed.
5. Two black bars slide in at the top and bottom when a cut-scene starts and slide out when it ends, so the player knows when the controls are theirs. A cut-scene that comes before a played day ends at home, on the day's first frame, and play begins without a cut. The next leader is shown the beat before, followed by one camera move home. "The way out" and "The day without you" have no tomorrow and end on the last frame. [ASSUMPTION]
6. The cut-scenes are told through what the cats do, like the rest of the game. A cut-scene may show the count of days left ("Twenty days left") and the few lines the cats say in [the story](../../story.md), as text. "A month back", and no other cut-scene, also tells what happened in five large lines. [ASSUMPTION] The first beat shows the place where Tux died, from high up, and names what killed him: "Last day of the month. The dogs caught Tux.", or the game's own words where the dogs did not do it (a sea death: "Last day of the month. Tux fell into the sea."). Then "The kitten cannot get out of town alone." as the dogs leave, "Time runs back one month." while the town runs backwards, and at the end, for about 2.5 seconds before play starts, the title "ONE MONTH EARLIER" with "30 days to get the kitten out of town" under it. [ASSUMPTION] The narrator is off by default, and never speaks on the last frame of "The way out" or "The day without you". The code can play one recorded line with any beat and the scripts carry a narrator's lines, so the owner can watch a cut-scene both ways and choose.
7. Holding the pause button for 1 second skips a cut-scene, and a small ring fills while it is held. A tap pauses it. [ASSUMPTION]
8. Skipping changes nothing in the month: the days pass, the gifts are given, and the day starts from the same frame.
9. A return after a death is not a cut-scene. The town runs back one day in about 2 seconds [ASSUMPTION] and the receipt is written (see [regression and the seed](../regression-and-seed/design.md)). The cut-scene that came before the morning Tux returns to is not shown again.
10. Nothing in a cut-scene flashes. In "A month back" the shadows sweep and the animals walk backwards, and the picture never strobes.

### The six cut-scenes

The six scripts, beat by beat, are in [docs/cutscenes](../../docs/cutscenes/00-how-to-read.md).

The owner's rule: where a script or a film shows something the story does not say, the story wins. The base version of every script follows [the story](../../story.md) beat by beat, and other months' versions are marked variants with the feature note that rules them.

| Cut-scene | When | Length | What it must show |
|---|---|---|---|
| A month back | after the opening death | about 51 s | Two cats on the last day, and the black one dies. The town runs backwards: the shadows sweep the wrong way, the pack walks backwards, the tin fills, the kitten shrinks. The old cat comes back to his hollow. Tux wakes with the torn ear and the kitten sniffs it. He will not walk through the lane where he died. The three faded numbers, the leader of the first day, and the old cat setting off. |
| The first ten days | after the first dusk | 40 to 48 s | The dusk frame. When the night was not his, the old cat looks back at home and goes [ASSUMPTION]. On the first morning the old cat's place is empty, in every month. The kitten walks his round every morning, calling, and by the tenth morning it has stopped calling. The tin goes down. More dogs come, and they are thinner. "Twenty days left", and the next leader. |
| The second ten days | after the second dusk | 36 to 45 s | The dusk frame. Ten days beside the cat Tux lay against. The tin is nearly empty and the kitten is almost Tux's size. "Ten days left", and the next leader. |
| The last ten days | after the third dusk | 36 to 41 s | The dusk frame. The grey cat looks once at each place where a cat lies, Tux's last, and takes the road, unless she has had two nights or Tux lay at her place. Her bell gets quieter. The tin is empty. It ends at noon on the laundromat roof, framed exactly as the game opened, with what the month changed: the scar, the grown kitten, who stands beside Tux. Tomorrow shows the last leader on the open road with no fish, the numbers of the three ways, none of them faded, and the words "The last day". [ASSUMPTION] |
| The way out | after Tux gets out by the road, the wall or the shutter | 30 to 34 s | Who goes with him and who cannot, each by its own rule (see [the end](../the-end/design.md)). Each cat left in town is seen where its own rule or its nights left it. Then the last frame. |
| The day without you | after "stay" | 40 to 60 s [ASSUMPTION] | Ruled in [the end](../the-end/design.md): the last day once more, without Tux. It is built from the same beats and the same code. |

[ASSUMPTION] In "A month back" the month's losses are seen backwards and unexplained: an old cat is suddenly lying in the hollow. The player learns who he is later.

### The first cut-scene: who goes back

The beats are in [docs/cutscenes](../../docs/cutscenes/01-a-month-back.md). A stranger who has watched it once must be able to say these five things, or the film is not done [ASSUMPTION]:

1. On the last day there are two cats, a black one and a ginger one. The dogs corner the black one and he dies.
2. Time runs backwards for a month. The dogs and the shadows go backwards, and the ginger cat gets smaller.
3. The black cat wakes a month earlier. He still has the torn ear, so he remembers.
4. A month earlier there are three cats: an old white cat is alive, lying in a place that was empty.
5. The black cat will not go where he died.

In it are three cats and the pack: Tux, the kitten and the old cat. There is no grey cat and no big tomcat. There are two cats until the old cat comes back in beat 5.

These rules are [ASSUMPTION]s:

- Tux is the only one who does not run backwards.
- The kitten shrinks on screen, so it is plainly the same kitten.
- Until his eyes open in beat 6, Tux wears the `still` face: eyes shut as two straight lines. A dead cat does not smile.
- Beat 9 is the frame of beat 1, the same camera, so the viewer knows the place where he died.
- The three pale numerals are one still frame.
- Beats 11 and 12 hand over to play.
- Everything Tux remembers is drawn see-through pale: the shape where he lay, the three numbers, and the leader, the wall and the shutter they belong to.
- The torn ear is shown in a close shot, because it is faint at game size.
- The leader of the first day is a different dog from the leader of the last day.

### Beats that depend on the month

| What the month holds | The beat | Rank |
|---|---|---|
| Tux lay against the old cat | Tux taps a thing twice with his white paw, as the old cat did, and it shows what it is. | 1 |
| Tux lay against the kitten | The kitten adds a bottle cap to its row, one for each day, and touches Tux's nose. | 1 |
| Tux lay against the big tomcat | The big tomcat does not start eating until Tux has sat down beside him. | 1 |
| Tux lay against the grey cat | Tux sits near her perch with his back turned, and she comes down and sits beside him. | 1 |
| A second night with the same cat | That cat's gift is shown working once. The gifts are listed in [dusk and bonds](../dusk-and-bonds/design.md). | 1 |
| A cat who has had no night | It is seen once at its own evening, with one thing turned Tux's way, further off than in the cut-scene before. | 2 |
| The kitten | It misses a jump early in the second ten days and makes it at the end. | 2 |
| The scar | Tux favours it once, in the first ten days: he shakes the torn ear, steps short on the limp, or licks the split claw. | 3 |
| Tomorrow | The camera finds the next day's leader where it will stand, its number rises over it, and the count of days left is shown. Before the last day no leader holds a fish, so it shows the last leader on the open road, the numbers of the three ways and the words "The last day" [ASSUMPTION]. Then one camera move goes home, and play starts from the day's first frame. | 1 |

The beats in this table that are not in [the story](../../story.md) are [ASSUMPTION]s: the big tomcat waiting to eat, the grey cat coming down, the kitten's jump and the scar.

## Numbers

| Name | Value | Unit | What to watch in playtests |
|---|---|---|---|
| Length of a cut-scene | 30 to 60 | seconds | The rule for every cut-scene in every month. The table above gives the length to aim for. Does a player in a third month still watch it? |
| A beat | 3 to 6 | seconds | |
| Beats in a cut-scene | 6 to 12 | | |
| The town running back a month | 12 to 15 | seconds | Inside "A month back". Is it clear that time is going backwards? |
| The town running back a day | about 2 | seconds | A return after a death. It must never feel like a wait. |
| Hold to skip | 1 | second | |
| A narrator's lines in one cut-scene, if the owner turns the narrator on | at most 4, none over ten words | | |

## Edge cases

- Tux dies and returns to a morning: the cut-scene before that morning is not shown again.
- A beat needs a cat who has left: its condition is false, and the beat for that cat's empty place plays.
- The game is closed during a cut-scene: the dusk before it is already saved, so the next start opens on the morning after it.
- The player skips "A month back" the first time: Tux still wakes with the scar, and the kitten still sniffs it once before the controls are given.
- The window loses focus: the cut-scene pauses.
- [ASSUMPTION] The kitten's hole is in the wall of a small yard. The only way into the yard that fits a grown cat is a gate that weighs 6. The hole also has a crack onto the lane that only the kitten fits through, and that is where the hound stands.
- [ASSUMPTION] What is behind the shutter is never shown. That ending is the shutter coming down, with the bell outside it when the grey cat is in town, then the street from far back.
- [ASSUMPTION] A cat that walks with Tux and cannot lie against him sits where its own rule stops it.
- [ASSUMPTION] Three dusks to one cat read as two.

## Open questions

- The first cut-scene is written for the torn ear. A limp or a split claw month has no version yet.
- A narrator, or none. The cut-scenes are written to work without one.
- Is 30 to 60 seconds right the third time a player sees the same dusk? The beats change with the month, and the hold to skip is always there.
- Does the count of days left read better as words on the picture or as the three faded numbers getting closer?
- Should "A month back" show the month's losses backwards, as proposed above?

### Found while building, in the jam

- Built: "A month back" plays in the game's town after the opening death, and holding pause for a second skips it. The three nights are written in `cutscene/scenes/` and pass their own test at 30 to 60 s each.
- Not built: the game does not play the three nights. `cutscene/director.gd` needs the change that `cutscene/scenes/README.md` names, so that a scene can bring its own spots. "The way out" is not written. "The day without you" is in `game/stay/` and not joined.
- [ASSUMPTION] The kitten's hole has no inside, so its beats play in its mouth. No gate swings: the two cats lean on it and the beat ends. A dog on its back or flat is shown by giving up and standing still. The cap is a tap of the paw and a tin click. The grey cat's wire is not in the town, so she sits on the next roof.
- [ASSUMPTION] In the second night Tux lies outside the kitten's hole whatever place he reached. The kit's cats cannot lie on one another, so he hops up beside the old cat. The old cat's round is the lane it starts from. In the last night the grey cat sits on the high house over the bend.

## History

- 2026-12-31: the leader in the films is the mastiff that stands in the street (it was a whippet). On the way back from the leader to the place where Tux wakes, the camera climbs until no wall fills the picture, so the whole town goes by, and play begins on its last picture. In "A month back" a pillar or a house before the two cats turns pale.
- 2026-12-30: the second playthrough on machine B said "the cut-scene explains what happened poorly", so "A month back" now says it in four captions (rule 6), and its last beat is 2 seconds longer.
- 2026-12-30: a cut-scene ends at home, the narrator is off by default, and "who goes back" was written after the first cut-scene was watched.
- 2026-12-30: written after the owner approved cut-scenes between the played days. The longer version of the ten days moved here from the note on dusk and bonds.
- 2026-12-30: found while building: the three nights written as scenes.
