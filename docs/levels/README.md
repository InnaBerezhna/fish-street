# The town

One continuous town on a hill by the sea, written as data. Nothing in `levels/` needs the art. Nobody has played any of it: the numbers here are measured on the cat's movement graph, and none of them is a judgement of play.

## What it is

- 240 tiles wide and 36 deep. One tile is one metre. `x` runs east along the shore, `z` runs south toward the sea and the camera, `y` is up. Tile (x, z) covers x to x+1 and z to z+1.
- Four places side by side, each 60 wide, plus the strip of hill wall behind them. From west to east: Road End, Laundry (home), Fish Market, Harbour Square.
- Three terraces: the quay at 0, the middle lanes at 6, the top at 12. On each terrace there are three layers of play: the ground, the ledges (2 to 5 above it) and the roofs (6 and more).
- Walls of rock stand between the places, and rock spurs stand inside them. Three of the walls are shut from the hill to the sea and have two gates each, one at the top and one on the quay (see "The walls and their gates"). Inside a part of the town the plain way on the ground goes down to the quay, up a stair street, over the top and down again.
- A height above the ground is a number: a cat that drops from a 4 hits as a 4.
- What the player learns stays true. The buildings are the same in every life, and the seed only changes who is in them (`deal.md`).

| Place | What it holds | How it is crossed |
|---|---|---|
| Road End | the kitten's hole, the road out, the leader's posts `hill` by the top gate and `slip` at the end of the stone mole | the hill spur is passed on the quay, the sea spur is a wall with two gates that wear a 22 |
| Laundry | home, the old cat's hollow | the west rock at the quay, the east rock at the quay; the wall to the Fish Market has two gates that wear a 2, the wall to Road End two that wear a 12 |
| Fish Market | the fish shop, the big tomcat's wall, the leader's post `arcade` | two spurs cut it into three yards |
| Harbour Square | the grey cat's perch, the sea wall, the leader's post `quay` | a raised stage in the middle, and a road of boats in front |

## Load it

```gdscript
const TownScript := preload("res://levels/town.gd")
const Loader := preload("res://levels/loader.gd")

var town := TownScript.new()
town.load_places()                                   # or load_places(["laundry"]): one place alone sits at 0, 0
for e in town.errors:
	push_error(e)                                    # must be empty
add_child(Loader.build(town, {"labels": "none", "collide": true}))    # grey boxes, one box shape for each box
```

Other ways to use the same data:

| You need | Call |
|---|---|
| The boxes only, for your own collision | `Loader.boxes(town)`: a list of `{x0, x1, z0, z1, y0, y1, what, walk, kind, thin}` |
| The town with its look | `Dress.place([...], seed)` or `Dress.dress(town, seed)` in `look/town/dress.gd`; it adds no collision |
| One day of one month | `Deal.month(seed, town)`, then `Deal.apply(town, month.stages[1])`, before you build (`deal.md`) |
| Where things are | `town.things_of(["dog", "leader"])`: each has `type, kind, x, z, y, note`, and `tag` or `name` |
| A tile | `town.cell[i]`, `town.ground[i]`, `town.top[i]` with `i = town.idx(x, z)`; `town.number(i)` is the height above its ground |
| Can a dog stand here | `town.is_dog_ground(i)`: lanes and stairs only |
| A route or a time | `levels/nav.gd`: `build(town)`, then `search([from])` gives milliseconds to every top; `node_at(x, z)` finds the start |

A place row uses the place's own tiles. In the loaded town they are moved by the place's `origin`, so Laundry 27,8 is town 87,10.

The loader draws a railing as a top rail and a lamp post as a thin pole, so the player sees through them. Their collision keeps the full height.

## Look at it and check it

Run these from the folder that holds `levels/`, with Godot 4.8. Godot's exit code does not show script errors, so read the log for `SCRIPT ERROR`.

