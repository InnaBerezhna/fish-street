# The format of a cut-scene

A cut-scene is data: one GDScript file in `cutscene/scenes/` that holds one Dictionary named `DATA`. The director (`cutscene/director.gd`) plays it. The self-test (`cutscene/selftest.gd`) refuses a file that breaks any rule on this page, and names the beat.

A script written in prose is fine, as long as every beat gives the fields below. Words in `code type` are the exact words the data uses.

## The cut-scene

| Field | What it is |
|---|---|
| `id` | The file's name with dashes: `a-month-back`, `the-first-ten-days`. |
| `name` | The name shown in notes: "A month back". |
| `light` | The light it starts in: `noon` or `dusk`. |
| `cast` | Where each animal stands when the cut-scene starts: `{"kitten": "corner", "tux": "roof"}`. An animal not listed here cannot act. |
| `beats` | The list of beats, in the order they play. |

## A beat

A beat is one thing that one animal does, with one camera move.

| Field | Needed | What it is |
|---|---|---|
| `id` | yes | A short name, unique in the cut-scene: `kitten-waits`. |
| `rank` | yes | 1, 2 or 3. The rank 1 beats alone must run 30 seconds or more in every month. |
| `when` | no | The condition. Left out or `""` means every month. See "Conditions". |
| `seconds` | yes | 3 to 6. |
| `shot` | yes | The camera. See "The shot". |
| `acts` | no | What the animals do. See "Acts". |
| `back` | no | `true` makes time run backwards for this beat: every walk in it is played in reverse, with the animal moving tail first. |
| `dials` | no | Where the world's dials stand at the end of the beat. Each one moves there smoothly over the beat. See "The dials". |
| `numbers` | no | Numbers that rise over an animal or a place. See "Numbers". |
| `cues` | no | Sound. A list of `{"at": seconds, "cue": name}` and `{"at": seconds, "music": state}`. The director only announces them. |
| `text` | no | One piece of text on the picture. See "Text". |
| `narrator` | no | `{"say": "At most ten words.", "voice": "res://voice/file.ogg"}`. Shown and played only when the narrator is switched on. At most 4 in one cut-scene. |

### Conditions

A condition is read against the month. These are the month's facts:

| Fact | Holds | Example |
|---|---|---|
| `lay_against` | The cat Tux lay against at the last dusk: `old`, `kitten`, `tomcat`, `grey` or `""`. | `lay_against == old` |
| `nights` | How many nights each cat has had. | `nights.grey >= 2` |
| `left` | The cats who have left town. | `left has old` |
| `kitten_finished` | The kinds of dog the kitten has finished. | `kitten_finished has terrier` |
| `scar` | `ear`, `limp`, `claw` or `""`. | `scar == ear` |
| `days_left` | 30, 20, 10 or 0. | `days_left == 20` |
| `way_out` | `road`, `wall`, `shutter` or `""`. | `way_out == wall` |
| `walks_out` | The cats who leave with Tux. | `walks_out has grey` |
| `most_used_way` | `ground` or `roofs`. | `most_used_way == ground` |

The tests are `==`, `!=`, `>=`, `<=`, `>`, `<` and `has`. `not` in front turns a test round. Tests are joined with `and`: `not nights.grey >= 2 and lay_against != grey`. There is no `or`: write two beats.

### The shot

