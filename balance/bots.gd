extends RefCounted
## The players. A bot is a skill between 0 and 1, a taste (how it crosses the town and how it gets
## the fish), a way out it builds for, and a way of choosing its dusk.
##
##   travel   "fight" drops on every dog it meets, "roof" stays above them, "sneak" passes unseen,
##            "first" does the obvious thing
##   fish     "fight" flattens the leader, "bait" drops a small fish and takes the big one
##   way      "road", "wall", "shutter", "auto" (the nearest after what it has seen) or "none"
##   dusk     "plan:OTG" (one letter a dusk: Old, Tomcat, Grey, Kitten), "same:T", "favoured",
##            "fit" (the cat that fits tomorrow's leader) or "random"
##   scout    spends the first morning of every day dying on purpose among the dogs to learn it

const TASTES := {
	"roofs": {"travel": "roof", "fish": "bait", "way": "wall", "teach": false, "scout": false},
	"fighter": {"travel": "fight", "fish": "fight", "way": "road", "teach": true, "scout": false},
	"sneak": {"travel": "sneak", "fish": "bait", "way": "shutter", "teach": false, "scout": false},
	"learner": {"travel": "fight", "fish": "fight", "way": "road", "teach": true, "scout": true},
	"first": {"travel": "first", "fish": "fight", "way": "none", "teach": false, "scout": false,
		"knows_kinds": false, "tag": false, "items": false, "probe": false, "pounce_only": true, "caution": 0.0,
		"planner": false, "lend": false, "aim": 0.5},
}


static func make(taste: String, skill: float, dusk: String = "favoured", changes: Dictionary = {}) -> Dictionary:
	var b := {"name": taste, "taste": taste, "skill": skill, "dusk": dusk,
		"knows_kinds": true, "tag": true, "items": true, "probe": true, "pounce_only": false, "caution": 1.0,
		"planner": true, "lend": true, "aim": 1.0}
	var t: Dictionary = TASTES[taste]
	for k: String in t:
		b[k] = t[k]
	for k: String in changes:
		b[k] = changes[k]
	return b


## The five tastes the questions ask for, each at its own skill.
static func cast() -> Array:
	return [
		make("first", 0.3, "favoured"),
		make("roofs", 0.6, "favoured"),
		make("fighter", 0.6, "favoured"),
		make("sneak", 0.6, "favoured"),
		make("learner", 0.6, "favoured"),
	]
