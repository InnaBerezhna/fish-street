# The plan

How the full game is built by two people on two machines: the kits and how the game calls them, who owns which folder, which model does what, what is cut first, what was cut, and the prompts to copy. `PRODUCT.md` says what the game holds and in which order it is built. `AGENTS.md` has the commands, the limits and what done means.

These rules were written for the jam of 30 December 2026 and still apply. `JAM.md` is the jam's history.

## The kits

A kit draws, deals or plays what it is asked to, and it has no game in it. The game is built on top of the kits. Change a kit only when play asks for it, and never make its part again.

| The kit | Where | The game calls it like this |
|---|---|---|
| Every cat, dog and bird with all its states, and the big fish | `look/animals/` | `Animal.make("tux")` as a child of the body. It runs, jumps and lands by watching that body. `animal.feel.state = "sneak"` sets a lasting state, `animal.feel.act("claw")` plays one action, and `animal.crouch()` goes at the press of a jump |
| Springs, soft bodies and the look-ahead that make an animal feel alive | `look/anim/` | Part of every animal already. Give each animal a ray once (`animal.feel.ray`, see `look/anim/README.md`), or it does not brace before a landing |
| Things built from stacked slices: crates, pots, barrels, the tin | `look/stack/` | `Stack.make("crate")`. A fixed one wears two straps (`{"strapped": true}`), a loose one wears none |
| Houses, roofs, awnings, gates, lamps: the town's dress | `look/town/` | `Dress.place("laundry", seed)`. It follows the level data |
| The town as data: the places, the ways through them, the checks | `levels/`, `docs/levels/README.md` | `town.load_places()` |
| Solid ground for the whole town | `levels/collide/` | `Collide.build(town, self)` |
| The month: one seed deals the opening, three days and the last day | `levels/deal.gd`, `docs/levels/deal.md` | `Deal.month(seed, town)`, then `Deal.apply(town, month.stages[1])` |
| The interface for the street, the fight and the cards, with prompts for keys or a pad | `look/ui/` | `Hud.Town.new()`, `Fight.Hud.new()` |
| Marks on the ground, five ready effects, and the flat outline of an animal behind a wall | `look/marks/`, `look/fx/` | `Fx.land(parent, where, height)`, `Fx.hit`, `Fx.hurt`, `Fx.pick`, `Fx.splash`; `Ghost.on(animal)`; the marks are in `look/marks/README.md` |
| Sound effects made in code and music loops on one tune | `sound/` | `Sound.play("land_dog", where, 4)`, `Music.set_state("fight")`; `sound/cutscene_link.gd` plays a cut-scene's sounds |
| The cut-scene player and its scenes. The scripts are in `docs/cutscenes/` | `cutscene/` | `director.play(scene, month, world)`, and it sends `finished` |
| A model that plays whole months, and what it found | `balance/`, `docs/balance.md` | The numbers to watch in playtests |
| The showroom: every kit in one scene, a town walk, and the first cut-scene on the dressed town | `sampler/` | It proves that the kits work together. It is not the game, so do not grow it into the game |

The short names in the third column are constants, and a script gets each with one `preload` line. `Sound` and `Music` are autoloads and need no line.

| Name | `preload` |
|---|---|
| `Animal` | `res://look/animals/animal.gd` |
| `Stack` | `res://look/stack/stack.gd` |
| `Dress` | `res://look/town/dress.gd` |
| `Ghost` | `res://look/town/ghost.gd` |
| `Fx` | `res://look/fx/fx.gd` |
| `Hud` | `res://look/ui/hud.gd` |
| `Fight` | `res://look/ui/fight.gd` |
| `Collide` | `res://levels/collide/collide.gd` |
| `Deal` | `res://levels/deal.gd` |
| `town` | `preload("res://levels/town.gd").new()` |

A cut-scene is a list of beats kept as data, one file for each scene in `cutscene/scenes/`, in the format `cutscene/README.md` explains. It is not a video file. The game hands the director the scene, the month's facts and a world to play it in, and takes the controls back when the director sends `finished`; `game/month/README.md` says how. The director draws its own bars, spoken lines and days-left words, and it reads pause and skip itself. A film file in a report is only a recording for review.

## Two machines

Machine A does the deep work with Claude Code. Machine B works with a smaller local model, tunes, and plays. Each folder has one owner, and only the owner's machine changes it. This is what keeps two machines from breaking each other's work.

| Machine A | Machine B |
|---|---|
| `game/`, all of it | `levels/places/` |
| `look/`, `cutscene/`, `sampler/`, `balance/` | `levels/deal/`, with a rebuilt `ways.gd` in the same commit as each map change |
| `sound/`, except `sound/music/` | `sound/music/` |
| The code in `levels/`: `town.gd`, `loader.gd`, `nav.gd`, `deal.gd`, `metrics.gd`, `collide/`, `checks/` | `data/`, once it is made: the tables of finds, hints and the cats' words, one file each |
| `project.godot` (the main session only), `README.md`, `AGENTS.md`, `PLAN.md`, `features/`, `docs/`, and [ASSUMPTION] the other notes at the root | `playtests/`, and the cut log's rows in this file for cuts B asks for |

[ASSUMPTION] The dog kinds stay where the kits put them, in `DOG` in `levels/metrics.gd`, which is machine A's file. Machine B asks for a change to one of those numbers in a playtest note, under "One number I would change", and machine A makes it in its next slice.

