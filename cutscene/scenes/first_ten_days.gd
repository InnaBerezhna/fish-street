extends RefCounted
## "The first ten days": it plays after the first dusk. The source is docs/cutscenes/02-first-ten-days.md, ranks 1 and 2.
## What the player must know when it ends: the old cat is gone; what the night left Tux; twenty days are left, and
## where tomorrow's leader stands. The beats that later nights play again are constants here, and
## second_ten_days.gd and last_ten_days.gd take them from this file.

## The spots of all three nights. Spots the kit's stage and the level data have no name for, measured on the live town (levels/places/).
## [ASSUMPTION] The inside of the kitten's hole is not built, so its beats play in the mouth of the hole.
const MARKS := {
	"tom_wall": Vector3(129.3, 11, 18.5), "tom_wall_tux": Vector3(130.7, 11, 18.5), "tom_wall_kitten": Vector3(131.8, 11, 18.5),
	"tom_wall_east": Vector3(134.0, 10, 18.5), "tom_far_end": Vector3(128.4, 11, 18.5),
	"perch": Vector3(180.5, 8, 32.5), "perch_step": Vector3(180.25, 6, 33.25), "perch_step_tux": Vector3(180.75, 6, 33.75),
	"perch_low": Vector3(180.5, 4, 34.5), "perch_sea": Vector3(186.0, 6, 40.0), "perch_road": Vector3(150.0, 8, 32.5),
	"hole": Vector3(37.5, 6, 14.0), "hole_caps": Vector3(37.4, 6, 14.7), "hole_tux": Vector3(38.7, 6, 15.1),
	"alone_tux": Vector3(38.7, 6, 15.1), "alone_bare": Vector3(37.4, 6, 14.7), "alone_kitten": Vector3(35.2, 6, 15.4),
	"gate6": Vector3(39.5, 6, 13.6), "gate_tux": Vector3(39.1, 6, 14.7), "gate_tom": Vector3(40.2, 6, 14.7), "gate_tom_from": Vector3(43.6, 6, 15.6),
	"gate_kitten": Vector3(38.2, 6, 15.7), "gate_hound_from": Vector3(33.6, 6, 18.0), "gate_hound": Vector3(35.4, 6, 15.9),
	"round_dog_a": Vector3(82.4, 6, 16.4), "round_dog_b": Vector3(82.6, 6, 15.3), "round_dog_c": Vector3(82.2, 6, 14.6),
	"round_off_a": Vector3(78.0, 6, 16.4), "round_off_b": Vector3(77.5, 6, 15.3), "round_off_c": Vector3(77.2, 6, 14.6),
	"kitten_nest": Vector3(87.0, 6, 19.6), "round_mid": Vector3(85.4, 6, 19.8),
	"grey_home": Vector3(92.5, 12, 12.5),
	"tom_place_far": Vector3(133.6, 6, 20.4), "tom_place_1": Vector3(127.6, 6, 20.4), "tom_place_2": Vector3(129.0, 6, 20.6), "tom_place_3": Vector3(130.3, 6, 20.4),
	"tom_place_from": Vector3(131.6, 6, 19.6), "tom_place_out": Vector3(129.0, 6, 26.0), "tom_fish_from": Vector3(125.4, 6, 19.6),
	"perch_tux": Vector3(180.78, 8, 32.3), "perch_beside": Vector3(180.25, 8, 32.75),
	"perch_foot": Vector3(178.6, 6, 25.4),
	"hole_perch": Vector3(36.5, 10, 13.5), "hole_perch_from": Vector3(35.5, 8, 13.5), "hole_lane": Vector3(39.8, 6, 16.6), "hole_lane_off": Vector3(44.0, 6, 16.6),
	"wall_perch": Vector3(130.5, 12, 17.4), "wall_perch_from": Vector3(129.5, 12, 15.6), "wall_perch_road": Vector3(100.0, 12, 17.4),
	"yard_dog": Vector3(88.4, 6, 19.3), "yard_kitten": Vector3(86.3, 6, 19.6), "yard_kitten_off": Vector3(87.2, 6, 19.9), "yard_tux_off": Vector3(90.3, 6, 19.6),
	"tin_tux": Vector3(86.7, 12, 9.2), "tin_kitten": Vector3(85.8, 12, 9.9),
	"high_house": Vector3(80.5, 18, 5.3), "high_house_road": Vector3(60.0, 18, 5.3),
	"grey_road": Vector3(7.8, 6, 16.3), "yard_kitten_late": Vector3(85.6, 6, 19.6),
	"tin_south": Vector3(86.0, 12, 9.9), "bed_tomcat": Vector3(87.1, 6, 20.4), "old_goes": Vector3(80.6, 6, 19.8),
	"last_leader": Vector3(4.8, 6, 16.0), "way_nine": Vector3(4.2, 8.2, 17.7), "way_seven": Vector3(4.2, 8.2, 14.3),
	"last_dog_a": Vector3(3.4, 6, 14.6), "last_dog_b": Vector3(3.2, 6, 17.4), "last_dog_c": Vector3(1.9, 6, 15.2), "last_dog_d": Vector3(1.6, 6, 16.8), "last_dog_e": Vector3(0.6, 6, 16.0),
	# The next leader's post is dealt with the seed: game/month/month.gd writes the month's own over these.
	"next_leader": Vector3(210.5, 2, 27.5), "next_leader_look": Vector3(204.5, 2, 28.5),
	"next_dog_a": Vector3(212.4, 2, 26.4), "next_dog_b": Vector3(213.2, 2, 28.2),
}
## Everyone out of the picture: each beat brings in the animals it shows.
const CAST := {
	"tux": ["tux_roof", "stand", "tux_roof_face"], "kitten": ["kitten_by", "stand", "tux_roof"], "old": ["buried", "stand"],
	"tomcat": ["tom_wall", "sit", "hollow"], "grey": ["perch", "sit", "perch_road"], "leader": ["buried", "stand"],
	"roadleader": ["buried", "stand"], "shade": ["buried", "stand"], "memory": ["buried", "stand"],
	"dog1": ["buried", "stand"], "dog2": ["buried", "stand"], "dog3": ["buried", "stand"],
	"dog4": ["buried", "stand"], "dog5": ["buried", "stand"], "dog6": ["buried", "stand"],
}

