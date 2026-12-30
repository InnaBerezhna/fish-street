extends RefCounted
## "A month back": it plays after the opening death. From the writer's script scripts/01-a-month-back.md.
## What the player must know when it ends: the month ahead has already happened once and Tux carries its
## scar; three numbers stand at the edge of town; today's leader holds the big fish; the old cat is alive.
## The one picture to remember: the kitten sniffs the scar, backs off, and sniffs it again.

const SNIFF := [
	{"who": "kitten", "do": "stand"},
	{"who": "kitten", "do": "sniff", "to": "tux", "at": 0.3, "for": 1.0},
	{"who": "kitten", "do": "face", "as": "alert", "at": 1.4},
	{"who": "kitten", "do": "step", "by": -0.45, "at": 1.4, "for": 0.6},
	{"who": "kitten", "do": "step", "by": 0.45, "at": 2.4, "for": 0.6},
	{"who": "kitten", "do": "face", "as": "", "at": 2.9},
	{"who": "kitten", "do": "sniff", "to": "tux", "at": 3.0, "for": 0.9},
]
const SNIFF_SHOT := {"on": "kitten", "with": ["tux"], "size": "close", "stand": "low", "move": "hold"}
const SNIFF_CUES := [{"at": 0.4, "cue": "sniff"}, {"at": 3.1, "cue": "sniff"}]

