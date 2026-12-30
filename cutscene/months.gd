extends RefCounted
## Twelve sample months, from the writer's table (scripts/00-how-to-read.md). The self-test plays every
## cut-scene in them, and the demo plays one of them: Months.at(1, 0) is the story's first month before
## any dusk. A real month is made by the game in the same shape.

const MONTHS := [
	{"name": "The first month in the story", "scar": "ear", "dusks": ["old_cat", "kitten", "kitten"], "left": ["old_cat", "grey"], "finished": ["terrier", "whippet"], "way_out": "", "walks_out": [], "way": "ground"},
	{"name": "The second month in the story", "scar": "limp", "dusks": ["old_cat", "grey", "grey"], "left": ["old_cat"], "finished": ["terrier"], "way_out": "wall", "walks_out": ["kitten", "grey"], "way": "roofs"},
	{"name": "One dusk to each cat", "scar": "claw", "dusks": ["old_cat", "tomcat", "grey"], "left": ["old_cat"], "finished": ["terrier", "hound"], "way_out": "shutter", "walks_out": ["kitten"], "way": "ground"},
	{"name": "Two dusks to the big tomcat", "scar": "claw", "dusks": ["tomcat", "tomcat", "grey"], "left": ["old_cat"], "finished": ["terrier"], "way_out": "shutter", "walks_out": ["kitten", "tomcat"], "way": "ground"},
	{"name": "A night for nobody", "scar": "ear", "dusks": ["grey", "nobody", "tomcat"], "left": ["old_cat", "grey"], "finished": [], "way_out": "", "walks_out": [], "way": "roofs"},
	{"name": "The open road", "scar": "ear", "dusks": ["tomcat", "grey", "grey"], "left": ["old_cat"], "finished": ["terrier", "hound", "whippet"], "way_out": "road", "walks_out": ["kitten", "grey"], "way": "ground"},
	{"name": "The tomcat kept, the wall taken", "scar": "limp", "dusks": ["old_cat", "tomcat", "tomcat"], "left": ["old_cat", "grey"], "finished": ["terrier"], "way_out": "wall", "walks_out": ["kitten"], "way": "roofs"},
	{"name": "The grey cat kept, the shutter lifted", "scar": "claw", "dusks": ["grey", "grey", "kitten"], "left": ["old_cat"], "finished": ["terrier", "whippet"], "way_out": "shutter", "walks_out": ["kitten"], "way": "ground"},
	{"name": "The tomcat kept, then stay", "scar": "ear", "dusks": ["old_cat", "tomcat", "tomcat"], "left": ["old_cat", "grey"], "finished": ["terrier", "hound"], "way_out": "", "walks_out": [], "way": "dogs"},
	{"name": "The grey cat kept, then stay", "scar": "limp", "dusks": ["old_cat", "grey", "grey"], "left": ["old_cat"], "finished": ["terrier"], "way_out": "", "walks_out": [], "way": "roofs"},
	{"name": "One dusk to each, and no way learned", "scar": "claw", "dusks": ["tomcat", "kitten", "grey"], "left": ["old_cat"], "finished": ["terrier", "hound"], "way_out": "", "walks_out": [], "way": "none"},
	{"name": "Alone with the kitten", "scar": "claw", "dusks": ["nobody", "kitten", "kitten"], "left": ["old_cat", "grey"], "finished": ["terrier", "hound", "whippet"], "way_out": "", "walks_out": [], "way": "ground"},
]


## Month `n` (1 to 12) as it stands after `dusk` dusks (0 before the first, 3 after the last).
static func at(n: int, dusk: int) -> Dictionary:
	var m: Dictionary = MONTHS[clampi(n, 1, MONTHS.size()) - 1]
	var nights := {"old_cat": 0, "kitten": 0, "tomcat": 0, "grey": 0}
	for i in dusk:
		var cat: String = m["dusks"][i]
		if nights.has(cat):
			nights[cat] += 1
	var left: Array = []
	if dusk >= 1:
		left.append("old_cat")
	if dusk >= 3 and (m["left"] as Array).has("grey"):
		left.append("grey")
	return {
		"name": m["name"], "lay_against": m["dusks"][dusk - 1] if dusk >= 1 else "nobody", "nights": nights, "left": left,
		"kitten_finished": m["finished"] if dusk >= 3 else (m["finished"] as Array).slice(0, mini(dusk, (m["finished"] as Array).size())),
		"scar": m["scar"], "days_left": 30 - 10 * dusk, "way_out": m["way_out"] if dusk >= 3 else "",
		"walks_out": m["walks_out"] if dusk >= 3 else [], "most_used_way": m["way"],
	}
