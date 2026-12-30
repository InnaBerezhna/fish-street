# The deal: what one seed puts in the town

The buildings never change. One seed says who is in them, for a whole month: the opening, the first, second and third played day, and the last day. The same seed always gives the same month. The deal only picks from rows that are already in the place files, so it follows the map when the map changes.

Nobody has played any of this. "Harder" and "quickest" below are measured on the cat's graph (`levels/nav.gd`), not felt.

## The rules, each one a sentence a player could say

1. Two dogs hold each valley on the first day, and one more comes every day. The home valley starts with three gentle ones.
2. The new dog on the second day is a whippet, and on the third day a bulldog.
3. Two roof troubles lie in each valley on the first day, and one more comes every day. The home valley has more. On the first day a crow, a cracked strip and the live wire (or wet tin, on a wet day) lie within 30 tiles of home.
4. What was there yesterday is there today: the same dog on the same round, the same crow on the same roof.
5. The leader stands at three different posts on the three played days, so a different cat is the near one each day.
6. A find is always watched, by a dog within earshot or by a trouble on its roof.
7. When the big fish is taken, one dog comes out on the way to each open sleeping place, and the rest come out by the leader.
8. At every rock with a gate, one way is clear for the whole month: the door is open, or no dog holds the ground, or no trouble lies on the roofs. The roofs are the way round a shut gate, so every shut gate also has one trouble on its roof way, its toll: a clear roof has the toll and nothing else.
9. There is less small fish every day, and one lies near the leader every day.
10. The opening is the last day itself, dog for dog.
11. From the second day, one of the day's own dogs looks across the quick way home from the leader's post.
12. The dogs' numbers rise every day, and a dog behind a shut gate is 2 higher.

**Why rules 3 and 8 changed.** All of it is [ASSUMPTION], and the reason is the owner's playtest: "the platforming is almost free: where are all the traps?" Before, the roofs of the first day cost 0.2 seconds on average, and most shut gates had a free roof way.

- The first day's crow, strip and wire are picked by the seed among the rows within 30 tiles of home (`near_home`), and one on the day's own roof way comes first. Only one wire lies that near, so on a dry first day it is always the same one, on the roof 8 tiles from home.
- A gate's toll is picked by the seed for the whole month from `Ways.PAST`, which `make_ways.gd` writes: the troubles on the two ways over the tops from one side of the gate to the other, one that keeps to the roofs and the quickest one. The gate on the Fish Market's stairs had none, so a flock now sits on the corner of the shop roof there. The toll of the old cat's door lies there from the second day, when the door shuts. The kitten's gate has no toll: its own hole is the way round.
- A toll, a trouble near home or a find's watcher may bring a valley over its number.

How rule 8 is dealt: one door in the town stands open all month, and each other rock gets a clear ground or a clear roof. "Clear" reaches 5 columns to each side of the gate [ASSUMPTION]. The other gates share out the same weights in a new order each month. Two gates are apart from this. The quay door between the Laundry and the Fish Market stands open on the first day, so that the old cat's round can be walked, and wears a 4 from the second day. The kitten's gate always stays shut, because the hole beside it has to stop a dog. The fixed dogs of the first day may stand on a clear ground, and so may a dog that comes out when the fish is taken.

Rule 4 is what makes a death worth something. A dog's round that a death wrote on the town is true for the rest of the month. Rule 10 is the regression: the first thing the player sees is the end, and it is the end that comes.

## Use it

```gdscript
const TownScript := preload("res://levels/town.gd")
const Deal := preload("res://levels/deal.gd")

var town := TownScript.new()
town.load_places()
var month: Dictionary = Deal.month(1234, town)      # plain data for the whole month
Deal.apply(town, month.stages[1])                   # this town now holds only what the first day holds
```

`stages` is `[opening, day 1, day 2, day 3, last day]`. Load a fresh town for each stage, because `apply` takes rows out of the one it is given. After `apply`, the grey-box loader, the dresser and the graph all see that one day. `Deal.month(seed, town, {"last_leader": 30})` changes any number in `RULES`; the balance model's finished rule set can be passed as it is.

