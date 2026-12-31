# Fish Street

A small game about a cat in an empty seaside town, made in Godot 4.8. It is the result of a game jam on 30 and 31 December 2026: one whole month, from the title to an ending.

![The title: Tux and the kitten on the laundromat roof](docs/title.jpg)

## Play it

Free, with nothing to install.

| System | Download |
|---|---|
| Windows 10 or 11, 64-bit | [FishStreet-windows.zip](https://github.com/InnaBerezhna/fish-street/releases/latest/download/FishStreet-windows.zip) |
| Mac with an Apple chip (M1 to M4 and later), macOS 11 or later | [FishStreet-macos-arm64.zip](https://github.com/InnaBerezhna/fish-street/releases/latest/download/FishStreet-macos-arm64.zip) |
| Linux, 64-bit, for example Arch Linux | [FishStreet-linux.tar.gz](https://github.com/InnaBerezhna/fish-street/releases/latest/download/FishStreet-linux.tar.gz) |

**Windows.** Unzip, and open `FishStreet.exe`. Keep the `.pck` file beside it. The game is not signed, so Windows may warn the first time: press "More info", then "Run anyway".

**Mac.** Unzip, and open "Fish Street". The game is not signed with an Apple account, so macOS refuses the first time. Open System Settings, Privacy & Security, scroll down, press "Open Anyway" and confirm. After that it opens normally.

**Linux.** It needs a working Vulkan driver. On Arch that is `vulkan-radeon`, `vulkan-intel` or `nvidia-utils`, and `ttf-dejavu` gives it a good font.

```
tar xzf FishStreet-linux.tar.gz
cd FishStreet
./FishStreet.x86_64
```

### Controls

The game shows the buttons of what you use, a controller or the keys.

| | Keys | Controller |
|---|---|---|
| Run | W A S D or the arrows | Left stick |
| Jump; landing on a dog is the hit. In a fight, jump as the ring closes to dodge | Space | A |
| Claw | J | X |
| Bat, push a gate, put the fish down | K | Y |
| Yowl | L | B |
| Sneak, in the street | Shift | LB |
| Switch to another cat, in a fight | Q | LB |
| End the turn, in a fight | E | RB |
| Everyone attacks at once, when a fight offers it | Enter | LB and RB |
| Drop a small fish | F | RT |
| Look at everything, hold | Tab | LT |
| Pause; hold it to skip a film | Esc | Start |

The game keeps no save yet: a month is lost when you close it.

## What is in this repository

The game, the design, the story, the maps, the balance, and the kits the game is built from. The rest of this page is for whoever builds on it. [BUILD.md](BUILD.md) says how the downloads are made.

## What the game is

You are a young cat. The dogs kill you on the last day, and you wake a month earlier with the scar. Every day you cross the town over roofs, ledges and lanes, take a big fish from the leader of a hungry dog pack, and carry it to the one cat you will sleep beside that night. Your strength is how high you are standing when you drop on a dog. When one drop is not enough, the street freezes and cats and dogs take turns where they stand. You die often and always wake on the same morning, knowing more. The whole design is on one page in [design.md](design.md).

## Read in this order

A coding agent starts with [AGENTS.md](AGENTS.md): the commands, the limits and what done means. [PRODUCT.md](PRODUCT.md) says what the full game holds, line by line, and in which order it is built, and [PRINCIPLES.md](PRINCIPLES.md) settles an argument between two good options.

1. [design.md](design.md): the game on one page, the foundations, the pillars, the list of features, what is decided, and the blanks still to fill.
2. [story.md](story.md): one month told from start to finish, and a second month that goes differently.
3. The feature notes in [features/](features/), one folder each. Start with [movement](features/movement/design.md), [the fight](features/fight/design.md), [the cats](features/cats/design.md) and [the dogs](features/dogs/design.md).
4. [docs/levels/](docs/levels/README.md): every map, route and thing in the town, with the checks that prove them. [docs/balance.md](docs/balance.md): the numbers and how they were tested.
5. [docs/look-two/](docs/look-two/README.md): the pictures the look aims at. `look/README.md`: the code that draws it and how to call it.
6. [docs/tech.md](docs/tech.md): which parts of Godot and which addons to use.
7. [docs/quality-bar.md](docs/quality-bar.md): the questions the game is judged by.
8. [PLAN.md](PLAN.md): the kits and how the game calls them, who does what on two machines, what to cut first, the cut log, and prompts to copy. [JAM.md](JAM.md) is the plan of the jam, kept as history.

## Four things to hold on to

**The five foundations.** They are at the top of [design.md](design.md), in the owner's words. Every design choice, document and review is checked against them.

**Gameplay goes first.** This is the owner's main rule for everything: any design, any place, any picture, any placement of a box. Before adding anything, say what the player does with it.

**The kits came first, and the game was built on them.** The look code, the target pictures, the maps and the numbers were prepared before the jam. The kits are made and checked, so build on them and do not make them again. None of them is a limit: change one when play asks for it. The aim is a polished game that stands beside Super Mario Bros. Wonder for its platforming, Persona 5 Royal for its fights and ambushes, and Mario + Rabbids and Super Mario RPG for how the two blend. Borrow how those games are built. Copy nothing from them.

**Small on purpose.** One town, one month, five cats, a handful of rules, a new deal every run. When in doubt, cut.

## Where everything is

| Path | What it holds |
|---|---|
| `design.md`, `story.md` | The design on one page and the story |
| `AGENTS.md`, `PRODUCT.md`, `PRINCIPLES.md` | The commands, the limits and what done means; what the full game holds; what settles an argument |
| `PLAN.md` | The kits' names and paths, the folder owners, which model does what, the cut order, the cut log and the prompts |
| `JAM.md` | The plan of the jam, kept as history |
| `BUILD.md` | How the three downloads are made |
| `features/` | One note per feature: its rules, its numbers, its open questions |
| `levels/` | The town as data (four places and the hill wall), the loader, the cat's measures (`metrics.gd`), the way-finder (`nav.gd`), the deal that fills a month from a seed (`deal.gd`), the solid ground for physics (`collide/`), a viewer and the checks. `docs/levels/README.md` explains the town and `docs/levels/deal.md` the deal |
| `balance/`, `docs/balance.md` | A model that plays a whole month with scripted players, and what it found: which targets pass, which do not, and what to try first |
| `look/`, `docs/look-two/` | The code that draws the look, and the look's target pictures. Each folder has its own page: the animals (`look/animals/`), the springs, soft bodies and look-ahead (`look/anim/`), the sprite-stack things (`look/stack/`), the town's pieces and dressing (`look/town/`), the marks (`look/marks/`), the effects (`look/fx/`) and the interface (`look/ui/`). Start at `look/README.md` |
| `cutscene/`, `docs/cutscenes/` | The cut-scene player, which plays a list of beats in the game's own town, with the first cut-scene as data; and the scripts of all six cut-scenes with the format they are written in |
| `sound/` | Sound effects made in code (`sfx.gd`), the music player (`music.gd`), music loops built on one tune, the link that plays a cut-scene's sounds (`cutscene_link.gd`) and an audition scene. `Sound` and `Music` are autoloads |
| `sampler/` | The showroom: one scene in which the kits meet, the first cut-scene played on the dressed town, and a walk through the town with solid ground. It is not the game, and the game is not built from it |
| `docs/tech.md` | The Godot technology list |
| `docs/quality-bar.md` | The bar |
| `addons/godot_ai/` | The editor plugin for the Godot AI MCP server |
| `.claude/skills/` | Game development skills for Claude Code, installed for this project only |
| `game/` | The game: the main scene, one folder for each part, and the check command. `PLAN.md` lists the folders under "Two machines" |
| `mail/` | Notes between the sessions on the two machines, one file each way. `mail/README.md` has the rules |
| `project.godot` | A Godot 4.8 project. Physics is Jolt, `Sound` and `Music` are autoloads, and the main scene is `res://game/main.tscn` |

**The kits were written the night before the jam.** Each passes its own test, and the tests were run again from inside this repository. What people have said about playing on them is in `playtests/`. Judge everything by eye, by ear and by hand, and change what does not hold. `PLAN.md` says what each kit is for and how the game calls it.

**Four results are red on the first run, and each is known.**

- `levels/checks/run_checks.gd` ends with `RESULT failed=1`. The check `sleeps` asks that a way home with the fish out of every dog's sight costs at least a third more than the quick way, and it rarely does. `docs/levels/README.md` says why under "What is still open", and what to try first.
- `levels/checks/challenge/numbers.gd` passes 12 of 15 rows. The three red rows are the open square's long run on dog ground, one dog post in the Fish Market whose perches are all easy, and the row that needs every level check green.
- `balance/tune.gd` passes 7 of 16 targets with the default rules on 100 seeds, and 6 on the 600 seeds of `docs/balance.md`. The model finds that a skilled player dies too rarely and that the three cats' lines do not yet differ enough from seed to seed. `docs/balance.md` says what to count in the first playtests.
- `levels/layout.gd` builds the optional coast shape of the town and ends with `RESULT failed=3`. `docs/levels/shape.md` explains the coast and why the strip is the default.

Everything else ends green: the deal's twelve checks on 500 seeds, the solid ground, the look, the sound, the cut-scene player and the balance model's own test.

## Working with Claude Code here

- For any game development task, load the `router` skill first and follow the skill it points to.
- To build the game or a playable part of it, use `game-loop`. It builds, plays, learns and improves in passes.
- `game-feel` for how actions answer back, `game-ui-ux` for the display and menus, `game-visuals` for lighting and effects, `level-design` and `platformer` for the town, `game-docs` to keep the design notes true to the code.
- After every feature that gets code, sync its note: the note's numbers must match the constants in the code. Run the notes checker from the repository root:

```
python3 .claude/skills/game-docs/scripts/check_docs.py . --gdd design.md
```

- Lines marked [ASSUMPTION] in the notes are proposals that nobody has played. Treat them as the first thing to test, and change them when play says so.

## Running things

Godot 4.8 is needed. On a Mac the binary is usually `/Applications/Godot.app/Contents/MacOS/Godot`; below it is written as `godot`. The first time on a machine, run `godot --headless --path . --import` once. Godot's exit code does not show script errors, so read the output for lines with `SCRIPT ERROR` or `ERROR`.

To play, and to check everything before a push:

```
godot --path .                                                                # the game: the main scene is res://game/main.tscn
godot --headless --path . --script res://game/checks/check.gd                 # the check, under two minutes: every test below and the game's own, the deal on 20 seeds, no solid ground
godot --headless --path . --script res://game/checks/check.gd -- --full       # at the end of a work session and after any change in levels/: everything, over ten minutes
```

The check's last line is `CHECK RESULT failed=N known=K`, and it exits 1 when N is above 0. The one known red is the town's `sleeps` check. The game's own tests are the files named `selftest.gd` under `game/`.

To look and listen:

```
godot --path . --editor                          # open the project
godot --path . res://sampler/sampler.tscn        # the showroom: a dressed place, the animals, the two screens, the music
godot --path . res://sampler/walk.tscn           # walk Tux through the whole dressed town on solid ground
godot --path . res://sampler/film.tscn           # the first cut-scene, played on the dressed town
godot --path . res://look/gallery.tscn           # page through the look: Left and Right, N for noon or dusk, F for the fight's freeze
godot --path . res://sound/audition.tscn         # hear the music states and the sound effects
godot --path . res://levels/viewer.tscn          # look over the town as grey boxes
```

To check (each prints its result on the last lines):

```
godot --headless --fixed-fps 60 --path . --script res://look/animals/selftest.gd   # the animals
godot --headless --path . --script res://look/stack/selftest.gd                    # the sprite stacks
godot --headless --path . --script res://look/town/selftest.gd                     # the town's pieces and dressing
godot --headless --path . --script res://look/ui/selftest.gd                       # the interface and its budget
godot --headless --fixed-fps 60 --path . --script res://look/fx/selftest.gd        # the effects
godot --headless --path . --script res://levels/checks/run_checks.gd               # the town's layout; it prints RESULT failed=N
godot --headless --path . --script res://levels/checks/deal_checks.gd              # the deal, over many seeds
godot --headless --path . --script res://levels/collide/selftest.gd                # the solid ground
godot --headless --path . --script res://sound/selftest.gd                         # the sound kit; the last line is SELFTEST PASS
godot --headless --path . --script res://cutscene/selftest.gd                      # the cut-scene player and the first cut-scene
godot --headless --path . --script res://balance/selftest.gd                       # the balance model
```

To print numbers:

```
godot --headless --path . --script res://levels/deal/show.gd -- --seed 7              # one month as the deal makes it
godot --headless --path . --script res://levels/checks/challenge/numbers.gd | grep '^TABLE'   # the town's fifteen measures
godot --headless --path . --script res://balance/tune.gd -- --rules story --seeds 100 # the balance targets, pass or fail
godot --headless --path . --script res://balance/run.gd -- --only 1                   # play 3000 months and print the first table
```

The Godot AI MCP server is registered in `.mcp.json` and talks to the editor through the plugin in `addons/godot_ai/`. It answers only while the editor is open on this project. It needs `uvx` on the path.

## Rules to keep

- Godot 4.8 and GDScript only, for the game, its tests and its tools. The notes checker is the one exception: it is Python, belongs to a skill in `.claude/skills/`, and checks documents.
- The look is made in code. No picture files in the game. The pictures in `docs/look-two/targets/` were made with an AI image tool as targets and must never ship.
- Do not recreate an existing game. No names, characters, art, levels or interface shapes from another game.
- Every screen and every action works with a controller alone.
- The same seed always gives the same month.

## Licences of what is included

- `addons/godot_ai/` is the Godot AI plugin, MIT licence, see `addons/godot_ai/LICENSE`.
- `.claude/skills/` holds skills from the awesome-gamedev-agent-skills collection, Apache-2.0, see `.claude/skills/GAMEDEV-SKILLS-LICENSE` and `.claude/skills/GAMEDEV-SKILLS-NOTICE`.
