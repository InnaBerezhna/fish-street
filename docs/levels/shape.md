# The shape of the town

## The question
On the plan the town is one long bar: four places in a row, 240 x 36 tiles, 8.0 x 1.8 screens. The owner wants the labyrinth of a European seaside town. Inside, the strip already winds: its quickest ways are 1.75 times the straight line. The outline is the part to try.

## What was tried and measured
**The fold, twice.** Road End and the Laundry were lifted, and the Square and the Market laid in front of them. The first try left a wall 22 high, and most drops landed below the picture. The second put a terrace on the wall, with steps of about one house.
- The gain: 4.1 x 3.7 screens, and 5 of 6 trips with a ground, a roof and a hidden way. Its solid ground passed the collision test.
- Why it lost: home stands 4.3 seconds from the arcade leader. On day 1 the ground way met 5.9 dog numbers, against 19.3 on the strip. It passed 6 of 15 measures, and the strip 11.

**The coast.** The four places stay in a row, but Road End and the Market sit back 12 tiles behind coves of wet sand. Three short streets with two turns each join the places.

![The strip and the coast, with the quickest ways home](pictures/strip-vs-coast.png)

| Measure | Strip | Coast |
|---|---|---|
| Size in screens | 8.0 x 1.8 | 8.7 x 2.4 |
| Measures passed, of 15 | 11 | 11 |
| Level checks passed, of 20 | 19 | 17 |
| Home to the slip, arcade and quay leaders | 21.2, 22.2, 22.4 s | 21.3, 21.4, 22.6 s |
| Ground hidden from the camera (limit 4%) | 4.0% | 6.6% |
| Deal checks failed, of 11 (100 seeds) | 0 | 2 |

These numbers were taken before the last changes to the maps and the deal. The strip now passes 12 of the 15 measures, and the deal has twelve checks that the strip passes on 500 seeds. Measure both shapes again before choosing.

What the coast fails:
- `sleeps`: the strip fails it too.
- `camera`: low rocks in the coves hide parts of the quay. They stop a cat from walking round the quay's gates.
- `lanes`: two tiles beside a crate at the top doors count as a lane 5 wide.
- `stays`: in 10 cases a valley misses the day's new kind of dog. The deal counts each street as a valley.
- `ramp`: 5 of 600 steps from one day to the next do not get harder.

## The decision
[ASSUMPTION, for the owner to approve or change] The strip is the default. The coast is an option. The shape is the first map task of the jam.

## How to switch to the coast
Nothing in the game refers to `levels/layout.gd`, so the strip loads as before until you do this. Work from the root of the repository.

1. Build the coast. This writes `levels/coast/` and runs the level checks on it, which fail on the points above. Run it again after any change to a place file.
```
godot --headless --path . --script res://levels/layout.gd
```
2. In `levels/town.gd`, change one line. `load_places` stays as it is.
```
# before
const PLACES := ["road_end", "laundry", "fish_market", "harbour_square", "hill_wall"]
# after (the tool prints this line too)
const PLACES := ["../coast/road_end", "../coast/laundry", "../coast/fish_market", "../coast/harbour_square", "../coast/street_west", "../coast/street_east", "../coast/street_rail", "../coast/cove_west", "../coast/cove_east", "../coast/bulge_home", "../coast/bulge_square", "../coast/hill_wall"]
```
3. Build the deal's ways again, then check the deal.
```
godot --headless --path . --script res://levels/deal/make_ways.gd
godot --headless --path . --script res://levels/checks/deal_checks.gd -- --seeds 100
```
4. Build the solid ground again from the loaded town, wherever it has been saved. The marks move with their places.
5. Set again by hand any camera frame or cut-scene path that holds town coordinates.
6. In `levels/checks/challenge/numbers.gd`, measures 9 and 10 look at the strip's columns 60, 120 and 180. For the coast use 67, 134 and 201.

To go back, restore `levels/town.gd` and `levels/deal/ways.gd` from git.

The measurements were made on copies of the town, most of them with an earlier loader that changed `load_places`. Both loaders give the same town, for the strip and for the coast: every tile's kind, ground, height and stair direction, and every thing, compared by one hash. The strip needs no change at all.

## What nobody has checked on the coast
Nobody has played it. All times come from the movement graph. The dressed look, the cut-scene's path and the frame rate were not tried. The collision test passed on it, before three more dog posts were added. `levels/deal.gd` changed after the deal checks in the table, so run them again.

## What else could be tried
- The fold with home and the arcade post far apart, and the dogs placed again.
- The coast with the other two places set back, or with lower rocks in the coves.
- A shorter town: the coast is longer than the strip, so it does not answer a worry about length.
