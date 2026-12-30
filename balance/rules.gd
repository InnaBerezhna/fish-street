extends RefCounted
## Every number of the model, in one place. Change a number here, run the runner, read the tables.
##
## story() is the default. notes() is the design notes as written, tuned() is an alternative to play,
## lab() is the changes of the fight lab (an earlier grey-box of the fight, kept outside this repository) on top of the notes.
## A line marked [A] is a stand-in the notes do not give: it is listed in docs/balance.md.

static func notes() -> Dictionary:
	return {
		"set": "notes",
		# --- the month (regression note, the-day note, build note) ---
		"leaders": [12, 15, 18],          # the three played days
		"last_leader": 20, "last_leader_marked": 24,
		"wall": 9, "wall_marked": 11,     # tiles above the last awning
		"shutter": 7, "shutter_marked": 9,
		"bounce": 4.5,                    # a timed jump on cloth, plus Leap
		"push0": 2,
		"set_worth": [0, 1, 4, 7],        # none, one, two, three finds of one mark
		"scar": 1,
		"steps": 3,
		"pack": [3, 4, 5],                # dogs that come out when the fish is taken
		"last_pack": 5,                   # [A] dogs on the road beside the last leader
		"street_dogs": [2, 3, 4],         # [A] dogs met on the way in, day by day
		"near_leader": [1, 1, 2],         # [A] street dogs that stand within 7 tiles of the leader
		"perch_cap": [2, 4, 5],           # the highest top near each day's leader (dogs note, rule 16)
		"hearts": 3, "gift_heart": 1,
		"milk": 4,                        # [A] in the town, each gives a heart back
		"wet_chance": 0.3,                # [A] a day is wet
		"scared_chance": 0.1,             # [A] the grey cat was scared off her perch that evening
		"day_max_tries": 9,               # [A] mornings a bot gives one day before it gives the month up
		"last_tries": 4,                  # [A] tries at one way out before the bot turns to the next
		# --- dogs (dogs note) ---
		"dog_n": {"terrier": 4, "hound": 8, "whippet": 6, "bulldog": 10},
		"dog_scale": 1.0,                 # the lab doubles the dogs after the gentle start
		"day_scale": [1.0, 1.15, 1.3, 1.45],  # the common dogs grow by this on day 1, 2, 3 and the last day (first playtest)
		"steady": ["whippet"],            # but not these: the story's whippet on the third day is a 6
		"old_plus": 2,
		# how high a dog throws Tux (movement note: terrier 6, hound 9, leader 11; the others are [A])
		"thrown": {"terrier": 6, "hound": 9, "whippet": 7, "bulldog": 10, "leader": 11},
		"thrown_timed": 2,
		"bounce_on_back": true,           # notes: a dog put on its back throws him too. Lab: only a flat dog.
		"bait_any_leader": true,          # any leader puts the big fish down to eat a dropped small fish
		"bait_once": false,               # hole 7: each dog takes bait once in a fight
		# --- the fight (fight note) ---
		"jump": 3,                        # a full jump adds this to a Pounce
		"street_jump": 3,                 # what a Pounce that starts in the street is worth, before Hit (notes: a full jump)
		"street_downs": true,             # can such a Pounce put a standing dog on its back
		"chain": true,                    # does the throw off one dog carry him onto the next
		"claw": 2, "yowl": 1, "bat_min": 2, "bat_slide": 2,
		"tag": [2, 3, 4],
		"pile_tux": 3, "pile_tom": 3, "pile_grey": 3,   # added to the height a cat stands at
		"pile_min_dogs": 1,               # hole 8 asks for 2
		"timed": 1, "catnip": 3,
		"up_is_turn": true,               # rule 8: getting up is the dog's whole turn
		"leader_up_acts": false,          # hole 6 asks for true
		"ram_reach": 2,                   # the leader shakes a cat off a top this low. Hole 12 asks for 4.
		"hound_reach": 2,
		"kitten_left": 2,
		"loud_round": 3,
		"give_up": 2,
		"ambush_all": false,              # the lab: an ambush counts for every dog the first move hits
		"ambush_pounce_only": false,      # fight lab job 1: only a Pounce can be an ambush
		"growl_backs": true,              # fight lab job 1: false, a hit of 0 never puts a dog on its back
		"left_heals": false,              # fight lab job 1: a dog that gives up gets its number back
		"dodge_costs_jump": false,        # the lab: a dodge leaves no jump on the next turn
		"hurt_cat_keeps_night": false,    # [A] a cat bitten out of a fight is not at its place that night
		"leader_half": true,              # half its number puts a leader on its back, as it does a dog (notes)
		"last_down": true,                # the leader on the road can be put on its back at all (notes)
		"dodge": true,                    # a cat that kept its jump springs away from the first bite (rule 16)
		"tom_guard": true,                # cats note: the big tomcat takes the first bite aimed at a cat beside him
		# --- the other cats (cats note) ---
		"tom_slam": 2, "tom_claw": 3, "tom_crate": 4, "tom_hearts": 2, "tom_push": 6, "growl_max": 4,
		"grey_jump": 4, "grey_claw": 2, "grey_hearts": 1, "bell_moves": 2,
		# --- a skill between 0 and 1 becomes a chance [A, all of these] ---
		"land_fight": [0.75, 0.22],       # landing on a dog in a frozen street: base, plus this times skill
		"land_street": [0.55, 0.40],      # landing on a walking dog
		"timed_p": [0.15, 0.70],
		"chain_p": [0.25, 0.60],          # steering a bounce onto the next dog
		"unseen_p": [0.50, 0.40],         # passing one dog on the ground without being noticed
		"jump_p": [0.45, 0.50],           # one hard jump
		"know_bonus": 0.2,                # added once the dogs' rounds are written on the town
		"ambush_p": [0.45, 0.30],
		"bite": {"terrier": 0.75, "hound": 0.65, "whippet": 0.90, "bulldog": 0.90, "leader": 0.85},
		"bite_skill": 0.35,               # a skilled player stands out of reach this much more often
		"wall_crash": 0.35,               # a hound's charge ends in a wall
		# --- the clock, in minutes [A] ---
		"min_opening": 4.0, "min_gentle": 5.0, "min_day": 3.0, "min_round": 0.5, "min_step": 1.0, "min_home": 1.5,
	}


