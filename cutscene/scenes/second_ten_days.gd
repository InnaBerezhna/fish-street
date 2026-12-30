extends RefCounted
## "The second ten days": it plays after the second dusk. The source is docs/cutscenes/03-second-ten-days.md, rank 1 and
## the rank 2 beats of the cats who got no night. Beats 5 and 9, the kitten's jump, are not in the story and are left out.
## What the player must know when it ends: what this night bought; who has moved further off; ten days are left, and
## where tomorrow's leader stands.

const First := preload("res://cutscene/scenes/first_ten_days.gd")

# ---------- whose night it was ----------

## [ASSUMPTION] The big fish is the only thing a mouth can carry: the cap is a tap of the paw and a tin click.
const KITTEN_NIGHT := {
	"id": "the-kitten-adds-a-cap", "who": "kitten", "rank": 1, "when": "lay_against == kitten", "seconds": 4.0,
	"shot": {"on": "hole_caps", "with": ["hole_tux"], "size": 4.1, "stand": [16, 9], "enter": "cut", "room": "right"},
	"acts": [
		{"who": "tux", "do": "place", "to": "hole_tux", "toward": "hole_caps"}, {"who": "tux", "do": "lie"}, {"who": "tux", "do": "carry", "on": false},
		{"who": "kitten", "do": "place", "to": "hole", "toward": "hole_caps"}, {"who": "kitten", "do": "stand"},
		{"who": "kitten", "do": "walk", "to": "hole_caps", "for": 0.7}, {"who": "kitten", "do": "tap", "at": 0.9},
		{"who": "kitten", "do": "nose", "to": "tux", "at": 1.6, "for": 0.9}, {"who": "kitten", "do": "lie", "at": 2.7},
	],
	"cues": [{"at": 0.0, "music": "dusk_out"}, {"at": 1.0, "cue": "tin_click"}, {"at": 2.9, "cue": "purr_kitten"}],
}
const TOMCAT_SECOND := {
	"id": "the-tomcat-lays-five-places", "who": "tomcat", "rank": 1, "when": "lay_against == tomcat and nights.tomcat >= 2", "seconds": 5.0, "still": 4.4,
	"shot": {"move": "travel", "enter": "cut", "wide": true, "a": {"on": "tom_place_far", "size": 5.0, "stand": [30, 14]}, "b": {"on": "tom_place_2", "size": 5.0, "stand": [30, 14]}},
	"acts": [
		{"who": "tomcat", "do": "place", "to": "tom_place_from", "toward": "tom_place_1"}, {"who": "tomcat", "do": "stand"},
		{"who": "tomcat", "do": "walk", "to": "tom_place_1", "for": 2.2}, {"who": "tomcat", "do": "turn", "to": "tom_place_2", "at": 2.3}, {"who": "tomcat", "do": "sit", "at": 2.4},
		{"who": "tux", "do": "place", "to": "tom_place_2", "toward": "tom_place_1"}, {"who": "tux", "do": "stand"}, {"who": "tux", "do": "carry", "on": false},
		{"who": "tux", "do": "sit", "at": 3.2}, {"who": "tomcat", "do": "eat", "at": 3.7},
		{"who": "kitten", "do": "place", "to": "tom_place_3", "toward": "tom_place_1"}, {"who": "kitten", "do": "sit"},
	],
	"cues": [{"at": 0.0, "music": "dusk_out"}, {"at": 0.2, "cue": "heavy_paws"}, {"at": 3.8, "cue": "purr_tomcat"}],
}
const GREY_SECOND := {
	"id": "the-grey-cat-turns-from-the-road", "who": "grey", "rank": 1, "when": "lay_against == grey and nights.grey >= 2", "seconds": 4.0,
	"shot": {"on": "perch_beside", "size": 4.3, "stand": [-20, 10], "enter": "cut", "room": "right"},
	"acts": [
		{"who": "tux", "do": "place", "to": "perch_tux", "toward": "perch_sea"}, {"who": "tux", "do": "lie"}, {"who": "tux", "do": "carry", "on": false},
		{"who": "grey", "do": "place", "to": "perch_beside", "toward": "perch_road"}, {"who": "grey", "do": "sit"},
		{"who": "kitten", "do": "place", "to": "perch_step_tux", "toward": "perch_sea"}, {"who": "kitten", "do": "sit"},
		{"who": "grey", "do": "turn", "to": "tux", "at": 1.4}, {"who": "grey", "do": "lie", "at": 2.3},
	],
	"cues": [{"at": 0.0, "music": "dusk_out"}, {"at": 1.4, "cue": "grey_bell"}, {"at": 2.6, "cue": "purr_grey"}],
}
# ---------- who got no night, and who stops short ----------

