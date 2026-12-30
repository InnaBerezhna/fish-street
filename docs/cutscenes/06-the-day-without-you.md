# 06. The day without you

**The player must know when it ends:** whether the kitten got out; that it went the way it saw Tux go most often; that it got past only the kinds of dog it had finished, and was stopped by the first kind it had not; and who walked behind it, which is the cat that had two nights, or nobody.

**The one picture:** past the last wall the kitten turns round to touch noses, and no one is there. In a month where it does not get out, the picture is the kitten sitting at the corner beside its bottle cap.

It plays after the player holds "stay". The last day plays once more and Tux is not in it. It has no tomorrow. It ends on the last frame. How to read the columns is in `00-how-to-read`.

## Beats

| # | Rank | When | Sec | Shot | Who | Does | Sound | Text | Narrator |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | always | 6 | Noon on the laundromat roof, framed exactly as the game opened, with the sea behind. Tux is not in the frame. The tin stands on the ledge, empty. The hollow by the washing machines is empty. The kitten is grown. No move. Cats: 1. | the kitten | Stands up alone, with a bottle cap in its mouth. | The music box alone. The sea. | | |
| 4 | 1 | `most_used_way` is ground | 5 | One move: the camera travels with the kitten from the laundromat through the yards to the corner by the edge of town. It keeps to the side of every dog it passes, and no dog lifts its head. No cat is ahead of it. Cats: 1. | the kitten | Runs to the corner with the cap in its mouth. | The music box. One set of paws. | | Dogs ignore a kitten that keeps out of their way. |
| 5 | 1 | always | 6 | The corner, framed as in the first beat of "A month back". No move. Cats: 1. | the kitten | Puts its cap down on the ledge, and taps the ledge twice with its white front paw. | The cap on stone. The tap: two small knocks. | | |
| 6a | 1 | `kitten_finished` is yes for terrier | 6 | The same frame. The terrier with the collar comes up the lane to the kitten. No move. Cats: 1. | the kitten | Wiggles for 1 second, pounces, and the terrier goes flat (NEW ACT: go flat). | The music box. A thump with a low tail, and a little rising ring. | | |
| 7b | 1 | `kitten_finished` is yes for terrier and `most_used_way` is ground | 5 | One move: the camera follows the kitten down from the corner. Cats: 1. | the kitten | Walks under a fence and sets off through the yards. | The music box. Small paws on stone. | | It goes the way it saw you go. |
| 8a | 1 | `walks_out` of kitten is yes and `kitten_finished` is yes for whippet | 5 | Cut to a place further along the kitten's way. A whippet lies across it. No move. Cats: 1. | the whippet | Lifts its head, and lets the kitten by. | The music box. A falling huff from the dog. | | It passes any kind of dog it has finished. |
| 11 | 1 | `walks_out` of kitten is yes | 5 | Near the edge of town, looking back along the lane the kitten came by, with the laundromat roof far off at the end of it. No move. Cats: 1. | the kitten | Stops, and looks back once at the lane. | The music box. | This way. | |
| 12 | 1 | `walks_out` of kitten is yes and `nights` of tomcat is 0 or 1 and `nights` of grey is 0 or 1 | 6 | Past the last wall, outside the town. Close behind the kitten there is room for one cat, and nothing is in it. No move. Cats: 1. | the kitten | Turns round and starts to touch noses. No one is there. Its nose stays out for 2 seconds, and then it turns back. | The music box, slower. | | |
| 15 | 1 | `walks_out` of kitten is yes | 6 | The last frame. One move: the camera pulls back until the whole town is in the picture, from far back, in dusk light. Each cat left in town is at its own place, the big tomcat on the quay. The hollow is empty. The kitten is on the way out and getting smaller. Ruled by: the note on the end, rule 15. Cats: 1, and each cat alive and in town. | the kitten | Walks on, away from the town. | The music box stops on its last note. The sea. | | |

## Variants

The table above is the story's month: the kitten alone, along the ground. These rows replace or add to it in other months. Each names the note that rules it.