Commands, from the folder that holds `levels/`:

| To | Run |
|---|---|
| Read a month as text | `godot --headless --path . --script res://levels/deal/show.gd -- --seed 7` |
| Prove the deal (about 5 minutes) | `godot --headless --path . --script res://levels/checks/deal_checks.gd -- --seeds 500` |
| Rebuild the ways after any map change | `godot --headless --path . --script res://levels/deal/make_ways.gd` |
| Picture: day 1 and day 3, two seeds | `godot --path . res://levels/deal/shot.tscn -- --at 208,20 --seeds 7,8 --zoom 1.6 --out <file.png>` |

The picture needs the look kit in the same project, and `rendering/limits/global_shader_variables/buffer_size=1048576`, because it dresses the whole town at once. At 262144 the log fills with errors.

**After a map change, rebuild the ways.** `levels/deal/ways.gd` is written from the map. The deal reads it to put trouble where the cat runs. If it is old, the check `ramp` says so.

## What is dealt, and what the player does about it

| Dealt | Where in the data | What the player does |
|---|---|---|
| The leader's post | `stage.leader.post, x, z` | sees it from the morning, and picks the layer and the side to come from |
| Its weak point, shrug and trait | `leader.weak, shrug, trait` | finds them in one fight or one death, and opens with the right move next time |
| Dogs: post, kind, number, round, which end they start from | `stage.dogs` | reads the round, then drops on the dog, slips past its back, or goes over the roofs |
| Pigeons | `stage.troubles` | sneaks past, or flushes them to pull the dogs below |
| A crow | `stage.troubles` | moves as it dives, or stands by a chimney |
| Loose tiles | `stage.troubles` | jumps them, or runs without stopping |
| The live wire, one at most | `stage.troubles` | steps on as the sparks stop, or takes another way |
| A wet day | `stage.wet` | stops early on tin roofs or avoids them; finds marked "wet" count, those marked "dry" do not |
| The pack that comes out | `stage.pack` | chooses whose place to carry the fish to by which dog now stands before it |
| Gates: weight, open or shut, and which way is clear | `stage.gates` (`weight, open, clear`) | finds the clear way at each rock and keeps it for the run home; opens a shut door with Push or the big tomcat |
| Three finds a day | `stage.finds` | spends a step of light and a loud noise on one, knowing what watches it |
| Small fish, milk, catnip | `stage.fish, milk, catnip` | carries a fish as bait, drinks when hurt, saves catnip for a wall |
| Loose things | `stage.loose` | bats one onto a dog. Near the leader none is ever missing |
| The trap, from the second day | `stage.trap` | sees a fish on the ground with a dog by it, and leaves it, or draws the dog off first |
| The grey cat's seat | `stage.grey_seat` | climbs to her for a step of light, or skips her when a find is nearer |
| The way out that is the trap | `month.mark`, `month.ways` | reads the print beside the old cat, and does not build a pair and a scar for that way |
| Dogs before the ways out | last stage, `last` | sees them in the opening, and knows what each way will cost |
| Kinds the kitten will meet | `month.kitten_ways` | leaves those kinds of dog for the kitten to finish |

`apply` does not tear down the upper awning of the sea wall in a month marked for the wall. That depends on what Tux holds, so the game does it.

## The numbers

| Number | Opening | Day 1 | Day 2 | Day 3 | Last day | From |
|---|---|---|---|---|---|---|
| Leader | 20 | 12 | 15 | 18 | 20 | dogs note |
| Dogs in each valley | 5 | 2 (home 3) | 3 | 4 | 5 | [ASSUMPTION] for the owner to approve or change |
| Roof troubles in each valley | 5 (home 7) | 2 (home 3) | 3 (home 5) | 4 (home 6) | 5 (home 7) | [ASSUMPTION] the owner's playtest; one lower before it, and none more at home |
| Pack when the fish is taken | none | 3 | 4 | 5 | none | dogs note |
| Dogs before the ways out | 5 on the road, and those of the wall and the shutter | | | | the same | [ASSUMPTION] |
| Finds | none | 3 | 3 | 3 | none | build note |
| Small fish | 3 | 12 | 9 | 6 | 3 | [ASSUMPTION] |

