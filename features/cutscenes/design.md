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
4. Each beat has a rank from 1 to 3. The rank 1 beats are the cut-scene, and they alone run for at least 30 seconds in every month. If time is short, rank 3 beats go first and rank 2 beats next. A cut-scene is never removed.
5. Two black bars slide in at the top and bottom when a cut-scene starts and slide out when it ends, so the player knows when the controls are theirs. A cut-scene ends at home, on the day's first frame, and play begins without a cut. The next leader is shown the beat before, followed by one camera move home. [ASSUMPTION]
6. The cut-scenes are told through what the cats do, like the rest of the game. A cut-scene may show the count of days left ("Twenty days left") and the few lines the cats say in [the story](../../story.md), as text. [ASSUMPTION] The narrator is off by default, and never speaks on the last frame of "The way out" or "The day without you". The code can play one recorded line with any beat and the scripts carry a narrator's lines, so the owner can watch a cut-scene both ways and choose.
7. Holding the pause button for 1 second skips a cut-scene, and a small ring fills while it is held. A tap pauses it. [ASSUMPTION]
8. Skipping changes nothing in the month: the days pass, the gifts are given, and the day starts from the same frame.
9. A return after a death is not a cut-scene. The town runs back one day in about 2 seconds [ASSUMPTION] and the receipt is written (see [regression and the seed](../regression-and-seed/design.md)). The cut-scene that came before the morning Tux returns to is not shown again.
10. Nothing in a cut-scene flashes. In "A month back" the shadows sweep and the animals walk backwards, and the picture never strobes.

### The six cut-scenes

The six scripts, beat by beat, are in [docs/cutscenes](../../docs/cutscenes/00-how-to-read.md).

| Cut-scene | When | Length | What it must show |
|---|---|---|---|
| A month back | after the opening death | about 45 s | Tux lying where the death left him, and the kitten far back at the corner. The picture does not cut away. The town runs backwards through the whole month: the shadows sweep the wrong way, the tin fills, the dogs walk backwards out of the lanes and fatten, the kitten shrinks. It stops on the same roof a month earlier. Tux wakes with the scar of the death. The kitten sniffs it, backs off and sniffs it again. An old cat lies in the hollow that was empty, and Tux walks all the way round him. The three faded numbers stand at the edge of town. |
| The first ten days | after the first dusk | about 45 s | The dusk frame. On the first morning the old cat's place is empty, in every month. The kitten walks his round every morning, calling, and by the tenth morning it has stopped calling. The tin goes down. More dogs come, and they are thinner. "Twenty days left", and the next leader. |
| The second ten days | after the second dusk | about 45 s | The dusk frame. Ten days beside the cat Tux lay against. The tin is nearly empty and the kitten is almost Tux's size. "Ten days left", and the next leader. |
| The last ten days | after the third dusk | about 45 s | The dusk frame. The grey cat looks once at each place where a cat lies, Tux's last, and takes the road, unless she has had two nights or Tux lay at her place. Her bell gets quieter. The tin is empty. It ends at noon on the laundromat roof, framed exactly as the game opened, with what the month changed: the scar, the grown kitten, who stands beside Tux. Tomorrow shows the three ways out with their numbers and the words "The last day". [ASSUMPTION] |
| The way out | after Tux gets out by the road, the wall or the shutter | about 45 s | Who goes with him and who cannot, each by its own rule (see [the end](../the-end/design.md)). Each cat left in town is seen once at its own place. Then the last frame. |
| The day without you | after "stay" | 40 to 60 s [ASSUMPTION] | Ruled in [the end](../the-end/design.md): the last day once more, without Tux. It is built from the same beats and the same code. |

[ASSUMPTION] In "A month back" the month's losses are seen backwards and unexplained: an old cat is suddenly lying in the hollow. The player learns who he is later.

### The first cut-scene: who goes back

The viewer must never be unsure whose month runs back. All of these are [ASSUMPTION]s. Where the script in [docs/cutscenes](../../docs/cutscenes/01-a-month-back.md) says otherwise, these rules win.

The film has eleven beats, numbered 1 to 12 with 3 left empty, and runs about 46 seconds. The story ends the opening on the kitten at the corner, alone, and the film opens on that same picture from Tux's side: he lies in front and the kitten is at the corner behind him, alone.

