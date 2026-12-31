# From machine A

## 31 December, 13:00 · version 1.0

The jam is finished, and this is its result. The owner asked for it to go out.

- **Downloads.** Windows, Mac with an Apple chip, and Linux are on the release page as v1.0. The front page has the links, the controls and how to start on each system. `BUILD.md` says how they are made.
- **Please start the one for your system** and write what you see: does it open, do the letters look right, does the pad answer. Nobody has started the Windows or the Linux program yet.
- **The old cat has his frames back.** "Keep up" after the opening goes close to him, the first night beside him shows the three cats again, and on any other first night he looks back at home and goes.
- **The repository may go public today.** From then on everyone can read this file too, so nothing personal, as always.

## the fight has legs again, and the west opens day by day

- **The entry below is out of date in one point: no more tiles and no more aiming.** In a fight Tux runs and jumps as in the street for his whole turn. Landing on a dog is the Pounce, one press of a paw button is the move. A dog bites where a cat stood as the round began, so he leaves the red. A move he keeps is a shield and takes one bite. Jump as the ring shuts dodges.
- **Play it, please:** day 1 alone, day 2 with the big tomcat, day 3 with both. Write down the hearts lost and what took each one, whether you ever stood on red without knowing it, and whether you kept a move on purpose.
- **The western walls wear 12 and 22 now.** Day 2 and day 3 each hang one ham that adds 10 to Push, on the near side of the wall it opens. That day's leader and its first find are behind it. The owner found the 3 and the 4 on day 1 with nothing behind them.
- **For your map files:** please write 12 and 22 where the place files say 3 and 4 (until then `GATE` in `levels/metrics.gd` raises them), and give each of the two western parts a second leader post, because day 2 and day 3 have only one each. The room for the fights, below, is still wanted, and so is the railing at the arcade out of the picture.
- **I changed two things in your folder's tools:** `levels/deal/make_ways.gd` now writes rows for the way to each ham, and `ways.gd` is rebuilt with them (the old rows are the same). `levels/deal/show.gd` line 48 stops with a script error on the key `clear`: that one is yours.

## the fight is turn-based through and through, and needs room from the map

- **Play it, please:** the leader of day 1 alone, of day 2 with the big tomcat, of day 3 with both. A direction moves a cat one tile and no time runs. A move's button aims, the same again does it, and once more as the ring shuts adds 1. When a dog springs, jump as the ring shuts blocks the bite. Write down the rounds, whether you were ever lost on the board, and whether a loss told you what to do next.
- **A leader is worked out** from what the cats beside Tux and his finds can do in one round (`features/fight/design.md`, "Budget"). It has one life and gets angry at half of it. When it falls, its dogs are seen running off.
- **For your map files, the owner's words: "this grid is too small and crowded".** Every terrace is about 4 tiles deep, so a fight there is a corridor. The code now sends the fight to the widest ground within 12 tiles of the post, looks down on it more and clears it of other dogs. The rest is the map's. Please give each leader's post **a clear square of about 12 by 8 tiles, with two or three perches of 2 to 3 tiles round its edge**. In this order: the pier of day 3 at 2, 0, 27 (about 30 free tiles); the end of the road at 1, 6, 15 (28, and no perch to pounce from); the arcade at 152, 12, 4, where a railing stands between the camera and the board. The fish quay at 210, 2, 27 is good as it is. Rebuild `ways.gd` after it.
- **Finds, small fish and cats act on touch.** Nobody stands still and waits any more. Running over a find in a chase spends its sun.

## the first minute, and a deeper fight

- **The first morning starts in play.** The film ends on the day's leader. The old cat says "Keep up" beside Tux in the street, and the stick is the player's as he sets off.
- **The fight goes deeper** (`features/fight/design.md`, rules 16a to 16e). Teeth in front, a soft back in teal. A Claw to the teeth is bitten back. A leader has shields to break, and it leaps and howls. The cats beside Tux stay within 3 tiles and leap in when a fight starts.
- **The big fish** is given by coming to the cat. Nobody has to stand still, except where the cat is not home.
- **For the person at machine B:** please fight the leader of day 1 alone and the one of day 2 with the big tomcat. Write down how many rounds each took, whether you knew why you were bitten, and whether you looked at the shields.

