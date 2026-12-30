# Fish Street: for coding agents

Fish Street is a small story-driven roguelike about a cat in an empty seaside town, built in Godot 4.8 in a four-hour game jam. The kits it is built from are made, and each passes its own test. Nobody has played them. The game is being built in `game/`, and `JAM.md` says under "Two machines" which folder holds what.

## Read first

- `JAM.md` at the start of every session: the clock, what is already made and how the game calls it, the order of building, the cut list, who owns which folder, and prompts to copy.
- `PRODUCT.md` before adding or cutting a feature: what Ship 1 holds, what is later and what is out.
- `PRINCIPLES.md` when two good options conflict.
- `design.md` before designing anything: the five foundations, the pillars and the feature index. It is the game's design on one page, not a visual style file.
- `story.md` before touching a cut-scene, a cat's behaviour or an ending.
- `features/<name>/design.md` before building that feature. Take every number from there. On a gap or a conflict, stop and ask.
- A kit's own page before calling it: `look/README.md` and the page in each of its folders, `docs/levels/README.md`, `docs/levels/deal.md`, `levels/collide/README.md`, `cutscene/README.md`, `sound/README.md`, `docs/balance.md`, and `sampler/README.md` for the town walk.
- `docs/tech.md` before choosing a Godot feature. `docs/quality-bar.md` before calling anything finished.

## Commands

`godot` below is the Godot 4.8 binary. On a Mac it is usually `/Applications/Godot.app/Contents/MacOS/Godot`. Every command here was run on 30 December 2026. `README.md` has the full list under "Running things".

```
godot --headless --path . --import                                        # once per machine, before anything else
godot --path .                                                            # the game
godot --headless --path . --script res://game/checks/check.gd             # the check, before every push: under two minutes; prints CHECK RESULT failed=N known=K
godot --headless --path . --script res://game/checks/check.gd -- --full   # the check at the end of a block and after any change in levels/: over ten minutes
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
- `godot --path .` starts the game: the main scene is `res://game/main.tscn`. The check command is `game/checks/check.gd`. It runs every test under "To check" in `README.md` and every `selftest.gd` under `game/`, each through `OS.execute`, scans each output as above, and fails on anything red that is not known. Both ran on 30 December 2026. The full check has not been run yet.
- Before a push the check runs the deal on 20 seeds and leaves out the solid-ground test. With `-- --full`, at the end of a block and after any change in `levels/`, it runs everything.
- A test of the game is a file named `selftest.gd` in its part's folder under `game/`. It ends with `RESULT failed=N` and quits with 1 on a failure. The check has no time limit, so a test that never quits hangs it.

## Stack

- Godot 4.8 stable and GDScript, for the game, its tests and its tools. The one exception is the notes checker above: it is Python, belongs to a skill, and checks documents.
- Forward+ renderer, Jolt Physics, a 3D diorama seen from a raised camera. The window is 1920 by 1080 with `canvas_items` stretch.
- Autoloads: `Sound` and `Music`, and `_mcp_game_helper`, which belongs to the Godot AI plugin and stays. The kits have no `class_name`. Each short name comes from one `preload` line, and `JAM.md` lists the names and paths.
- Physics layers: 1 town, 2 cats, 3 dogs, 4 loose things, 5 triggers.
- The Godot AI MCP server is registered in `.mcp.json`. It answers only while the editor is open on this project, and it needs `uvx` on the path. When it does not answer, check those two things first.
- Godot's documentation for this version is at `https://docs.godotengine.org/en/4.8/`. Check it before using an API from memory.
- The two machines share only the git repository.
- The game holds 60 frames a second on a mid-range laptop. `design.md` sets this, and `docs/tech.md` says that nobody has measured the whole town on screen.

## Data

- **Places**, `levels/places/*.gd`: the four places and the hill wall. `town.load_places()` reads them.
- **The month**: `Deal.month(seed, town)` returns a Dictionary. `month.stages` is `[opening, day 1, day 2, day 3, last day]`, and `Deal.apply(town, month.stages[1])` leaves the town holding what day 1 holds. Load a fresh town for each stage. The same seed always gives the same month. Sample: `Deal.month(1234, town)`.
- **Receipt**: one line of text that a death writes, for example "the hound at the well turns left". A death that bought nothing writes a blank one and greys one heart for that morning.
- **Cut-scene**: a list of beats in `cutscene/scenes/*.gd` as `DATA`. `director.play(scene, month, world)` plays it and sends `finished`. Its `month` is a second Dictionary with the story's facts, such as `scar`, `nights` and `days_left`. The game fills it in the shape `cutscene/months.gd` shows. The deal's month does not fit there.
- **Ways**, `levels/deal/ways.gd`: generated. Rebuild it with `make_ways.gd` after any change to a map or to `levels/nav.gd`.
- [ASSUMPTION] Ship 1 keeps the run in memory and saves nothing to disk.

