# The jam plan

The jam is over, and [version 1.0](https://github.com/InnaBerezhna/fish-street/releases/tag/v1.0) is its result. This file is history and is not kept up to date: the rules that still apply are in `PLAN.md` and `AGENTS.md`.

How to get from this repository to a finished game in the time of the jam, with two people on two machines. The owner fills the blanks, and everyone logs cuts at the bottom.

The aim, in the owner's words: "the game jam must result in a ready game". So the plan is built from three versions of done. Each one is a whole game, and each later one is the same game with more of the design in it. Work never starts on the next one before the one before is playable from start to end.

## The jam

| | |
|---|---|
| Length | One day, four hours, on 30 December 2026. The owner said so on the day. |
| Start and end | 15:11 to 19:11 on machine A's clock. Feature freeze at 18:23, `jam-final` at 18:56. |
| People and machines | Two. Machine A does the deep work with Claude Code. Machine B works with a smaller local model, tunes, and plays. |
| Where the game is shown | [ASSUMPTION] for the owner to approve or change: run from Godot on machine A. A build other people can start needs Godot's export templates, and they are not installed. |
| Done means | A person who has never seen the game starts it, plays it to an ending without help, and can start it again. |

## The game in one sentence

You drop on dogs from the roofs to get a kitten out of town, while each night you keep one cat and lose the others.

## What is already made, and what the jam builds

The night before the jam, the parts that take time and are not the game itself were made and checked: how everything looks, the town, the month's deal, the sounds, the cut-scene player and the story's scripts. They are kits. A kit draws, deals or plays what it is asked to, and it has no game in it. The jam builds the game on top of the kits. Nothing in a kit has to be made again to finish the game. One kit needs additions, the cut-scene player, and its row says which. Change a kit only when play asks for it.

| Already made | Where | The game calls it like this | What the jam adds |
|---|---|---|---|
| Every cat, dog and bird with all its states, and the big fish | `look/animals/` | `Animal.make("tux")` as a child of the body. It runs, jumps and lands by watching that body. `animal.feel.state = "sneak"` sets a lasting state, `animal.feel.act("claw")` plays one action, and `animal.crouch()` goes at the press of a jump | The cat's controller and the dogs' minds, which decide the state |
| Springs, soft bodies and the look-ahead that make an animal feel alive | `look/anim/` | Part of every animal already. Give each animal a ray once (`animal.feel.ray`, see `look/anim/README.md`), or it does not brace before a landing | Tuning by eye |
| Things built from stacked slices: crates, pots, barrels, the tin | `look/stack/` | `Stack.make("crate")`. A fixed one wears two straps (`{"strapped": true}`), a loose one wears none | The loose bodies, and what happens when one is pushed or batted |
| Houses, roofs, awnings, gates, lamps: the town's dress | `look/town/` | `Dress.place("laundry", seed)` | Nothing. It follows the level data |
| The town as data: four places, the ways through them, the checks | `levels/`, `docs/levels/README.md` | `town.load_places()` | Tuning from play, on machine B |
| Solid ground for the whole town | `levels/collide/` | `Collide.build(town, self)` | The cat's body stands on it |
| The month: one seed deals the opening, three days and the last day | `levels/deal.gd`, `docs/levels/deal.md` | `Deal.month(seed, town)`, then `Deal.apply(town, month.stages[1])` | The day reads its stage, and a death writes its fact into the month |
| The interface for the street, the fight and the cards, with prompts for keys or a pad | `look/ui/` | `Hud.Town.new()`, `Fight.Hud.new()` | The game feeds it its numbers |
| Marks on the ground, five ready effects, and the flat outline of an animal behind a wall | `look/marks/`, `look/fx/` | `Fx.land(parent, where, height)`, `Fx.hit`, `Fx.hurt`, `Fx.pick`, `Fx.splash`; `Ghost.on(animal)`; the marks are in `look/marks/README.md` | When each one shows |
| Sound effects made in code and eight music loops on one tune | `sound/` | `Sound.play("land_dog", where, 4)`, `Music.set_state("fight")`; `sound/cutscene_link.gd` plays a cut-scene's sounds | One call per event, judged by ear |
| The cut-scene player, with the first cut-scene as data | `cutscene/` | `director.play(scene, month, world)`, and it sends `finished` | Scripts 02 to 06 turned into data files. They need about ten things the director cannot do yet, such as a cat lying against another, a head that turns, and a gate that swings: the list is in `cutscene/README.md`. The game also writes one small `world.gd` that hands the director its own cats, marks and camera, as `cutscene/demo/` does |
| The scripts of all six cut-scenes | `docs/cutscenes/` | | |
| A model that plays whole months, and what it found | `balance/`, `docs/balance.md` | | The numbers to watch in the first playtests |
| A showroom that loads every kit in one scene, a town walk, and the first cut-scene on the dressed town | `sampler/` | See "Running things" in the README | Nothing. It proves the kits work together. It is not the game, so do not grow it into the game |

The short names in the third column are constants, and a script gets each with one `preload` line: `Animal` is `res://look/animals/animal.gd`, `Stack` is `res://look/stack/stack.gd`, `Dress` is `res://look/town/dress.gd`, `Ghost` is `res://look/town/ghost.gd`, `Fx` is `res://look/fx/fx.gd`, `Hud` is `res://look/ui/hud.gd`, `Fight` is `res://look/ui/fight.gd`, `Collide` is `res://levels/collide/collide.gd`, `Deal` is `res://levels/deal.gd`, and `town` is `preload("res://levels/town.gd").new()`. `Sound` and `Music` are autoloads and need no line. `sampler/sampler.gd` shows all of them working in one scene.

**What the jam builds, in this order.** Each line is a part of the game that no kit holds.

1. The cat: movement that feels right, with the kit's Tux on the town's solid ground. The town walk shows how the two join. The movement itself is written fresh from the movement note.
2. Landing on a dog, and the fight, from the fight note.
3. The dogs' minds: what they see and hear, their rounds, the pack.
4. The day: the steps of light, the big fish, the way home, dusk.
5. Death and the return: the receipt, and the facts that stay true for the month.
6. The month: the deal, three days, the nights and what they give, the last day and the three ways out.
7. The cut-scenes between the days.
8. Sound on every event, and the large feel tier.

**How a cut-scene gets into the game.** A cut-scene here is a list of beats, kept as data. It is not a video file. At the end of a day the game hands the director the scene's data and the month's facts. The director moves the game's own cats and the game's own camera in the game's own town, and when it sends `finished` the game gives the controls back. The first one is made and plays after the opening death. The director draws its own bars, spoken lines and days-left words, and it reads pause and skip itself. `look/ui/cutscene.gd` draws the same things as a separate layer, for a screen the director does not run; never show both at once. For the other five, the scripts are written, and each becomes a data file in `cutscene/scenes/` in the format that `cutscene/README.md` explains. Any film file in a report is only a recording for review.

## Three versions of done

| | What it is | Notes it carries out | Tag |
|---|---|---|---|
| **Ship 1: one day** | The opening death, the cut-scene "A month back", and the first day whole: movement, landing on dogs, the fight with Tux and the big tomcat, three steps of light, one find, the old cat's round, the leader and the big fish, the way home to a sleeping place, deaths that write receipts, the dusk frame, an end card, restart. | movement, fight, dogs (terrier, hound, leader), the-day, part of town, feel (small and medium), interface | `ship-1` |
| **Ship 2: the month** | Three days and three dusks, the cut-scenes between them, the nights and what they give, the finds and the three numbers, the kitten's lessons, the seed, and the last day with its three ways out and "stay". Until ship 3, "stay" ends on its card alone. | dusk-and-bonds, cutscenes, build, regression-and-seed, the-end, cats (all five), the rest of town | `ship-2` |
| **Ship 3: the finish** | Sound and music, the large feel tier, the look polished to the bar, the mark, the leader's traits, the day without you (the cut-scene that plays after "stay"), tuning from play. | sound, look, feel, quality bar | `ship-final` |

Ship 1 is the design's milestones M1 and M2. Ship 2 is M3 and the rules of M4. Ship 3 is the rest of M4.

## The clock

The jam is four hours long. [ASSUMPTION] for the owner to approve or change: in four hours the ready game is Ship 1, one whole day with its opening, its end card and a restart. Ship 2 starts in the jam only if Ship 1 is tagged with time left. The rest of Ship 2 and Ship 3 are built after the jam from the same notes, in the same order.

Times count from the start of the jam.

| Block | Machine A builds | Machine B does | The block ends when |
|---|---|---|---|
| 0:00 to 1:00 | The toy: Tux moves, lands on a terrier, the street freezes, the four-move fight works against a terrier and a hound, death restarts. The town's solid ground and the look kit's animals, both already made. One check command. | Sets up, runs the checks, plays every build A pushes. Writes the first playtest notes. | Both have played a fight and said whether it is fun. **If it is not fun, nothing else is built until it is.** |
| 1:00 to 2:00 | A day: the lower town from the level data and the deal, the three steps of light, a find, the big tomcat's act, the leader and the fish, the pack, the way home. | Places and tunes the first day's dogs, finds and hazards in the level data. Plays. | The first day can be won and lost. |
| 2:00 to 2:45 | The opening death and its cut-scene, which is already made, receipts, the dusk frame, the title and the end card. Sound and music from the kit's two autoloads, where one line does it. Then only fixes. | Plays the whole of Ship 1 twice from a cold start. | **Ship 1 is tagged**, and it has been played from start to end on both machines. |
| 2:45 to 3:12 | Only if Ship 1 is tagged: day two from the deal, with one dusk and its night. If Ship 1 is not tagged, this block is spent on Ship 1. | Plays, and reports only what blocks an ending. | Day two can be reached and the game still ends, or the slice is taken out again. |
| 3:12 to 4:00, the last fifth | **Feature freeze.** Only crashes, dead ends and unfair deaths. A build, if one is wanted. | Plays from a cold start and reports only what blocks an ending. | **`jam-final` is tagged** at 3:45, on the newest commit that plays from a cold start. `ship-final` stays for a finished Ship 3. |

Rules of the clock:

- The last fifth of the time is for finishing. Nothing new starts in it.
- At the end of every block, `main` runs from a cold start. If it does not, the next block starts by fixing that.
- If a block ends late, cut from the list below before starting the next block, and log the cut.

## What to cut, in this order

Cut from the top. Each cut leaves the game whole.

1. Beats of rank 3 in the cut-scenes, then beats of rank 2. Every cut-scene keeps its rank 1 beats.
2. The chance reading on the return screen. Keep the receipts.
3. Conditional finds. Every find always counts.
4. The leader's traits, except "Under cover" and "Never alone".
5. The live wire and the wet roof.
6. The bulldog, then the whippet.
7. The tap. The old cat's night then shows every dog's marks for the month.
8. Music states other than morning and fight.
9. The mark of the month. The ways out keep their numbers.
10. The grey cat's turn in fights. She still walks with Tux, gives her gap, and leaves.
11. The upper town. The month is played in the lower town.

Never cut: landing on a dog as the hit; weak point, on its back and "again"; a death that returns to the morning and writes something; three dusks that each go to one cat; the cut-scenes between the days; the three ways out; "stay".

## Two machines

**Who owns what.** Each folder has one owner, and only the owner's machine changes it. This is what keeps two machines from breaking each other's work.

| Machine A | Machine B |
|---|---|
| The game's code and scenes: movement, the fight, dogs, cats, the day, the month, the interface, the look, sound playback | The level data (where dogs, finds, hazards and small things stand each day), the data tables (the twelve finds, the dog kinds, the sound recipes, the hints and the cats' words), the playtest notes, the music files |

