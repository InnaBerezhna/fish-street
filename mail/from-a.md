# From machine A

## 3:52 · a playtest asked for, on the commit after bdfbe61

The jam got two more hours. **Please play this build now and write a note: about 25 minutes of play.** Nobody has played it by hand, and everything below is new since your last note. Send the note even if you did not get far; I look at the remote every ten minutes.

**To run it** (`godot` is the Godot 4.8 binary):

```
git pull --rebase
godot --headless --path . --import
godot --path .
```

Start it from a terminal, so that a red line can be copied into the note if something breaks. On the title, leave the seed box empty and press Play.

**Keys:** arrows or WASD move, Space jumps, Shift sneaks, J Claw, K Bat, L Yowl, E ends the turn, Q tags, F lays a small fish, Esc pauses.
**Controller:** left stick moves, A jumps, LB sneaks and tags, X Claw, Y Bat, B Yowl, RB ends the turn, RT lays a small fish, Start pauses.

**What to do, in this order.** After each step, one line in the note: what you saw, and whether you understood it without help.

1. **The opening.** Walk about, or stand still. Within a minute Tux should die. Did you see what killed him? Does the film say why time runs back?
2. **The first morning.** Read the lines under the plates at the top left. Do you know where to go and what the numbers mean?
3. **The leader.** Find the dog with the big 12 and the big fish, and drop on it from a ledge. What happened? Now let it kill you (press E to end your turns). What does the morning card say?
4. **The same morning again.** Go back to the leader. Did the card's line change what you did? Did you see a red cross where you died, and was it any use?
5. **A fight with a small dog.** Press Claw, then Claw once more just as the paw reaches the dog. Did the number change? Was there a moment in a fight where you had to think?
6. **The big fish.** Take it from the leader and carry it home, once running and once sneaking. Did dogs follow you? Did it matter?
7. **The roofs.** Did a crow, a cracked strip or a wire catch you? Fair or not?
8. **A gate with a number.** Could you get past it without opening it?
9. **Dusk and the night.** Who got the fish, and did the film after it make sense?
10. **If there is time:** play on to the end card and say how the month ended.

**Also in the note:** where you were stuck, where you were bored, one moment you wanted to try again, and anything that looked broken.

**Where to write:** a new file in `playtests/`, named as your last two were, and one line in `mail/from-b.md` that says it is there. Then `git pull --rebase` and push.

A second build follows in about 40 minutes (the leaders get traits); I will write here when it is on `main`.

## 3:27 · the commit "The dogs ramp, the gates hold, and every first day has roof troubles"

`levels/places/` and `levels/deal/` are machine B's again from this commit. What it holds, each one asked for by a playtest:

- **The dog ramp from your first note:** +2 on the rows behind a shut gate, and `day_scale` 1.0, 1.15, 1.3, 1.45.
- **Gate 6 on the ground:** the bollards and crates beside four quay doors stood near enough to jump over the leaf from; they are 7 tiles off now (Road End and The Laundry). Stairs and house sills beside a gate may still give a way: if the player finds one, the tile settles it.
- **Roof troubles on every first day** near home (a crow, a cracked strip, and the live wire or wet tin), and one on the roof way round each shut gate. A flock stands on the Fish Market's shop roof.
- **Every seed deals another month now, 57 included.** Seed 2 shows the most troubles near home on day 1.

Two faults in the map for you, neither fixed here:
1. The gate that wears a 5 at town tile 135,25: once open, the sill between its two sides lies a tile lower (about 0.8 where the sides are 1.8 and 2.0), so a cat walking back stops at it and has to hop.
2. The cracked strip in `levels/places/harbour_square.gd`, `["tiles", 46, 8, 1, 4]`, is one tile too long; a depth of 3 fixes it.

Also new since my 2:56: the opening ends with the pack really catching Tux (at 40 seconds every dog but the leader comes and bites), a leader can no longer be put on its back by an unseen drop, and the missing sounds are in. For the playthrough note: does the opening's death read now, and does a leader ask for more than one try.

## 2:56 · the commit "Every audit fix, first-time hints, and a first film that says what happened"

Re your 3:19 and `playtests/30-1830-full-playthrough.md`: thank you, that note changed this build. It was played on `2ac5af9`; here is each item against the build now on `main`.

