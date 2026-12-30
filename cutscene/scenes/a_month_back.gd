extends RefCounted
## "A month back": it plays after the opening death. The only source is docs/cutscenes/01-a-month-back.md.
## Two cats on the last day (Tux, the kitten), three a month back (the old cat, ivory).
## What the player must know when it ends: it is Tux who has gone back a month and he carries his scar; three
## numbers stand at the edge of town; today's leader holds the big fish; the old cat is alive.

## The head and its torn ear fill the picture in beats 4 and 5: the same camera at the corner and on the roof,
## so Tux can be moved from one to the other while nothing else can be seen.
const HEAD := {"on": "tux", "size": 1.6, "stand": [78, 3], "head": 0.27, "lift": 0.3}
## The place where Tux died, from high up and from the side the game looks from: no house stands in between.
const AT_CORNER := {"on": "fall", "with": ["kitten"], "size": 9.0, "stand": [0, 50], "room": "left"}
const DIES_CUES := [{"at": 0.0, "music": "sea_only"}, {"at": 1.7, "cue": "kitten_meow"}]
const ON_ROOF := {"on": "tux", "size": 4.2, "stand": [78, 3], "lift": 0.3, "room": "left"}
const SNIFF := [
	{"who": "tux", "do": "crouch"},
	{"who": "kitten", "do": "stand"},
	{"who": "kitten", "do": "sniff", "to": "tux", "at": 0.5, "for": 1.0},
	{"who": "kitten", "do": "face", "as": "alert", "at": 1.6},
	{"who": "kitten", "do": "step", "by": -0.45, "at": 1.6, "for": 0.6},
	{"who": "kitten", "do": "step", "by": 0.45, "at": 2.5, "for": 0.6},
	{"who": "kitten", "do": "face", "as": "", "at": 3.0},
	{"who": "kitten", "do": "sniff", "to": "tux", "at": 3.1, "for": 0.8},
]
const SNIFF_SHOT := {"on": "kitten", "with": ["tux"], "size": 2.65, "stand": [62, 9], "move": "hold", "enter": "cut"}
## The torn ear: close on it from the front while the kitten sniffs, then back to the two of them. Tux stands, so no pose folds the ear.
const EAR_SHOT := {"move": "travel", "enter": "cut", "wait": 2.4, "fills": true,      # a head close-up, on purpose
	"a": {"on": "tux", "size": 1.5, "stand": [-14, 5], "head": 0.27, "lift": 0.62},
	"b": {"on": "kitten", "with": ["tux"], "size": 2.65, "stand": [62, 9]}}
const EAR_SNIFF := [
	{"who": "tux", "do": "place", "to": "tux_roof", "toward": "tux_roof_face"},
	{"who": "tux", "do": "stand"},
	{"who": "kitten", "do": "place", "to": "kitten_ear", "toward": "tux_roof"},
	{"who": "kitten", "do": "stand"},
	{"who": "kitten", "do": "hop", "to": "kitten_ear", "at": 0.4, "for": 0.6, "height": 0.34},      # up to the ear
	{"who": "kitten", "do": "face", "as": "alert", "at": 1.1},
	{"who": "kitten", "do": "step", "by": -0.25, "at": 1.1, "for": 0.4},
	{"who": "kitten", "do": "step", "by": 0.25, "at": 1.7, "for": 0.4},
	{"who": "kitten", "do": "face", "as": "", "at": 2.1},
	{"who": "kitten", "do": "hop", "to": "kitten_ear", "at": 1.9, "for": 0.5, "height": 0.34},
]
const SNIFF_CUES := [{"at": 0.6, "cue": "sniff"}, {"at": 3.2, "cue": "sniff"}]