## The fight lab's rule set: what it changed to make the fight work in the hand.
static func lab() -> Dictionary:
	var r: Dictionary = notes()
	r["set"] = "lab"
	r["day_scale"] = [1.0, 1.0, 1.0, 1.0]   # the lab had no ramp
	r["dog_scale"] = 2.0              # terrier 8, whippet 12, hound 16, bulldog 20, leaders doubled
	r["up_is_turn"] = false           # a dog that gets up still makes the move it showed
	r["leader_up_acts"] = true
	r["pile_tux"] = 9                 # the pile-on adds 6 for each cat, and Tux counts his jump
	r["pile_tom"] = 6                 # job 1: the tomcat counts his height plus the pile number
	r["pile_grey"] = 9
	r["bounce_on_back"] = false       # after a hit that only puts a dog on its back he lands beside it
	r["ambush_all"] = true
	r["ambush_pounce_only"] = true
	r["growl_backs"] = false
	r["left_heals"] = true
	r["tom_guard"] = false              # job 1: built and switched off, it gave two free hearts
	r["pile_min_dogs"] = 2
	r["dodge_costs_jump"] = true
	r["ram_reach"] = 3                # the lab's leader rams anything lower than 3.6 tiles
	return r


## A copy of a rule set with some numbers changed, for the sensitivity runs.
static func named(set_name: String) -> Dictionary:
	match set_name:
		"lab": return lab()
		"tuned": return tuned()
		"notes": return notes()
	return story()


## The default, and what the town's deal uses: the notes with one change.
static func story() -> Dictionary:
	var r: Dictionary = notes()
	r["set"] = "story"
	# [ASSUMPTION] A Pounce that starts in the street is worth 1 (plus Hit) and never knocks a dog over:
	# "A hit is the height you fell from".
	r["street_jump"] = 1
	r["street_downs"] = false
	return r


## The set docs/balance.md asks for: the notes' rules with four changes, and nothing else.
static func tuned() -> Dictionary:
	var r: Dictionary = notes()
	r["set"] = "tuned"
	# 1. A Pounce that starts in the street is worth 1 (plus Hit) and never knocks a dog over.
	r["street_jump"] = 1              # before: 3, a full jump
	r["street_downs"] = false         # before: true
	# 2. Finds are worth less, so a way out needs a whole row of three.
	r["set_worth"] = [0, 1, 3, 5]     # before: 0, 1, 4, 7 for none, one, two, three of a mark
	r["wall_marked"] = 10             # before: 11. A whole row and the matching scar still opens it
	r["shutter_marked"] = 8           # before: 9. The same
	# 3. The leader on the road is a real wall.
	r["last_leader"] = 30             # before: 20
	r["last_leader_marked"] = 44      # before: 24
	# 4. A gentler first street and a fuller last one.
	r["street_dogs"] = [1, 3, 5]      # before: 2, 3, 4 on day 1, 2, 3
	return r


## A copy of a rule set with some numbers changed, for the sensitivity runs.
static func with(base: Dictionary, changes: Dictionary) -> Dictionary:
	var r: Dictionary = base.duplicate(true)
	for k: String in changes:
		r[k] = changes[k]
	return r


static func p(curve: Array, skill: float, extra: float = 0.0) -> float:
	return clampf(float(curve[0]) + float(curve[1]) * skill + extra, 0.02, 0.98)


## One seed for each day and each purpose, so that the deal and the play never share a number.
static func sub(seed_value: int, a: int, b: int) -> int:
	var x: int = seed_value * 73856093 + a * 19349663 + b * 83492791 + 12345
	x = x ^ (x >> 29)
	x = x * 1540483477
	x = x ^ (x >> 32)
	x = x * 668265263
	x = x ^ (x >> 27)
	return x & 0x7FFFFFFFFFFF