The dog numbers are a rule with exceptions, because a watched find brings its watcher and the day's new dog always comes. One dog does both where it can. Over 100 seeds, on the second day the home valley has 4 dogs in 86 months and 5 in 14, and in the other valleys 67 to 75 months keep to 3 dogs and the rest have 4. On the third day the home valley has 5 to 7 dogs, and the others 4 to 6. A find's watcher can bring a roof trouble over its number in the same way.

**What the count does not change.** The quickest ground way to the leader still meets about 3 dogs on the first day. Two of them are the gentle ones at home, the walking terrier and the sleeping hound, which lie on that way in every month. The hound sleeps, so a player who walks past it meets two. The home valley stays this way on purpose: the terrier, which walks beside ledges 2 and 4 high, teaches the drop, the hound teaches walking past a dog, and then a dog the player has not met stands before the leader. The terrier is the first dog on that way in all of 200 months. [ASSUMPTION] for the owner to approve or change. **The first playtests should count how many new players fight the hound.** With three dogs in each valley the first day gave the same figure.

Dogs wear 4 (terrier), 6 (whippet), 8 (hound) and 10 (bulldog), as in the dogs note, times the day's scale, rounded, and 2 more behind a shut gate (rule 12). Both came out of the first playtest:

| Kind | Day 1 | Day 2 | Day 3 | Opening and last day | Behind a shut gate |
|---|---|---|---|---|---|
| `day_scale` | 1.0 | 1.15 | 1.3 | 1.45 | `gate_plus` |
| Terrier | 4 | 5 | 5 | 6 | 2 more |
| Whippet | does not come | 6 | 6 | 6 | 2 more |
| Hound | 8 | 9 | 10 | 12 | 2 more |
| Bulldog | does not come | does not come | 13 | 15 | 2 more |

**What the story holds still.** Its terrier with the collar is a 4 in the opening, so `yard-1` is a 4 on every day. Its whippet on the third day is a 6, so whippets do not grow by the day (`steady`). [ASSUMPTION] A whippet behind a shut gate is an 8: the story's stands in the open. The leaders do not change: 12, 15, 18 and 20. Over 200 months no dog of a played day reaches its day's leader.

**What "behind a shut gate" means.** [ASSUMPTION] The walk from the lane nearest home to the dog's row, with no jump, is longer than it would be with every gate open, or there is none left. The town has no closed rooms: nearly every row can still be walked to over the top lane, so a gate shuts the short way and not the place. On the first day this is all nine rows of Road End in 174 of 200 months, and three of them in the 26 months whose open door is the Laundry's west one. To the east it is at most one row, because the old cat's door is open. From the second day that door is shut, and 7 or 8 of the Fish Market's 9 rows and 8 of the Harbour Square's 10 count too. It never counts at home. It holds for the pack and for the dogs before the ways out as well. The two rows on the west quay of the square, `hs-7` and `hs-9`, cannot be walked to from home at all, gates open or not, so they never count.

The deal still picks its dogs by the kinds' own numbers, so that a change of scale does not deal a seed another month. The new numbers must rise from day to day too, and for that, and for the props moved away from the quay doors, 13 of the first 200 seeds were dealt another month than before. The roof troubles of rule 3 then dealt most seeds another month again.

The leader's trait "old" adds 2. The ways out wear 20, 9 and 7, and 24, 11 and 9 for a cat with two finds of the trap's mark.

Others of this file's own, all [ASSUMPTION]: two thirds of the loose things lie there on a day; a sitting or sleeping dog keeps 4 tiles from any leader's post; the trap's dog lies within 6 tiles of the fish; a find is not dealt within 3 tiles of the leader.

**The first day at home is the same in every month**: two terriers and the sleeping hound, and no roof trouble within 12 tiles of home but the crow, the strip and the wire of rule 3. The terrier of the old cat's second stop is also always there.

