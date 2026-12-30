# The look kit

This folder is the code that draws the game in Godot 4.8: the town, the animals, their movement, the marks, the effects and the screens. It uses flat colour with a dark ink line, and everything is drawn by code. It draws only: jumping, fighting and the rules are the game's job.

## The parts

| Part | What it draws or does | One call that makes something | What the player uses it for |
|---|---|---|---|
| `look.gd` | colours, materials, simple solids, sun, sky, sea, camera | `Look.box(parent, size, at, Look.WOOD, {"top": true})` | reads where a cat can stand |
| `shaders/` | flat colour, ink lines, dusk and the fight freeze | `Look.mat(Look.TEAL)` uses them | reads the same shapes at any time of day |
| [`animals/`](animals/README.md) | cats, dogs, birds | `Animal.make("tux")` | knows who is who and what they are doing |
| [`anim/`](anim/README.md) | springs, soft body, look-ahead, cloth | `Cloth.sheet(Vector2(3, 1.6), Look.PAPER)` | sees weight, a landing coming, a fright |
| [`stack/`](stack/README.md) | ten loose things as flat slices | `Stack.body("tin")` | bats, carries and climbs them |
| [`town/`](town/README.md) | the dressed places | `Dress.place("harbour_square", 1)` | finds a way across roofs and lanes |
| [`marks/`](marks/README.md) | shapes on the ground | `Marks.sight(dog_body, Marks.arc(7.0, 1.1))` | stays out of sight and out of reach |
| [`fx/`](fx/README.md) | five short bursts | `Fx.hit(self, dog_feet, true)` | knows that a hit counted |
| [`ui/`](ui/README.md) | street and fight display, menus, cut-scene bars | `Style.setup(get_viewport())`, then `Hud.Town.new()` | reads hearts, numbers and moves |
| `gallery.tscn`, `gallery/` | pages that show the parts | `godot --path . res://look/gallery.tscn` | not part of the game |

Each name is a `preload` of that part's script, for example `const Look := preload("res://look/look.gd")`.

## Colour rules

The names are constants in `look.gd`.

| Colour | Use it for |
|---|---|
| `INK` | lines, dark shapes, panels |
| `PAPER` (cream) | paper, light text, cats' chests, the top edge of anything a cat can stand on |
| `MARIGOLD` | what the player should look at: numbers, the chosen button, eyes |
| `TEAL` | the cats' side, the sea, the edge light, block shadows |
| `CORAL` | danger, and nothing else (`EAR` is the paler pink for ears and tongues) |

- Anything a cat can stand on gets `{"top": true}`, which paints the cream edge. The town dresser also sets the shader uniform `cap_pale` to 1, so the edge stays pale in shade and at dusk. For your own solids, set it on the material: `mat.set_shader_parameter("cap_pale", 1.0)`.
- No halftone dots anywhere. `Look.dots` and `Look.disc` keep their old names and draw flat tints.
- A crate or barrel with two dark bands is fixed: `Stack.make("crate", {"strapped": true})`, the same for `"barrel"`. One with no strap can be pushed.
- `Look.light(parent, "noon")` adds sun and sky; `Look.set_grade("dusk", sun)` changes the time.

## Cats' coats

The one white front paw belongs to Tux, the kitten (all three ages) and the old cat, and to no other cat. It is how the player reads that they are one line. The table of every coat is in [`animals/README.md`](animals/README.md).

## Seeing behind a house

Two tools, each for one use ([ASSUMPTION] for the owner to approve or change).

    const Ghost := preload("res://look/town/ghost.gd")
    Ghost.on(tux)                      # once for each animal, after it is in the tree
    Ghost.on(dog, Look.CORAL)

    Look.set_all(house, "veil", 1.0)   # 0.0 turns the house solid again

- **The ghost is the default and always on.** An animal hidden behind a wall shows as a flat shape, teal for a cat and coral for a dog. It tells the player where the danger is. It needs the Forward+ renderer.
- **The veil is for one house at a time:** the house that hides the player's own cat. The game switches it on when the cat has been behind it for about half a second and off when the cat comes out. The player then sees the ground, the crates and the dogs round the cat.
- **A veiled house still reads as a place to stand.** The walls fade; the cream top edge and the ink outline of a town house stay at full strength.

**On the dressed town today it is the ghost only.** The veil needs a house that is its own node, and the dresser does not build each house as one group yet (the task is in [`town/README.md`](town/README.md) under "Still off"). It works today on a house from `town/kit.gd`.

Still off: a veiled house casts no shadow, a veiled awning stops waving, and a box made with the `top` option of `Look.box` or `Look.slab` (not a town house) loses its cream edge while veiled.

## Project settings

The dressed town needs this in `project.godot`, or the log fills with "Too many instances using shader instance variables":

    [rendering]
    limits/global_shader_variables/buffer_size=1048576

The town also needs `res://levels/`. The loose things expect Jolt physics, and the screens expect the `canvas_items` stretch mode with the `expand` aspect.

## Checks and pictures

Run from the repository root. Results are from the last run on 30 December. Godot's exit code does not show script errors, so search the output for `SCRIPT ERROR`.

| Command | Result |
|---|---|
| `godot --headless --fixed-fps 60 --path . --script res://look/animals/selftest.gd` | 0 failures |
| `godot --headless --path . --script res://look/stack/selftest.gd` | 360 passed, 0 failed |
| `godot --headless --path . --script res://look/town/selftest.gd` | PASS |
| `godot --headless --path . --script res://look/ui/selftest.gd` | 85 checks, 0 failed |
| `godot --headless --fixed-fps 60 --path . --script res://look/fx/selftest.gd` | 36 checks, 0 failed |
| `godot --path . res://look/gallery.tscn -- --only base --shot <folder>` | 5 pictures |
| `godot --path . res://look/gallery.tscn -- --only animals --shot <folder>` | 40 pictures |
| `godot --path . res://look/gallery.tscn -- --only stack --shot <folder>` | 3 pictures |
| `godot --path . res://look/ui/shots.tscn -- --out <folder>` | 23 pictures |
| `godot --path . res://look/fx/sheet.tscn -- --out <folder>` | 1 picture |
| `godot --path . res://look/town/shot.tscn -- --what place --place harbour_square --at 30,21 --out <file.png> --ms` | 1 picture; 377 draw calls, 7.0 ms a frame |

Without `--shot` the gallery opens a window: Left and Right turn the page, N changes noon and dusk, F freezes, Esc quits.

## Speed

A test showroom with one town place dressed (the laundry), two cats, three dogs and the street screen ran at 143 to 146 frames a second on an Apple M4 Max with a 144 Hz screen. That is the screen's own limit, so the spare room is unknown. Other work was loading the machine. The other three places, the fight screen, dusk and a weaker computer were not timed.

## Not finished

- The look-ahead does nothing until the game sets `animal.feel.ray` ([how](animals/README.md)).
- `fx/sound.gd` makes no sound.
- The town kit draws and does not collide: solid ground comes from the level data in `levels/`, not from this kit.
- The gallery has no pages for the town, the marks, the effects or the screens; some have their own commands above.
- Nothing calls `bounce()` on an awning; the game does that when a cat lands.