# ---------- whose night it was ----------

const TOMCAT_FIRST := {
	"id": "the-tomcat-waits-to-eat", "who": "tomcat", "rank": 1, "when": "lay_against == tomcat and nights.tomcat == 1", "seconds": 4.0,
	"shot": {"on": "tomcat", "with": ["tom_wall_tux"], "size": 3.9, "stand": [24, 10], "enter": "cut", "room": "right"},
	"acts": [
		{"who": "tomcat", "do": "place", "to": "tom_wall", "toward": "tom_wall_east"}, {"who": "tomcat", "do": "sit"},
		{"who": "tux", "do": "place", "to": "tom_wall_tux", "toward": "tom_wall"}, {"who": "tux", "do": "stand"},
		{"who": "tux", "do": "carry", "on": true}, {"who": "tux", "do": "carry", "on": false, "at": 0.8}, {"who": "tux", "do": "sit", "at": 1.8},
		{"who": "kitten", "do": "place", "to": "tom_wall_kitten", "toward": "tom_wall"}, {"who": "kitten", "do": "sit"},
		{"who": "tomcat", "do": "eat", "at": 2.5},
	],
	"cues": [{"at": 0.0, "music": "dusk_out"}, {"at": 0.8, "cue": "fish_on_stone"}, {"at": 2.6, "cue": "purr_tomcat"}],
}
const GREY_FIRST := {
	"id": "the-grey-cat-comes-down", "who": "grey", "rank": 1, "when": "lay_against == grey and nights.grey == 1", "seconds": 5.0, "still": 3.6,
	"shot": {"on": "perch_step", "size": 4.6, "stand": [20, 6], "enter": "cut", "room": "right", "lift": 0.9},
	"acts": [
		{"who": "grey", "do": "place", "to": "perch", "toward": "perch_road"}, {"who": "grey", "do": "sit"},
		{"who": "tux", "do": "place", "to": "perch_step_tux", "toward": "perch_sea"}, {"who": "tux", "do": "sit"},       # his back is to her
		{"who": "tux", "do": "carry", "on": false},
		{"who": "kitten", "do": "place", "to": "perch_low", "toward": "perch_sea"}, {"who": "kitten", "do": "sit"},
		{"who": "grey", "do": "stand", "at": 1.6}, {"who": "grey", "do": "hop", "to": "perch_step", "height": 0.3, "at": 1.9, "for": 0.6},
		{"who": "grey", "do": "turn", "to": "perch_sea", "at": 2.8}, {"who": "grey", "do": "sit", "at": 2.9},
	],
	"cues": [{"at": 0.0, "music": "dusk_out"}, {"at": 2.5, "cue": "grey_bell"}, {"at": 3.2, "cue": "purr_grey"}],
}
## A night that was nobody's. month.gd moves the three marks to the place Tux reached; by themselves they are the kitten's hole.
const NOBODY := {
	"id": "tux-lies-down-alone", "who": "tux", "rank": 1, "when": "lay_against == nobody", "seconds": 4.0,
	"shot": {"on": "alone_tux", "size": 4.0, "stand": [-10, 12], "enter": "cut", "room": "right"},
	"acts": [
		{"who": "tux", "do": "place", "to": "alone_tux", "toward": "alone_kitten"}, {"who": "tux", "do": "stand"}, {"who": "tux", "do": "carry", "on": true},
		{"who": "tux", "do": "carry", "on": false, "at": 0.7}, {"who": "tux", "do": "lie", "at": 1.3}, {"who": "tux", "do": "turn", "to": "alone_bare", "at": 2.6},
		{"who": "kitten", "do": "place", "to": "alone_kitten", "toward": "alone_tux"}, {"who": "kitten", "do": "sit"},
	],
	"cues": [{"at": 0.0, "music": "dusk_out"}, {"at": 0.7, "cue": "fish_on_stone"}],
}
## The dusk frame. The camera goes back from Tux, so it needs no version for each sleeping place.
const DUSK_FRAME := {
	"id": "the-dusk-frame", "who": "tux", "rank": 1, "seconds": 5.0, "still": 0.9,
	"shot": {"move": "travel", "wide": true, "a": {"on": "tux", "size": "mid", "stand": "left"}, "b": {"on": "tux", "size": "town", "stand": "high"}},
	"cues": [{"at": 0.0, "music": "sea_only"}, {"at": 1.0, "cue": "dogs_far"}],
}
const PURRS_END := [{"at": 0.0, "cue": "purr_old_off"}, {"at": 0.0, "cue": "purr_tomcat_off"}, {"at": 0.0, "cue": "purr_grey_off"},
	{"at": 0.0, "cue": "purr_kitten_off"}, {"at": 0.0, "cue": "dogs_far_off"}, {"at": 0.0, "music": "music_box"}]

