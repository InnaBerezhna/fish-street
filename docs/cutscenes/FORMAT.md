# The format of a cut-scene

A cut-scene is data: one GDScript file in `cutscene/scenes/` that holds one Dictionary named `DATA`. The director (`cutscene/director.gd`) plays it. What the self-test checks is at the end of this page.

A script written in prose is fine, as long as every beat gives the fields below. Words in `code type` are the exact words the data uses. The examples are from the first film, `cutscene/scenes/a_month_back.gd`. "Not in the film" marks a word the code understands and the film does not use; its example is made up.

## The cut-scene

| Field | What it is | Example |
|---|---|---|
| `id` | The file's name with dashes. | `"a-month-back"` |
| `name` | The name shown in notes and on the sheet. | `"A month back"` |
| `light` | The light it starts in: `noon`, `dusk` or `morning`. Read by `set_stage` only. | `"noon"` |
| `start` | Where the dials stand when it starts. Read by `set_stage` only. | `{"tin": 0.0, "kitten": 1.0, "dogs": 3, "thin": 1.0}` |
| `cast` | Each animal: a mark, or `[mark, pose, mark it faces]`. `set_stage` puts it there. An animal not listed is still taken if an act names it. | `"tux": ["fall", "stand", "fall_face"]` |
| `beats` | The list of beats, in the order they play. | 16 beats |

`set_stage` is for a demo, a test or a film that opens the game. In a month in progress the game leaves its own animals where they are.

## A beat

A beat is one thing that one animal does, with one camera move.

| Field | Needed | What it is | Example |
|---|---|---|---|
| `id` | yes | A short name, unique in the cut-scene. | `"tux-dies-at-the-corner"` |
| `who` | yes | The animal the beat belongs to. The self-test checks that it is in the picture and big enough, so it must be an animal in the cut-scene. | `"tux"` |
| `rank` | yes | 1, 2 or 3. The rank 1 beats alone should run 30 seconds or more. | `1` |
| `seconds` | yes | 3 to 6. | `4.0` |
| `shot` | yes | The camera. See "The shot". | `SNIFF_SHOT` |
| `when` | no | The condition. Left out or `""` means every month. | `"scar == ear"` |
| `acts` | no | What the animals do. See "Acts". | `[{"who": "tux", "do": "still"}]` |
| `back` | no | `true` runs time backwards: walks play in reverse, the animal moving tail first. | `true` |
| `dials` | no | Where the dials stand at the end of the beat. Each moves there smoothly. | `{"sun": -360.0}` |
| `numbers` | no | Numbers that rise over an animal or a place. | `[{"on": "roadleader", "value": 20, "at": -2.0}]` |
| `cues` | no | Sound. `{"at": seconds, "cue": name}` or `{"at": seconds, "music": state}`. The director only announces them. | `[{"at": 1.7, "cue": "kitten_meow"}]` |
| `text` | no | One piece of text on the picture. See "Text". | `{"count": "Ten days left"}` |
| `narrator` | no | A line and its voice file, shown and played only when the narrator is on. At most 4 in a cut-scene, ten words each. | `{"say": "Your ear tears a month from now.", "voice": "res://voice/month-back-07-ear.ogg"}` |
| `still` | no | The second at which the sheet takes its picture and the self-test checks the framing. Left out: 62 percent of the way in. Not the cat state `still`. | `1.8` |
| `tux` | no | An extra framing check: `in` (Tux is inside the picture) or `over_old` (Tux looks larger than the old cat). | `"over_old"` |

### Conditions

| Fact | Holds | Example |
|---|---|---|
| `lay_against` | The cat Tux lay against at the last dusk: `old_cat`, `kitten`, `tomcat`, `grey` or `nobody`. | `lay_against == old_cat` (not in the film) |
| `nights` | Nights each cat has had: `nights.old_cat`, `nights.kitten`, `nights.tomcat`, `nights.grey`. | `nights.grey >= 2` (not in the film) |
| `left` | The cats who have left town. | `left has old_cat` (not in the film) |
| `kitten_finished` | The kinds of dog the kitten has finished. `!= []` means any at all. | `kitten_finished has terrier` (not in the film) |
| `scar` | `ear`, `limp`, `claw` or `none`. | `scar == ear` |
| `days_left` | 30, 20, 10 or 0. | `days_left == 20` (not in the film) |
| `way_out` | `road`, `wall`, `shutter` or empty before the end. | `way_out == wall` (not in the film) |
| `walks_out` | Who leaves town: `kitten`, `tomcat`, `grey`. | `walks_out has grey` (not in the film) |
| `most_used_way` | `ground`, `roofs`, `dogs` or `none`. | `most_used_way == ground` (not in the film) |