In `game/` each part has one folder. The main session writes `main.tscn`, `main.gd`, `input.gd`, `cat/` and `fight/`. Every other folder is written by one sub-agent at a time, which works in that folder only. A new folder gets a line here before it gets code.

| In `game/` | What it holds |
|---|---|
| `main.tscn`, `main.gd`, `input.gd` | The main scene: it builds the dealt town, starts the street and the fight, and restarts a morning. The input actions, added in code |
| `bonds/` | Whose nights the dusks were and what they give, as plain code |
| `build/` | The three finds, the three numbers and catnip, as plain code |
| `camera/` | A house that hides a cat turns pale |
| `cat/` | Tux's body and movement |
| `cats/` | The kitten, the big tomcat, the old cat and the grey cat in the street |
| `checks/` | The one check command |
| `day/` | The steps of light, what lies in the town, the big fish |
| `dogs/` | The dogs' minds: sight, smell, hearing, rounds, the pack |
| `end/` | The three ways out and the dusk frame |
| `feel/` | Shake, hit-stop and number pops |
| `fight/` | The fight's flow: the freeze, whose turn, the chips, the camera |
| `gates/` | The day's shut gates and what a paw does to them |
| `goal/` | The goal of the day on screen, and the pointer to it |
| `hazards/` | The troubles of the roofs |
| `hints/` | One line about a button when it first matters |
| `lessons/` | What the kitten has learned this month |
| `month/` | What the month remembers: receipts, fear, the scar; and the cut-scenes in the game's own town |
| `pad/` | A test that plays with a controller alone, then with a keyboard alone |
| `perf/` | The frame-time probe |
| `rules/` | The fight's rules as plain code, with a test |
| `run/` | A test that plays the month in the main scene by each way out |
| `screens/` | The title and the cards |
| `stay/` | How the month was played, and the day without you |
| `things/` | The loose things and Bat |

**Git.** Both machines push small commits to `main`, by the rules in `AGENTS.md` under "How to build".

- A conflict in a file you do not own means the ownership rule was broken. Stop and tell the owner of the file.
- A push that breaks the check is fixed before anything else.

## Which model does what

A wrong fight that looks right costs more time than slow typing. So the strongest model does the work where feel and rules meet, and smaller models do work that is narrow and can be checked by a command.

| Work | Who | Why |
|---|---|---|
| The skeleton, movement, the fight's flow, the camera, joining everything, every merge, every review | The strongest Claude model, in the main session on machine A, doing the work itself | These need the whole design in one head. Handing them to a sub-agent loses the detail that makes them feel right. |
| A system with real logic and a clear note: the fight's rules as plain code with tests, dog senses and rounds, the seed and the deal, the kitten and followers, receipts | A sub-agent on the next model down (Opus), one at a time per folder, with a written brief and a check command | Self-contained, testable without a screen, and worth doing carefully. |
| Narrow and mechanical work: data tables from the notes, menu screens from the interface note, sound recipes, tests for code that exists, syncing notes to code | Sub-agents on the fast model (Sonnet), several at once | Fully specified by a file that already exists, quick, and cheap to redo. |
| Level tuning, data entry, sound tuning by ear, hints, playing | Machine B with its local model | Small files, a check that says pass or fail, and a person's ear and hands. |

The split follows the Claude Code documentation as read on 30 December 2026: Opus for most coding and multi-step work, Sonnet for lighter, well-scoped tasks, Haiku for simple ones, and Fable for the hardest and longest, which is never a default and has to be chosen by hand. A sub-agent runs on the model of the session that starts it unless its definition or the call names another: the `model` field takes `sonnet`, `opus`, `haiku`, `fable`, a full model name or `inherit`.

This split is a judgement, and nobody has measured it on this game. The first time a brief comes back wrong, move that kind of work up one model.

Rules for sub-agents:

- At most three code-writing sub-agents at once, each in its own folder. Two agents in one folder cost more than they save.
- Every brief names the files the agent owns, the files it must not touch, and the command that proves it is done.
- A sub-agent's report is a claim. The main session runs the check and plays the result before it merges.
- A sub-agent that works for a long time does not read new messages until it stops. Tell it in the brief to stop and report at named points, and keep each job under about half an hour.

## What to cut, in this order

Cut from the top, and only with the owner's yes. Each cut leaves the game whole. Log it below. What is never cut is in `AGENTS.md` under "Never".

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

## Cut log

Nothing was logged in the jam.

| When | What was cut | Why |
|---|---|---|
| 2026-12-31 | The last picture of the first film, where the old cat gets up and walks off | The owner asked for it: play now starts there, and he gets up in the street |

## Prompts

Copy, fill the square brackets, paste.

### Machine A: a brief for a sub-agent

```
Goal: [one sentence: what exists when you are done].
Read: [the one or two notes that specify it]. Take every number from them.
You own: [folder]. Do not change any file outside it. Do not change project.godot.
Godot 4.8, GDScript only. No new addons.
Stop and report at: [named points]. Keep the job under half an hour.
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

### Both machines: the end of a work session

```
Do not start anything new.
1. Run the check and start the game from a cold start. Play from the title to an ending, or as far as the game goes.
2. List what is broken, and fix only crashes and dead ends.
3. If something has to go, name the next cut from the cut list and wait for my yes.
4. Sync the notes, run the notes checker, commit and push.
```

### Machine A: before the final tag

```
Play a whole month from a cold start on seed [number], then on two more seeds. After each, list what blocked or confused, and fix in order of harm.
When three months in a row reach an ending without help and "Done means" in AGENTS.md holds, tag ship-final.
```
