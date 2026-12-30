# The town kit

## Dress a place

    const Dress := preload("res://look/town/dress.gd")
    var made := Dress.place("harbour_square", 1)      # or Dress.place(["laundry", "fish_market"], seed)
    add_child(made["node"])
    camera_target = made["at"].call(30, 21)           # the standing point of tile (30, 21)

`made` also holds `town` (the level data), `numbers`, `gates`, `cloth` and `loose` for the parts that move.
The seed changes colours, windows and washing, and never what can be stood on. The kit adds no collision.
It needs `res://look/` and `res://levels/`.

To stand a body of your own where the level data has a crate, a barrel or a pot (the stack kit's `Stack.body`),
leave them out of the dressing and read where they were:

    var made := Dress.place("laundry", 1, {"skip": ["loose", "crate", "barrel", "dryer"]})
    for s: Dictionary in made["skipped"]:     # type, at (north-west corner on its floor), size, note
        pass

The level data still counts a crate or barrel as solid ground, so the game must handle its collision too.

A crate or barrel with a strap (two dark bands) is fixed; one with no strap can be pushed. The dresser straps all it
draws and `Stack.body` has none, so skip only what the player should push: the maps use fixed crates as steps.
For each skipped crate or barrel, put `Stack.body(type)`
at `at + Vector3(x + 0.5, y, z + 0.5)` for x, y, z under `size`; for `"dryer"` use `"washer"`. For each skipped
`"loose"` use `Stack.body(Kit.stack_kind(note))` at `at + Vector3(0.5, 0, 0.5)`; jars, floats and tiles stay drawn.

## One project setting, required

    [rendering]
    limits/global_shader_variables/buffer_size=1048576

Every mesh takes instance shader slots. One place runs at 262144, but the whole town (25,644 meshes) does not;
it ran at 524288, and 1048576 leaves room for the animals and a second dressing. Too small fills the log with
"Too many instances using shader instance variables".

## An animal hidden by a house

It shows through as a flat shape of itself with an ink outline (cats teal, dogs coral). The house stays solid.
Call once for each animal, after it is in the tree:

    const Ghost := preload("res://look/town/ghost.gd")
    Ghost.on(tux)
    Ghost.on(dog, Look.CORAL)

Use both: this outline is always on; the veil (`Look.set_all(house, "veil", 1.0)`) goes only on the one house hiding the
player's cat, after about half a second, and off when the cat is out. See "Seeing behind a house" in `look/README.md`.
Still off:

- A veiled house casts no shadow.
- On the dressed town, only the outline works. The veil works on a house built on its own. Task: in `structure.gd`,
  build each house's walls and roof as its own pair of meshes; in `dress.gd`, hang that house's windows and doors under the
  same node and return the nodes in `made["houses"]`. Harbour Square has about 60 such blocks and the four places about 262.
  At 2 to 4 more draw calls each (an estimate, not measured), the Square goes up by 120 to 240 from 441.

The ghost needs Forward+ and uses the stencil
buffer (value 1). Anything opaque that hides an animal shows it through, awnings and the thin rails of a railing
included. Meshes added to an animal after the call are not covered.

## The cream edge in shade

The look shader's uniform `cap_pale` (0 by default, set to 1 by the dresser) keeps the cream top edge pale in shade and at dusk.

## Self-test

    godot --headless --path . --script res://look/town/selftest.gd

It must print `TOWN SELFTEST: PASS` and no `SCRIPT ERROR` line.

## What the player does with each piece

A cream top edge marks every place a cat can stand. Sizes are in tiles.

| In the level data | What the player does with it |
|---|---|
| `house`, `tall`, `shed` roofs (three tones, a seam between) | runs on it and jumps to the next one |
| `wall` beside a roof (low parapet, cream cap) | walks its top; a dog's sight stops at it |
| `railing` beside a roof | walks the rail, and watches the lane through it |
| gap of 1 to 3 tiles in a parapet or railing (teal threshold) | slips through without a jump |
| `chimney` | jumps up on it; cover from the crow |
| `tin` | dry it is a floor, wet the cat slides |
| `tiles` (cracked strip, coral sides) | crosses without stopping, or goes round |
| `plank` | crosses a gap on it |
| `wire`, `rail` (marigold end posts) | walks it like a tightrope |
| `balcony` | a step of the ledge road, with room to hide under |
| `jetty`, `boat` | walks out over the water; the deck catches a bad jump |
| `awning`, `line` | bounces higher |
| terrace wall windows, doors and pipes | nothing: flat paint with no cream top |
| shut gate, 4 high, points on top, weight painted on both faces | reads the weight; too tall to jump |
| rock faces: small arched windows and ivy | nothing: scenery, no pipe because a pipe means a way up |

A block type that `town.gd` does not list yet is drawn as a ledge (a `railing` as a railing). The levels
loader itself still stops on such a type, so add it to `BLOCKS` before the game calls the loader.

`demo.gd` is a made-up strip with every playable piece, for pictures: `shot.tscn -- --what playables`.