The old cat is `old_cat` in a condition and `old` as an animal.

The tests are `==`, `!=`, `>=`, `<=`, `>`, `<` and `has`, each written as three words. `not` in front turns a test round. Tests are joined with `and`: `not nights.grey >= 2 and lay_against != grey`. There is no `or`: write two beats. A condition the director cannot read is false.

### The shot

| Field | What it is | Example |
|---|---|---|
| `move` | `hold`, `push_in`, `pull_back`, `pan`, `follow`, `tour` or `travel`. Left out: `hold`. | `"travel"` |
| `on` | The subject: an animal or a mark. Not used by `tour` and `travel`. | `"kitten"` |
| `with` | Others that must also be in the picture. | `["tux"]` |
| `size` | `close` (3.4 m away), `mid` (8 m), `wide` (24.3 m, the game's view), `town` (60 m, one valley), or a number of metres. | `3.1` |
| `stand` | `game`, `low`, `left`, `right`, `high`, `day` (the frame the day starts from), `stay` (where the camera is; with `"enter": "cut"`, the game's own frame at once), or `[turn, tilt]` in degrees. | `[62, 9]` |
| `room` | The side left open for the subject: `left`, `right` or `none`. Left out, the side it faces. | `"left"` |
| `lift` | Metres above the subject's feet that the camera aims. A larger number sets the subject lower. | `0.12` |
| `enter` | `blend` (the default: travels from the last shot, high enough that no wall fills the picture on a long way) or `cut`. The first beat always blends from the game's camera. | `"cut"` |
| `ease` | `in_out` (default), `out` or `in`, for `push_in`, `pull_back` and `pan`. | `"out"` |
| `amount` | How far `push_in` comes in (0.16) or `pull_back` goes out (0.22), as a share of the distance. | `0.3` (not in the film) |
| `to`, `to_size`, `to_with` | What a `pan` ends on, its size, and who else is in that frame. | `"to": "tin"` (not in the film) |
| `a`, `b` | For `travel`: the framing it goes from and the framing it goes to, each with its own `on`, `size`, `stand`, `room`, `lift`. | `"a": AT_CORNER, "b": HEAD` |
| `wait` | For `travel`, `push_in` and `pull_back`: seconds the camera rests on the first framing before it goes. | `2.4` |
| `head` | Inside `a` or `b`: metres from the feet forward to the head, for a picture the head fills. | `0.27` |
| `stops` | For `tour`: two or more framings visited in turn, resting 1 second on each. | `[{"on": "roadleader", "size": 7.0}, {"on": "way_wall", "size": 22.0}]` (not in the film) |
| `wide` | `true`: the subject is meant to be small; skip the size and third-line checks. | `true` |
| `fills` | `true`: the subject is meant to run past the edges; skip the framing checks. | `true` |

`follow` rides a straight rail from where the subject starts to where it ends. A film that ends at home should end with `"stand": "day"`, so the game takes over on the same frame.

### Acts

An act is `{"who": animal, "do": act, "at": seconds into the beat}` plus its own fields. `at` left out means 0. A moving act takes `for` (seconds). Left out: `hop` 0.55, `step` 0.7, `sniff` 1.1, `nose` 0.9, `wiggle` 0.9, `step_short` 1.2, and the others run to the end of the beat. An act not in this table stops the cut-scene from playing.

The animals are whatever the game's `actor()` knows. The demo stage has `tux`, `kitten`, `old`, `tomcat`, `grey`, `leader`, `roadleader`, `shade` (the pale shape of the black cat) and `dog1` to `dog6` (terrier, hound, whippet, terrier, hound, whippet).

| Act | Fields | What the animal does | Example (in `who`, `do` order) |
|---|---|---|---|
| `walk` | `to`, `via` (marks), `gap` (metres short) | Walks there. | `old walk to "lane_west", "for": 2.9` |
| `run` | the same | Runs there. | `kitten run to "lane"` (not in the film) |
| `hop` | `to`, `height` (metres above the higher end) | Jumps there in one arc, to the target's feet. | `tux hop to "gutter_up", "for": 0.6` |
| `step` | `by` (metres, minus is backwards) | Steps or backs off without turning. | `kitten step "by": -0.45` |
| `step_short` | `by` (0.45) | Two uneven steps, the lame leg. | `tux step_short "at": 3.0` |
| `circle` | `around`, `radius`, `turns` | Walks round it. | `tux circle "around": "old", "radius": 1.15` |
| `turn` | `to` | Turns its body to face it. | `kitten turn to "tux"` |
| `sit` | | Sits and stays sitting. | `tux sit` |
| `stand` | | Stands. | `tux stand` |
| `sleep` | | Lies asleep. | `kitten sleep "at": 3.1` |
| `lie` | | Lies with a calm face, eyes open. | `old lie` |
| `still` | | Lies with eyes shut flat: dead. | `tux still` |
| `open_eyes` | | Opens its eyes; ends `still`. | `tux open_eyes "at": 0.5` |
| `eat`, `crouch`, `give_up` | | Takes that pose. | `tux crouch` (`eat` and `give_up` are not in the film) |
| `alert` | | Ears forward, stays so. | `leader alert "at": 1.0` |
| `wake` | | From sleep to standing, with a stretch. | `tux wake "at": 2.6` |
| `tap` | | One tap with the white front paw. | `tux tap "at": 3.5` |
| `groom` | | Washes its paw once. | `old groom "at": 0.6` |
| `meow` | | Opens its mouth and calls. | `kitten meow "at": 1.7` |
| `flinch`, `shake`, `claw`, `pounce` | | Starts back; shakes its head; the game's claw and pounce. | `tux shake` (not in the film) |
| `sniff` | `to` | Leans its nose in twice. | `kitten sniff to "tux"` |
| `nose` | `to` | Leans in once: noses touch. | `kitten nose to "tux"` (not in the film) |
| `press_head` | `to` | Leans its head against the other and stays. | `tux press_head to "old"` (not in the film) |
| `push` | | Leans its weight forward, then eases off. It moves nothing else. | `old push "at": 1.3` (not in the film) |
| `wiggle` | | The wiggle before a pounce. | `kitten wiggle` (not in the film) |
| `face` | `as`: `calm`, `alert`, `squint`, `focus`, `angry`, `hurt`, `fright`, `sleep`, or `""` to let go | Holds that face. | `kitten face "as": "alert"` |
| `carry` | `on`: true or false | The big fish in its mouth. | `roadleader carry "on": true` |
| `place` | `to`, `toward`, `up` (metres) | Is put there at once. Only out of the picture. | `tux place to "tux_roof", "toward": "tux_roof_face"` |
| `hide`, `show` | | Taken out of the town or put back. Only out of the picture. | `dog1 hide` (`show` is not in the film) |

### The dials

| Dial | Value | What it turns | Example |
|---|---|---|---|
| `sun` | Degrees: 0 noon, -90 sunrise, 90 sunset. Past either end it sweeps through more days. | Sun, shadows, colour of the light. | `-1130.0` |
| `tin` | 0 empty to 1 full | The fish in the tin. | `1.0` |
| `kitten` | 0 the first morning to 1 almost Tux's size | The kitten's size. | `0.5` |
| `dogs` | A count | Dogs in the lanes. | `3` |
| `thin` | 0 fat to 1 thin | How thin the dogs are. | `1.0` (in `start`) |
| `shade` | 0 to 1 | The pale shape where Tux lay: there as the dial leaves 0, gone by 0.3. | `1.0` |
| `signs` | 0 or 1 | The piece of wall and the shutter under the 9 and the 7. | `1.0` |

The dial `back` is set by the director from the beat's `back`. The other dials stay where the last beat left them.

### Numbers

`{"on": "leader", "value": 12, "at": 1.1}`, on an animal or a mark. The number rises over it and stays to the end of the cut-scene, or until a beat names it with `"gone": true`, as in `{"on": "num_20", "gone": true}`. An `at` below 0 means it is already standing. `faded` draws it as one of the old numbers at the edge of town; naming a standing number again with `faded` turns it pale.

### Text

- A cat's line: `{"who": "kitten", "say": "Which way?"}`. It stands by the cat who says it. Only lines from the story.
- The count of days: `{"count": "Twenty days left"}`. It stands low on the left.
- A caption: `{"caption": "Time runs back one month."}`. Large, at the top in the middle. Only "A month back" has captions (the cut-scenes note, rule 6).
- The month may carry `marks`, a Dictionary of name to place. They come before the scene's own marks and the town's, and the cast is put on them again. The game uses it to say where Tux died.
- A title: `{"title": "ONE MONTH EARLIER"}`. The largest line, in the middle of the picture. A `caption` in the same beat then stands under it.

One beat can hold several of these. Two more fields say when:

- `from`: the second at which the title and the caption come in. Left out: 0.
- `until`: the second by which a cat's line is gone. Left out: the end of the beat. The last beat of the film has `"until": 2.5` for the old cat's line and `"from": 2.6` for the title.

Without them a text shows for the whole beat, less a short fade at each end. Give it 3.5 seconds or more.

### Marks

A mark is a named place in the town. The game's `mark()` answers for it. The demo stage (`cutscene/demo/stage.gd`, `MARKS`) has, among others:

| Mark | Where |
|---|---|
| `roof`, `roof_edge`, `ledge`, `porch` | The laundromat where every day starts, and the steps down from it. |
| `hollow`, `tin` | The old cat's hollow and the fish tin. |
| `lane`, `lane_west`, `lane_east`, `gutter` | The lane below and the way round above it. |
| `corner`, `stairs`, `quay`, `road`, `leader_post` | The corner, the quay, the road out, where the next leader stands. |
| `way_road`, `way_wall`, `way_shutter` | The three ways out. |
| `away`, `gone` | Out of every picture, for an animal that is not in the beat. |
| `num_20`, `num_9`, `num_7` | Where the first film stands the three faded numbers. |

The first film's other spots (`fall`, `pack_a`, `tux_roof` and so on) are in the same table. A missing mark is reported only when it is the camera's subject or a pan's end; an act that walks to it does nothing.

## One full beat

```gdscript
{
	"id": "the-kitten-sniffs-the-ear", "who": "kitten", "tux": "in", "rank": 1,
	"when": "scar == ear", "seconds": 4.0, "still": 1.0,
	"shot": {"on": "kitten", "with": ["tux"], "size": 3.1, "stand": [62, 9], "move": "hold", "enter": "cut"},
	"acts": [
		{"who": "tux", "do": "crouch"},
		{"who": "kitten", "do": "stand"},
		{"who": "kitten", "do": "sniff", "to": "tux", "at": 0.5, "for": 1.0},
		{"who": "kitten", "do": "face", "as": "alert", "at": 1.6},
		{"who": "kitten", "do": "step", "by": -0.45, "at": 1.6, "for": 0.6},
		{"who": "kitten", "do": "step", "by": 0.45, "at": 2.5, "for": 0.6},
		{"who": "kitten", "do": "face", "as": "", "at": 3.0},
		{"who": "kitten", "do": "sniff", "to": "tux", "at": 3.1, "for": 0.8},
	],
	"cues": [{"at": 0.6, "cue": "sniff"}, {"at": 3.2, "cue": "sniff"}],
	"narrator": {"say": "Your ear tears a month from now.", "voice": "res://voice/month-back-07-ear.ogg"},
}
```

## What the self-test checks

- Every beat that plays is 3 to 6 seconds.
- In all twelve sample months the beats come to 30 to 60 seconds, and the rank 1 beats to 30 or more.
- Every act is one the actor has, and the director reports no problem (an animal not in town, a camera subject that does not exist).
- In sample months 1 to 3, each beat's picture passes the framing check for its `who`.

It does not check that acts fit inside their beat, the last beat, or the narrator's lines. Check those by eye.