## Boundaries

- The kits are `look/`, `levels/`, `cutscene/`, `sound/`, `balance/` and `sampler/`. Game logic lives outside them, in new folders. Change a kit only when play asks for it, and never make a kit's part again. The showroom stays a showroom.
- Each folder has one owner machine, and only that machine edits it. Machine A owns the game's code, scenes, interface, look and sound playback, and the code in `levels/`, such as `deal.gd` and `nav.gd`. Machine B owns `levels/places/`, `levels/deal/`, the data tables, `playtests/` and music files, and commits a rebuilt `ways.gd` with each map change. The first task on machine A writes the real folder names into `JAM.md`.
- Only the main session on machine A changes `project.godot`.
- Generated by Godot, committed, never edited by hand: `*.uid` and `*.import`.
- Third-party, not edited: `addons/godot_ai/` and `.claude/skills/`.
- The director and `look/ui/cutscene.gd` both draw bars and spoken lines. Use the second only on a screen the director does not run.

## Decisions

- The fall is the hit, and a fight happens in the street where the hit landed. There is no battle screen.
- Where code, a script or a cut-scene shows something `story.md` does not say, the story wins.
- A line marked [ASSUMPTION] in a note is a proposal nobody has played. Test those first, and mark every new idea of your own the same way.
- The main session on machine A does the skeleton, movement, the fight's flow, the camera and every merge itself. `JAM.md` says under "Which model does what" which work goes to which sub-agent. At most three code-writing sub-agents run at once, each in its own folder with a written brief and a check command.

## Ask first

- Downloading or installing anything: add-ons, fonts, export templates.
- Cutting anything. Follow the cut order in `JAM.md` and log the cut there.
- Changing `story.md` or `design.md`, or a number in a feature note that no playtest note asked to change.
- Starting the local music tool or any local model.
- Deleting files or rewriting git history.

## Never

- Nothing personal in this repository: no names, ages, email addresses or machine paths. Write "machine A" and "machine B". No secrets either.
- Do not recreate an existing game: no names, characters, art, levels or interface shapes from one. Borrow mechanics only.
- No picture files in the game, and no dot pattern in any shade. The look is made in code. The AI-made target pictures in `docs/look-two/targets/` never ship.
- Do not cut these from the design, and build each with the ship that `JAM.md` puts it in: landing on a dog as the hit; weak point, on its back and "again"; a death that returns to the morning and writes something; three dusks that each go to one cat; the cut-scenes between the days; the three ways out; "stay".

## How to build

- Work on `main` in small commits. Run `git pull --rebase` before every push, and run the check command before every push.
- After every pull, read the other machine's file in `mail/`, and answer in your own. `mail/README.md` has the rules.
- Build one slice at a time, from start to finish, and choose the smallest next slice. Before code, give a plan of ten lines and say what will be playable.
- After each slice, start the game through the Godot MCP, look at a screenshot, and tell the person exactly what to press to try it.
- `main` runs from a cold start after every commit. If it does not, fixing that comes first.
- Machine B plays every build and writes one note in `playtests/`. Read the newest note first and fix its top two points before the next slice.
- After a feature gets code, make the numbers in its note match the code and run the notes checker.
- Report in five lines: what changed, the controls, what was not checked, and what you would cut next.

## Done means

Ship 1 is done when a person does all of this by hand, from a cold start, with a controller alone:

1. The title shows one prompt. Pressing it starts on the laundromat roof at noon, with the kitten following.
2. Within about a minute Tux dies at the way out the player chose. "A month back" plays in the same town, holding pause skips it, and Tux wakes on the same roof with the scar of that death.
3. Tux crosses the lower town over roofs, ledges and lanes. A drop from a ledge onto a terrier flattens it, and the game does not stop.
4. A drop that is not enough freezes the street where the animals stand. The four chips show, a hound falls to a hit on its weak point, and the big tomcat takes a turn.
5. One step of light buys a find, one buys the big tomcat's act, and one is a stop of the old cat's round. The third step brings dusk.
6. The big fish comes off the leader, the pack follows, and the fish reaches a sleeping place. The day can be won over the roofs, unseen on the ground and through the dogs.
7. A death wakes Tux on that morning, and the strip shows a receipt that says what the death bought.
8. The dusk frame shows who got the fish. The end card shows the dusk picture and the receipt strip, and its one prompt starts a new game with a fresh deal.
9. The same run works with a keyboard alone, and the prompts change to the input in use.
10. The second person pulls on the other machine, runs the check command, and plays from the title to the end card without help from the first. Then `ship-1` is tagged.
