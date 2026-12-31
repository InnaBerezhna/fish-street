extends RefCounted
## "The last ten days": it plays after the third dusk, before the last day. The source is
## docs/cutscenes/04-last-ten-days.md, rank 1 and the rank 2 beats of the big tomcat.
## What the player must know when it ends: whether the grey cat took the road; what this last night bought; the tin is
## empty; the last day is the day the game opened on, and who stands beside Tux for it.

const First := preload("res://cutscene/scenes/first_ten_days.gd")
const Second := preload("res://cutscene/scenes/second_ten_days.gd")

# ---------- the grey cat looks once at each place where a cat lies ----------

## [ASSUMPTION] The places are too far apart for one picture, so she sits on the high house over the bend, where the
## level data has her on some days, and turns to each: the kitten's hole in the west, the tomcat's wall in the east.
## The director never cuts into its first beat: the camera flies here from Tux for up to 4 seconds, so she looks after that.
const LOOK_SHOT := {"on": "high_house", "size": 4.4, "stand": [12, 8], "enter": "cut", "room": "right"}
const LOOK_FROM := [{"who": "grey", "do": "place", "to": "high_house", "toward": "high_house_road"}, {"who": "grey", "do": "lie"}, {"who": "grey", "do": "sit", "at": 0.6}]
const LOOK_CUES := [{"at": 0.0, "music": "sea_only"}, {"at": 3.2, "cue": "grey_bell_faint"}, {"at": 4.6, "cue": "grey_bell_faint"}]

# ---------- the last night's gift ----------

const GOES_FIRST := "lay_against == kitten and nights.kitten >= 2 and "
const TUX_LEAVES_IT := [
	{"who": "tux", "do": "place", "to": "porch_edge", "toward": "yard_dog"}, {"who": "tux", "do": "stand"}, {"who": "tux", "do": "carry", "on": false},
	{"who": "tux", "do": "wiggle", "at": 0.2, "for": 1.0}, {"who": "tux", "do": "pounce", "at": 1.2},
	{"who": "tux", "do": "hop", "to": "yard_dog", "height": 0.4, "at": 1.2, "for": 0.5}, {"who": "tux", "do": "hop", "to": "yard_tux_off", "height": 0.4, "at": 1.9, "for": 0.5},
	{"who": "tux", "do": "turn", "to": "yard_dog", "at": 2.5},
	{"who": "kitten", "do": "place", "to": "yard_kitten", "toward": "yard_dog"}, {"who": "kitten", "do": "stand"},
	{"who": "kitten", "do": "wiggle", "at": 2.4, "for": 1.0}, {"who": "kitten", "do": "pounce", "at": 3.4},
	{"who": "kitten", "do": "hop", "to": "yard_dog", "height": 0.7, "at": 3.4, "for": 0.5}, {"who": "kitten", "do": "hop", "to": "yard_kitten_off", "height": 0.3, "at": 4.2, "for": 0.4},
]
const LEFT_1 := [{"who": "dog1", "do": "show"}, {"who": "dog1", "do": "place", "to": "yard_dog", "toward": "lane_east"}, {"who": "dog1", "do": "stand"}, {"who": "dog1", "do": "flinch", "at": 1.7}, {"who": "dog1", "do": "give_up", "at": 1.8}, {"who": "dog1", "do": "still", "at": 3.9}]
const LEFT_2 := [{"who": "dog2", "do": "show"}, {"who": "dog2", "do": "place", "to": "yard_dog", "toward": "lane_east"}, {"who": "dog2", "do": "stand"}, {"who": "dog2", "do": "flinch", "at": 1.7}, {"who": "dog2", "do": "give_up", "at": 1.8}, {"who": "dog2", "do": "still", "at": 3.9}]
const LEFT_3 := [{"who": "dog3", "do": "show"}, {"who": "dog3", "do": "place", "to": "yard_dog", "toward": "lane_east"}, {"who": "dog3", "do": "stand"}, {"who": "dog3", "do": "flinch", "at": 1.7}, {"who": "dog3", "do": "give_up", "at": 1.8}, {"who": "dog3", "do": "still", "at": 3.9}]
const LEFT_CUES := [{"at": 0.0, "music": "music_box"}, {"at": 1.7, "cue": "thump"}, {"at": 1.8, "cue": "yelp"}, {"at": 3.9, "cue": "thump"}, {"at": 4.0, "cue": "dog_finished"}]

