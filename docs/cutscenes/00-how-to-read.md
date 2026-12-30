# How to read the cut-scene scripts

There are six scripts, one for each cut-scene in the note on the cut-scenes. Each script is a list of beats that the game plays in its own town with its own animals. Nothing in a script is a drawing or a film.

| File | Cut-scene | Plays |
|---|---|---|
| 01-a-month-back | A month back | after the opening death |
| 02-first-ten-days | The first ten days | after the first dusk |
| 03-second-ten-days | The second ten days | after the second dusk |
| 04-last-ten-days | The last ten days | after the third dusk |
| 05-the-way-out | The way out | after Tux gets out of town |
| 06-the-day-without-you | The day without you | after the player holds "stay" |

## What is in a script

1. Two lines at the top: what the player must know when the cut-scene ends, and the one picture they should remember. If time is short, the polish goes to that picture first.
2. The beat table.
3. Notes for the build: new acts, assumptions, and anything the coder has to decide.
4. A table of sample months, with the beats that play in each and the seconds they come to.

## The columns of a beat

| Column | What it holds |
|---|---|
| # | The order of play. A number with a letter (7a, 7b, 7c) is one slot with several versions. Exactly one version plays in any month. |
| Rank | 1, 2 or 3. The rank 1 beats are the cut-scene. If time is short, rank 3 beats go first and rank 2 beats next. |
| When | The condition, built only from the state names below. "Always" means every month. |
| Sec | How long the beat is held, 3 to 6 seconds. |
| Shot | Where the camera stands, what it frames, and its one move. "No move" means the camera is still. "Cut" means the beat starts on a new frame. |
| Who | The one animal the beat belongs to. |
| Does | What that animal does, in acts from the list below. |
| Sound | The effects, and the state of the music. Where a beat names no music, the music goes on as in the beat before. |
| Text | Words on the picture: a cat's line from the story, or the count of days left. Most beats have none. |
| Narrator | An optional line. Every script works with this column deleted. |

A beat is one thing that one animal does. Where that one thing takes two or three acts in a row, they are written in order and they are still one beat. The kitten sniffing the scar, backing off and sniffing it again is one thing.

Other animals can be in the frame. The Shot column says where they are and how they answer. The beat belongs to the animal in the Who column, and its act is the one the player has to see.

## State names

A condition uses these and nothing else.

| Name | Values | Meaning |
|---|---|---|
| `lay_against` | old_cat, kitten, tomcat, grey, nobody | The cat Tux lay against at the dusk just before this cut-scene. |
| `nights` | 0, 1, 2 for each cat | The nights each cat has had so far, the last dusk included. 2 means two or more. |
| `left` | yes or no for each cat | The cat has gone from town. The old cat has left from the first morning on, in every month. The grey cat has left if she took the road at the third dusk. |
| `kitten_finished` | yes or no for each kind of dog | The kinds of dog the kitten has finished. |
| `scar` | none, ear, limp, claw | The scar of the opening death. |
| `days_left` | 30, 20, 10, 0 | The count at the morning the cut-scene ends on. |
| `way_out` | road, wall, shutter | The way Tux got out by. |
| `walks_out` | yes or no for each cat | The cats who leave town. In script 05 they leave with Tux. In script 06 Tux has stayed: `walks_out` of kitten says whether the kitten gets out. |
| `most_used_way` | roofs, ground, dogs, none | The way the kitten saw Tux take most often. |

[ASSUMPTION] Two values are added to the names the scripts were given, because the rules need them. `lay_against` can be "nobody": a loud fight at a sleeping place empties it, and the night then counts for no cat. `most_used_way` can be "none": if no way had more than 40 percent of Tux's time, the kitten sits at the corner.

## Acts

An animal in a beat does only these: walk to, run to, sit, lie down, lie against, stand up, look at, turn its head, turn an ear, groom, tap twice with a paw, sniff, back off, jump to, miss a jump and drop, carry in its mouth, put down, eat, purr, hiss, meow, touch noses, tail up or down, wiggle before a pounce, pounce, go over on its back (dogs), walk backwards, grow or shrink (the kitten), ring its bell (the grey cat).

An act that is not on this list is marked NEW ACT in the beat. There are three in all six scripts:

| New act | Who | Where |
|---|---|---|
| Push: a paw or a shoulder held against a thing until it moves or does not | Tux, the big tomcat, the old cat | 01 beat 11 (the old cat pushes the kitten off), 02 beats 7b and 7d, 03 beat 6b, 04 beat 6c (a gate) |
| Go flat: a dog that is finished lies flat and stays down | dogs | 03 beat 7a, 04 beat 6b, 06 beat 6a |
| Hop sideways at a dog, to ask it to play | the kitten | 06 beat 6b |

"Go flat" and "hop sideways" are both in the story and the note on the cats. They are on this list because the list of acts the scripts were given does not have them.

## The end of a cut-scene

