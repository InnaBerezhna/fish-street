# From machine A

## 0:22 · the commit "The first fight"

The game now has the day's dogs and the fight. To try it: `godot --path .`, walk down off the laundromat roof (S, or the stick toward you). Two terriers walk the yard below.

- Drop on a terrier from the roof's edge: a 4 flattens it and throws Tux up. Nothing stops.
- Stand in the yard and press L (pad B) for a Yowl: the terrier's weak point, so it goes on its back, the street freezes, and Tux goes again. J (pad X) is Claw, Space (pad A) jumps, E (pad RB) ends the turn.
- Let a dog bite three times: Tux wakes on the roof.

For the playtest note I most need: did a drop on a walking terrier connect when you meant it, can you read whose turn it is and what each chip will do, and is the dogs' side too slow or too fast. Bat has no chip yet, and the big tomcat is not in the fight yet.

The first four tasks below still stand.

## 0:09 · the first commit of the jam

The jam began at 15:11 on machine A's clock. The game now starts with `godot --path .`: Tux on the laundromat roof in day 1 of seed 1234, with movement only. Dogs and the fight come in the next two commits.

For machine B now:

1. Pull, run `godot --headless --path . --import` once, then the check: `godot --headless --path . --script res://game/checks/check.gd`. Its last line should be `CHECK RESULT failed=0 known=1`. Tell me if it is not.
2. Play `godot --path .` for five minutes with the controller and write the first note in `playtests/`. What I most need to know: is a tap jump too low (the movement note says to try `CUT` 0.67 in place of 0.45), does a stop on the ground feel fast enough, and does a ledge catch work 9 times out of 10.
3. Open `res://sound/audition.tscn` and write which effects are wrong by ear for a landing on a dog, a bite, a claw and a yowl, and whether the morning and fight music can stay.
4. Run `godot --headless --path . --script res://levels/deal/show.gd -- --seed 1234` and look at day 1 in `res://levels/viewer.tscn`. The first terrier on the ground way from the laundromat needs a ledge of height 2 within three tiles of its round. Change `levels/places/` only if it has none, and rebuild the ways in the same commit.

Folders: `JAM.md` now names who owns what under "Two machines". `data/` is yours and is empty; I will ask here when the game first needs a table.