The real folders, written at the start of the jam:

| Machine A | Machine B |
|---|---|
| `game/`, all of it | `levels/places/` |
| `look/`, `cutscene/`, `sampler/`, `balance/` | `levels/deal/`, with a rebuilt `ways.gd` in the same commit as each map change |
| `sound/`, except `sound/music/` | `sound/music/` |
| The code in `levels/`: `town.gd`, `loader.gd`, `nav.gd`, `deal.gd`, `metrics.gd`, `collide/`, `checks/` | `data/`: the tables of finds, hints and the cats' words, one file each, made when the game first reads them |
| `project.godot` (the main session only), `README.md`, `AGENTS.md`, `JAM.md`, `features/`, `docs/` | `playtests/`, and the cut log's rows in this file for cuts B asks for |

[ASSUMPTION] The dog kinds stay where the kits put them, in `DOG` in `levels/metrics.gd`, which is machine A's file. Machine B asks for a change to one of those numbers in a playtest note, under "One number I would change", and machine A makes it in the next beat.

Inside `game/`, one folder for each part, and each sub-agent works in one folder only:

| Folder | What it holds | Who writes it |
|---|---|---|
| `game/main.tscn`, `game/main.gd`, `game/input.gd` | The main scene: it builds the dealt town, starts the street and the fight, and restarts a morning. The input actions, added in code | The main session |
| `game/cat/` | Tux's body and movement | The main session |
| `game/fight/` | The fight's flow: the freeze, whose turn, the chips, the camera | The main session |
| `game/rules/` | The fight's rules as plain code, with a test | A sub-agent on Opus |
| `game/dogs/` | The dogs' minds: sight, smell, hearing, rounds, the pack | A sub-agent on Opus |
| `game/checks/` | The one check command | A sub-agent on Sonnet |
| `game/day/`, `game/month/`, `game/screens/` | The steps of light and the fish; receipts and the deal; the title and the cards. Made in the second and third blocks | Named when the block starts |
| `game/bonds/` | Whose nights the dusks were and what they give, as plain code | A sub-agent |
| `game/build/` | The three finds, the three numbers and catnip, as plain code | A sub-agent |
| `game/camera/` | A house that hides a cat turns pale | A sub-agent |
| `game/cats/` | The kitten, the big tomcat, the old cat and the grey cat in the street | A sub-agent |
| `game/end/` | The three ways out and the dusk frame | A sub-agent |
| `game/feel/` | Shake, hit-stop and number pops | A sub-agent |
| `game/gates/` | The day's shut gates and what a paw does to them | A sub-agent |
| `game/hazards/` | The troubles of the roofs | A sub-agent |
| `game/run/` | A test that plays the month in the main scene by each way out | A sub-agent |
| `game/stay/` | How the month was played, and the day without you | A sub-agent |
| `game/things/` | The loose things and Bat | A sub-agent |