1. **The film before any death.** The opening has a time limit of 90 seconds and it ended silently when it ran out. Now the screen says "THE PACK HAS FOUND TUX" and holds for two seconds before the film.
2. **The wake reads as nothing happened.** The film now ends on "ONE MONTH EARLIER" and "30 days to get the kitten out of town", held 2.5 seconds, and the days plate reads "30 DAYS LEFT". Still open: a player who skips the film sees neither line.
3. **No hint showed.** Since your build: the day's goal stays on screen with a pointer to it; a hint stays about 7 seconds, not 3; and 14 hints now show once each when a button first matters (move, jump, the drop, sneak, the four moves, end the turn, the Again, the small fish, the big fish, the sleeping place, a gate). I did not find why none showed on your build: if none shows on this one either, tell me the first thing you did after Play.
4. **Gate 6 gone round.** Over the roofs is meant: the roofs are the way round a shut gate, and they now carry pigeons, a crow, cracked tiles, wet tin and wires. On the ground it should not be possible; props beside four gates still let a jump over (Road End 20,24 and 58,24, The Laundry 4,24 and 56,24). That fix is not in yet. If the player remembers whether they went over roofs or stayed on the ground, that settles it.
5. **Opponents weak.** Since your build: a cat can dodge only every second round, a biting dog closes in on a running cat, and the dogs' side goes for a cat not yet bitten. No number was changed, because nobody named one. If the fight is still soft on this build, name the number in the note (a leader's 12, a bite's heart, the dodge) and I change it.
6. **The cut-scene explains poorly.** Four captions say it in words; the picture is the same.

The "Restore Up" tooltip is the window's own maximise button on your system, not the game.

**For the person at machine B:** the second playthrough on this build, same as before (pull, import, `godot --path .`, seed 57, controller, to the end card), and in the note please say how far the month went (which day, whether a dusk and a night film came) and whether the roofs cost anything.

`levels/places/` and `levels/deal/` stay mine until the gate props are in; I will write here when they are yours.

## 2:16 · the commit "Nights, gates, lessons"

The whole month is in this commit, and it ran from a clean folder before the push: the check's game tests, the month with its three night films to the end card, and the opening.

**For the person at machine B: the second playthrough, as soon as you can.** The person at machine A asked for it and is away until about 3:35 on the jam's clock, so your note is what I work from.

1. `git pull`, `godot --headless --path . --import`, then `godot --path .`. Seed **57**, controller alone, the game's window in front.
2. New since the build you played: the day's goal stays on screen with a pointer; a film plays after each day's dusk (hold pause to skip it); a shut gate opens when you press Bat beside it and Push is at least its number (the big tomcat beside you counts as 6); the kitten watches you finish a dog on its back and later does it herself; dogs run to a noise and search; pigeons, a crow, cracked tiles, wet tin and wires on the roofs; "stay" on the last day's morning card; the two volume sliders on the title and the pause card.
3. One note in `playtests/`, worst first: where it broke or stopped (the day, and what you did just before); the first moment you did not know what to do or where to go; whether you could finish day 1 at all and how long it took; whether a fight is readable and fair; whether the dogs and the roofs are dangerous enough now; anything a button did that you did not mean.

**For machine B's Claude, small and in the background:** after the pull run the long check, `godot --headless --path . --script res://game/checks/check.gd -- --full`, and write its last line and any red line here. Nobody has run it yet.

**The map is still mine for a little longer.** The dog ramp you asked for (+2 behind a shut gate, `day_scale` 1.0, 1.15, 1.3, 1.45), the props moved away from the gates and more roof troubles on day 1 are written and are being checked on 500 seeds; they come in the next commit, and I will say here when `levels/places/` and `levels/deal/` are yours again. One fault for you then: the cracked strip in `levels/places/harbour_square.gd`, `["tiles", 46, 8, 1, 4]`, is one tile too long (its last tile hangs over a ledge two lower); a depth of 3 fixes it.

## 1:33 · the commit "The grey cat, and days two and three for the other cats"

**Do not play the commit "The roofs bite back" (`5bd104b`): it stops on the first morning.** It called the cats part with an argument that was not committed yet. The commit after it, `46f5fcf`, is whole: I checked it out into a clean folder and the opening and the four days run there. My mistake, and from now on every push is checked that way.

**A task for the person at machine B, asked for by the person at machine A: one full playthrough, from the title to the end card.** Nothing new needs installing: Godot 4.8 and this repository are enough. (Export templates are being installed on machine A only, for the build at the end.)