const TOMCAT_ALONE := {
	"id": "the-tomcat-on-his-wall", "who": "tomcat", "rank": 2, "when": "nights.tomcat == 0", "seconds": 3.0, "still": 2.2,
	"shot": {"on": "tom_far_end", "size": 6.0, "stand": [-14, 8], "enter": "cut", "room": "right"},
	"acts": [
		{"who": "tomcat", "do": "place", "to": "tom_far_end", "toward": "tom_wall_east"}, {"who": "tomcat", "do": "lie"},      # his back is to the place where Tux lies
		{"who": "tomcat", "do": "turn", "to": "hollow", "at": 1.4},
	],
}
const TOMCAT_AT_THE_FOOT := {
	"id": "the-tomcat-stops-at-the-climb", "who": "tomcat", "rank": 2, "when": "nights.tomcat >= 1 and lay_against == grey", "seconds": 3.0,
	"shot": {"on": "perch_foot", "size": 4.4, "stand": [-24, 10], "enter": "cut", "room": "right"},
	"acts": [{"who": "tomcat", "do": "place", "to": "perch_foot", "toward": "perch"}, {"who": "tomcat", "do": "sit"}, {"who": "tomcat", "do": "alert", "at": 1.0}],
}
## The story has him walk home by himself: he is too big for the hole.
const TOMCAT_WALKS_HOME := {
	"id": "the-tomcat-walks-home", "who": "tomcat", "rank": 2, "when": "nights.tomcat >= 1 and lay_against != grey and lay_against != tomcat", "seconds": 3.0, "still": 1.2,
	"shot": {"on": "hole_lane", "size": 4.6, "stand": [-10, 10], "enter": "cut", "room": "right"},
	"acts": [
		{"who": "tomcat", "do": "place", "to": "hole_lane", "toward": "hole"}, {"who": "tomcat", "do": "sit"},
		{"who": "tomcat", "do": "stand", "at": 1.3}, {"who": "tomcat", "do": "walk", "to": "hole_lane_off", "at": 1.5, "for": 1.5},
	],
	"cues": [{"at": 1.5, "cue": "heavy_paws"}],
}

# ---------- what the night bought ----------

const FOURTH_HEART := {
	"id": "the-tomcat-brings-another-fish", "who": "tomcat", "rank": 1, "when": "lay_against == tomcat and nights.tomcat >= 2", "seconds": 5.0, "still": 3.0,
	"shot": {"on": "tom_place_1", "with": ["tom_place_2"], "size": 4.0, "stand": [16, 12], "enter": "cut", "room": "right"},
	"acts": [
		{"who": "tux", "do": "place", "to": "tom_place_2", "toward": "tom_place_1"}, {"who": "tux", "do": "sit"}, {"who": "tux", "do": "stand", "at": 0.5},
		{"who": "kitten", "do": "place", "to": "tom_place_3", "toward": "tom_place_1"}, {"who": "kitten", "do": "sit"},
		{"who": "tomcat", "do": "place", "to": "tom_fish_from", "toward": "tom_place_1"}, {"who": "tomcat", "do": "stand"}, {"who": "tomcat", "do": "carry", "on": true},
		{"who": "tomcat", "do": "walk", "to": "tom_place_1", "at": 0.4, "for": 1.8}, {"who": "tomcat", "do": "turn", "to": "tux", "at": 2.2},
		{"who": "tomcat", "do": "carry", "on": false, "at": 2.6}, {"who": "tomcat", "do": "sit", "at": 2.8},
		{"who": "tux", "do": "sit", "at": 3.2}, {"who": "tux", "do": "eat", "at": 3.7},
	],
	"dials": {"sun": 670.0},
	"cues": [{"at": 0.0, "music": "music_box"}, {"at": 0.4, "cue": "heavy_paws"}, {"at": 2.6, "cue": "fish_on_stone"}],
}