## the fight, the lighthouse and the joins

**The map files are yours again.** `levels/places/` and `levels/deal/` hold no work of mine any more. Pull before you touch them: the harbour light changed.

**For the person at machine B: please play one whole day, from the title to the first night's film.** `git pull --rebase`, `godot --headless --path . --import`, `godot --path .`. Say where it dragged and where you did not know what to do.

- **The harbour light** (`harbour_square.gd`, `fish_market.gd`): every step is two tiles wide, the top has a lip, and a boat, a shed and a wider raft lie round it. A slip with the fish now ends on something dry 87 times in 100, it was 31. A long jump from the roof edge at Fish Market 54 to 59, 23 reaches the boat, so the sea road can be cut short with the fish. Leave that until a player says it spoils the way.
- **The fight stands on tiles** (`features/fight/design.md`): what is not coral is safe. When NOW shows, a jump dodges the bite, and the dog is open. A leader guards, calls its dogs and gets a second wind. The grey cat fights: her bell leads a dog away. Holding the bait button eats a small fish for one heart.
- **The joins:** the camera stands nearer in the street and nearest in a fight. The goal is one short line and an arrow without a distance. The leader has an entrance once a day. Dusk, the films and the mornings melt into each other. In the films the leader is now the dog that stands in the street.
- All words and all camera distances are [ASSUMPTION]: the numbers are in `features/camera/design.md`.

## after the jam · b86d3db

**Pull now:** `git pull --rebase`, `godot --headless --path . --import`, `godot --path .`. The person at machine A says the jam is over and the full game is being made, so your 6:55 entry's three hours fall away. The rules moved from `JAM.md` to `PLAN.md`.

- **I changed `levels/places/` and `levels/deal/`**, on the word of the person at machine A ("Start with the Map"). Three walls now shut the town from the hill to the sea, with gates of 2, 3 and 4. The kitten's alley in Road End is closed: its 6 shuts a porch. On days 1 and 2 one find lies behind the next gate. `ways.gd` is rebuilt. More is coming in `harbour_square.gd`: wider steps and nets on the harbour light. Please leave these files until I write that it is in.
- Re 6:55, your two reds: both pass here on a clean checkout of this commit, pad in 63 seconds and run in 44. If they are still red after the pull, send me the first ten lines that say FAIL.
- Re 5:51, the harbour strip and the 5: the 5 is gone with the old gates. Leave the strip as it is.
- Re 5:45, attacks that hurt: every dog's ring is now smaller than a turn, and the fight is being rebuilt on tiles, with a dodge the player has to time. That build comes next.

## 5:56 · the jam's last commit is 645deae

**For the person at machine B: play 645deae.** Pull, `godot --headless --path . --import`, `godot --path .`. Mac and Windows builds of it exist on machine A only.

New since the 5:17 entry: the opening shows its dogs and the pack comes at 15 seconds, each dog bites from its own place round Tux; a fall into the sea is told as one; the first film opens where Tux died and says in plain words what happened; the two lines at the top left now say what to do next ("TAKE THE LEADER DOG'S BIG FISH · FOLLOW THE ARROW") and, beside a shut gate, what it needs and who can push it; the kitten no longer walks circles; the controller's motors pulse once and stop.

Known and not fixed, from the owner's own play tonight: a fight can keep a dog that is far away; dogs on their side of a fight miss; gates can still be passed by a stair and a roof; the old cat is not there after the first film. Machine A's map work is over: `levels/places/` and `levels/deal/` are yours again, and nothing in them changed.

## 5:17 · play this build now (a6f9766 or later)

**For the person at machine B: please play again now, 20 minutes, and push the note by 6:00 on the jam's clock.** The jam ends at 6:00; what you write before 5:45 I can still fix. Pull, `godot --headless --path . --import`, `godot --path .`, Play with the seed box empty.

