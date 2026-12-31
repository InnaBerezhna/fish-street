# Fish Street: for coding agents

Fish Street is a small story-driven roguelike about a cat in an empty seaside town, built in Godot 4.8. It was made in a game jam on 30 and 31 December 2026. The jam is over, and version 1.0 is its result: one whole month, from the title to an ending. Work on the full game goes on from there. The game is in `game/`. It is built from kits that each pass their own test, and `PLAN.md` says under "Two machines" which folder holds what. What people have played so far is in `playtests/`.

## Read first

- `PLAN.md` at the start of every session: the kits and how the game calls them, who owns which folder, which model does what, the cut order, the cut log, and prompts to copy.
- `PRODUCT.md` before adding or cutting a feature: what the full game holds, the order of building, and what is out.
- `PRINCIPLES.md` when two good options conflict.
- `design.md` before designing anything: the five foundations, the pillars and the feature index. It is the game's design on one page, not a visual style file.
- `story.md` before touching a cut-scene, a cat's behaviour or an ending.
- `features/<name>/design.md` before building that feature. Take every number from there. On a gap or a conflict, stop and ask.
- A kit's own page before calling it: `look/README.md` and the page in each of its folders, `docs/levels/README.md`, `docs/levels/deal.md`, `levels/collide/README.md`, `cutscene/README.md`, `sound/README.md`, `docs/balance.md`, and `sampler/README.md` for the town walk.
- `docs/tech.md` before choosing a Godot feature. `docs/quality-bar.md` before calling anything finished.
- `JAM.md` is the history of the jam. Take no rule from it.

## Commands

`godot` below is the Godot 4.8 binary. On a Mac it is usually `/Applications/Godot.app/Contents/MacOS/Godot`. Every command here was run on 30 December 2026. `README.md` has the full list under "Running things".

```
godot --headless --path . --import                                        # once per machine, before anything else
godot --path .                                                            # the game
godot --headless --path . --script res://game/checks/check.gd             # the check, before every push: under two minutes; prints CHECK RESULT failed=N known=K
godot --headless --path . --script res://game/checks/check.gd -- --full   # the check at the end of a work session and after any change in levels/: over ten minutes
godot --path . --editor                                                   # open the project
godot --path . res://sampler/sampler.tscn                                 # the showroom: every kit in one scene
godot --path . res://sampler/walk.tscn                                    # walk Tux through the dressed town
godot --path . res://sampler/film.tscn                                    # the first cut-scene
godot --headless --path . --script res://levels/checks/run_checks.gd      # the town, about 20 seconds; prints RESULT failed=N
godot --headless --path . --script res://levels/checks/deal_checks.gd     # the deal on 500 seeds, about 5 minutes; add -- --seeds 20 for half a minute
godot --headless --path . --script res://levels/collide/selftest.gd       # the solid ground, over 5 minutes
godot --headless --path . --script res://cutscene/selftest.gd             # the cut-scene player
godot --headless --path . --script res://sound/selftest.gd                # the sound kit
godot --headless --fixed-fps 60 --path . --script res://look/animals/selftest.gd   # the animals
godot --headless --path . --script res://look/ui/selftest.gd              # the interface
godot --headless --path . --script res://levels/deal/make_ways.gd         # rebuild the ways after any map change
godot --headless --path . --script res://levels/deal/show.gd -- --seed 7  # print one month
python3 .claude/skills/game-docs/scripts/check_docs.py . --gdd design.md  # the notes checker
```

- Godot's exit code says nothing about script errors. After every run, save the output and scan it: `grep -nE "SCRIPT ERROR|^ERROR|Parse Error" run.log`. No match means clean.
- Four results are red on the first run and each is known. `README.md` lists them under "Four results are red". One of them is in the list above: the town check prints `RESULT failed=1`, and its one failing check is `sleeps`. Anything else red is new.
- `godot --path .` starts the game: the main scene is `res://game/main.tscn`. The check command is `game/checks/check.gd`. It runs every test under "To check" in `README.md` and every `selftest.gd` under `game/`, each through `OS.execute`, scans each output as above, and fails on anything red that is not known. Both ran on 30 December 2026.
- Before a push the check runs the deal on 20 seeds and leaves out the solid-ground test. With `-- --full`, at the end of a work session and after any change in `levels/`, it runs everything.
- A test of the game is a file named `selftest.gd` in its part's folder under `game/`. It ends with `RESULT failed=N` and quits with 1 on a failure. The check has no time limit, so a test that never quits hangs it.

## Stack