## The dog the kitten finishes is of a kind it has finished in this month, so there is one beat for each kind.
## [ASSUMPTION] The director has no act for a dog on its back or flat: "give_up" and "still" stand for them.
const TERRIER := "kitten_finished has terrier"
const HOUND := "kitten_finished has hound and not kitten_finished has terrier"
const WHIPPET := "kitten_finished != [] and not kitten_finished has hound and not kitten_finished has terrier"
const DOG_1 := [{"who": "dog1", "do": "show"}, {"who": "dog1", "do": "place", "to": "yard_dog", "toward": "lane_east"}, {"who": "dog1", "do": "give_up"}, {"who": "dog1", "do": "still", "at": 4.0}]
const DOG_2 := [{"who": "dog2", "do": "show"}, {"who": "dog2", "do": "place", "to": "yard_dog", "toward": "lane_east"}, {"who": "dog2", "do": "give_up"}, {"who": "dog2", "do": "still", "at": 4.0}]
const DOG_3 := [{"who": "dog3", "do": "show"}, {"who": "dog3", "do": "place", "to": "yard_dog", "toward": "lane_east"}, {"who": "dog3", "do": "give_up"}, {"who": "dog3", "do": "still", "at": 4.0}]
const KITTEN_FINISHES := [
	{"who": "tux", "do": "place", "to": "porch_edge", "toward": "lane_east"}, {"who": "tux", "do": "sit"},      # he looks the other way
	{"who": "tux", "do": "groom", "at": 0.8}, {"who": "tux", "do": "groom", "at": 2.4},
	{"who": "kitten", "do": "place", "to": "yard_kitten", "toward": "yard_dog"}, {"who": "kitten", "do": "stand"},
	{"who": "kitten", "do": "wiggle", "at": 0.4, "for": 3.0}, {"who": "kitten", "do": "pounce", "at": 3.5},
	{"who": "kitten", "do": "hop", "to": "yard_dog", "height": 0.7, "at": 3.5, "for": 0.5},
	{"who": "kitten", "do": "hop", "to": "yard_kitten_off", "height": 0.3, "at": 4.2, "for": 0.4},
]
const FINISH_SHOT := {"on": "yard_kitten", "with": ["yard_dog"], "size": 4.2, "stand": [10, 14], "enter": "cut", "room": "right"}
const FINISH_CUES := [{"at": 0.0, "music": "music_box"}, {"at": 4.0, "cue": "thump"}, {"at": 4.1, "cue": "dog_finished"}]
const FINISH_DIALS := {"sun": 670.0}

const HOME_BOTH := {"id": "home-with-both", "who": "tux", "rank": 1, "when": "nights.tomcat >= 1 and nights.grey >= 1",
	"seconds": 4.0, "still": 3.6, "shot": First.HOME_SHOT, "acts": First.HOME_ACTS + First.TOMCAT_BELOW + First.GREY_ABOVE, "cues": First.HOME_CUES}