# ---------- the last day's first frame ----------

## He walks round the tin without touching it, because he knows what the sound brings.
const NOON_ACTS := [
	{"who": "tux", "do": "place", "to": "tin_south", "toward": "tin_tux"}, {"who": "tux", "do": "stand"},
	{"who": "tux", "do": "circle", "around": "tin", "radius": 1.2, "turns": -0.5, "at": 0.2, "for": 2.4}, {"who": "tux", "do": "walk", "to": "tux_roof", "at": 2.8, "for": 1.8},
	{"who": "kitten", "do": "place", "to": "kitten_by", "toward": "tux_roof_face"}, {"who": "kitten", "do": "stand"},
]
const NOON_CUES := [{"at": 2.0, "music": "last_day"}]
const NOON_NUMBERS := [{"on": "roadleader", "gone": true}, {"on": "way_nine", "gone": true}, {"on": "way_seven", "gone": true}]
const NOON_DIALS := {"sun": 720.0}

const DATA := {
	"id": "the-last-ten-days",
	"name": "The last ten days",
	"light": "dusk",
	"start": {"tin": 0.1, "kitten": 0.8, "dogs": 5, "thin": 0.7, "shade": 0.0, "signs": 0.0},
	"marks": First.MARKS,
	"cast": First.CAST,
	"beats": [
		{
			"id": "the-grey-cat-looks-at-each-place", "who": "grey", "rank": 1, "when": "lay_against != grey", "seconds": 6.0, "still": 5.0, "shot": LOOK_SHOT, "cues": LOOK_CUES,
			"acts": LOOK_FROM + [{"who": "grey", "do": "turn", "to": "tom_wall", "at": 3.2}, {"who": "grey", "do": "turn", "to": "hole", "at": 4.6}],
		},
		{
			# Tux is beside her, so her last look is at him.
			"id": "the-grey-cat-looks-at-tux-last", "who": "grey", "rank": 1, "when": "lay_against == grey", "seconds": 6.0, "still": 5.0,
			"shot": {"on": "perch", "size": 4.4, "stand": [12, 8], "enter": "cut", "room": "right"}, "cues": LOOK_CUES,
			"acts": [
				{"who": "grey", "do": "place", "to": "perch", "toward": "perch_road"}, {"who": "grey", "do": "lie"}, {"who": "grey", "do": "sit", "at": 0.6},
				{"who": "tux", "do": "place", "to": "perch_step_tux", "toward": "perch_sea"}, {"who": "tux", "do": "stand"}, {"who": "tux", "do": "carry", "on": true},
				{"who": "kitten", "do": "place", "to": "perch_low", "toward": "perch_sea"}, {"who": "kitten", "do": "sit"},
				{"who": "grey", "do": "turn", "to": "tom_wall", "at": 3.2}, {"who": "grey", "do": "turn", "to": "tux", "at": 4.6},
			],
		},
		Second.KITTEN_NIGHT, First.TOMCAT_FIRST, Second.TOMCAT_SECOND, First.GREY_FIRST, Second.GREY_SECOND, First.NOBODY,
		First.DUSK_FRAME,
		Second.TOMCAT_ALONE, Second.TOMCAT_AT_THE_FOOT, Second.TOMCAT_WALKS_HOME,
		{
			"id": "the-grey-cat-takes-the-road", "who": "grey", "rank": 1, "when": "left has grey", "seconds": 5.0, "still": 1.0,
			"shot": {"on": "grey_road", "size": 6.0, "stand": [72, 14], "enter": "cut", "room": "none", "wide": true},
			"acts": [
				{"who": "tux", "do": "place", "to": "mouth", "toward": "road_far"}, {"who": "tux", "do": "sit"}, {"who": "tux", "do": "carry", "on": false},
				{"who": "kitten", "do": "place", "to": "trot_from", "toward": "road_far"}, {"who": "kitten", "do": "sit"},
				{"who": "grey", "do": "place", "to": "grey_road", "toward": "road_far"}, {"who": "grey", "do": "stand"},
				{"who": "grey", "do": "walk", "to": "road_far", "at": 0.4}, {"who": "grey", "do": "hide", "at": 5.0},
			],
			"cues": First.PURRS_END + [{"at": 0.4, "cue": "bell_going"}, {"at": 0.0, "music": "sea_only"}],
		},
		{
			"id": "the-grey-cat-stays", "who": "grey", "rank": 1, "when": "not left has grey", "seconds": 5.0,
			"shot": {"on": "perch_beside", "size": 4.4, "stand": [12, 8], "enter": "cut", "room": "right"},
			"acts": [
				{"who": "tux", "do": "carry", "on": false},
				{"who": "grey", "do": "place", "to": "perch_beside", "toward": "perch_sea"}, {"who": "grey", "do": "sit"},
				{"who": "grey", "do": "turn", "to": "perch_road", "at": 1.0}, {"who": "grey", "do": "turn", "to": "perch_sea", "at": 2.6}, {"who": "grey", "do": "lie", "at": 2.9},
			],
			"cues": [{"at": 1.0, "cue": "grey_bell"}],
		},
		{"id": "the-kitten-goes-first-terrier", "who": "kitten", "rank": 1, "when": GOES_FIRST + Second.TERRIER, "seconds": 5.0, "still": 2.8, "shot": Second.FINISH_SHOT, "acts": TUX_LEAVES_IT + LEFT_1, "dials": Second.FINISH_DIALS, "cues": LEFT_CUES},
		{"id": "the-kitten-goes-first-hound", "who": "kitten", "rank": 1, "when": GOES_FIRST + Second.HOUND, "seconds": 5.0, "still": 2.8, "shot": Second.FINISH_SHOT, "acts": TUX_LEAVES_IT + LEFT_2, "dials": Second.FINISH_DIALS, "cues": LEFT_CUES},
		{"id": "the-kitten-goes-first-whippet", "who": "kitten", "rank": 1, "when": GOES_FIRST + Second.WHIPPET, "seconds": 5.0, "still": 2.8, "shot": Second.FINISH_SHOT, "acts": TUX_LEAVES_IT + LEFT_3, "dials": Second.FINISH_DIALS, "cues": LEFT_CUES},
		First.GATE, Second.FOURTH_HEART,
		{
			"id": "the-kitten-goes-first", "who": "kitten", "rank": 1, "when": GOES_FIRST + "kitten_finished == []", "seconds": 5.0, "still": 3.6,
			"shot": {"on": "porch_edge", "with": ["hollow_side"], "size": 4.6, "stand": [14, 10], "enter": "cut", "room": "right", "wide": true},
			"acts": [
				{"who": "tux", "do": "place", "to": "hollow_side", "toward": "porch_edge"}, {"who": "tux", "do": "stand"}, {"who": "tux", "do": "carry", "on": false},
				{"who": "kitten", "do": "place", "to": "lane_east", "toward": "lane"}, {"who": "kitten", "do": "stand"},
				{"who": "kitten", "do": "run", "to": "tux_stop", "at": 0.4, "for": 1.4}, {"who": "kitten", "do": "hop", "to": "porch_edge", "height": 0.5, "at": 1.9, "for": 0.6},
				{"who": "kitten", "do": "turn", "to": "hollow_side", "at": 2.8}, {"who": "kitten", "do": "sit", "at": 3.0},
			],
			"dials": {"sun": 670.0},
			"cues": [{"at": 0.0, "music": "music_box"}, {"at": 0.4, "cue": "small_paws"}, {"at": 2.5, "cue": "ledge_catch"}],
		},
		{
			"id": "the-tin-is-empty", "who": "kitten", "rank": 1, "seconds": 4.0, "still": 2.6,
			"shot": {"on": "tin_kitten", "with": ["tin_tux"], "size": 4.6, "stand": [20, 16], "enter": "cut", "room": "none"},
			"acts": [
				{"who": "tux", "do": "place", "to": "tin_tux", "toward": "tin"}, {"who": "tux", "do": "stand"}, {"who": "tux", "do": "carry", "on": false},
				{"who": "kitten", "do": "place", "to": "tin_kitten", "toward": "tin"}, {"who": "kitten", "do": "stand"}, {"who": "kitten", "do": "sniff", "to": "tin", "at": 1.0},
			],
			"dials": {"sun": 670.0, "tin": 0.0, "kitten": 1.0, "dogs": 6, "thin": 1.0}, "dials_in": 2.0,
			"numbers": [{"on": "gate6", "gone": true}],
			"cues": First.PURRS_END + [{"at": 1.2, "cue": "sniff_in_tin"}],
		},
		{
			# None of the three is faded now. game/month/month.gd writes the month's own numbers over these three.
			"id": "the-last-leader", "who": "roadleader", "rank": 1, "seconds": 4.0, "still": 3.0,
			"shot": {"on": "roadleader", "size": 6.0, "stand": [76, 8], "room": "none", "move": "push_in", "ease": "out", "enter": "cut", "wide": true},
			"acts": [
				{"who": "roadleader", "do": "place", "to": "last_leader", "toward": "fall"}, {"who": "roadleader", "do": "show"}, {"who": "roadleader", "do": "carry", "on": false}, {"who": "roadleader", "do": "alert", "at": 0.8},
				{"who": "dog1", "do": "show"}, {"who": "dog1", "do": "place", "to": "last_dog_a", "toward": "fall"}, {"who": "dog1", "do": "stand"},
				{"who": "dog2", "do": "show"}, {"who": "dog2", "do": "place", "to": "last_dog_b", "toward": "fall"}, {"who": "dog2", "do": "stand"},
				{"who": "dog3", "do": "show"}, {"who": "dog3", "do": "place", "to": "last_dog_c", "toward": "fall"}, {"who": "dog3", "do": "stand"},
				{"who": "dog4", "do": "show"}, {"who": "dog4", "do": "place", "to": "last_dog_d", "toward": "fall"}, {"who": "dog4", "do": "stand"},
				{"who": "dog5", "do": "show"}, {"who": "dog5", "do": "place", "to": "last_dog_e", "toward": "fall"}, {"who": "dog5", "do": "stand"},
				{"who": "tux", "do": "place", "to": "tin_south"}, {"who": "kitten", "do": "place", "to": "kitten_by"},
			],
			"dials": NOON_DIALS, "dials_in": 1.0,
			"numbers": [{"on": "roadleader", "value": 20, "at": 0.8}, {"on": "way_nine", "value": 9, "at": 1.4}, {"on": "way_seven", "value": 7, "at": 2.0}],
			"cues": [{"at": 0.0, "music": "sea_only"}, {"at": 0.4, "cue": "growl_pack"}],
			"text": {"count": "The last day"},
		},
		{"id": "noon", "who": "tux", "rank": 1, "when": "nights.tomcat == 0 and left has grey", "seconds": 5.0, "still": 4.7,
			"shot": First.HOME_SHOT, "acts": NOON_ACTS, "dials": NOON_DIALS, "cues": NOON_CUES, "numbers": NOON_NUMBERS},
		{"id": "noon-alone", "who": "tux", "rank": 1, "when": "nights.tomcat == 0 and nights.grey == 0 and not left has grey", "seconds": 5.0, "still": 4.7,
			"shot": First.HOME_SHOT, "acts": NOON_ACTS, "dials": NOON_DIALS, "cues": NOON_CUES, "numbers": NOON_NUMBERS},
		{"id": "noon-with-the-tomcat", "who": "tux", "rank": 1, "when": "nights.tomcat >= 1 and left has grey", "seconds": 5.0, "still": 4.7,
			"shot": First.HOME_SHOT, "acts": NOON_ACTS + First.TOMCAT_BELOW, "dials": NOON_DIALS, "cues": NOON_CUES, "numbers": NOON_NUMBERS},
		{"id": "noon-with-the-grey-cat", "who": "tux", "rank": 1, "when": "nights.tomcat == 0 and nights.grey >= 1 and not left has grey", "seconds": 5.0, "still": 4.7,
			"shot": First.HOME_SHOT, "acts": NOON_ACTS + First.GREY_ABOVE, "dials": NOON_DIALS, "cues": NOON_CUES, "numbers": NOON_NUMBERS},
		{"id": "noon-with-both", "who": "tux", "rank": 1, "when": "nights.tomcat >= 1 and nights.grey >= 1 and not left has grey", "seconds": 5.0, "still": 4.7,
			"shot": First.HOME_SHOT, "acts": NOON_ACTS + First.TOMCAT_BELOW + First.GREY_ABOVE, "dials": NOON_DIALS, "cues": NOON_CUES, "numbers": NOON_NUMBERS},
	],
}