- Godot 4.8 stable and GDScript, for the game, its tests and its tools. The one exception is the notes checker above: it is Python, belongs to a skill, and checks documents.
- Forward+ renderer, Jolt Physics, a 3D diorama seen from a raised camera. The window is 1920 by 1080 with `canvas_items` stretch.
- Autoloads: `Sound` and `Music`, and `_mcp_game_helper`, which belongs to the Godot AI plugin and stays. The kits have no `class_name`. Each short name comes from one `preload` line, and `PLAN.md` lists the names and paths under "The kits".
- Physics layers: 1 town, 2 cats, 3 dogs, 4 loose things, 5 triggers.
- The Godot AI MCP server is registered in `.mcp.json`. It answers only while the editor is open on this project, and it needs `uvx` on the path. When it does not answer, check those two things first.
- Godot's documentation for this version is at `https://docs.godotengine.org/en/4.8/`. Check it before using an API from memory.
- The two machines share only the git repository.
- The game holds 60 frames a second on a mid-range laptop. `design.md` sets this. `game/perf/README.md` has the probe and the frame times of one fast machine. Nobody has measured a mid-range laptop.

## Data

- **Places**, `levels/places/*.gd`: the four places and the hill wall. `town.load_places()` reads them.
- **The month**: `Deal.month(seed, town)` returns a Dictionary. `month.stages` is `[opening, day 1, day 2, day 3, last day]`, and `Deal.apply(town, month.stages[1])` leaves the town holding what day 1 holds. Load a fresh town for each stage. The same seed always gives the same month. Sample: `Deal.month(1234, town)`.
- **Receipt**: one line of text that a death writes, for example "the hound at the well turns left". A death that bought nothing writes a blank one and greys one heart for that morning.
- **Cut-scene**: a list of beats in `cutscene/scenes/*.gd` as `DATA`. `director.play(scene, month, world)` plays it and sends `finished`. Its `month` is a second Dictionary with the story's facts, such as `scar`, `nights` and `days_left`. The game fills it in the shape `cutscene/months.gd` shows. The deal's month does not fit there.
- **Ways**, `levels/deal/ways.gd`: generated. Rebuild it with `make_ways.gd` after any change to a map or to `levels/nav.gd`.
- **A closed game**: `features/regression-and-seed/design.md` rules it under "Edge cases", as an [ASSUMPTION]. Closing the game in the middle of a day is a chosen return: the month opens again at the start of that morning, with every mark kept and a blank receipt.

## Boundaries

- The kits are `look/`, `levels/`, `cutscene/`, `sound/`, `balance/` and `sampler/`. Game logic lives outside them, in new folders. Change a kit only when play asks for it, and never make a kit's part again. The showroom stays a showroom.
- Each folder has one owner machine, and only that machine edits it. Machine A owns the game's code, scenes, interface, look and sound playback, and the code in `levels/`, such as `deal.gd` and `nav.gd`. Machine B owns `levels/places/`, `levels/deal/`, the data tables, `playtests/` and music files, and commits a rebuilt `ways.gd` with each map change. `PLAN.md` lists every folder under "Two machines". A new folder gets a line there before it gets code.
- Only the main session on machine A changes `project.godot`.
- Generated by Godot, committed, never edited by hand: `*.uid` and `*.import`.
- Third-party, not edited: `addons/godot_ai/` and `.claude/skills/`.
- The director and `look/ui/cutscene.gd` both draw bars and spoken lines. Use the second only on a screen the director does not run.

## Decisions

- The fall is the hit, and a fight happens in the street where the hit landed. There is no battle screen.
- Where code, a script or a cut-scene shows something `story.md` does not say, the story wins.
- A line marked [ASSUMPTION] in a note is a proposal nobody has played. Test those first, and mark every new idea of your own the same way.
- The main session on machine A does the skeleton, movement, the fight's flow, the camera and every merge itself. `PLAN.md` says under "Which model does what" which work goes to which sub-agent. At most three code-writing sub-agents run at once, each in its own folder with a written brief and a check command.

## Ask first

- Downloading or installing anything: add-ons, fonts, export templates.
- Cutting anything. Follow the cut order in `PLAN.md` and log the cut there.
- Changing `story.md` or `design.md`, or a number in a feature note that no playtest note asked to change.
- Starting the local music tool or any local model.
- Deleting files or rewriting git history.

## Never

- Nothing personal in this repository: no names, ages, email addresses or machine paths. Write "machine A" and "machine B". No secrets either.
- Do not recreate an existing game: no names, characters, art, levels or interface shapes from one. Borrow mechanics only.
- No picture files in the game, and no dot pattern in any shade. The look is made in code. The AI-made target pictures in `docs/look-two/targets/` never ship.
- Do not cut these from the design: landing on a dog as the hit; weak point, on its back and "again"; a death that returns to the morning and writes something; three dusks that each go to one cat; the cut-scenes between the days; the three ways out; "stay".

## How to build

- Work on `main` in small commits. Run `git pull --rebase` before every push, and run the check command before every push.
- After every pull, read the other machine's file in `mail/`, and answer in your own. `mail/README.md` has the rules.
- Build one slice at a time, from start to finish, and choose the smallest next slice. Before code, give a plan of ten lines and say what will be playable.
- After each slice, start the game through the Godot MCP, look at a screenshot, and tell the person exactly what to press to try it.
- `main` runs from a cold start after every commit. If it does not, fixing that comes first.
- The game plays from start to end after every change. A new feature waits until the month plays from the title to an ending without a break (principle 5 in `PRINCIPLES.md`).
- Machine B plays every build and writes one note in `playtests/`. Read the newest note first and fix its top two points before the next slice.
- After a feature gets code, make the numbers in its note match the code and run the notes checker.
- Report in five lines: what changed, the controls, what was not checked, and what you would cut next.