# ---------- what the night bought ----------

## [ASSUMPTION] No act or dial swings a gate, so the beat ends with both cats' weight on it, its number and its hinges.
const GATE := {
	"id": "the-tomcat-opens-the-gate", "who": "tomcat", "rank": 1, "when": "lay_against == tomcat and nights.tomcat == 1", "seconds": 6.0, "still": 4.4,
	"shot": {"on": "gate_tom", "with": ["gate_tux"], "size": 4.0, "stand": [-22, 12], "enter": "cut", "room": "left"},
	"acts": [
		{"who": "tux", "do": "place", "to": "gate_tux", "toward": "gate6"}, {"who": "tux", "do": "stand"}, {"who": "tux", "do": "carry", "on": false},
		{"who": "tux", "do": "push", "at": 0.4, "for": 1.6}, {"who": "tux", "do": "push", "at": 3.4, "for": 2.4},
		{"who": "kitten", "do": "place", "to": "gate_kitten", "toward": "gate_hound_from"}, {"who": "kitten", "do": "stand"},
		{"who": "tomcat", "do": "place", "to": "gate_tom_from", "toward": "gate_tom"}, {"who": "tomcat", "do": "stand"},
		{"who": "tomcat", "do": "walk", "to": "gate_tom", "at": 0.9, "for": 2.2}, {"who": "tomcat", "do": "turn", "to": "gate6", "at": 3.1},
		{"who": "tomcat", "do": "push", "at": 3.4, "for": 2.4},
		{"who": "dog2", "do": "show"}, {"who": "dog2", "do": "place", "to": "gate_hound_from", "toward": "gate_hound"}, {"who": "dog2", "do": "stand"},
		{"who": "dog2", "do": "walk", "to": "gate_hound", "at": 1.6, "for": 2.6},
	],
	"dials": {"sun": 670.0},
	"numbers": [{"on": "gate6", "value": 6, "at": 3.4}],
	"cues": [{"at": 0.0, "music": "music_box"}, {"at": 1.0, "cue": "heavy_paws"}, {"at": 1.8, "cue": "growl_rising"}, {"at": 4.4, "cue": "gate_hinges"}],
}