## The corner from a point that stays put, so the place is known again in beat 9 when nobody lies there.
const DATA := {
	"id": "a-month-back",
	"name": "A month back",
	"light": "noon",
	"start": {"tin": 0.0, "kitten": 1.0, "dogs": 3, "thin": 1.0, "shade": 0.0, "signs": 0.0},
	"cast": {
		"tux": ["fall", "stand", "fall_face"], "kitten": ["kitten_corner", "sit", "fall"], "old": ["away", "stand", "lane"],
		"shade": ["buried", "stand", "fall"], "memory": ["buried", "stand", "gutter_look"], "roadleader": ["half_mid", "stand", "fall"], "leader": ["slip", "stand", "slip_look"],
		"dog1": ["half_a", "stand", "fall"], "dog2": ["half_b", "stand", "fall"],
	},
	"beats": [
		{   # the game puts its own words in this caption when the dogs did not kill him, and its own place under `fall`
			"id": "tux-dies-at-the-corner", "who": "tux", "tux": "in", "rank": 1, "seconds": 4.0,
			"shot": {"move": "travel", "a": AT_CORNER, "b": AT_CORNER},
			"acts": [
				{"who": "tux", "do": "still"},
				{"who": "kitten", "do": "meow", "at": 1.7},
				{"who": "roadleader", "do": "carry", "on": true},
			],
			"numbers": [{"on": "where_20", "value": 20, "at": -2.0}],
			"cues": DIES_CUES,
			"text": {"caption": "Last day of the month. The dogs caught Tux."},
		},
		{
			"id": "the-town-runs-backwards", "who": "tux", "tux": "in", "rank": 1, "seconds": 4.0, "back": true,
			"shot": {"move": "travel", "a": AT_CORNER, "b": AT_CORNER}, "still": 1.8,
			"acts": [
				{"who": "tux", "do": "still"},
				{"who": "roadleader", "do": "walk", "to": "out_a", "at": 0.1, "for": 3.7},
				{"who": "dog1", "do": "walk", "to": "out_c", "at": 0.1, "for": 3.7},
				{"who": "dog2", "do": "walk", "to": "out_b", "at": 0.1, "for": 3.7},
				{"who": "roadleader", "do": "hide", "at": 3.9},
				{"who": "dog1", "do": "hide", "at": 3.9},
				{"who": "dog2", "do": "hide", "at": 3.9},
			],
			"dials": {"sun": -360.0},
			"numbers": [{"on": "where_20", "value": 20, "at": 0.4, "faded": true}],
			"cues": [{"at": 0.0, "music": "backwards"}, {"at": 0.2, "cue": "claws_backwards"}],
			"text": {"count": "Ten days left", "caption": "The kitten cannot get out of town alone."},
		},
		{
			"id": "the-kitten-shrinks", "who": "tux", "tux": "in", "rank": 1, "seconds": 4.0, "back": true,
			"shot": {"move": "travel", "a": AT_CORNER, "b": AT_CORNER}, "still": 3.6, "dials_in": 3.0,
			"acts": [
				{"who": "tux", "do": "still"},
			],
			"dials": {"sun": -720.0, "kitten": 0.0},
			"numbers": [{"on": "where_20", "gone": true}],
			"cues": [{"at": 0.4, "cue": "paws_backwards"}],
			"text": {"count": "Twenty days left", "caption": "Time runs back one month."},
		},
		{
			"id": "the-same-roof-a-month-earlier", "who": "tux", "tux": "in", "rank": 1, "seconds": 4.0, "back": true,
			"shot": {"on": "tux", "with": ["kitten"], "size": 7.0, "stand": [0, 45], "room": "left", "move": "hold", "enter": "cut"}, "still": 3.6,      # the home roof from high up, not the back of a head
			"acts": [
				{"who": "tux", "do": "place", "to": "tux_roof", "toward": "tux_roof_face"},
				{"who": "tux", "do": "still"},
				{"who": "roadleader", "do": "place", "to": "gone"},
				{"who": "dog1", "do": "place", "to": "gone"},
				{"who": "dog2", "do": "place", "to": "gone"},
				{"who": "roadleader", "do": "hide"},
				{"who": "shade", "do": "place", "to": "buried"},
				{"who": "dog1", "do": "hide"},
				{"who": "dog2", "do": "hide"},
				{"who": "kitten", "do": "place", "to": "kitten_from"},
				{"who": "kitten", "do": "walk", "to": "kitten_by", "at": 1.0, "for": 2.0},
				{"who": "kitten", "do": "sleep", "at": 3.1},
			],
			"dials": {"sun": -1130.0, "kitten": 0.0, "tin": 1.0},
			"numbers": [{"on": "where_20", "gone": true}],
			"text": {"count": "Thirty days left"},
		},
		{
			"id": "the-old-cat-is-back", "who": "old", "rank": 1, "seconds": 3.0, "back": true,
			"shot": {"on": "hollow", "size": 4.6, "stand": [30, 22], "move": "hold", "enter": "cut", "fills": true}, "still": 2.8,
			"acts": [
				{"who": "old", "do": "place", "to": "old_from", "toward": "lane"},
				{"who": "old", "do": "walk", "to": "hollow", "at": 1.0, "for": 1.2},
				{"who": "old", "do": "lie", "at": 2.3},
			],
			"dials": {"sun": -1490.0},
			"cues": [{"at": 2.6, "music": "sea_only"}],
			"text": {"count": "Thirty days left"},
		},
		{
			"id": "tux-wakes-ear", "who": "tux", "tux": "in", "rank": 1, "when": "scar == ear", "seconds": 4.0,
			"shot": {"on": "tux", "size": 3.2, "stand": [78, 12], "enter": "cut", "move": "push_in", "ease": "out", "lift": 0.12, "room": "left"}, "still": 1.5,
			"acts": [
				{"who": "tux", "do": "still"},
				{"who": "tux", "do": "open_eyes", "at": 0.5},
				{"who": "tux", "do": "face", "as": "alert", "at": 0.5},
				{"who": "tux", "do": "turn", "to": "look_left", "at": 1.6},
				{"who": "tux", "do": "turn", "to": "look_right", "at": 2.1},
				{"who": "tux", "do": "wake", "at": 2.6},
				{"who":"tux","do":"turn","to":"roof_edge","at":3.3},
			],
			"dials": {"dogs": 3},
			"cues": [{"at": 2.7, "cue": "claws_on_roof"}],
		},
		{
			"id": "tux-wakes-leg", "who": "tux", "tux": "in", "rank": 1, "when": "scar == limp", "seconds": 4.0,
			"shot": {"on": "tux", "size": 3.2, "stand": [78, 12], "enter": "cut", "move": "push_in", "ease": "out", "lift": 0.12, "room": "left"}, "still": 1.5,
			"acts": [
				{"who": "tux", "do": "still"},
				{"who": "tux", "do": "open_eyes", "at": 0.5},
				{"who": "tux", "do": "face", "as": "alert", "at": 0.5},
				{"who": "tux", "do": "turn", "to": "look_left", "at": 1.6},
				{"who": "tux", "do": "turn", "to": "look_right", "at": 2.1},
				{"who": "tux", "do": "wake", "at": 2.6},
				{"who":"tux","do":"step_short","by":0.45,"at":3.0,"for":1.0},
			],
			"dials": {"dogs": 3},
			"cues": [{"at": 2.7, "cue": "claws_on_roof"}],
		},
		{
			"id": "tux-wakes-claw", "who": "tux", "tux": "in", "rank": 1, "when": "scar == claw", "seconds": 4.0,
			"shot": {"on": "tux", "size": 3.2, "stand": [78, 12], "enter": "cut", "move": "push_in", "ease": "out", "lift": 0.12, "room": "left"}, "still": 1.5,
			"acts": [
				{"who": "tux", "do": "still"},
				{"who": "tux", "do": "open_eyes", "at": 0.5},
				{"who": "tux", "do": "face", "as": "alert", "at": 0.5},
				{"who": "tux", "do": "turn", "to": "look_left", "at": 1.6},
				{"who": "tux", "do": "turn", "to": "look_right", "at": 2.1},
				{"who": "tux", "do": "wake", "at": 2.6},
				{"who":"tux","do":"turn","to":"roof_edge","at":2.9},{"who":"tux","do":"tap","at":3.5},
			],
			"dials": {"dogs": 3},
			"cues": [{"at": 2.7, "cue": "claws_on_roof"}],
		},
		{
			"id": "the-kitten-sniffs-the-ear", "who": "kitten", "tux": "in", "rank": 1, "when": "scar == ear", "seconds": 4.0,
			"shot": EAR_SHOT, "acts": EAR_SNIFF, "cues": [{"at": 0.65, "cue": "sniff"}, {"at": 2.15, "cue": "sniff"}], "still": 0.72,
			"narrator": {"say": "Your ear tears a month from now.", "voice": "res://voice/month-back-07-ear.ogg"},
		},
		{
			"id": "the-kitten-sniffs-the-leg", "who": "kitten", "tux": "in", "rank": 1, "when": "scar == limp", "seconds": 4.0,
			"shot": SNIFF_SHOT, "acts": SNIFF, "cues": SNIFF_CUES, "still": 1.0,
			"narrator": {"say": "You fall from the sea wall a month from now.", "voice": "res://voice/month-back-07-leg.ogg"},
		},
		{
			"id": "the-kitten-sniffs-the-claw", "who": "kitten", "tux": "in", "rank": 1, "when": "scar == claw", "seconds": 4.0,
			"shot": SNIFF_SHOT, "acts": SNIFF, "cues": SNIFF_CUES, "still": 1.0,
			"narrator": {"say": "Your claw splits a month from now.", "voice": "res://voice/month-back-07-claw.ogg"},
		},
		{
			"id": "tux-walks-all-round-him", "who": "tux", "tux": "over_old", "rank": 1, "seconds": 5.0,
			"shot": {"on": "old", "with": ["tux_stop", "kitten_edge"], "size": 4.2, "stand": [62, 13], "move": "hold", "enter": "cut", "room": "none"}, "still": 1.4,
			"acts": [
				{"who": "tux", "do": "place", "to": "tux_in", "toward": "hollow"},
				{"who": "tux", "do": "stand"},
				{"who": "tux", "do": "walk", "to": "tux_stop", "at": 0.0, "for": 0.8},
				{"who": "tux", "do": "alert", "at": 0.8},
				{"who": "tux", "do": "stand", "at": 1.8},
				{"who": "tux", "do": "circle", "around": "old", "radius": 1.15, "turns": 1.0, "at": 1.8, "for": 3.0},
				{"who": "old", "do": "face", "as": "calm"},
				{"who": "old", "do": "groom", "at": 0.6},
				{"who": "old", "do": "groom", "at": 2.4},
				{"who": "old", "do": "groom", "at": 4.3},
				{"who": "kitten", "do": "place", "to": "kitten_edge", "toward": "hollow"},
				{"who": "kitten", "do": "sit"},
			],
			"cues": [{"at": 0.1, "cue": "paws_on_tile"}],
		},
		{
			"id": "which-way", "who": "tux", "tux": "in", "rank": 1, "seconds": 5.0,
			"shot": {"on": "fall", "with": ["mouth", "trot_from"], "size": 9.0, "stand": [0, 50], "room": "none", "move": "hold", "enter": "cut", "fills": true}, "still": 0.9,
			"acts": [
				{"who": "old", "do": "place", "to": "away"},
				{"who": "shade", "do": "place", "to": "fall", "toward": "fall_face"},
				{"who": "shade", "do": "still"},
				{"who": "tux", "do": "place", "to": "mouth", "toward": "fall"},
				{"who": "tux", "do": "stand"},
				{"who": "tux", "do": "face", "as": "fright", "at": 0.3},
				{"who": "tux", "do": "step", "by": 0.3, "at": 0.9, "for": 0.5},
				{"who": "tux", "do": "step", "by": -0.3, "at": 1.6, "for": 0.4},
				{"who": "tux", "do": "hop", "to": "gutter_up", "at": 2.1, "for": 0.6},
				{"who": "tux", "do": "walk", "to": "gutter_on", "at": 2.8, "for": 1.2},
				{"who": "tux", "do": "face", "as": "", "at": 2.0},
				{"who": "kitten", "do": "place", "to": "trot_from", "toward": "fall"},
				{"who": "kitten", "do": "stand"},
				{"who": "kitten", "do": "walk", "to": "fall", "at": 1.6, "for": 1.8},
				{"who": "kitten", "do": "turn", "to": "tux", "at": 3.6},
				{"who": "kitten", "do": "sit", "at": 3.7},
			],
			"dials": {"shade": 1.0, "kitten": 0.0}, "dials_in": 2.2,
			"numbers": [{"on": "where_20", "value": 20, "at": -2.0, "faded": true}],
			"text": {"who": "kitten", "say": "Which way?", "say_from": 2.6},
		},
		{
			"id": "the-road-out", "who": "shade", "rank": 1, "seconds": 3.3,
			"shot": {"on": "by_20", "with": ["num_20"], "size": 10.0, "stand": "game", "room": "none", "move": "hold", "enter": "cut", "wide": true}, "still": 2.4,
			"acts": [
				{"who": "shade", "do": "place", "to": "by_20", "toward": "num_20"},
				{"who": "shade", "do": "stand"},
				{"who": "memory", "do": "place", "to": "under_20", "toward": "by_20"},
				{"who": "tux", "do": "place", "to": "away"},
				{"who": "kitten", "do": "place", "to": "away"},
			],
			"dials": {"shade": 0.5},                    # Tux as he remembers himself there: pale, and not gone as in the beat before
			"numbers": [{"on": "where_20", "gone": true}, {"on": "num_20", "value": 20, "at": 0.3, "faded": true}],
			"cues": [{"at": 0.3, "cue": "tick"}],
			"text": {"caption": "Three ways out. The road, past the last leader."},
		},
		{
			"id": "the-sea-wall", "who": "shade", "rank": 1, "seconds": 3.3,
			"shot": {"on": "by_9", "with": ["num_9"], "size": 10.0, "stand": "game", "room": "none", "move": "hold", "enter": "cut", "wide": true}, "still": 2.4,
			"acts": [
				{"who": "shade", "do": "place", "to": "by_9", "toward": "num_9"},
				{"who": "shade", "do": "stand"},
				{"who": "memory", "do": "place", "to": "buried"},
			],
			"dials": {"shade": 0.5},
			"numbers": [{"on": "num_20", "gone": true}, {"on": "num_9", "value": 9, "at": 0.3, "faded": true}],
			"cues": [{"at": 0.3, "cue": "tick"}],
			"text": {"caption": "The sea wall, up from its awning."},
		},
		{
			"id": "the-shutter", "who": "shade", "rank": 1, "seconds": 3.3,
			"shot": {"on": "by_7", "with": ["num_7"], "size": 10.0, "stand": "game", "room": "none", "move": "hold", "enter": "cut", "wide": true}, "still": 2.4,
			"acts": [
				{"who": "shade", "do": "place", "to": "by_7", "toward": "num_7"},
				{"who": "shade", "do": "stand"},
				{"who": "shade", "do": "tap", "at": 1.2},
			],
			"dials": {"shade": 0.5},
			"numbers": [{"on": "num_9", "gone": true}, {"on": "num_7", "value": 7, "at": 0.3, "faded": true}],
			"cues": [{"at": 0.3, "cue": "tick"}],
			"text": {"caption": "The shutter, if you can push it."},
		},
		{
			"id": "todays-leader", "who": "leader", "rank": 1, "seconds": 4.0,
			"shot": {"on": "leader", "size": 5.2, "stand": [-12, 48], "room": "right", "move": "push_in", "ease": "out", "enter": "cut"},
			"acts": [{"who": "leader", "do": "carry", "on": true}, {"who": "leader", "do": "alert", "at": 1.0}, {"who": "tux", "do": "place", "to": "away"}, {"who": "roadleader", "do": "hide"}, {"who": "shade", "do": "place", "to": "buried"}],
			"numbers": [{"on": "leader", "value": 12, "at": 1.1}, {"on": "num_7", "gone": true}],
			"cues": [{"at": 0.5, "cue": "growl"}, {"at": 0.9, "music": "music_box"}, {"at": 3.3, "music": "silence"}],
		},
		{
			"id": "keep-up", "who": "tux", "rank": 1, "seconds": 6.0,
			"shot": {"move": "travel", "enter": "cut", "wide": true, "wait": 1.8,
				"a": {"on": "old", "with": ["tux", "kitten"], "size": 7.4, "stand": [20, 28], "room": "none"},
				"b": {"on": "tux", "size": "wide", "stand": "day"}}, "still": 1.4,
			"acts": [
				{"who": "tux", "do": "place", "to": "start_tux", "toward": "hollow"},
				{"who": "tux", "do": "sit"},
				{"who": "kitten", "do": "place", "to": "start_kitten", "toward": "hollow"},
				{"who": "kitten", "do": "sit"},
				{"who": "old", "do": "place", "to": "hollow", "toward": "lane"},
				{"who": "old", "do": "lie"},
				{"who": "old", "do": "stand", "at": 0.5},
				{"who": "old", "do": "walk", "to": "lane_east", "at": 1.1, "for": 2.9},
			],
			"cues": [{"at": 0.0, "music": "morning"}, {"at": 1.1, "cue": "old_paws"}],
			# the old cat speaks, and then the frame play starts on says where the player is
			"text": {"who": "old", "say": "Keep up. I'll show you once.", "until": 2.5,
				"title": "ONE MONTH EARLIER", "caption": "30 days to get the kitten out of town", "from": 2.6},
		},
	],
}
