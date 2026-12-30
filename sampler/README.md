# Sampler

One scene in which the kits meet: a town place from the level data, the animals, a few loose things, the two screens and the morning music.
It is not the game: there is no jumping and there are no rules, and the game is built from the kits, not from this folder.
Open it from the folder that holds `project.godot`: `godot --path . res://sampler/sampler.tscn` (the first time on a machine, run `godot --headless --path . --import` once).
Left stick or WASD walks, 1 to 4 pick the place, N is noon or dusk, G is the fight screen, held Tab shows the rest of the street screen, Esc quits.
Pictures of every place: `godot --path . res://sampler/sampler.tscn -- --shots <folder>`. The first cut-scene on the dressed town: `godot --path . res://sampler/film.tscn`.

## Town walk (walk.tscn)

Tux on foot in the whole dressed town, with the collision from `levels/collide/`, to try the maps and feel whether crossing them is fun. It is a tool, not the game's movement: no dogs, no fight.

    godot --path . res://sampler/walk.tscn

WASD, arrows or left stick walk; Space or A jumps, held for higher; Shift or B sneaks; R or Back goes to the laundromat roof; 1 to 4 start at Road End, the Laundry, the Fish Market, Harbour Square; Esc quits. A cat that falls in the sea starts again where it last started.

Check, about 10 s: `godot --headless --path . res://sampler/walk.tscn -- --check` (exit 1 on failure; also read the log for script errors). Picture: `-- --shot <file.png>`.

For the jam's builder: `walk.gd` is a `CharacterBody3D` cat on the kit's town, with run, jump, gravity, coyote time and jump buffer from `levels/metrics.gd`, a 0.05 s crouch before take-off (`animal.crouch()`), a claw catch and the awning bounce. Variable jump cuts the rising speed by `CUT` on release, as the earlier grey-box of the fight did, so a quick tap rises about 0.6 tiles and a held jump 2.9.

Tux has the look-ahead ray (`tux.feel.ray = Probe.physics(cat, 1)`), so he braces before a landing and squints at a wall: this is the scene to watch that in. The walk puts in no loose `Stack.body` things, so the no-strap rule has nothing to change here; crates and barrels are the town's fixed ones.