const DATA := {
	"id": "the-second-ten-days",
	"name": "The second ten days",
	"light": "dusk",
	"start": {"tin": 0.67, "kitten": 0.35, "dogs": 4, "thin": 0.35, "shade": 0.0, "signs": 0.0},
	"marks": First.MARKS,
	"cast": First.CAST,
	"beats": [
		KITTEN_NIGHT, First.TOMCAT_FIRST, TOMCAT_SECOND, First.GREY_FIRST, GREY_SECOND, First.NOBODY,
		First.DUSK_FRAME,
		TOMCAT_ALONE, TOMCAT_AT_THE_FOOT, TOMCAT_WALKS_HOME,
		{
			"id": "the-grey-cat-further-off", "who": "grey", "rank": 2, "when": "nights.grey == 0", "seconds": 3.0, "still": 1.2,
			"shot": {"on": "perch", "size": 6.0, "stand": [28, 6], "enter": "cut", "room": "left"},
			"acts": [{"who": "grey", "do": "place", "to": "perch", "toward": "perch_road"}, {"who": "grey", "do": "sit"}, {"who": "grey", "do": "alert", "at": 1.0}, {"who": "grey", "do": "sit", "at": 2.0}],
			"cues": [{"at": 1.0, "cue": "grey_bell_faint"}],
		},
		{
			"id": "the-grey-cat-above-the-hole", "who": "grey", "rank": 2, "when": "nights.grey == 1 and lay_against != grey and lay_against != tomcat", "seconds": 3.0, "still": 2.2,
			"shot": {"on": "hole_perch", "size": 4.0, "stand": [20, 8], "enter": "cut", "room": "right"},
			"acts": [
				{"who": "grey", "do": "place", "to": "hole_perch_from", "toward": "hole_perch"}, {"who": "grey", "do": "stand"},
				{"who": "grey", "do": "hop", "to": "hole_perch", "height": 0.4, "at": 0.5, "for": 0.6}, {"who": "grey", "do": "turn", "to": "road", "at": 1.4}, {"who": "grey", "do": "sit", "at": 1.5},
			],
			"cues": [{"at": 1.1, "cue": "grey_bell"}],
		},
		{
			"id": "the-grey-cat-above-the-wall", "who": "grey", "rank": 2, "when": "nights.grey == 1 and lay_against == tomcat", "seconds": 3.0, "still": 2.2,
			"shot": {"on": "wall_perch", "size": 4.0, "stand": [20, 8], "enter": "cut", "room": "left"},
			"acts": [
				{"who": "grey", "do": "place", "to": "wall_perch_from", "toward": "wall_perch"}, {"who": "grey", "do": "stand"},
				{"who": "grey", "do": "hop", "to": "wall_perch", "height": 0.4, "at": 0.5, "for": 0.6}, {"who": "grey", "do": "turn", "to": "wall_perch_road", "at": 1.4}, {"who": "grey", "do": "sit", "at": 1.5},
			],
			"cues": [{"at": 1.1, "cue": "grey_bell"}],
		},
		{
			# The row of caps cannot be drawn yet: the days go by in the light, and each cap is a click.
			"id": "ten-more-caps", "who": "kitten", "rank": 1, "seconds": 4.0, "still": 3.0,
			"shot": {"on": "hole_caps", "size": 3.5, "stand": [16, 10], "enter": "cut", "room": "right"},
			"acts": [
				{"who": "tux", "do": "place", "to": "hole_lane_off", "toward": "hole"}, {"who": "tux", "do": "sit"}, {"who": "tux", "do": "carry", "on": false},
				{"who": "tomcat", "do": "place", "to": "tom_wall", "toward": "hollow"}, {"who": "tomcat", "do": "sit"},
				{"who": "grey", "do": "place", "to": "perch", "toward": "perch_road"}, {"who": "grey", "do": "sit"},
				{"who": "kitten", "do": "place", "to": "hole_caps", "toward": "hole_tux"}, {"who": "kitten", "do": "sit"},
				{"who": "kitten", "do": "tap", "at": 0.6}, {"who": "kitten", "do": "tap", "at": 1.8}, {"who": "kitten", "do": "tap", "at": 3.0},
			],
			"dials": {"sun": 310.0, "kitten": 0.55},
			"cues": First.PURRS_END + [{"at": 0.7, "cue": "tin_click"}, {"at": 1.9, "cue": "tin_click"}, {"at": 3.1, "cue": "tin_click"}],
		},
		First.GATE, FOURTH_HEART,
		{"id": "the-kitten-finishes-a-terrier", "who": "kitten", "rank": 1, "when": TERRIER, "seconds": 5.0, "still": 1.6, "shot": FINISH_SHOT, "acts": KITTEN_FINISHES + DOG_1, "dials": FINISH_DIALS, "cues": FINISH_CUES},
		{"id": "the-kitten-finishes-a-hound", "who": "kitten", "rank": 1, "when": HOUND, "seconds": 5.0, "still": 1.6, "shot": FINISH_SHOT, "acts": KITTEN_FINISHES + DOG_2, "dials": FINISH_DIALS, "cues": FINISH_CUES},
		{"id": "the-kitten-finishes-a-whippet", "who": "kitten", "rank": 1, "when": WHIPPET, "seconds": 5.0, "still": 1.6, "shot": FINISH_SHOT, "acts": KITTEN_FINISHES + DOG_3, "dials": FINISH_DIALS, "cues": FINISH_CUES},
		{
			"id": "the-tin-is-nearly-empty", "who": "kitten", "rank": 1, "seconds": 4.0, "still": 2.6,
			"shot": {"on": "tin_kitten", "with": ["tin_tux"], "size": 4.2, "stand": [20, 16], "enter": "cut", "room": "none"},
			"acts": [
				{"who": "tux", "do": "place", "to": "tin_tux", "toward": "tin"}, {"who": "tux", "do": "eat"},
				{"who": "kitten", "do": "place", "to": "tin_kitten", "toward": "tin"}, {"who": "kitten", "do": "stand"}, {"who": "kitten", "do": "eat", "at": 1.0},
			],
			"dials": {"sun": 1030.0, "tin": 0.1, "kitten": 0.8, "dogs": 5, "thin": 0.7},
			"numbers": [{"on": "gate6", "gone": true}],
			"cues": [{"at": 1.2, "cue": "tongue_on_tin"}],
		},
		{
			"id": "tomorrows-leader", "who": "leader", "rank": 1, "seconds": 4.0,
			"shot": First.LEADER_SHOT, "acts": First.LEADER_ACTS, "cues": First.LEADER_CUES,
			"numbers": [{"on": "leader", "value": 18, "at": 1.1}],      # the third leader's number in docs/levels/deal.md
			"text": {"count": "Ten days left"},
		},
		First.HOME, First.HOME_TOMCAT, First.HOME_GREY, HOME_BOTH,
	],
}