A test of the game is a file named `selftest.gd` in its part's folder. The check command finds every one.

**Git.**

- Everyone works on `main` and pushes small commits often. Run `git pull --rebase` before every push.
- A conflict in a file you do not own means the ownership rule was broken. Stop and tell the owner of the file.
- Before every push, run the one check command. A push that breaks the check is fixed before anything else.
- Tag the three ships.

**The beat.** Work in beats of 20 to 30 minutes, two or three to each block of the clock. Every beat is the same loop:

1. Machine A builds one slice and pushes it.
2. Machine B pulls, plays for five to ten minutes, and writes one new file in `playtests/`: what was tried, where it got stuck, what felt bad, what felt great, and one number to change.
3. Machine A reads the newest playtest note first and fixes its top two points before starting the next slice.

Claude cannot hear sound, cannot feel a controller, and cannot tell whether a jump is fun. The two people are the only judges of feel, sound and fun, and the playtest notes are how that judgement reaches the code.

## Which model does what

A wrong fight that looks right costs more jam time than slow typing. So the strongest model does the work where feel and rules meet, and smaller models do work that is narrow and can be checked by a command.

| Work | Who | Why |
|---|---|---|
| The skeleton, movement, the fight's flow, the camera, joining everything, every merge, every review | The strongest Claude model, in the main session on machine A, doing the work itself | These need the whole design in one head. Handing them to a sub-agent loses the detail that makes them feel right. |
| A system with real logic and a clear note: the fight's rules as plain code with tests, dog senses and rounds, the seed and the deal, the kitten and followers, receipts | A sub-agent on the next model down (Opus), one at a time per folder, with a written brief and a check command | Self-contained, testable without a screen, and worth doing carefully. |
| Narrow and mechanical work: data tables from the notes, menu screens from the interface note, sound recipes, tests for code that exists, syncing notes to code | Sub-agents on the fast model (Sonnet), several at once | Fully specified by a file that already exists, quick, and cheap to redo. |
| Level tuning, data entry, sound tuning by ear, hints, playing | Machine B with its local model | Small files, a check that says pass or fail, and a person's ear and hands. |