- **F1.** Tux is in the picture in every beat from 1 to 7. Beat 1 opens on Tux lying on his side where the death left him, large, low in the frame and facing the camera. Far back at the corner, small, the grown ginger kitten sits looking toward him. It meows once, takes one step and stops.
- **F2.** The month runs back around him, and he is the one thing that does not run backwards. Beat 2 keeps the same frame. The pack walks backwards, tails first, out of the top of the frame, and the shadows sweep the wrong way across him. The 20 turns pale. He lies still and the kitten stays at the corner. "Ten days left".
- **F3.** Beat 4 has no travel with the kitten. The kitten backs away round the corner and is gone. The camera moves in on Tux until his head fills the picture, eye closed. The shadows sweep a second time across his face. "Twenty days left".
- **F4.** Beat 5 pulls back out of the same close picture. While his head fills the frame, Tux and the camera are moved to the laundromat roof, and the close picture hides the move. He lies in the same pose, in the same place in the frame, on the roof in morning light. The shadows sweep a third time and stop long. The tin fills. The kitten, small now, backs into the frame and lies down against him, asleep. The backwards tune runs out on its first note. "Thirty days left".
- **F5.** In beat 6 his eye opens, and it is the first thing in the film that moves forward. The open eyes are held for a full second. He lifts his head, looks left and right and stands. Every sound from here on plays forward. In beat 7 the kitten wakes, sniffs the scar, backs off and sniffs it again.
- **F6.** In beat 8 Tux is the one who is startled. He comes round the washing machines and stops dead for a second with his ears forward. The old cat lies in the hollow washing a paw and does not look up. Tux walks all the way round him, then presses his head against the old cat's neck. The old cat goes on washing and his tail flicks once. Tux is the larger cat in the frame and nearer the camera for the whole beat. The old cat gets no close picture of his own.
- **F7.** Beats 11 and 12 stay with Tux. In beat 11 the camera is behind Tux, who is large in front. The kitten runs to the old cat as he stands and rubs against his legs. He pushes it off with one paw without looking and walks away into the lane, getting smaller, with his line over him. The kitten looks back at Tux. Beat 12 ends on Tux in the middle of the frame with the kitten beside him looking up and the old cat small, going.
- **Beats 9 and 10.** Beat 9 goes to the edge of the roof. Tux looks out, and the camera moves along his look until all three ways are in the frame with their pale numbers, while "Which way?" stands over the kitten. Beat 10 shows the leader of the day with the fish and its 12.
- **F9.** No caption explains the regression.
- **F10.** Three cats only are in this film: Tux, the kitten and the old cat. The grey cat is not in it.
- **F11.** A dead cat does not smile. At the corner, and on the roof until his eyes open in beat 6, Tux wears the `still` face: eyes shut as two short straight lines, mouth shut, no blush. The upward arcs of the sleeping face are not used for him there.
- **F12.** The close picture in beat 4 holds the scar. A torn ear stays in the frame, torn, while everything else un-happens.
- **F13.** The corner shows why he is lying there. In beat 1 the pack stands in a half ring three or four tiles behind him, facing him, with the leader in the middle, a head taller, its 20 over it. A wall is on one side of him and the sea wall on the other.
- **F14.** The film is not done until someone who has never read the story has looked at its frames and said, unprompted, that the black cat is the one who went back, that the ginger cat is a different and younger cat, and that the black cat is surprised to find the white cat.

The old cat's white front paw is seen once, plainly, in the same frame as Tux's, in beat 8 and again in beat 11.

### Beats that depend on the month

| What the month holds | The beat | Rank |
|---|---|---|
| Tux lay against the old cat | Tux taps a thing twice with his white paw, as the old cat did, and it shows what it is. | 1 |
| Tux lay against the kitten | The kitten adds a bottle cap to its row, one for each day, and touches Tux's nose. | 1 |
| Tux lay against the big tomcat | The big tomcat does not start eating until Tux has sat down beside him. | 1 |
| Tux lay against the grey cat | Tux sits near her perch with his back turned, and she comes down and sits beside him. | 1 |
| A second night with the same cat | That cat's gift is shown working once. The gifts are listed in [dusk and bonds](../dusk-and-bonds/design.md). | 1 |
| A cat who has had no night | It is seen once at its own evening, with one thing turned Tux's way, further off than in the cut-scene before. | 2 |
| The kitten | It misses a jump early in the ten days and makes it at the end. | 2 |
| The scar | Tux favours it once: he shakes the torn ear, steps short on the limp, or licks the split claw. | 3 |
| Tomorrow | The camera finds the next day's leader where it will stand, its number rises over it, and the count of days left is shown. Before the last day no leader holds a fish, so it shows the three ways out with their numbers and the words "The last day" [ASSUMPTION]. Then one camera move goes home, and play starts from the day's first frame. | 1 |

The beats in this table that are not in [the story](../../story.md) are [ASSUMPTION]s: the big tomcat waiting to eat, the grey cat coming down, the kitten's jump and the scar.

## Numbers

| Name | Value | Unit | What to watch in playtests |
|---|---|---|---|
| Length of a cut-scene | 30 to 60 | seconds | The rule for every cut-scene in every month. The table above gives the length to aim for. Does a player in a third month still watch it? |
| A beat | 3 to 6 | seconds | |
| Beats in a cut-scene | 7 to 12 | | |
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
- [ASSUMPTION] What is behind the shutter is never shown. That ending is the shutter coming down with the bell outside it, then the street from far back.
- [ASSUMPTION] A cat that walks with Tux and cannot lie against him sits where its own rule stops it.
- [ASSUMPTION] Three dusks to one cat read as two.

## Open questions

- A narrator, or none. The cut-scenes are written to work without one.
- Is 30 to 60 seconds right the third time a player sees the same dusk? The beats change with the month, and the hold to skip is always there.
- Does the count of days left read better as words on the picture or as the three faded numbers getting closer?
- Should "A month back" show the month's losses backwards, as proposed above?

## History

- 2026-12-30: a cut-scene ends at home, the narrator is off by default, and "who goes back" was written after the first cut-scene was watched.
- 2026-12-30: written after the owner approved cut-scenes between the played days. The longer version of the ten days moved here from the note on dusk and bonds.