const DATA := {
	"id": "a-month-back",
	"name": "A month back",
	"light": "noon",
	"start": {"tin": 0.0, "kitten": 1.0, "dogs": 6, "thin": 1.0},
	"cast": {
		"kitten": ["corner", "sit", "road"], "tux": ["roof", "sleep", "roof_edge"], "old": ["hollow", "lie", "lane"],
		"grey": ["road_out", "stand", "road"], "leader": ["slip", "stand", "slip_look"],
		"dog1": ["pack_a", "stand", "road_far"], "dog2": ["pack_b", "stand", "road_far"], "dog3": ["pack_c", "stand", "road_far"],
		"dog4": ["watch_a", "stand", "bend_b"], "dog5": ["watch_b", "stand", "bend_d"], "dog6": ["watch_c", "stand", "bend_f"],
	},
	"beats": [
		{
			"id": "kitten-waits", "rank": 1, "seconds": 4.0,
			"shot": {"on": "kitten", "size": "wide", "stand": "stay", "move": "hold"},
			"acts": [
				{"who": "kitten", "do": "sit"},
				{"who": "kitten", "do": "meow", "at": 1.7},
				{"who": "leader", "do": "carry", "on": true},
			],
			"numbers": [{"on": "edge_road", "value": 20, "at": -2.0}, {"on": "edge_wall", "value": 9, "at": -2.0}, {"on": "edge_shutter", "value": 7, "at": -2.0}],
			"cues": [{"at": 0.0, "music": "silence"}, {"at": 1.7, "cue": "kitten_meow"}],
		},
		{
			"id": "the-pack-walks-back", "rank": 1, "seconds": 4.0, "back": true,
			"shot": {"on": "kitten", "size": "wide", "stand": "stay", "move": "hold"},
			"acts": [
				{"who": "dog1", "do": "walk", "to": "lane_end", "via": ["bend_a"], "at": 0.2, "for": 3.6},
				{"who": "dog2", "do": "walk", "to": "lane_end_b", "via": ["bend_a"], "at": 0.5, "for": 3.4},
				{"who": "dog3", "do": "walk", "to": "lane_end_c", "via": ["bend_a"], "at": 0.0, "for": 3.3},
			],
			"dials": {"sun": -360.0},
			"numbers": [{"on": "edge_road", "value": 20, "at": 0.4, "faded": true}, {"on": "edge_wall", "value": 9, "at": 0.7, "faded": true}, {"on": "edge_shutter", "value": 7, "at": 1.0, "faded": true}],
			"cues": [{"at": 0.0, "music": "backwards"}, {"at": 0.2, "cue": "claws_backwards"}],
			"text": {"count": "Ten days left"},
		},
		{
			"id": "the-grey-cat-comes-back", "rank": 2, "seconds": 3.0, "back": true,
			"shot": {"on": "kitten", "size": "wide", "stand": "stay", "move": "hold"},
			"acts": [{"who": "grey", "do": "walk", "to": "lane_end_d", "via": ["road", "bend_a"], "for": 2.9}],
			"cues": [{"at": 0.2, "cue": "bell_coming"}],
		},
		{
			"id": "the-kitten-walks-back", "rank": 1, "seconds": 4.0, "back": true,
			"shot": {"on": "kitten", "size": "wide", "stand": "game", "room": "right", "move": "follow"},
			"acts": [
				{"who": "kitten", "do": "stand"},
				{"who": "kitten", "do": "hop", "to": "corner_lane", "at": 0.25, "for": 0.35},
				{"who": "kitten", "do": "walk", "to": "lane_west", "via": ["lane_end", "bend_b", "bend_c", "bend_d", "bend_e", "bend_f", "bend_g", "bend_h", "bend_i"], "at": 0.6, "for": 3.4},
				{"who": "dog4", "do": "walk", "to": "watch_a2", "at": 0.3, "for": 2.5},
				{"who": "dog5", "do": "walk", "to": "watch_b2", "at": 0.8, "for": 2.5},
				{"who": "dog6", "do": "walk", "to": "watch_c2", "at": 1.4, "for": 2.5},
			],
			"dials": {"sun": -720.0, "kitten": 0.5, "thin": 0.35},
			"cues": [{"at": 0.6, "cue": "paws_backwards"}],
			"text": {"count": "Twenty days left"},
		},
		{
			"id": "the-roof-a-month-earlier", "rank": 1, "seconds": 4.0, "back": true,
			"shot": {"on": "tux", "size": "wide", "stand": "day", "move": "hold"},
			"acts": [
				{"who": "kitten", "do": "walk", "to": "barrel_foot", "at": 0.2, "for": 1.4},
				{"who": "kitten", "do": "hop", "to": "barrel", "at": 1.6, "for": 0.3},
				{"who": "kitten", "do": "hop", "to": "porch", "at": 1.9, "for": 0.32},
				{"who": "kitten", "do": "hop", "to": "ledge", "at": 2.22, "for": 0.3},
				{"who": "kitten", "do": "hop", "to": "roof_side", "at": 2.52, "for": 0.3},
				{"who": "kitten", "do": "turn", "to": "roof_edge", "at": 2.85},
				{"who": "kitten", "do": "sleep", "at": 3.0},
			],
			"dials": {"sun": -1130.0, "kitten": 0.0, "thin": 0.0, "tin": 1.0},
			"cues": [{"at": 2.6, "music": "sea_only"}],
			"text": {"count": "Thirty days left"},
			"narrator": {"say": "Only this first death takes you back a whole month.", "voice": "res://voice/month-back-05.ogg"},
		},
		{
			"id": "tux-wakes", "rank": 1, "seconds": 3.0,
			"shot": {"on": "tux", "size": "close", "stand": "low", "room": "left", "move": "push_in", "ease": "out"},
			"acts": [
				{"who": "tux", "do": "wake", "at": 0.9},
				{"who": "tux", "do": "shake", "at": 2.0},
			],
			"dials": {"dogs": 3},
			"cues": [{"at": 1.0, "cue": "claws_on_roof"}],
		},
		{
			"id": "the-kitten-sniffs-the-ear", "rank": 1, "when": "scar == ear", "seconds": 4.0,
			"shot": SNIFF_SHOT, "acts": SNIFF, "cues": SNIFF_CUES, "still": 0.85,
			"narrator": {"say": "Your ear tears a month from now.", "voice": "res://voice/month-back-07-ear.ogg"},
		},
		{
			"id": "the-kitten-sniffs-the-leg", "rank": 1, "when": "scar == limp", "seconds": 4.0,
			"shot": SNIFF_SHOT, "acts": SNIFF, "cues": SNIFF_CUES,
			"narrator": {"say": "You fall from the sea wall a month from now.", "voice": "res://voice/month-back-07-limp.ogg"},
		},
		{
			"id": "the-kitten-sniffs-the-claw", "rank": 1, "when": "scar == claw", "seconds": 4.0,
			"shot": SNIFF_SHOT, "acts": SNIFF, "cues": SNIFF_CUES,
			"narrator": {"say": "Your claw splits a month from now.", "voice": "res://voice/month-back-07-claw.ogg"},
		},
		{
			"id": "tux-walks-round-the-old-cat", "rank": 1, "seconds": 5.0,
			"shot": {"on": "old", "size": 5.0, "stand": [-76, 9], "room": "none", "move": "push_in", "amount": 0.1, "enter": "cut"},
			"acts": [
				{"who": "tux", "do": "place", "to": "hollow_side", "toward": "lane"},
				{"who": "tux", "do": "stand"},
				{"who": "tux", "do": "circle", "around": "old", "radius": 1.1, "turns": 1.0, "at": 0.4, "for": 4.2},
				{"who": "kitten", "do": "stand"},
			],
			"cues": [{"at": 0.4, "cue": "paws_on_tile"}],
			"narrator": {"say": "On your last day nobody lies here.", "voice": "res://voice/month-back-08.ogg"},
		},
		{
			"id": "three-numbers-at-the-edge-of-town", "rank": 1, "seconds": 4.0,
			"shot": {"on": "tux", "size": "mid", "stand": "game", "room": "left", "move": "pan", "to": "edge_view", "to_size": 14.58, "enter": "cut"}, "still": 3.7,
			"acts": [
				{"who": "tux", "do": "place", "to": "roof_west", "toward": "edge_wall"},
				{"who": "tux", "do": "stand"},
				{"who": "tux", "do": "sit", "at": 0.25},
				{"who": "kitten", "do": "place", "to": "old", "up": 0.34, "toward": "lane"},
				{"who": "kitten", "do": "sit"},
			],
			"cues": [{"at": 2.7, "cue": "tick"}, {"at": 3.0, "cue": "tick"}, {"at": 3.3, "cue": "tick"}],
			"narrator": {"say": "You have a month to get past one of them.", "voice": "res://voice/month-back-09.ogg"},
		},
		{
			"id": "todays-leader", "rank": 1, "seconds": 4.0,
			"shot": {"on": "leader", "size": "mid", "stand": "left", "room": "right", "move": "push_in", "ease": "out", "enter": "cut"},
			"acts": [{"who": "leader", "do": "alert", "at": 1.0}],
			"numbers": [{"on": "leader", "value": 12, "at": 1.1}],
			"cues": [{"at": 0.5, "cue": "growl"}, {"at": 0.9, "music": "music_box"}],
			"text": {"count": "Thirty days left"},
		},
		{
			"id": "the-old-cat-sets-off", "rank": 1, "seconds": 4.0,
			"shot": {"on": "tux", "size": "wide", "stand": "day", "move": "hold"},
			"acts": [
				{"who": "old", "do": "stand", "at": 1.5},
				{"who": "kitten", "do": "hop", "to": "hollow_side", "height": 0.25, "at": 1.6, "for": 0.4},
				{"who": "old", "do": "walk", "to": "hollow_west", "at": 2.1, "for": 1.9},
			],
			"cues": [{"at": 2.1, "cue": "old_paws"}],
			"text": {"who": "old", "say": "Keep up. I'll show you once."},
		},
		{
			"id": "which-way", "rank": 1, "seconds": 3.0,
			"shot": {"on": "tux", "size": "wide", "stand": "day", "move": "hold"},
			"acts": [
				{"who": "old", "do": "walk", "to": "lane_west", "at": 0.0, "for": 3.0},
				{"who": "kitten", "do": "turn", "to": "tux", "at": 0.2},
				{"who": "kitten", "do": "sit", "at": 0.5},
			],
			"cues": [{"at": 0.0, "music": "morning"}],
			"text": {"who": "kitten", "say": "Which way?"},
		},
	],
}
