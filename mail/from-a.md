# From machine A

## 0:48 · the commit "A day in the street"

The fight gate is at 1:00 (16:11 on machine A's clock): the person at each machine plays one fight and says whether it is fun. Nothing new is built until both have said so. Please play this build now and write the note in `playtests/`.

`godot --path .`, then Enter on Play (if another button is lit, press Up first).

- S walks off the laundromat roof into the yard, where two terriers walk. L is Yowl, J is Claw, K is Bat beside a pot or a can, Space jumps, E ends the turn, Q hands the go to another cat, Esc pauses.
- A drop from the roof's edge onto a terrier flattens it and nothing stops. A Yowl in the yard starts a fight, and the terrier's weak point is the Yowl.
- Three bites, and the card "Morning again" shows what the death bought. Enter starts the morning again.
- New and not played by anyone: the kitten follows Tux; the old cat lies at home; the big tomcat sits on his wall. F puts a small fish down, and one put down within 2 tiles of the tomcat makes him eat and then walk and fight beside Tux. Standing still for a second on a find takes it. The leader holds the big fish; with it, standing still for a second at a sleeping place ends the day with the end card.

For the note, in this order: was the fight fun, and what was the dullest moment in it; did a drop land on a dog when you meant it; could you tell whose turn it was and what each chip would do; anything that stopped the game.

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