| To | Run |
|---|---|
| Walk the grey town | `godot --path . res://levels/viewer.tscn -- --place all` (arrows move, Tab changes the view) |
| Save a picture | add `--view top --labels none --size 1920x1080 --shot <file.png>` |
| Run the level checks | `godot --headless --path . --script res://levels/checks/run_checks.gd` |
| Run a few of them | add `-- --only reach,trap,lanes` |
| Print a place as text | add `-- --ascii laundry` |
| Run the acceptance table | `godot --headless --path . --script res://levels/checks/challenge/numbers.gd` |
| See the ways and their times | `godot --headless --path . --script res://levels/tools/routes.gd -- --way` |
| Rebuild the deal's ways after a map change | `godot --headless --path . --script res://levels/deal/make_ways.gd` |
| Build the coast, the other town shape, and check it | `godot --headless --path . --script res://levels/layout.gd` (writes `levels/coast/`; a red result is expected, see `shape.md`) |

After any edit: 0 data errors, `reach` and `trap` pass, and nothing that passed before fails.

| Check | It asks |
|---|---|
| data | every row is on the grid and known |
| usable | every top has a use and a whole tile of room |
| reach | a cat gets to every top from home |
| trap | from every top and all ground there is a way home, with the big fish too |
| ways_up | a way off the ground every 8 tiles |
| lanes | lanes are 3 to 4 wide outside the squares |
| straight | no straight lane or roof run over 15 tiles |
| density | no 12 tiles of run with nothing to do, on each layer |
| exits | places join where they should |
| camera | at most 4% of the ground is hidden from the game's camera |
| square | large open ground is broken up |
| sleeps | how far each sleeping place is from each leader with the fish |
| ways_out | the three ways out ask what they should |
| leaders | each day has posts where one jump does not already win the fight |
| round | the old cat can walk his round on the first day |
| finds | enough find spots, asking different skills |
| gates | nobody gets past a wall with a Push one short of its gates, each gate lets a strong enough cat through, and each ham can be reached before the gate it is for |
| leap | a cat with a high Leap breaks nothing |
| arenas | each dog's post has a perch, a hiding place and a loose thing near |
| marks | the named spots of the cut-scenes are there |

## A place file

`levels/places/<id>.gd` holds one constant, `DATA`: `id`, `name`, `origin`, `size`, `idea`, `open`, `terrain` and `things`. Terrain is painted in order, so a later row covers an earlier one.

| Terrain row | Meaning | What the player does |
|---|---|---|
| `["ground", x, z, w, d, height]` | a lane | walks it, and so do the dogs |
| `["stairs", x, z, w, d, "n", low]` | stairs that climb one a tile toward n, s, e or w | changes terrace, and so do the dogs |
| `["yard", x, z, w, d, height]` | ground only a cat reaches | rests, or hops it as a step where a dog must stop |
| `["jetty", x, z, w, d, height]` | boards over the water, cats only | runs out over the sea |
| `["opening", x, z, w, d, height]` | a hole a cat fits through | leaves a chasing dog behind |
| `["gate", x, z, w, d, weight, high]` | a gate on a lane, 4 high; with `high`, solid stone stands over it up to that height, and its number hangs there | raises Push, or brings the big tomcat |
| `["block", x, z, w, d, h, type]` | something solid, `h` above the ground under it | see the next table |
| `["cliff", x, z, w, d, height]` | sheer rock, nobody stands on it | goes round, on another layer |
| `["sea", x, z, w, d]` | water | falls in when a jump is missed |

Rows in `things` come in three forms:

- a walk: `[type, name, how, kinds, [[x, z], ...], note]` for `dog`, `pack`, `old` and `last`. `how` is `round`, `guard`, `sleep` or `walk`. `kinds` are the dogs that may be dealt there: `t` terrier, `w` whippet, `h` hound, `b` bulldog, `L` a leader, `any`;
- a span: `[type, x0, z0, x1, z1, note]` for `line`, `plank`, `wire` and `rail`, between two tops of the same height;
- everything else: `[type, x, z, w, d, h, tag, note]`. `w`, `d`, `h` and `tag` may be left out.

### Block types