What the Claude Code documentation says, read on 30 December 2026: Opus is "the recommended starting point for most coding and other complex, multi-step work", Sonnet "suits lighter, well-scoped tasks", Haiku is for simple tasks, and Fable is for "your hardest and longest-running tasks" and is never a default, so it has to be chosen by hand. A sub-agent runs on the model of the session that starts it unless its definition or the call names another: the `model` field takes `sonnet`, `opus`, `haiku`, `fable`, a full model name or `inherit`. The table above follows that.

This split is a judgement, and nobody has measured it on this game. A four-hour jam has no time to compare models, so start with this split. The first time a brief comes back wrong, move that kind of work up one model.

Rules for sub-agents:

- At most three code-writing sub-agents at once, each in its own folder. Two agents in one folder cost more than they save.
- Every brief names the files the agent owns, the files it must not touch, and the command that proves it is done.
- A sub-agent's report is a claim. The main session runs the check and plays the result before it merges.
- A sub-agent that works for a long time does not read new messages until it stops. Tell it in the brief to stop and report at named points, and keep each job under about half an hour.

## Prompts

Copy, fill the square brackets, paste.

### Machine A: the first prompt of the jam

This one prompt starts the whole build and keeps it going. The main session leads, sub-agents build beside it, and every beat ends with a push that machine B can play.