## Done means

The full game is done when a person does all of this by hand, from a cold start, with a controller alone, and then again with a keyboard alone. It takes several months of play, because no month shows all of it. [ASSUMPTION] A thing cut with the owner's yes and logged in `PLAN.md` leaves this list.

1. The title shows one prompt, drawn for the input in use. Pressing it starts on the laundromat roof at noon on the last day, with the kitten following. A first-time player moves within 10 seconds and flattens a terrier within the first minute, with no words on the screen.
2. Within about a minute Tux dies at the way out the player chose: the road, the sea wall or the shutter. The kitten waits alone at the corner. "A month back" runs the same town backwards, holding pause skips it, and Tux wakes on the same roof with the scar of that death: a torn ear, a limp or a split claw. Three faded numbers stand at the edge of town.
3. Tux crosses the town over roofs, ledges and lanes. A drop from high enough flattens a dog, and the game does not stop. A drop that is not enough freezes the street where the animals stand. A hit on a weak point puts a dog on its back, "again" gives another go, a tag hands it to another cat, and the pile-on ends it. Tux, the big tomcat and the grey cat each have their own version of the same four moves on the same four buttons.
4. A month has three played days, with thirty, twenty and ten days left. Each day has three steps of light: a find, a cat's act, a fight that gets loud, or, on the first day, a stop of the old cat's round. The third brings dusk. The big fish comes off the leader and the pack follows. The first day can be won over the roofs, unseen on the ground and through the dogs, and every later day by at least one of these.
5. Each of the three dusks goes to one cat: Tux lies down with the fish at that cat's sleeping place, only that cat purrs, and no later day can change it. A cut-scene of 30 to 60 seconds then shows the ten days beside that cat: the tin goes down, the dogs get thinner, the kitten grows, and a cat who has gone is missing. It ends on tomorrow's leader. Two months that went differently show different films.
6. The old cat walks his round on the first day at his own pace, and no dog chases him. He leaves a terrier on its back for the kitten. The night beside him gives his tap: tapped twice, a thing shows what it is. In every month his place is empty on the next morning.
7. The big tomcat comes with Tux for a small fish put down in front of him. He takes the first bite meant for a cat near him and pushes open what Tux cannot. After one night he walks with Tux on every day that is left. After two Tux has a fourth heart.
8. The grey cat comes when Tux sits near her with his back turned. She takes him over gaps that no dog can cross. After one night she walks with him. At the third dusk she takes the road out of town, unless she has had two nights or Tux lies at her place that night.
9. The kitten finishes a dog that a grown cat has left on its back for it, and from that dusk on it knows that kind of dog for the month. A night in its hole adds a bottle cap to its row. After two nights it goes ahead and finishes at once whatever is left for it.
10. Tux keeps three finds, marked Hit, Leap or Push. Finds of one mark are worth more together, and each find is loud and costs a step. At the old cat's last stop the print in the sand lights one of the three faded numbers. That is the mark of the month, the way out that is harder than its number says.
11. A death after the opening wakes Tux on that same morning. The nights before it stay, the town shows what he learned, and the strip gains a receipt that says what the death bought. A death that taught nothing, or that the player chose, writes a blank and greys one heart. [ASSUMPTION] A game closed in the middle of a day opens again on that morning.
12. The last day opens on the same roof with the tin empty and the kitten grown, and nothing more can be gained. In a month built for it, each of the three ways lets Tux and the kitten out. By the road he flattens the leader, and it stays open for every cat. By the sea wall the big tomcat stays behind on the quay. By the shutter the grey cat stays outside. Only the cat with two nights leaves with them, and one dusk for each of three cats leaves nobody close enough to follow.
13. Every return on the last day offers "again" and "stay". "Stay" has to be held and cannot be undone. The last day then plays once more without Tux: the kitten goes the way it saw him go most often and gets past the kinds of dog it has finished. A kind it has not finished stops it, and it goes back to the corner. The cat with two nights walks behind it, or nobody.
14. Every ending closes on the whole town from far back, with who is on the road out and who is not, and no month ends with every cat. The end card shows who walked out, a line for each cat who did not, the receipts and the seed, and one prompt deals a new month. The same seed deals the same month again. Two different builds reach its last day, and a build that gets out of one month fails in another.
15. A person who has played, and not a check, answers yes to every question in `docs/quality-bar.md`. These are measured: 60 frames a second on a mid-range laptop; a first-time player wins a fight within the first five minutes; a fight played well is over in under a minute; text that carries play is at least 26 pixels at 1080p. Every action answers at once and in proportion, with a sound, and the music follows the day. With the sound off and with shake, flashing and camera motion turned down, the player can still tell what happened.
16. Someone who has never seen the game plays a whole month without help and can say who they lost and why. The second person pulls on the other machine, runs the check command, and plays from the title to an ending without help from the first. Then `ship-final` is tagged.