| Type | Kind | What the player does with it |
|---|---|---|
| `house` | surface | its roof is a road, a perch to drop from and a way onto the lane behind |
| `tall` | surface | a high roof: a lookout floor that only a ladder of ledges reaches |
| `shed` | surface | a low roof: the first step of a ladder |
| `terrace` | surface | a floor two tiles above the lane: a dog cannot climb it, and a cat on it is a 2 |
| `ledge` | surface | a step of a ladder: a porch, an outside stair or a window sill |
| `crate` | surface | a way up from the ground, and a perch that makes the cat a 2 |
| `barrel` | surface | a way up from the ground |
| `counter` | surface | a stall counter: a perch under cloth and a wall for a charging hound |
| `chimney` | surface | cover from a crow, and one more step up |
| `tower` | surface | the highest tops in town: a lookout |
| `wall` | narrow | a wall top: a tightrope that holds a walking cat and shakes off a running one |
| `railing` | narrow | iron posts and a top rail: a cat jumps onto it and walks it, and the lane behind stays in view |
| `boat` | surface | a deck over the water that catches a bad jump |
| `cabin` | surface | a step up from a deck |
| `fountain` | surface | a rim to stand on in open ground, out of a terrier's reach |
| `post` | narrow | a lamp or a pole: a single high tile, and an end for a wire |
| `tree` | surface | a trunk and a crown: a ladder of branches |
| `cart` | surface | a low top in open ground |
| `bollard` | surface | a stump on the quay: one jump from the ground |
| `tin` | wet | a tin roof: dry it is a roof, after rain the cat slides and can hardly turn |
| `vending` | machine | bat it: it rattles for six seconds and dogs within 12 tiles come to look |
| `dryer` | machine | bat it: it rumbles for six seconds and dogs within 12 tiles come to look |
| `winch` | machine | bat it: the chain runs and dogs within 12 tiles come to look |
| `bell` | machine | bat the rope: every dog within 12 tiles turns to it, and sleepers wake |
| `fan` | machine | bat it: it runs for six seconds, and a jump from its top rises 2 more |
| `bin` | smell | dogs nose at it, and a cat beside it is not smelled |
| `fishbox` | smell | dogs nose at it, and a cat beside it is not smelled |
| `smoker` | smell | the smokehouse: its smell hides a cat in the whole yard around it |
| `seawall` | surface | the sea wall: its top is the way out over the wall, 9 tiles above the last awning |
| `shop` | surface | the fish shop: a roof like any other, with the shutter in its front |
| `hall` | surface | the fish market hall: a roof like any other, with the arcade along its front |
| `laundry` | surface | the laundromat: its roof is home, where every day starts |
| `lamp` | surface | a street lamp with a hood: a single perch two tiles up, in reach of a hound |
| `mast` | surface | a step of the harbour crane: a ladder of twos over the water |

### Thing types

| Type | Kind | What the player does with it |
|---|---|---|
| `awning` | cloth | a jump timed on landing rises 4.5; dogs under it cannot be landed on |
| `line` | cloth | washing on a line: a bounce across a lane |
| `balcony` | surface | a ledge with room under it |
| `arcade` | surface | the arcade of the fish market: a roof on posts. Cats walk on it, dogs stand under it, and nothing drops through it |
| `plank` | surface | a bridge between two tops |
| `branch` | surface | a step of the tree |
| `hull` | hollow | a boat on trestles: stand on it, or hide under it |
| `wire` | narrow | a tightrope between two tops; one a day is live |
| `rail` | narrow | a rail or a pipe: a tightrope |
| `hide` | hollow | a low cat in here is not seen; a dog within smell still finds it |
| `loose` | loose | bat it off its ledge onto a dog, or along the ground |
| `tiles` | wet | cracked tiles: they give way a third of a second after a step |
| `puddle` | wet | wet ground: the cat keeps its speed and can hardly turn |
| `pigeons` | hazard | a running cat within 2 tiles flushes them and is thrown 2.5; a sneaking cat passes |
| `crow` | hazard | it dives at a cat in the open on this roof; move as it dives or stand by a chimney |
| `fish` | pickup | a small fish: score, and bait |
| `milk` | pickup | gives one heart back |
| `catnip` | pickup | adds 3 to the number for 12 seconds |
| `lookout` | view | stand still for a second: every round within 25 tiles is shown |
| `dog` | dog | a post and a round that a dog may be dealt to |
| `pack` | dog | where one of the pack comes out when the big fish is taken |
| `leader` | dog | where the pack leader can stand |
| `home` | goal | the roof of the laundromat: the day starts here, beside the kitten |
| `tin` | goal | the fish tin: it shows the month, full on the first morning and empty on the last; batted off the ledge it rings in the lane |
| `sleep` | bond | a sleeping place: lie down here with the big fish and the night is this cat's |
| `cat` | bond | where a cat is by day: do its act here and it walks with Tux until dusk |
| `old` | bond | a stop of the old cat's round on the first day: walk it beside him, at his pace |
| `find` | build | where a find can lie: taking it costs a step of light and is loud |
| `way_out` | goal | a way out of town on the last day, wearing its number from the first morning |
| `last` | dog | where a dog stands on a way out on the last day |
| `corner` | bond | the corner where the kitten waits on the last day |
| `cover` | dog | where a leader with the trait Under cover stands |
| `bowl` | bond | one of the five places laid on the big tomcat's wall |
| `kerb` | guard | a low lip on the quay: it stops a run into the sea and does not stop a jump |
| `secret` | reward | a prize for a second visit |
| `beat` | lesson | a step of what this place teaches |
| `mark` | stage | a named spot for a cut-scene: an animal stands here, or the camera looks here |