```
The jam starts now, at [time]. It is four hours long. You are the lead on machine A.
Read JAM.md in full, "First version" in PRODUCT.md, design.md and story.md, then the notes for movement, fight, dogs, cats and the-day in features/.
We are building Ship 1 from JAM.md, block by block on its clock. AGENTS.md holds the rules: build on the kits, take every number from the notes, and main runs from a cold start after every commit.

First, in ten minutes or less and before any game code:
1. Write the folder layout and the two ownership columns into JAM.md.
2. Set the main scene and write the check command as AGENTS.md describes it. Add both to README.md and AGENTS.md.
3. Tell me in ten lines what this block builds, what I will be able to play at the end of it, and which sub-agents you start: each with its model, its folder and its check.

How to work:
- You write movement, the fight's flow, the camera and every merge yourself.
- Everything else that has a clear note goes to sub-agents, as "Which model does what" in JAM.md says: opus for a system with rules and tests, sonnet for narrow work. Start them in the background, so they work while you build. At most three that write code at once, each in its own folder, each with the brief from JAM.md and a check command, each job under half an hour.
- A sub-agent's report is a claim. Run its check and play its part before you merge it.
- A first wave that fits the first block: the fight's rules as plain code with tests (opus), what the dogs see and hear and their rounds (opus), the check command (sonnet). Change the split if you see a better one.

The loop, in beats of 20 to 30 minutes:
1. Pull. Read the newest file in playtests/ and fix its top two points.
2. Build the smallest next slice of the current block, and merge what the sub-agents finished.
3. Run the check, start the game through the Godot MCP, play the new part and look at a screenshot.
4. Sync the notes whose numbers changed. Commit and push.
5. Give me five lines: the time on the jam's clock, what is new, what to press to try it, what you did not check, and what you would cut if we are late.
Then start the next beat without waiting for me.

Stop and wait for me only for these:
- The end of the first block. Both of us play a fight and say whether it is fun. If it is not, nothing else is built until it is.
- A cut. Name the next one from the cut list in JAM.md and wait for my yes.
- A gap in a note, or two notes that disagree.
- Anything under "Ask first" in AGENTS.md.
At the end of every block, do what "Both machines: the end of a block" in JAM.md says.
```

### Machine A: every beat

The first prompt runs this loop without being asked. Paste this one to steer a single beat by hand, or to start again after the session stopped.