**One seed, two models.** The trap, the finds, the weather, the leaders' weak points, shrugs and traits, the pack on the road and the kitten's dogs come out the same as in the balance model for the same seed. The check `numbers` compares them, and the dogs' scale with them. The model has no gates, so it does not have the 2.

## The dog that watches the way home

Rule 11 is behind the switch `watch_home` in `RULES`, and it is on. The quick way home is the quickest way with the big fish from the leader's post to the nearest open sleeping place. The dog must see a tile of it from its round, with its kind's own reach and cone and with walls in the way. The player reads its round on the way in, and on the way home waits for its back, draws it off or takes a longer way. [ASSUMPTION] for the owner to approve or change.

It does not apply on the first day: from the quay only a whippet at one post can look across that way, and whippets come on the second day.

500 seeds with the switch on:

| Stage | Numbers met on the quickest ground way | Dogs met there | Seconds lost on the quickest roof way | The commonest quickest way is quickest on | Months where a dog looks across the quick way home |
|---|---|---|---|---|---|
| Day 1 | 15.4 | 2.7 | 4.7 | 38% of seeds | 95 of 500 |
| Day 2 | 30.8 | 4.3 | 6.2 | 25% of seeds | 500 of 500 |
| Day 3 | 44.5 | 5.2 | 8.3 | 39% of seeds | 500 of 500 |
| Last day | 60.5 | 6.1 | 10.7 | 48% of seeds | not measured |

The whole town holds 9.5 roof troubles on the first day on average, then 14, 18 and 22. The roofs were raised after the next two tables were measured.

500 seeds with the switch off, measured before the numbers rose by the day and behind a shut gate (with the switch on the first column then read 16.4, 24.8, 33.6 and 41.3):

| Stage | Numbers met on the quickest ground way | Dogs met there | Seconds lost on the quickest roof way | The commonest quickest way is quickest on | Months where a dog looks across the quick way home |
|---|---|---|---|---|---|
| Day 1 | 16.7 | 3.0 | 0.2 | 35% of seeds | 116 of 500 |
| Day 2 | 25.1 | 4.4 | 2.8 | 17% of seeds | 359 of 500 |
| Day 3 | 33.9 | 5.3 | 5.1 | 20% of seeds | 357 of 500 |
| Last day | 41.3 | 6.0 | 7.2 | 31% of seeds | not measured |

What this does to the walk home, over 200 months. A hidden way is one that no dog and no pack dog sees, from the leader's post to any open sleeping place.

| | Switch | Day 1 | Day 2 | Day 3 |
|---|---|---|---|---|
| No dog of the day looks at the quick way | off | 152 | 67 | 52 |
| | on | 155 | 0 | 0 |
| A hidden way exists | off | 200 | 192 | 193 |
| | on | 200 | 192 | 192 |
| The hidden way costs a third more, or longer | off | 21 | 15 | 19 |
| | on | 17 | 12 | 23 |

**So the rule is only half of the choice it was made for.** The quick way is now watched every day from the second, and a hidden way is nearly always there, but on most days the hidden way is almost as quick. A player who finds it loses little. Making it longer needs a change to the map or to the posts. The first thing to try is a dog that also sees the near detour. On 8 days of 200 there is no hidden way at all, on the second and on the third day alike.

The twelve checks of that time passed both ways. What the switch costs: when the leader stands at the quay on the second or third day, the watcher is always the whippet at `hs-7`, so a player who knows the game can expect it there. Another dog's post in sight of that way would end this. A month takes 83 ms to deal on average, against 67, and 528 ms at the slowest of 200 seeds, against 284. With the roof troubles of rule 3 the slowest of 500 seeds took 1.5 seconds, so deal it behind the title card.

## The ramp

A stage is harder when both of these are higher than on the day before:

- on the ground: the sum of the numbers of the dogs whose round comes within 3 tiles of the quickest ground way from home to the leader;
- on the roofs: the seconds lost to the troubles on the quickest roof way: a crow 3, a live wire 2, pigeons 1, loose tiles 1 [ASSUMPTION].