## Rulings the map is built on

Each is an assumption until the owner says otherwise.

1. [ASSUMPTION] A roof is never level with a lane beside it: a cat has to climb to be above a dog.
2. [ASSUMPTION] No layer runs through a place unbroken.
3. [ASSUMPTION] The quickest way from home to each leader's post is at least 1.4 times the straight line. It takes about 20 seconds; that is an aim and not a floor.
4. [ASSUMPTION] Every dog's round turns a corner, and rounds side by side do not run parallel.
5. [ASSUMPTION] Names of things stay as they are, because the deal, the story and the cut-scenes find them by name. The post `slip` keeps its name although it now stands on a mole.
6. [ASSUMPTION] Each cat's place stays in its own part of town: home and the old cat's hollow in the Laundry, the kitten's hole and the road out in Road End, the fish shop and the big tomcat's wall in the Fish Market, the grey cat's perch and the sea wall in Harbour Square.
7. [ASSUMPTION] The way with the big fish from a leader's post to a sleeping place is made long by winding the ways or moving the post, never by moving a cat's place.
8. [ASSUMPTION] The camera sees through a railing. A lamp post is treated the same way.
9. [ASSUMPTION] With the fish, a way from a leader's post to a sleeping place passes if it takes 12 seconds or more, or crosses two different troubles: a dog's line of sight, a jump the fish makes harder, a gate that wears a number. A post is legal if at most one open sleeping place fails; that one is the day's near cat. From every legal post there must also be a way home out of every dog's sight, and it must cost at least a third more time than the quick way. The best place for a fight is never given up to meet a number.
10. [ASSUMPTION] Each played day opens one more part of the town: a 2 on the first day, a 12 on the second, a 22 on the third. The owner ruled that a gate is the only way through and that the first one opens to Tux as he is. The place files say 3 and 4 for the last two, and `GATE` in `levels/metrics.gd` raises them.
11. [ASSUMPTION] A wall has two ways through, the low gate and the high gate, and no third. A spur inside a part of the town has three ways that are not equal: a plain one on the ground that a dog holds, a hard one over the roofs or ledges, and a hidden or a wet one that costs more.

## The walls and their gates

| Wall | Its two gates | What a strong enough cat finds behind it | The ham on this side |
|---|---|---|---|
| Between the Laundry and the Fish Market | 2, at the top and on the quay | the lower town: the old cat's round, the posts `arcade` and `quay`, the big tomcat, the grey cat | none is needed |
| Between the Laundry and Road End | 12, at the top and on the quay | the kitten's hole, the post `hill` | on the ledge over the quay gate, on the market hall, or on the tall house under the terrace |
| The sea spur, Road End | 22, at the top and on the quay | the mole, the post `slip`, the road out | on the ledge by the wall, on the roof by the sea spur, or on the boat in the bay |

A wall is `cliff` rows with no gap, 20 above the quay beside a yard and 16 beside a roof, so that no jump, bounce or claw catch clears it. The check `gates` proves it on the graph with a Leap of 8. The gate beside the kitten's hole wears a 6 and stands in no wall: it shuts a porch in the front of the house, under stone, with houses on its three other sides. [ASSUMPTION] The kitten's milk lies at the back of it. Until 30 December 2026 it was an alley open to the roofs and the top lane, and the owner walked round the gate.

## The crossings in the west