# ---------- tomorrow, and home ----------

const LEADER_ACTS := [
	{"who": "leader", "do": "place", "to": "next_leader", "toward": "next_leader_look"}, {"who": "leader", "do": "show"},
	{"who": "leader", "do": "stand"}, {"who": "leader", "do": "carry", "on": true}, {"who": "leader", "do": "alert", "at": 1.0},
	{"who": "dog1", "do": "show"}, {"who": "dog1", "do": "place", "to": "next_dog_a", "toward": "next_leader_look"}, {"who": "dog1", "do": "crouch"},
	{"who": "dog2", "do": "show"}, {"who": "dog2", "do": "place", "to": "next_dog_b", "toward": "next_leader_look"}, {"who": "dog2", "do": "crouch"},
]
const LEADER_SHOT := {"on": "leader", "size": 13.0, "stand": [19, 6], "lift": 0.95, "room": "left", "move": "push_in", "ease": "out", "enter": "cut"}
const LEADER_CUES := [{"at": 0.5, "cue": "growl"}, {"at": 0.9, "music": "one_instrument"}]

const HOME_SHOT := {"on": "tux", "size": "wide", "stand": "day", "wide": true}
const HOME_ACTS := [
	{"who": "tux", "do": "place", "to": "tux_roof", "toward": "tux_roof_face"}, {"who": "tux", "do": "sleep"}, {"who": "tux", "do": "wake", "at": 2.6},
	{"who": "kitten", "do": "place", "to": "kitten_by", "toward": "tux_roof_face"}, {"who": "kitten", "do": "sit"},
]
const TOMCAT_BELOW := [{"who": "tomcat", "do": "place", "to": "bed_tomcat", "toward": "tux_roof"}, {"who": "tomcat", "do": "sit"}]
## [ASSUMPTION] The script's wire above the roof is not in the town: the grey cat sits on the next roof, her back to Tux.
const GREY_ABOVE := [{"who": "grey", "do": "place", "to": "grey_home", "toward": "look_right"}, {"who": "grey", "do": "sit"}]
const HOME_CUES := [{"at": 2.6, "music": "morning_bars"}]

const HOME := {"id": "home", "who": "tux", "rank": 1, "when": "nights.tomcat == 0 and nights.grey == 0",
	"seconds": 4.0, "still": 3.6, "shot": HOME_SHOT, "acts": HOME_ACTS, "cues": HOME_CUES}
const HOME_TOMCAT := {"id": "home-with-the-tomcat", "who": "tux", "rank": 1, "when": "nights.tomcat >= 1 and nights.grey == 0",
	"seconds": 4.0, "still": 3.6, "shot": HOME_SHOT, "acts": HOME_ACTS + TOMCAT_BELOW, "cues": HOME_CUES}
const HOME_GREY := {"id": "home-with-the-grey-cat", "who": "tux", "rank": 1, "when": "nights.tomcat == 0 and nights.grey >= 1",
	"seconds": 4.0, "still": 3.6, "shot": HOME_SHOT, "acts": HOME_ACTS + GREY_ABOVE, "cues": HOME_CUES}