On the last day the way ends at the corner before the road, and the pack on the road counts. From the second day the new dogs and troubles lean toward the quickest ways, which the deal reads from `levels/deal/ways.gd`. The deal draws hands until both rise on every step, at most 48 orders of leaders' posts with 40 hands each. In the second half of the hands every valley deals its new troubles for the roof way of that day or of a later one. If none does, it keeps the best hand, and the check fails for that seed. The opening is outside the ramp: it is the last day, and it is meant to be too much.

## The checks

| Check | It passes when |
|---|---|
| same | the same seed gives the same month twice |
| differ | no two seeds give the same month |
| places | every dealt thing lies on a row of its type, no row is used twice in a day, and every dog stands where a dog can |
| numbers | the shared part of the month equals the balance model's, under its rule sets "notes", "story" and "tuned" |
| roofs | on day 1 a crow, a cracked strip and the live wire or wet tin lie within 30 tiles of home; every shut gate but the kitten's has a trouble on its roof way, measured on the graph; and the quickest roof way to the leader costs something on every day |
| gated | every dog has its kind's number for that day, and 2 more exactly when its row is behind a shut gate, measured on the graph and not by the deal's own walk |
| stays | rules 2, 4, 5 and 10 hold |
| clear | rule 8 holds at every gate on every day |
| posts | with the fish, at most one open sleeping place is nearer than 12 seconds, and the near cat is a different one on each played day |
| ways | from home to the leader at least two of ground, ledges and roofs are open, sitting and sleeping dogs counted as walls |
| fish | with the pack out, the fish can be carried to at least two of the three open places |
| watch | rule 11 holds on the second and third day of every month, measured on the graph and not from the deal's own table |
| ramp | every stage is harder than the last, on the ground and on the roofs |
| quickest | with every dog and trouble costing its wait, no one way is the quickest on more than half the seeds of a stage |

All fourteen pass on 500 seeds, with no error in the log, and the map files did not change during the run. The measures are in the first table of "The dog that watches the way home". Eleven of the checks were also run on 24 months broken on purpose, and each failed as it should. `gated` was run with `gate_plus` at 0 and failed. `roofs` was run on 20 months of the deal before the owner's playtest and failed: 20 first days without the three, and 168 shut gates with a free roof way. `quickest` was not broken on purpose; it has failed on earlier maps.

Not checked: whether every dealt day can be won, and how any of it feels. Nobody has played it. The waits in the measures are guesses.

If a new gate is added to the map, give it a weight other than 4: the deal knows the old cat's quay door by its 4.

## What the deal does not do yet

- **The month's lean.** The player reads on the first day whether roofs, ground or gates are cheap this month, and picks finds and cats to suit. It would go in `_crossings`, which now draws the clear way at each rock separately and would draw one lean for the month first. A check over 500 seeds would show each of the three cheapest in at least one seed in five, and the first day pointing the same way as the month in two of three.
  It matters because a lean makes the same build a better fit in one month and a worse one in the next, so no build is right every time.
- **The ambush that stays.** The player takes a way that looks open, meets a hidden dog or a shut gate, and after a death knows to go round it. It would go in `_plan`, as one marked way on each day from the second, and `show.gd` would print it. A check would show one on every such day, the same each time the seed is dealt, with another way still open.
  It matters because one route then leads to an ambush, and the player gives up a quick way or pays a death to learn it.
- **The near cat's name in the printed month.** The player weighs the short carry to the near cat against the long one to the cat they want, and the builder needs to see which is which. It would go on each stage in `_plan`, from a name that `make_ways.gd` writes, and `show.gd` would print it. The check `posts` already works out the near cat and would compare the two.
- **More than one watcher at the quay.** With the leader there on the second or third day, the watcher is always the whippet at `hs-7`. One more dog's post in sight of the way to the grey cat fixes it.
- **A hidden way home that costs something.** It costs a third more than the quick way on only 12 of 200 second days and 23 of 200 third days.