| Crossing | On the ground | Off dog ground | The third way |
|---|---|---|---|
| Hill spur, Road End | the quay, past the sleeper `re-5` | crate, raised step, crate, through the gulls | three boats, out over the sea |
| West rock, Laundry | the quay, past `yard-6` and `yard-3` | crate, step, awning, through the gulls | two boats |
| East rock, Laundry | the quay, past the sleeper `yard-2` | the cracked strip and a long jump to the step | the jetty and two boats, through the pigeons |

At three crossings the ways take about the same time, one to three seconds, and differ by the trouble they carry:

- Hill spur: the quay carries the sleeper `re-5`, who wakes at a noise; the crates carry the gulls, who make that noise; the boats carry timed jumps over the sea, and a cat with the big fish cannot use them.
- West rock: the quay carries two dogs, `yard-6` and `yard-3`; the crate and the awning carry the gulls; the boats carry timed jumps over the sea, and a cat with the big fish cannot use them.
- East rock: the quay carries the sleeper `yard-2`; the cracked strip gives way and asks for a long jump; the jetty and the boats carry the pigeons, and here the big fish can go too.

At the corner of Road End there are two ways up from the mole. The stairs are quick and `re-4` walks them. The stepped house beside them leads over the lane by a tall roof and a crate, above the sight of `re-2` and `re-4`.

## For the builder

- Rock tops are not floor, and the game must refuse them: nothing in the map's graph stands on a `cliff`, so the game must not let a cat land or walk there.
- [ASSUMPTION] "Out of a dog's sight" is `quiet_mask(dogs)` in `levels/checks/check_lib.gd`. A dog sees the cone that `DOG` in `levels/metrics.gd` gives its kind, and not through a wall. A dog that sleeps sees nothing and blocks its tile. A cat 1.3 or more above the dog's ground is not seen.
- [ASSUMPTION] for the owner to approve or change: a dog that sits looks along the most open side of its post, because no note says which way it faces.
- [ASSUMPTION] for the owner to approve or change: a dog that walks looks both ways along its round.
- That function judges sight only. In the game a dog also notices a cat within 1.6 tiles whichever way it faces, so a hidden way that passes close behind a dog still asks the player to sneak.

## What is still open

Measured on 30 December, with the corner rule and the final deal in. 19 of the 20 level checks pass. The one that fails is `sleeps`, on one demand of ruling 9: from every leader's post a way home out of every dog's sight, which costs at least a third more than the quick way. It was judged on 20 dealt months, three days each.

| Post | Day | Days judged | A hidden way home exists | It costs at least a third more |
|---|---|---|---|---|
| `quay` | 1 | 8 | 8 | 0 |
| `arcade` | 1 | 12 | 12 | 4 |
| `slip` | 2 | 8 | 8 | 0 |
| `arcade` | 2 | 3 | 2 | 0 |
| `quay` | 2 | 9 | 9 | 0 |
| `slip` | 3 | 12 | 12 | 0 |
| `arcade` | 3 | 5 | 3 | 2 |
| `quay` | 3 | 3 | 3 | 0 |

A hidden way home nearly always exists, but it is almost as quick as the quick way: on 37 of these 60 days the difference is 2% or less. On three days, all from `arcade`, there is no hidden way at all.

The deal already lays a dog's sight across the quick way home on days 2 and 3 (`watch_home` in its `RULES`), so going unseen there means taking another way.

Try this first: make the hidden way cost more, by a longer way round or by a second dog that watches it.

- These counts change each time the deal or a round changes.
- The hidden way is judged by sight only, and a dog also notices a cat within 1.6 tiles, whichever way it faces.
- The way-finder `levels/nav.gd` refuses a jump between two walls that touch at a corner, because without that rule the `trap` check counted such a jump as a way out for a cat that was really stuck.
- On day 1 the quick ground way from home meets about three dogs, two of them the walking terrier and the sleeping hound that always live there. That is by ruling and not a fault.

In the acceptance table (`levels/checks/challenge/numbers.gd`) 12 of 15 rows pass. Row 14 asks that every level check passes, so it is red only because `sleeps` is. The other two red rows are these.

- Row 5: the longest straight run on dog ground is 16.5 tiles, on a diagonal of Harbour Square, against 16. [ASSUMPTION] for the owner to approve or change: it stays, because the Square is the one open place by design.
- Row 12: every perch over the dog `fm-2` in the Fish Market is reached with easy jumps, and one should need a timed jump.