Scripts 01 to 04 end on the same two beats.

1. **Tomorrow.** The camera cuts to the place where the next day's leader stands. The leader holds the big fish, its number rises over it, and the count of days left is shown. What the player does with it: they see what stands over and around the leader before they plan the day.
2. **The morning frame.** The camera travels from the leader back to the laundromat roof and stops on the frame the day starts from. The black bars slide out and the controls are the player's. What the player does with it: they see how far the leader is from home and in which direction, and which cats stand beside Tux today.

[ASSUMPTION] The contract says that play starts from the frame that shows the leader, and also that the day starts at home. The leader stands far from home, so the scripts show the leader first and then bring the camera home in one move. Play begins without a cut.

Scripts 05 and 06 have no tomorrow. They end on the last frame: the whole town from far back.

## The narrator

The narrator is the owner's open choice. Every script is written to work without one. A narrator's line is told as the story is told: in the present tense, and to "you" wherever it speaks of Tux. It has ten words or fewer, and there are at most four in a cut-scene in any month. It says something the picture cannot show: a rule of the month, or a fact about time. It never says what a cat feels and never describes the picture. The last frame of 05 and 06 never has a line.

## The sample months

Every script ends with a table of months and the beats each one plays. These are the months. "Nobody" means the night counted for no cat.

| # | Month | Scar | Dusk 1 | Dusk 2 | Dusk 3 | Nights at the end | Left | The kitten has finished | How it ends |
|---|---|---|---|---|---|---|---|---|---|
| 1 | The first month in the story | ear | old_cat | kitten | kitten | old_cat 1, kitten 2 | old_cat, grey | terrier, whippet | Stay. `most_used_way` ground. |
| 2 | The second month in the story | limp | old_cat | grey | grey | old_cat 1, grey 2 | old_cat | terrier | `way_out` wall. The kitten and the grey cat walk out. |
| 3 | One dusk to each cat | claw | old_cat | tomcat | grey | old_cat 1, tomcat 1, grey 1 | old_cat | terrier, hound | `way_out` shutter. Only the kitten walks out. |
| 4 | Two dusks to the big tomcat | claw | tomcat | tomcat | grey | tomcat 2, grey 1 | old_cat | terrier | `way_out` shutter. The kitten and the big tomcat walk out. |
| 5 | A night for nobody | ear | grey | nobody | tomcat | grey 1, tomcat 1 | old_cat, grey | nothing | Stay. `most_used_way` roofs. |
| 6 | The open road | ear | tomcat | grey | grey | tomcat 1, grey 2 | old_cat | terrier, hound, whippet | `way_out` road. The kitten and the grey cat walk out. |
| 7 | The tomcat kept, the wall taken | limp | old_cat | tomcat | tomcat | old_cat 1, tomcat 2 | old_cat, grey | terrier | `way_out` wall. Only the kitten walks out. |
| 8 | The grey cat kept, the shutter lifted | claw | grey | grey | kitten | grey 2, kitten 1 | old_cat | terrier, whippet | `way_out` shutter. Only the kitten walks out. |
| 9 | The tomcat kept, then stay | ear | old_cat | tomcat | tomcat | old_cat 1, tomcat 2 | old_cat, grey | terrier, hound | Stay. `most_used_way` dogs. |
| 10 | The grey cat kept, then stay | limp | old_cat | grey | grey | old_cat 1, grey 2 | old_cat | terrier | Stay. `most_used_way` roofs. |
| 11 | One dusk to each, and no way learned | claw | tomcat | kitten | grey | tomcat 1, kitten 1, grey 1 | old_cat | terrier, hound | Stay. `most_used_way` none. |
| 12 | Alone with the kitten | claw | nobody | kitten | kitten | kitten 2 | old_cat, grey | terrier, hound, whippet | Stay. `most_used_way` ground. |

Months 1 and 2 are the two months the story tells. Month 3 gives one dusk to each cat. Month 4 gives two dusks to the big tomcat. Months 5 to 12 stress the conditions: a night for nobody, a first dusk away from the old cat, a cat with two nights who cannot follow by its own rule, a kitten that has finished nothing, and a kitten that learned no way.

Script 01 uses months 1 to 8. Scripts 02 to 04 use months 1 to 8, 11 and 12. Script 05 uses the months in which Tux gets out: 2, 3, 4, 6, 7 and 8. Script 06 uses the months that end with "stay": 1, 5, 9, 10, 11 and 12.

[ASSUMPTION] The story does not say where the first dusk of its second month goes, or what the kitten finishes in it. Month 2 gives that dusk to the old cat, because the story says Tux walks his whole round, and it has the kitten finish the terrier that the old cat leaves at the second stop.

## Lengths

Every month comes to between 30 and 60 seconds in every script, and the rank 1 beats alone come to 30 seconds or more. Between 7 and 12 beats play in any month. Where a month runs past 45 seconds, the script says which beats to drop first.