| # | Rank | When | Sec | Shot | Who | Does | Sound | Text | Narrator |
|---|---|---|---|---|---|---|---|---|---|
| 4a | 1 | `most_used_way` is roofs or none | 5 | One move: the camera travels with the kitten from the laundromat over the roofs to the corner by the edge of town. No dog lifts its head. Ruled by: the note on the end, rule 11. Cats: 1. | the kitten | Runs to the corner with the cap in its mouth. | The music box. One set of paws. | | Dogs ignore a kitten that keeps out of their way. |
| 4b | 1 | `most_used_way` is dogs | 5 | One move: the camera travels with the kitten from the laundromat down the lanes where the dogs are, to the corner. No dog lifts its head. Ruled by: the note on the end, rule 11. Cats: 1. | the kitten | Runs to the corner with the cap in its mouth. | The music box. One set of paws. | | Dogs ignore a kitten that keeps out of their way. |
| 6b | 1 | `kitten_finished` is no for terrier | 6 | The same frame. The terrier with the collar comes up the lane to the kitten, stands over it and growls. No move. Ruled by: the note on the end, rule 12, and the cats note, rule 10. Cats: 1. | the kitten | Hops sideways at the terrier (NEW ACT: hop sideways), twice. Then it backs off to the ledge. | The music box. A short rising growl. | | It has never finished a terrier. |
| 7a | 1 | `kitten_finished` is yes for terrier and `most_used_way` is roofs | 5 | One move: the camera follows the kitten up from the corner. Ruled by: the note on the end, rule 11. Cats: 1. | the kitten | Jumps to the first ledge and sets off over the roofs. | The music box. Two quick scratches as it catches the ledge. | | It goes the way it saw you go. |
| 7c | 1 | `kitten_finished` is yes for terrier and `most_used_way` is dogs | 5 | One move: the camera follows the kitten along the lane from the corner. Ruled by: the note on the end, rule 11. Cats: 1. | the kitten | Walks straight down the lane where the dogs are. | The music box. Small paws on stone. | | It goes the way it saw you go. |
| 7d | 1 | `kitten_finished` is yes for terrier and `most_used_way` is none | 5 | The corner. No move. Ruled by: the note on the end, rule 13. Cats: 1. | the kitten | Looks at the roofs, at the yards and at the lane where the dogs are, one after another. It does not set off. | The music box. | | It saw you go every way and learned none. |
| 8b | 1 | `walks_out` of kitten is no, `kitten_finished` is yes for terrier, and `most_used_way` is not none | 5 | Cut to a place further along the kitten's way. A dog of a kind the kitten has not finished stands up across it. No move. Ruled by: the note on the end, rule 12. Cats: 1. | the kitten | Stops, backs off, and goes back the way it came. | The music box. A short rising growl. | | It has never finished this kind of dog. |
| 8c | 1 | `walks_out` of kitten is yes and `kitten_finished` is no for whippet | 5 | Cut to a place further along the kitten's way. A dog of another kind the kitten has finished lies across it. No move. Ruled by: the note on the end, rule 12. Cats: 1. | that dog | Lifts its head, and lets the kitten by. | The music box. | | It passes any kind of dog it has finished. |
| 10a | 1 | `walks_out` of kitten is yes and `nights` of tomcat is 2 | 4 | The kitten's way, from behind. The kitten is ahead, small in the frame. No move. Ruled by: the note on the end, rule 14. Cats: 2. | the big tomcat | Walks behind the kitten, along the ground. | His paws, slow and heavy. | | The cat with two of your nights follows it. |
| 10b | 1 | `walks_out` of kitten is yes and `nights` of grey is 2 | 4 | The kitten's way, from behind. The kitten is ahead, small in the frame. No move. Ruled by: the note on the end, rule 14. Cats: 2. | the grey cat | Walks behind the kitten, along the wires above it. | Her bell with each step. | | The cat with two of your nights follows it. |
| 13 | 1 | `walks_out` of kitten is no | 5 | The corner, framed as in beat 5. The cap is on the ledge. No move. Ruled by: the note on the end, rule 12. Cats: 1. | the kitten | Sits down beside its cap, facing the lane. | The music box. The sea. | | |
| 15b | 1 | `walks_out` of kitten is no | 6 | The last frame. One move: the camera pulls back until the whole town is in the picture, from far back, in dusk light. Each cat left in town is at its own place, the big tomcat on the quay. The hollow is empty. The kitten is at the corner. Ruled by: the note on the end, rules 12 and 15. Cats: 1, and each cat alive and in town. | the kitten | Stays sitting at the corner. | The music box stops on its last note. The sea. | | |

