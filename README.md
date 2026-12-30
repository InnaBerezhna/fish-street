# Fish Street

A small game about a cat in an empty seaside town, made in Godot 4.8 for a two-day game jam. "Fish Street" is a working title.

This repository is the starting point for the jam. It holds a Godot project with no game in it yet, the design, the story, the maps, the balance, and the code that draws the game's look. The game itself is built here from scratch.

## What the game is

You are a young cat. The dogs kill you on the last day, and you wake a month earlier with the scar. Every day you cross the town over roofs, ledges and lanes, take a big fish from the leader of a hungry dog pack, and carry it to the one cat you will sleep beside that night. Your strength is how high you are standing when you drop on a dog. When one drop is not enough, the street freezes and cats and dogs take turns where they stand. You die often and always wake on the same morning, knowing more. The whole design is on one page in [design.md](design.md).

## Read in this order

1. [design.md](design.md): the game on one page, the foundations, the pillars, the list of features, what is decided, and the blanks still to fill.
2. [story.md](story.md): one month told from start to finish, and a second month that goes differently.
3. The feature notes in [features/](features/), one folder each. Start with [movement](features/movement/design.md), [the fight](features/fight/design.md), [the cats](features/cats/design.md) and [the dogs](features/dogs/design.md).
4. [docs/levels/](docs/levels/README.md): every map, route and thing in the town, with the checks that prove them. [docs/balance.md](docs/balance.md): the numbers and how they were tested.
5. [docs/look-two/](docs/look-two/README.md): the pictures the look aims at. `look/README.md`: the code that draws it and how to call it.
6. [docs/tech.md](docs/tech.md): which parts of Godot and which addons to use.
7. [docs/quality-bar.md](docs/quality-bar.md): the questions the game is judged by.
8. [JAM.md](JAM.md): the plan for the jam itself: three versions of done, the clock, what to cut, who does what on two machines, and prompts to copy.

## Four things to hold on to

**The five foundations.** They are at the top of [design.md](design.md), in the owner's words. Every design choice, document and review is checked against them.

**Gameplay goes first.** This is the owner's main rule for everything: any design, any place, any picture, any placement of a box. Before adding anything, say what the player does with it.

**What is here is a prototype, and the job is a real game.** The look code, the target pictures, the maps and the numbers are a prepared start. None of it is finished and none of it is a limit. The aim is a polished game that stands beside Super Mario Bros. Wonder for its platforming, Persona 5 Royal for its fights and ambushes, and Mario + Rabbids and Super Mario RPG for how the two blend. Borrow how those games are built. Copy nothing from them.

**Small on purpose.** One town, one month, five cats, a handful of rules, a new deal every run. When in doubt, cut.

## What is in the repository

| Path | What it holds |
|---|---|
| `design.md`, `story.md` | The design on one page and the story |
| `JAM.md` | The plan for the jam and the prompts |
| `features/` | One note per feature: its rules, its numbers, its open questions |
| `levels/` | The town as data (four places), a loader that builds it as grey boxes, a viewer and the checks. The layout is being rebuilt: 8 of its 20 checks fail in this first drop, and `docs/levels/` is not written yet |
| `balance/` | A model that plays a whole month with scripted players, about 550 months a second. `docs/balance.md`, the tuned numbers, is not written yet |
| `docs/look-two/`, `look/` | The look's target pictures and the code that draws the look: the animals (`look/animals/`), the sprite-stack things (`look/stack/`), the town's pieces (`look/town/`), the marks on the ground (`look/marks/`), the interface (`look/ui/`), the springs and soft bodies (`look/anim/`) and the effects (`look/fx/`) |
| `cutscene/`, `docs/cutscenes/` | The cut-scene player, which plays a list of beats in the game's own town, with the first cut-scene as data; and the scripts of all six cut-scenes with the format they are written in |
| `sound/` | Sound effects made in code (`sfx.gd`), the music player (`music.gd`), eight music loops built on one tune, and an audition scene. `Sound` and `Music` are autoloads (see `features/sound/design.md`) |
| `docs/tech.md` | The Godot technology list |
| `docs/quality-bar.md` | The bar |
| `addons/godot_ai/` | The editor plugin for the Godot AI MCP server |
| `.claude/skills/` | Game development skills for Claude Code, installed for this project only |
| `project.godot` | A Godot 4.8 project with no main scene yet. Physics is Jolt, and `Sound` and `Music` are autoloads |

**The kits are a first drop.** They were written the night before the jam and pass their own tests. Nobody has played any of it, and nobody has heard the music or the effects. The cats, the sprite-stack things and the interface are the furthest along. The dogs, the birds, the town's dressing and the town's layout are still being reworked, and a later commit replaces them.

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

Godot 4.8 is needed. On a Mac the binary is usually `/Applications/Godot.app/Contents/MacOS/Godot`; below it is written as `godot`. Godot's exit code does not show script errors, so read the output for lines with `SCRIPT ERROR` or `ERROR`.

```
godot --path . --editor                                               # open the project
godot --path . res://look/gallery.tscn                                # page through the look: Left and Right, N for noon or dusk, F for the fight's freeze
godot --path . res://sound/audition.tscn                              # hear the music states and the sound effects
godot --path . res://cutscene/demo/demo.tscn                          # watch the first cut-scene on a stand-in stage
godot --path . res://levels/viewer.tscn                               # look over the town as grey boxes
godot --headless --path . --script res://look/stack/selftest.gd       # check the sprite stacks
godot --headless --path . --script res://look/town/selftest.gd        # check the town's pieces
godot --headless --path . --script res://levels/checks/run_checks.gd  # check the town's layout; the last line is RESULT failed=N
godot --headless --path . --script res://sound/selftest.gd            # check the sound kit; the last line is SELFTEST PASS
godot --headless --path . --script res://balance/run.gd -- --only 1   # play 6000 months and print the first table
```

The Godot AI MCP server is registered in `.mcp.json` and talks to the editor through the plugin in `addons/godot_ai/`. It answers only while the editor is open on this project. It needs `uvx` on the path.

## Rules to keep

- Godot 4.8 and GDScript only, for the game, its tests and its tools.
- The look is made in code. No picture files in the game. The pictures in `docs/look-two/targets/` were made with an AI image tool as targets and must never ship.
- Do not recreate an existing game. No names, characters, art, levels or interface shapes from another game.
- Every screen and every action works with a controller alone.
- The same seed always gives the same month.

## Licences of what is included

- `addons/godot_ai/` is the Godot AI plugin, MIT licence, see `addons/godot_ai/LICENSE`.
- `.claude/skills/` holds skills from the awesome-gamedev-agent-skills collection, Apache-2.0, see `.claude/skills/GAMEDEV-SKILLS-LICENSE` and `.claude/skills/GAMEDEV-SKILLS-NOTICE`.