const DATA := {
	"id": "the-first-ten-days",
	"name": "The first ten days",
	"light": "dusk",
	"start": {"tin": 1.0, "kitten": 0.0, "dogs": 3, "thin": 0.0, "shade": 0.0, "signs": 0.0},
	"marks": MARKS,
	"cast": CAST,
	"beats": [
		{
			"id": "tux-lies-against-the-old-cat", "who": "tux", "rank": 1, "when": "lay_against == old_cat", "seconds": 4.0,
			"shot": {"on": "hollow_side", "with": ["hollow"], "size": 4.0, "stand": [20, 14], "enter": "cut", "room": "left"},
			"acts": [
				{"who": "old", "do": "place", "to": "hollow", "toward": "lane"}, {"who": "old", "do": "lie"},
				{"who": "tux", "do": "place", "to": "lane", "toward": "hollow"}, {"who": "tux", "do": "stand"}, {"who": "tux", "do": "carry", "on": true},
				{"who": "tux", "do": "walk", "to": "hollow_side", "for": 1.4}, {"who": "tux", "do": "carry", "on": false, "at": 1.7}, {"who": "tux", "do": "lie", "at": 2.1},
				{"who": "kitten", "do": "place", "to": "lane_east", "toward": "lane"}, {"who": "kitten", "do": "stand"},
				{"who": "kitten", "do": "walk", "to": "kitten_home", "for": 2.4}, {"who": "kitten", "do": "sit", "at": 2.5},
			],
			"cues": [{"at": 0.0, "music": "dusk_out"}, {"at": 1.7, "cue": "fish_on_stone"}, {"at": 2.4, "cue": "purr_old"}],
		},
		TOMCAT_FIRST,
		GREY_FIRST,
		NOBODY,
		DUSK_FRAME,
		{
			# [ASSUMPTION] The kit's cats cannot lie on one another: he hops up beside the old cat's belly.
			"id": "the-kitten-climbs-on", "who": "kitten", "rank": 1, "when": "lay_against == old_cat", "seconds": 4.0,
			"shot": {"on": "kitten_edge", "with": ["hollow"], "size": 4.1, "stand": [16, 12], "enter": "cut", "room": "right"},
			"acts": [
				{"who": "kitten", "do": "place", "to": "hollow_west", "toward": "hollow"}, {"who": "kitten", "do": "stand"},
				{"who": "kitten", "do": "walk", "to": "old", "gap": 1.3, "for": 0.9},
				{"who": "kitten", "do": "hop", "to": "kitten_nest", "height": 0.35, "at": 1.0, "for": 0.5}, {"who": "kitten", "do": "lie", "at": 1.6},
				{"who": "old", "do": "turn", "to": "kitten_nest", "at": 2.2},
			],
		},
		{
			"id": "the-grey-cat-jumps-the-gap", "who": "grey", "rank": 2, "when": "nights.grey == 0", "seconds": 3.0, "still": 2.2,
			"shot": {"on": "perch", "size": 4.4, "stand": [28, 6], "enter": "cut", "room": "left", "lift": 0.2},
			"acts": [
				{"who": "grey", "do": "place", "to": "perch_low", "toward": "perch"}, {"who": "grey", "do": "stand"},
				{"who": "grey", "do": "hop", "to": "perch", "height": 0.5, "at": 0.5, "for": 0.8},
				{"who": "grey", "do": "turn", "to": "perch_road", "at": 1.5}, {"who": "grey", "do": "sit", "at": 1.6},
			],
			"cues": [{"at": 1.3, "cue": "grey_bell"}],
		},
		{
			# [ASSUMPTION] A night that was not his: the dusk note's rule 12 gives him an evening of his own, and no shot had him.
			"id": "the-old-cat-goes", "who": "old", "rank": 1, "when": "lay_against != old_cat", "seconds": 4.0, "still": 1.0,
			"shot": {"on": "hollow_west", "size": 3.6, "stand": [18, 12], "enter": "cut", "room": "left"},
			"acts": [
				{"who": "old", "do": "place", "to": "hollow_west", "toward": "lane_east"}, {"who": "old", "do": "stand"},
				{"who": "old", "do": "turn", "to": "old_goes", "at": 1.5}, {"who": "old", "do": "walk", "to": "old_goes", "at": 1.8, "for": 2.2},
			],
			"cues": [{"at": 1.8, "cue": "old_paws"}],
		},
		{
			"id": "the-hollow-is-empty", "who": "tux", "rank": 1, "seconds": 4.0,
			"shot": {"on": "tux_stop", "with": ["hollow"], "size": 4.6, "stand": [30, 18], "enter": "cut", "room": "left"},
			"acts": [
				{"who": "old", "do": "place", "to": "buried"}, {"who": "old", "do": "hide"},
				{"who": "tux", "do": "place", "to": "tux_stop", "toward": "hollow"}, {"who": "tux", "do": "stand"}, {"who": "tux", "do": "carry", "on": false},
				{"who": "tux", "do": "sniff", "to": "hollow", "at": 1.4},
				{"who": "kitten", "do": "place", "to": "kitten_home", "toward": "hollow"}, {"who": "kitten", "do": "stand"},
			],
			"dials": {"sun": 310.0}, "dials_in": 1.4,
			"cues": PURRS_END,
		},
		{
			# [ASSUMPTION] The old cat's stops lie 200 m apart, so his round here is the lane it starts from.
			"id": "the-kitten-walks-his-round-calling", "who": "kitten", "rank": 1, "seconds": 6.0,
			"shot": {"on": "kitten", "size": 3.6, "stand": [0, 12], "enter": "cut", "move": "follow", "room": "left", "wide": true},
			"acts": [
				{"who": "kitten", "do": "place", "to": "lane", "toward": "hollow_west"}, {"who": "kitten", "do": "stand"},
				{"who": "kitten", "do": "meow", "at": 0.4}, {"who": "kitten", "do": "walk", "to": "round_mid", "at": 1.1, "for": 1.4},
				{"who": "kitten", "do": "meow", "at": 2.6}, {"who": "kitten", "do": "walk", "to": "lane_west", "at": 3.4, "for": 1.6},
				{"who": "kitten", "do": "meow", "at": 5.1},
				{"who": "tux", "do": "place", "to": "lane_east", "toward": "lane"}, {"who": "tux", "do": "stand"},
				{"who": "tux", "do": "walk", "to": "hollow_side", "at": 1.4, "for": 4.4},
			],
			"dials": {"sun": 670.0},
			"cues": [{"at": 0.0, "music": "music_box"}, {"at": 0.4, "cue": "kitten_meow"}, {"at": 2.6, "cue": "kitten_meow"}, {"at": 5.1, "cue": "kitten_meow"}],
		},
		{
			"id": "tux-taps-as-he-did", "who": "tux", "rank": 1, "when": "lay_against == old_cat", "seconds": 5.0, "still": 3.2,
			"shot": {"on": "gate_tux", "with": ["gate_kitten"], "size": 4.0, "stand": [-22, 12], "enter": "cut", "room": "left"},
			"acts": [
				{"who": "tux", "do": "place", "to": "gate_tux", "toward": "gate6"}, {"who": "tux", "do": "stand"},
				{"who": "tux", "do": "tap", "at": 1.2}, {"who": "tux", "do": "tap", "at": 1.8},
				{"who": "kitten", "do": "place", "to": "gate_kitten", "toward": "gate_tux"}, {"who": "kitten", "do": "sit"},
			],
			"numbers": [{"on": "gate6", "value": 6, "at": 2.2}],
			"cues": [{"at": 1.2, "cue": "tap"}, {"at": 1.8, "cue": "tap"}],
		},
		GATE,
		{
			"id": "the-tenth-morning", "who": "kitten", "rank": 1, "seconds": 5.0, "still": 4.0,
			"shot": {"on": "lane_west", "size": 3.6, "stand": [0, 12], "enter": "cut", "room": "right"},
			"acts": [
				{"who": "kitten", "do": "place", "to": "round_mid", "toward": "lane_west"}, {"who": "kitten", "do": "stand"},
				{"who": "kitten", "do": "walk", "to": "lane_west", "for": 2.4}, {"who": "kitten", "do": "sit", "at": 2.6},
				{"who": "tux", "do": "place", "to": "tux_old", "toward": "lane_west"}, {"who": "tux", "do": "sit"},
				{"who": "dog1", "do": "show"}, {"who": "dog1", "do": "place", "to": "round_dog_a", "toward": "round_off_a"}, {"who": "dog1", "do": "stand"},
				{"who": "dog2", "do": "show"}, {"who": "dog2", "do": "place", "to": "round_dog_b", "toward": "round_off_b"}, {"who": "dog2", "do": "stand"},
				{"who": "dog3", "do": "show"}, {"who": "dog3", "do": "place", "to": "round_dog_c", "toward": "round_off_c"}, {"who": "dog3", "do": "stand"},
				{"who": "dog1", "do": "walk", "to": "round_off_a", "at": 0.6}, {"who": "dog2", "do": "walk", "to": "round_off_b", "at": 1.0},
				{"who": "dog3", "do": "walk", "to": "round_off_c", "at": 0.8},
			],
			"dials": {"sun": 1030.0, "tin": 0.67, "kitten": 0.35, "dogs": 4, "thin": 0.35},
			"numbers": [{"on": "gate6", "gone": true}],
			"cues": [{"at": 0.8, "cue": "dog_claws"}, {"at": 4.6, "cue": "dog_claws_off"}],
		},
		{
			"id": "tomorrows-leader", "who": "leader", "rank": 1, "seconds": 4.0,
			"shot": LEADER_SHOT, "acts": LEADER_ACTS, "cues": LEADER_CUES,
			"numbers": [{"on": "leader", "value": 15, "at": 1.1}],
			"text": {"count": "Twenty days left"},
		},
		HOME, HOME_TOMCAT, HOME_GREY,
	],
}
