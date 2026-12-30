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

## Rulings

Each of these is an assumption for the owner to confirm. The scripts are built on them.

1. **Length.** Every cut-scene runs 30 to 60 seconds as played, with 30 or more of rank 1. The 45 seconds in the note's table is a guide.
2. **Where play starts.** A cut-scene ends at home, on the frame the day starts from. The leader is the beat before, then one camera move home.
3. **Narrator.** It is off by default. The lines stay in their column for the owner to try by ear. There is never one on the last frame of 05 or 06.
4. **Beats.** Up to 12 play in a cut-scene.
5. **The kitten's hole and the gate.** The hole is in the wall of a small yard. The only way into the yard that fits a grown cat is the gate, which weighs 6. The hole also has a crack onto the lane that only the kitten fits through, and that is where the hound stands.
6. **The shutter.** What is behind it is never shown. The picture of that ending is the shutter coming down with the grey cat's bell outside it, and then the street from far back.
7. **A cat that walks with Tux and cannot lie against him** sits where its own rule stops it.
8. **The day without you** runs 40 to 60 seconds.
9. **The tomcat at the wall ending** sits on the quay, as in the story.
10. **Three dusks to one cat** read as two.

## What is in a script

1. Two lines at the top: what the player must know when the cut-scene ends, and the one picture they should remember. If time is short, the polish goes to that picture first.
2. The beat table.
3. Notes for the build: new acts, assumptions, and anything the coder has to decide.
4. A table of sample months, with the beats that play in each and the seconds they come to.

## The columns of a beat

| Column | What it holds |
|---|---|
| # | The order of play. A number with a letter (7a, 7b, 7c) is one slot with several versions. At most one version plays in any month. Beat 2b of script 02 and beat 4c of script 03 are beats of their own. Some slots play none in some months (see "Slots that play no version"). |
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

## The coats

[ASSUMPTION] No two cats share a coat colour. Tux is black with one white front paw. The kitten is ginger with the same white front paw, at every age. The old cat is ivory with a grey muzzle, grey lower legs, ears and tail tip, and the same one white front paw. The grey cat is grey with a teal collar and her bell. The big tomcat is a dark brown tabby with a cream muzzle and no white paws. The white front paw is the family's mark and belongs to Tux, the kitten and the old cat only.

## The story wins

Scripts 02 to 06 show what the story says, with the cats it puts there. A beat that the story does not have names the feature note that rules it. Each Shot cell ends with the number of cats in the picture. In script 06 the first table is the story's month and the other months are under "Variants".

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

`lay_against` is never kitten at the first dusk, so script 02 has no kitten version in slots 1 and 7. On the first day the sleeping place at home is the old cat's hollow. The hole is a place to sleep only from the second day.

## Slots that play no version

This is meant. A slot with nothing to show is skipped.

| Script | Slot | Plays nothing when |
|---|---|---|
| 02 | 1 | never in a month that can happen (see the kitten, above) |
| 02 | 7 | Tux lay against the grey cat or nobody |
| 03 | 3 | the big tomcat had one night and it was this one, or he has had two |
| 03 | 4a, 4b | the grey cat had one night and it was this one, or she has had two |
| 03 | 6 | Tux lay against the kitten, the grey cat or nobody |
| 03 | 7 | the kitten has finished nothing |
| 04 | 3 | the big tomcat had a night and Tux lies against him |
| 04 | 6 | Tux lay against the grey cat or nobody, or against the kitten for the first time |
| 05 | 4 | Tux did not leave by the shutter |
| 06 | 7, 8 | the terrier stopped the kitten (7 and 8), or the kitten learned no way (8) |
| 06 | 10 | no cat had two nights, or the kitten is stopped |

## Acts

An animal in a beat does only these: walk to, run to, sit, lie down, lie against, stand up, look at, turn its head, turn an ear, groom, tap twice with a paw, sniff, back off, jump to, miss a jump and drop, carry in its mouth, put down, eat, purr, hiss, meow, touch noses, tail up or down, wiggle before a pounce, pounce, go over on its back (dogs), walk backwards, grow or shrink (the kitten), ring its bell (the grey cat).

An act that is not on this list is marked NEW ACT in the beat. There are five in all six scripts:

| New act | Who | Where |
|---|---|---|
| Push: a paw or a shoulder held against a thing until it moves or does not | Tux, the big tomcat, the old cat | 02 beat 7b, 03 beat 6b, 04 beat 6c (a gate) |
| Go flat: a dog that is finished lies flat and stays down | dogs | 03 beat 7a, 04 beat 6b, 06 beat 6a |
| Hop sideways at a dog, to ask it to play | the kitten | 06 beat 6b |
| Open eyes | Tux | 01 beat 6 |
| Step short on a lame leg | Tux | 02 beat 8 |

"Go flat" and "hop sideways" are both in the story and the note on the cats. They are on this list because the list of acts the scripts were given does not have them.

## The end of a cut-scene

Scripts 02 to 04 end on the same two beats. Script 01 shows the leader in beat 11 and ends on the first frame of play in beat 12, where the old cat sets off.

1. **Tomorrow.** The camera cuts to the place where the next day's leader stands. The leader holds the big fish, its number rises over it, and the count of days left is shown. What the player does with it: they see what stands over and around the leader before they plan the day.
2. **The morning frame.** The camera travels from the leader back to the laundromat roof and stops on the frame the day starts from. The black bars slide out and the controls are the player's. What the player does with it: they see how far the leader is from home and in which direction, and which cats stand beside Tux today.

[ASSUMPTION] The contract says that play starts from the frame that shows the leader, and also that the day starts at home. The leader stands far from home, so the scripts show the leader first and then bring the camera home in one move. Play begins without a cut.

Scripts 05 and 06 have no tomorrow. They end on the last frame: the whole town from far back.

## The narrator

The narrator is off by default, and turning it on is the owner's open choice. Every script is written to work without one. A narrator's line is told as the story is told: in the present tense, and to "you" wherever it speaks of Tux. It has ten words or fewer, and there are at most four in a cut-scene in any month. It says something the picture cannot show: a rule of the month, or a fact about time. It never says what a cat feels and never describes the picture. The last frame of 05 and 06 never has a line.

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

Every month comes to between 30 and 60 seconds in every script, and the rank 1 beats alone come to 30 seconds or more. Between 6 and 12 beats play in any month. One month is short of rank 1: in script 03, a night for nobody with nothing finished has 25 seconds, and runs past 30 only with its rank 2 beats. The 45 seconds in the note on the cut-scenes is a guide.

## What a returning player sees

This file lists no beats of its own. Each script names at its foot the beats that change with the month's state.
