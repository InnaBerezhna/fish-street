# The cut-scene player

## What a cut-scene is here

A list of beats that the game plays live, in its own town, with its own animals. There is no video file. A beat is one thing one animal does, held 3 to 6 seconds, with one camera move. A beat can carry a condition, so one script plays differently in different months. The scripts are in [docs/cutscenes](../docs/cutscenes/00-how-to-read.md), and every word the data uses is in [FORMAT](../docs/cutscenes/FORMAT.md).

| File | What it is |
|---|---|
| `director.gd`, `actor.gd` | Plays a cut-scene. The actor moves one animal's look node. |
| `world.gd` | What the game must answer. |
| `scenes/` | One data file a cut-scene. Only the first film is written. |
| `months.gd`, `demo/`, `selftest.gd` | Twelve sample months, a stand-in town with a player, and the checks without a window. |

## How the game plays one

```gdscript
var director := preload("res://cutscene/director.gd").new()
town_viewport.add_child(director)          # in the same viewport as the town
director.finished.connect(_on_finished)
director.play(preload("res://cutscene/scenes/a_month_back.gd").DATA, month, world)
```

- `month` is a Dictionary with the facts the conditions read. `Months.at(1, 1)` shows the shape.
- `world` extends `world.gd`: `actor`, `mark`, `solids`, `game_camera`, `day_pose`, `dial`, `set_dial`, `number`. Each has a harmless default.
- `Director.set_stage(scene, world)` first, only when the month has not already left the animals where the script expects them.
- The project needs `look/look.gd` and `look/ui/style.gd`.
Signals: `started`, `beat_began(index, id)`, `cue(name)`, `music(state)`, `problem(text)` and `finished(state)`. The director makes no sound: the game plays the cues and music.

**Control.** The director does not pause the game or block input. The game stops reading the player's moves, and stops its own cats and dogs, before `play`.

**Camera.** The director adds its own camera, starting where the game's camera stands, and makes it current. At the end it makes the game's camera current again. A last beat with `"stand": "day"` makes that change invisible.

**The end.** `finished(state)` gives `state.actors[name].at`, `heading` and `state`. Move the game's bodies there inside the handler, at once: when it returns, the look nodes go back onto the bodies. Dials stay where the last beat left them.

**Skip and pause.** Holding pause for 1 second skips, and the result is the same as a full play. A tap pauses. It reads the `pause` action, or Escape and the pad's Start. Losing focus pauses.

## From a script to a data file

One file in `scenes/`, holding `const DATA`. A row of the script becomes a beat: **When** is `when`, **Sec** is `seconds`, **Shot** is `shot`, **Does** is `acts`, **Sound** is `cues`, **Text** is `text`. Variants of a slot (1a, 1b) are separate beats with their own `when`. Beats play in array order, so write them in the order the script says they play.

Script 02, the first three beats that play when Tux lay against the old cat (1a, 2, 2b):