| Field | Needed | What it is |
|---|---|---|
| `on` | yes | The subject: an animal or a mark. |
| `with` | no | Other animals or marks that must also be in the picture. |
| `size` | yes | `close` (a face can be read), `mid` (two or three animals), `wide` (the game's own view, a street) or `town` (the whole valley). |
| `stand` | yes | Where the camera stands: `game` (the game's own angle, from the sea side, looking down), `low` (down at the animals' eye level), `left` or `right` (swung to that side of the subject), `high` (above, to show a layout) or `day` (the frame the next day starts from). |
| `room` | no | The side of the picture left open for the subject to look or walk into: `left` or `right`. Left out, the camera gives the room to the side the subject faces. |
| `move` | yes | One of `hold`, `push_in`, `pull_back`, `pan`, `follow`. |
| `to` | for `pan` | What the pan ends on: an animal or a mark. |
| `ease` | no | `in_out` (the default: a soft start and a soft stop), `out` (a soft stop) or `in` (a soft start). There is no straight-line move. |
| `enter` | no | `blend` (the default: the camera travels from the last shot, over walls and never through one) or `cut`. The first beat always blends from the game's camera. |

The last beat of every cut-scene is rank 1, has no condition, and its shot has `"stand": "day"`: it ends on the frame the next day starts from.

### Acts

An act is `{"who": animal, "do": act, "at": seconds into the beat}` plus the act's own fields. `at` left out means 0. An act that takes time has `for` (seconds); left out, it lasts to the end of the beat. Every move starts and stops softly.

The animals: `tux`, `kitten`, `old`, `tomcat`, `grey`, `leader`, `terrier`, `hound`, `whippet`, `bulldog`. A dog of the pack is `dog1` to `dog6`.

| Act | Fields | What the animal does |
|---|---|---|
| `walk` | `to` (a mark or an animal), `via` (a list of marks), `gap` (metres to stop short) | Walks there. |
| `run` | the same | Runs there. |
| `hop` | `to`, `height` (metres above the higher end) | Jumps there in one arc. |
| `step` | `by` (metres, minus is backwards) | Steps forward or backs off without turning. |
| `circle` | `around` (a mark or an animal), `radius` (metres), `turns` | Walks round it. |
| `turn` | `to` | Turns to face it. |
| `sit`, `stand`, `sleep`, `eat`, `crouch`, `alert`, `give_up` | | Takes that pose and keeps it until another one. |
| `tap` | | Taps once with the white front paw. Two acts make the old cat's double tap. |
| `sniff` | `to` | Leans its nose in twice. |
| `nose` | `to` | Touches noses. |
| `meow` | | Opens its mouth and calls. |
| `flinch` | | Starts back, ears flat. |
| `shake` | | Shakes its head and ears once. |
| `wiggle` | | The kitten's wiggle before a pounce. |
| `pounce`, `claw` | | The game's own pounce and claw. |
| `wake` | | From sleep to standing, with a stretch. |
| `face` | `as`: `calm`, `alert`, `squint`, `focus`, `angry`, `hurt`, `fright`, `sleep`, or `""` to let go | Holds that face. |
| `carry` | `on`: true or false | The big fish in its mouth. |
| `place` | `to` | Is put there at once. Only for an animal that is out of the picture. |
| `hide`, `show` | | Is taken out of the town or put back. Only out of the picture. |

### The dials

| Dial | Value | What it turns |
|---|---|---|
| `sun` | Degrees: 0 is noon, -90 sunrise, 90 sunset. It can go past either end to sweep through several days. | The sun, every shadow and the colour of the light. |
| `tin` | 0 (empty) to 1 (full) | The fish in the tin. |
| `kitten` | 0 (the first morning) to 1 (almost Tux's size) | The kitten's size. |
| `dogs` | A count | How many dogs are in the lanes. |
| `thin` | 0 (fat) to 1 (thin) | How thin the dogs are. |

### Numbers

`{"on": animal or mark, "value": 12, "at": seconds, "faded": false}`. The number rises over it and stays until the cut-scene ends. `faded` draws it as one of the three old numbers at the edge of town.

### Text

- A cat's line: `{"who": "kitten", "say": "Which way?"}`. It stands by the cat who says it. Only lines from the story.
- The count of days: `{"count": "Twenty days left"}`. It stands in the lower third of the picture.

A text shows for the whole beat, less a short fade at each end. Give it a beat of 3.5 seconds or more.

### Marks

A mark is a named place in the town. The stage of the two demo cut-scenes is the home valley from the level data, and it has these marks:

| Mark | Where |
|---|---|
| `roof` | The roof of the laundromat, where every day starts. |
| `roof_edge` | The front edge of that roof, over the porch. |
| `ledge` | The ledge one step down from the roof. |
| `porch` | The porch with the dryers. |
| `hollow` | The old cat's hollow in the front of the laundromat. |
| `tin` | The fish tin on the edge of the porch. |
| `lane` | The lane in front of the porch. |
| `lane_west`, `lane_east` | The two ends of that lane. |
| `corner` | The corner of the lane where the kitten waits. |
| `gutter` | The way round by the gutter, above the lane. |
| `stairs` | The foot of the stairs down to the quay. |
| `quay` | The quay below. |
| `road` | The road out of town, at the edge of the valley. |
| `edge_road`, `edge_wall`, `edge_shutter` | Where the three faded numbers stand. |
| `leader_post` | Where the next day's leader stands. |

A script may ask for a new mark by name. A mark the stage does not have fails the self-test with the beat's name.

## One full beat

```gdscript
{
	"id": "kitten-sniffs-the-ear",
	"rank": 1,
	"when": "scar == ear",
	"seconds": 5.5,
	"shot": {"on": "kitten", "with": ["tux"], "size": "close", "stand": "low", "room": "left",
		"move": "push_in", "ease": "out", "enter": "blend"},
	"acts": [
		{"who": "tux", "do": "sit"},
		{"who": "kitten", "do": "walk", "to": "tux", "gap": 0.5, "at": 0.0, "for": 1.2},
		{"who": "kitten", "do": "sniff", "to": "tux", "at": 1.3},
		{"who": "kitten", "do": "step", "by": -0.5, "at": 2.4, "for": 0.7},
		{"who": "kitten", "do": "face", "as": "alert", "at": 2.4},
		{"who": "kitten", "do": "step", "by": 0.5, "at": 3.5, "for": 0.8},
		{"who": "kitten", "do": "sniff", "to": "tux", "at": 4.3},
	],
	"back": false,
	"dials": {"sun": -40.0},
	"numbers": [],
	"cues": [{"at": 1.3, "cue": "sniff"}, {"at": 0.0, "music": "morning"}],
	"text": {},
	"narrator": {"say": "Yesterday the ear was whole.", "voice": "res://voice/month-back-03.ogg"},
}
```

## What the self-test checks in a script

- Every act, animal, mark, dial, move, size, stand and easing is one of the words on this page.
- Every beat is 3 to 6 seconds, and every act fits inside its beat.
- For six sample months, the beats that play come to 30 to 60 seconds, and the rank 1 beats alone to 30 or more.
- The last beat is rank 1, has no condition and stands at `day`.
- No more than 4 narrator's lines, none over ten words.