## What the player does with each beat

| # | What the player does with it |
|---|---|
| 1 | Knows the day at once, because it is the frame the game opened on, and sees who is missing from it. |
| 4 | Sees the opening's run with one cat in it, and learns that dogs leave a kitten alone. |
| 5 | Sees what the kitten kept from the old cat. |
| 6a | Sees the first lesson pay: a terrier was left for it once, and it gets past the terrier. |
| 6b | Sees what a month without one lesson costs. Next month the player leaves a terrier on its back on the first day. |
| 7a to 7c | Learns that the way they played all month is the way the kitten knows. |
| 7d | Learns that a month spread over every way taught the kitten none. |
| 8a | Sees a second lesson pay. |
| 8b | Sees which kind of dog was never left for it. The end card names the kind, and the player knows what to teach next month. |
| 10a, 10b | Sees what two dusks with one cat bought: the kitten does not go alone. |
| 11 | Hears the answer to the kitten's first line of the month. |
| 12 | Sees that the kitten is out, and that Tux is not there to meet it. |
| 13 | Sees the kitten back where the game left it after the first death. |
| 15, 15b | Reads the whole month in one frame before the end card. |

## Notes for the build

- **The base table is the story's month.** A variant row plays by its own condition, in its place by number.
- **Beat 6.** The terrier with the collar is the first dog on every way, in every month.
- **Beats 8a, 8b and 8c.** The scripts have no state name for the kinds of dog on the way, so they use `walks_out` of kitten. In 8b the dog is the first kind on the way that the kitten has not finished.
- **Beat 12** plays only when no cat walks behind the kitten.
- **There are no beats 2, 3, 9 or 14.** The numbers stay empty. No note says what a two-night cat does when the kitten is stopped, so that cat is seen only in the last frame.
- **The music** is the music box alone.
- **New acts:** go flat (6a), hop sideways (6b).

## Sample months

These are the months that end with "stay". Months 2, 3, 4, 6, 7 and 8 end with Tux getting out and do not reach this cut-scene.

| # | Month | What happens | Beats that play | Count | Total | Rank 1 alone |
|---|---|---|---|---|---|---|
| 1 | The first month in the story | It gets out along the ground, alone. | 1, 4, 5, 6a, 7b, 8a, 11, 12, 15 | 9 | 50 s | 50 s |
| 2 | The second month in the story | Tux gets out over the wall. | does not play; script 05 plays | | | |
| 5 | A night for nobody | The terrier stops it at the corner. | 1, 4a, 5, 6b, 13, 15b | 6 | 34 s | 34 s |
| 9 | The tomcat kept, then stay | It gets out through the dogs, and the big tomcat walks behind it. | 1, 4b, 5, 6a, 7c, 8c, 10a, 11, 15 | 9 | 48 s | 48 s |
| 10 | The grey cat kept, then stay | A dog on the roofs stops it. The grey cat comes down to it at the corner. | 1, 4a, 5, 6a, 7a, 8b, 13, 15b | 8 | 44 s | 44 s |
| 11 | One dusk to each, and no way learned | It gets past the terrier and knows no way to go. | 1, 4a, 5, 6a, 7d, 13, 15b | 7 | 39 s | 39 s |
| 12 | Alone with the kitten | It gets out along the ground, alone. | 1, 4, 5, 6a, 7b, 8a, 11, 12, 15 | 9 | 50 s | 50 s |

Every month runs 30 to 60 seconds with 30 or more of rank 1.

## What a returning player sees

Beat 4 follows `most_used_way`, slots 6, 7 and 8 what the kitten has finished, and beats 2, 3, 10 and 14 who had which nights.
A month the kitten gets out ends past the last wall; one where it is stopped ends at the corner.