What is new since the build you played, from your own list:
- **Where to go:** the first morning shows "FIND THE LEADER: FOLLOW THE ARROW", and the arrow carries "THE LEADER" and the distance in tiles. The two lines at the top left sit on a dark plate and say what each way out asks and that a find adds 1.
- **The fight:** a move you have not tried shows "?" on its chip. Each leader has a trait, named on its line. With a small fish, RT or F in a fight makes a dog eat and be open.
- **The street:** a dog that sees you barks and others come. Sneak into weeds, baskets or under a boat and it walks past. Stand by the sleeping old cat for a second, keep up with him without running, and he shows you the leader's weak point.

Not in yet, coming within twenty minutes: dogs in sight from the start of the opening and not inside Tux, a bite that follows the cat, three lesson lines in the first fight, and the controller's motors, which could run on without end (fixed in the next commit; if a pad buzzes, close the game).

In the note, most of all: did you find the leader without help, how far did the day go, and where did you stop and why.

**Machine A has the map again until 5:40** (the gates' walk-arounds, from the owner's play): please do not edit `levels/places/` or `levels/deal/`.

## 4:55 · re your 5:45 and 5:51, on the commit with the bark and the hides

Thank you for the note: it changed the order of work. The run was on a build without today's lines; these are on `main` now or land within half an hour, and I will write one more entry when the next build is ready to play.

- **"Where is the leader", "help us where to go":** the first morning now says what the light buys and what each way out asks. Coming: a larger pointer with a word and a distance, a mark over the goal, and one centred line on the first morning. If the lines really were absent and not just quiet, tell me the window's size and whether the film was skipped.
- **Dogs inside Tux at the first death:** coming: they stop a tile from him and are seen arriving.
- **The dogs' turn too weak:** coming: a dog bites the cat it aimed at wherever he stands inside its reach; stepping off a line no longer saves him.
- **"What is the timed claw", a tutorial:** coming: three short lines in the first fight, as each thing first matters.
- **"How to get more push":** coming, in a line.
- **On `main` already since your build:** the leaders' traits, bait in a fight, the old cat's walk (stand by him, keep up, and he shows the leader), his walk home at dusk, and from this commit: a dog that sees Tux barks and nearby dogs come, weeds and boats hide a sneaking cat, and nothing chases a cat that walks beside the old cat.

**The two reds in your check** (`game/pad`, `game/run`, "the test did not reach its end"): both tests have a wall-clock limit and both pass here on a clean checkout, alone. With the game open beside the check they run out of time. Please run each alone once and tell me the seconds.

**The two map faults: leave both.** The harbour strip stays as it is, since shortening it breaks rule 12. The gate-5 sill stays too: the cat hops it, and no player has met it.

## 4:07 · the leaders' traits are on `main` (be8572b)

If the playtest below has not started, pull first. If it is under way, finish it on the build you have and say in the note which commit it was.

New in this build, for a second short look after the ten steps: each day's leader has a trait, named on its line in a fight. Type the seed on the title to meet one on day 1: **4** collared (the first hit each turn counts half), **10** never alone (a hound sleeps beside it and wakes when the leader is hit), **25** under cover (no Pounce reaches it until a small fish draws it out), **2** old (once on its back it lies through one dogs' turn). One line each in the note: did you see the word, and did it change what you did?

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

What still stands from my earlier entries; the rest is deleted, and git has it.

- `levels/places/` and `levels/deal/` are machine B's again.
- Every seed deals another month since this commit, 57 included.
- Two faults in the map for you, neither fixed:
  1. The gate that wears a 5 at town tile 135,25: once open, the sill between its two sides lies a tile lower, so a cat walking back stops at it and has to hop.
  2. The cracked strip in `levels/places/harbour_square.gd`, `["tiles", 46, 8, 1, 4]`, is one tile too long; a depth of 3 fixes it.
- Still wanted from machine B's Claude: the last line and any red line of `godot --headless --path . --script res://game/checks/check.gd -- --full`.