```
Beat [number]. Pull main. Read the newest file in playtests/.
1. List its points, most harmful to play first. Fix the top two. Say which you are leaving and why.
2. Then build the next slice of the current ship in JAM.md: [name the slice, or "you choose the smallest next slice and say why"].
3. Before pushing: run the check, start the game, play the new part through the Godot MCP, look at a screenshot.
4. Sync the feature note for anything whose numbers changed, and run the notes checker.
5. Commit, push, and give me five lines: what is new, what to press to try it, what you did not check, what you would cut if we are late.
```

### Machine A: a brief for a sub-agent

```
Goal: [one sentence: what exists when you are done].
Read: [the one or two notes that specify it]. Take every number from them.
You own: [folder]. Do not change any file outside it. Do not change project.godot.
Godot 4.8, GDScript only. No new addons.
Done when: [command] exits without an error line. Write a headless test that would fail if the main rule were broken.
Report in under 200 words: what you built, the test's output, anything in the note you could not carry out, anything you guessed.
```

### Machine A: checking work that came from machine B or from a sub-agent

```
Pull main. Look at what changed since [commit or tag] in [folder].
Run the check. Start the game and play the changed part.
Tell me: does it do what the note says, does anything else break, and is it better to play than before.
If it is good, say so in one line. If not, give at most three concrete changes, each with the file and the number or line.
```

### Machine B: one task for the local model

A smaller model does best with one file, one goal and one check. Keep each task this small.

```
You are working in a Godot 4.8 project. GDScript only.
Read only these files: [the note], [the file to change].
Task: [one change, in one sentence].
Change only this file: [path]. Do not create other files.
When you are done, run: [the check command]. If it prints an error line, fix it and run again.
If it still fails after two tries, stop and write what failed.
Then tell me in three lines what you changed.
```

Tasks that suit machine B, each as its own prompt:

- Place the dogs of day [1, 2, 3] in the level data so that the first fight can be won from a box and the second needs a weak point. Check with the level checks, then play it.
- Write the twelve finds as data: a name, a mark (Hit, Leap or Push), where it can lie, and for four of them a condition.
- Move the three finds of day [number] so that each one asks for a different skill: one high, one behind dogs, one behind a gate.
- Tune one sound recipe by ear: change its numbers, listen, repeat until it fits the event.
- Write the hints: one short line for each thing the player meets for the first time.

### Machine B: the playtest note

One new file for each session, named `playtests/[day]-[time]-[name].md`. Short is fine.

```
Build: [commit or tag]. Seed: [number]. Minutes played: [number]. Controller or keys.
What I tried:
Where I got stuck or died without knowing why:
What felt bad (and the moment it happened):
What felt great:
One number I would change, and to what:
Did I want to play again? Why?
```

### Both machines: the end of a block

```
The block is over. Do not start anything new.
1. Run the check and start the game from a cold start. Play from the title to an ending, or as far as the game goes.
2. List what is broken, and fix only crashes and dead ends.
3. Compare where we are with the clock in JAM.md. If we are late, name the next cut from the cut list and wait for my yes.
4. Sync the notes, run the notes checker, commit, push, and tag if this block ends a ship.
```

### Machine A: the last fifth

```
Feature freeze. From now on change only what stops a player from reaching an ending: crashes, dead ends, a death the player could not have seen coming.
Play a whole month from a cold start on seed [number], then on two more seeds. After each, list what blocked or confused, and fix in order of harm.
Do not add, rename or restructure anything. When three months in a row reach an ending without help, tag ship-final. In the four-hour jam the same test is three plays of the newest ship in a row, and the tag is jam-final.
```

## Before the first hour

- [ ] Godot 4.8 is on both machines, and the project opens in the editor on both.
- [ ] Both machines have cloned the repository and can push.
- [ ] A controller is plugged in on the machine that plays.
- [ ] The look gallery, the showroom and the town walk start on both machines (the commands are in the README).
- [ ] If a build for other people is wanted: Godot's export templates are installed, and one export has been made and started once.
- [ ] Music: eight loops on one tune are already in `sound/music/`. Start the music tool on the machine that has it only if a new tune is wanted.
- [ ] The blanks in this file and in design.md are filled, or left open on purpose.

## Cut log

| When | What was cut | Why |
|---|---|---|
| | | |