```gdscript
extends RefCounted

const DATA := {
	"id": "the-first-ten-days",
	"name": "The first ten days",
	"light": "dusk",
	"cast": {"tux": ["lane_east", "stand", "hollow"], "kitten": ["lane", "stand", "hollow"], "old": ["hollow", "lie", "lane"]},
	"beats": [
		{"id": "tux-lies-down", "who": "tux", "rank": 1, "when": "lay_against == old_cat", "seconds": 4.0,
			"shot": {"on": "tux", "with": ["old"], "size": 4.4, "stand": "right", "move": "hold"},
			"acts": [
				{"who": "old", "do": "lie"},
				{"who": "tux", "do": "carry", "on": true},
				{"who": "tux", "do": "walk", "to": "old", "gap": 1.1, "at": 0.0, "for": 1.8},
				{"who": "tux", "do": "carry", "on": false, "at": 2.0},
				{"who": "tux", "do": "lie", "at": 2.4},
				{"who": "kitten", "do": "walk", "to": "tux", "gap": 1.0, "at": 0.4, "for": 2.2},
				{"who": "kitten", "do": "sit", "at": 2.7},
			],
			"cues": [{"at": 0.0, "music": "silence"}, {"at": 2.6, "cue": "purr"}]},
		{"id": "the-dusk-frame", "who": "old", "rank": 1, "seconds": 5.0,
			"shot": {"move": "travel", "wide": true,
				"a": {"on": "old", "size": "mid", "stand": "right"},
				"b": {"on": "old", "size": "town", "stand": "high"}},
			"cues": [{"at": 0.0, "cue": "sea"}, {"at": 1.0, "cue": "dogs_far"}]},
		{"id": "the-kitten-climbs-on", "who": "kitten", "rank": 1, "when": "lay_against == old_cat", "seconds": 4.0,
			"shot": {"on": "kitten", "with": ["old"], "size": 3.4, "stand": "right", "move": "hold", "wide": true},
			"acts": [
				{"who": "kitten", "do": "stand"},
				{"who": "kitten", "do": "hop", "to": "old", "height": 0.5, "at": 0.4, "for": 0.6},
				{"who": "kitten", "do": "lie", "at": 1.2},
				{"who": "old", "do": "turn", "to": "kitten", "at": 1.8},
			]},
	],
}
```

These three play on the demo stage with no problem reported. In the picture the lying cats run into each other, and the kitten lands inside the old cat, not on him: see the table below.

## What scripts 02 to 06 need that the director cannot do yet

| Needed | Scripts and beats |
|---|---|
| Lie against, or on top of, another cat without overlapping | 02 1a, 2b; every dusk beat (03 and 04, 1a and 1e) |
| Turn the head or one ear without turning the body | 02 1d, 2b, 4; 03 1f, 3a, 4a; 04 1f, 3a, 4; 05 1a, 1c, 5e |
| Tail down | 02 9 |
| A dog goes over on its back, or goes flat (the animal kit has `back` and `flat`; no act sets them) | 03 7a; 04 6b; 06 6a |
| Hop sideways | 06 6b |
| A gate that swings, a shutter that lifts and comes down (no act or dial) | 02 7b; 03 6b; 04 6c; 05 1b, 4a, 4b, 9 |
| A bottle cap in the mouth, and a row of caps that grows (`carry` is the big fish only) | 03 1a, 4c; 04 1a; 06 1, 4, 5, 13 |
| Fish lying on the ground | 02 1a to 1c; 03 1a to 1e, 6c; 04 1a to 1e, 6d; 05 5e |
| A beat with no animal: the self-test fails a `who` of nobody | 02 5; 05 3e, 4b, 6 |
| A camera that travels round corners with a cat (`follow` is a straight rail) | 02 6, 9; 06 4, 7a to 7c |
| Places: the kitten's hole (inside too), the tomcat's wall, the grey cat's perch, the gate, the quay sand, the fish market | scripts 02 to 06; the demo stage has no marks for them |
| Self-test: it wants every month to fill 30 seconds of rank 1; script 03 has one with 25 on purpose, and 05 and 06 play only in months that reach them | 03, 05, 06 |
| Self-test: it reads only a file named `first...` as after a dusk | the files for scripts 03 to 06 |
| Demo player: it knows the opening frame of the first two cut-scenes only (`OPENINGS` in `demo/demo.gd`) | scripts 03 to 06 |

## Check one without a window

```
godot --headless --path . --import                      # once, on a fresh copy
godot --headless --path . --script res://cutscene/selftest.gd  # exit code 1 and a FAIL line for each fault
```

It plays every file in `scenes/`. A file with only a few beats fails on length until the rest is written.
## Watch one, and render a sheet (both open a window)

```
godot --path . res://cutscene/demo/demo.tscn -- --scene a_month_back
godot --path . res://cutscene/demo/demo.tscn -- --scene a_month_back --shots <full path of a folder>
```

The second saves a picture of every beat and `sheet.png`, then quits. `--scene` is the file's name. Also: `--month 1..12`, `--rank 1..3`, `--narrator`, `--from <seconds>`.