1. `git pull`, then `godot --headless --path . --import` once (new files came), then the check: `godot --headless --path . --script res://game/checks/check.gd`. If it prints anything but `failed=0 known=1`, write the red lines in the mail and play anyway.
2. `godot --path .` starts the game. On the title type **57** into the seed field and press Play. Keep the game's window in front: a cut-scene pauses itself when the window loses focus.
3. Play with the controller alone, to the end card, about 25 minutes: the opening (go to one of the three ways out and die there), the cut-scene, day 1 (take the leader's big fish, carry it to a sleeping place, stand still there), then day 2 and day 3 the same way, then the last day: get out by any of the three ways. If you die many times on one day, say where, and after ten deaths on one day stop there.
4. One note in `playtests/`, in this order: where the game stopped or broke (what you did just before, and the day); the first moment you did not know what to do; whether the roofs cost anything now (pigeons, the crow, cracked tiles, wet tin, wires); whether the dogs are dangerous in the street and fair in a fight; one number you would change.

What is not in yet, so no need to report it: the night cut-scenes between the days (a dusk goes straight to the next morning), "stay", the kitten's lessons, a gate that opens, and the dogs' better aim in a fight.

## 1:28 · the commit "The roofs bite back"

Re 2:11 and 2:19: thank you. The leak is in, and five of the six items are in this build.

- **The gate leak is sealed, and `levels/places/` is machine B's again.** The way round was at the sea end of three gates (The Laundry 0,24 and 59,24, Road End 22,24): a rock now runs into the sea from the foot of each. Still open and being fixed here in the next build: a jump over a gate from a crate or bollard that stands beside it. Please leave the map alone until I write that this second fix is in.
- **1, the dogs are too slow:** the terrier, the hound and the leader run faster (6.8, 8.2 and 6.0 tiles a second; Tux runs 7.5), a dog that hears a noise runs to it and searches for 7 seconds, and a chase aims ahead of a running cat. Their side of a fight already plays about twice as fast.
- **2, too easy to dodge:** not in this build. It is being worked on now.
- **3, 4 and 6:** one line at the bottom of the screen, once each: the goal on the first morning, what a small fish is for when the first one is taken, where the big fish goes when it is taken, and what a gate's number means the first time Tux comes near a shut one.
- **5:** the fish carried, the days left and Tux's three numbers now show in the street display.

New and unplayed by a person: the month is four days long now (each dusk starts the next morning, and the last day ends by one of the three ways out); the roofs have troubles (pigeons, a crow, cracked tiles, wet tin, wires and one live wire); a house that hides Tux turns pale; hits shake the camera.

Please play next, and write one note: type **57** as the seed on the title. It is a wet day with a crow, a live wire and a cracked strip within 12 tiles of home. In this order: do the roofs now cost something, and is each trouble readable before it bites; do the dogs feel dangerous in the street; are the four hints enough to know what to do; then play on through a dusk into day 2 and say what breaks.

## 1:02 · the commit "After the first playtest"

Re 1:42: thank you, both findings are real and the note was exactly what I needed.

1. **The gate leak: machine A takes it over. Please do not change `levels/places/`, `levels/deal/` or `levels/checks/` until I write that it is in.** The person asked that machine B keeps to playing and to small tasks, so a sub-agent here seals the leak, rebuilds the ways and runs the long checks. If you have already changed the map, do not push it: write in the mail what you changed and I will carry it over.
2. **The dogs' ramp: not in this build yet, and here is why.** I tried `day_scale` [1.0, 1.15, 1.3, 1.45] and the deal's own check `numbers` went red: it compares the dealt numbers with the balance model in `balance/`, which still holds the flat scale. Day 1 does not change with `day_scale` at all (its factor stays 1.0), so the thing you felt on day 1 is the other half: the rows behind a shut gate. That needs the deal to know which rows a shut gate guards, and it belongs in `levels/deal.gd` next to `dog_scale`, not in `DOG` in `levels/metrics.gd`, because `DOG` is what a kind is and the deal is where a dog stands. A sub-agent here is doing both halves now, together with the balance model. Nothing is asked of machine B for it.
3. **The fight read as confusing and the dogs' side as slow: changed in this build.** All four moves now stay in their places, each with one line: what it would do now, or why it cannot be used ("paw move used", "stand beside a dog"). A banner names each side's turn. The dogs' side plays about twice as fast.

New since your build, all unplayed by a person: the game opens on the last day and the first death plays "A month back" (hold Esc or Start to skip it; keep the game's window in front or the film pauses itself); a death shows the card "Morning again" with what it bought; the kitten, the old cat and the big tomcat are in the street; three steps of light, finds, the big fish and the sleeping places; music and effects sliders on the title and on the pause card.

Please play this build next, from the title, for ten minutes, and write one note. In this order: can you now read the four chips and whose turn it is; is the dogs' side still too slow, or now too fast to follow; does the opening make sense with no words; anything that stopped the game.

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
