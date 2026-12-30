extends RefCounted
## The eight questions, each as a function that plays months and prints a table.

const Rules := preload("res://balance/rules.gd")
const Deal := preload("res://balance/deal.gd")
const Month := preload("res://balance/month.gd")
const Bots := preload("res://balance/bots.gd")

var quick := false
var base: Dictionary = {}
var lines: Array = []
var months := 0
var failed := 0


func say(text: String) -> void:
	lines.append(text)
	print(text)


func n(full: int) -> int:
	return maxi(20, full / 4) if quick else full


func table(head: Array, rows: Array) -> void:
	say("| " + " | ".join(head) + " |")
	var bar: Array = []
	for h: Variant in head:
		bar.append("---")
	say("| " + " | ".join(bar) + " |")
	for r: Array in rows:
		var cells: Array = []
		for c: Variant in r:
			cells.append(str(c))
		say("| " + " | ".join(cells) + " |")
	say("")


static func pct(a: float, b: float) -> String:
	if b <= 0.0:
		return "-"
	return "%d%%" % int(round(100.0 * a / b))


func play(seed_value: int, bot: Dictionary, R: Dictionary, salt: int = 0) -> Dictionary:
	months += 1
	return Month.play(seed_value, bot, R, salt)


static func median(a: Array) -> float:
	if a.is_empty():
		return -1.0
	var b: Array = a.duplicate()
	b.sort()
	return float(b[b.size() / 2])


## Plays one bot over a run of seeds and adds everything up.
func tally(bot: Dictionary, R: Dictionary, seeds: int, first_seed: int = 1, salt: int = 0) -> Dictionary:
	var t := {"n": seeds, "after_won": 0, "after_met": 0, "out": 0, "road": 0, "wall": 0, "shutter": 0, "kitten": 0, "corner": 0, "gave up": 0,
		"deaths": 0, "blanks": 0, "mornings": 0, "minutes": 0.0, "score": 0.0, "g0": 0, "g1": 0, "g2": 0,
		"dd": [0, 0, 0, 0], "dt": [0, 0, 0, 0], "no_death": 0, "first_min": [], "first_day": [0, 0, 0, 0],
		"steps_lost": 0, "bites": 0, "fights": 0, "fights_won": 0, "with": 0, "finds": 0, "lessons": 0,
		"bait": 0, "lead_fought": 0, "lead_bites": 0, "wins": [], "at": {}}
	for s in range(first_seed, first_seed + seeds):
		var r: Dictionary = play(s, bot, R, salt)
		t[r["ending"]] += 1
		if r["out"]:
			t["out"] += 1
		t["wins"].append(1 if r["out"] else 0)
		t["deaths"] += int(r["deaths"])
		t["blanks"] += int(r["blanks"])
		t["mornings"] += int(r["mornings"])
		t["minutes"] += float(r["minutes"])
		t["score"] += float(r["score"])
		for i in 3:
			if int(r["gentle"][i]) == 1:
				t["g%d" % i] += 1
		for d in 4:
			t["dd"][d] += int(r["day_deaths"][d])
			t["dt"][d] += int(r["day_tries"][d])
		if int(r["deaths"]) == 0:
			t["no_death"] += 1
		else:
			t["first_min"].append(float(r["first_death_min"]))
			t["first_day"][int(r["first_death_day"])] += 1
		for k: String in r["death_at"]:
			t["at"][k] = int(t["at"].get(k, 0)) + int(r["death_at"][k])
		t["steps_lost"] += int(r["steps_lost"])
		t["bites"] += int(r["bites"])
		t["after_won"] += int(r["after_won"])
		t["after_met"] += int(r["after_met"])
		t["fights"] += int(r["fights"])
		t["fights_won"] += int(r["fights_won"])
		t["finds"] += int(r["row"].size())
		t["lessons"] += int(r["learned"].size())
		if r["with"] != "":
			t["with"] += 1
		for d in 3:
			if r["fish_by"][d] == "bait":
				t["bait"] += 1
			elif r["fish_by"][d] == "fight":
				t["lead_fought"] += 1
				t["lead_bites"] += int(r["leader_bites"][d])
	return t


# ---------------------------------------------------------------- 1. the first minutes

func q1() -> void:
	say("## 1. The first minutes, and the rise from the first day to the last")
	say("")
	var seeds: int = n(600)
	for setname: String in (["notes", "lab"] if base["set"] in ["notes", "lab"] else [base["set"]]):
		var R: Dictionary = Rules.named(setname)
		say("Rule set: %s. %d seeds for each row. \"First-time\" is the bot that does the obvious thing and knows no weak point." % [setname, seeds])
		say("")
		var rows: Array = []
		var bots: Array = [["first-time, skill 0.15", Bots.make("first", 0.15)], ["first-time, skill 0.3", Bots.make("first", 0.3)],
			["first-time, skill 0.5", Bots.make("first", 0.5)], ["fighter, skill 0.6", Bots.make("fighter", 0.6)],
			["fighter, skill 0.9", Bots.make("fighter", 0.9)]]
		var rise: Array = []
		var wheres: Array = []
		for b: Array in bots:
			var t: Dictionary = tally(b[1], R, seeds)
			var fm: float = median(t["first_min"])
			rows.append([b[0], pct(t["g0"], seeds), pct(t["g1"], seeds), pct(t["g2"], seeds),
				pct(t["no_death"], seeds), ("minute %d" % int(fm)) if fm >= 0.0 else "never",
				"%.1f" % (float(t["mornings"]) / seeds), "%d min" % int(t["minutes"] / seeds), pct(t["out"], seeds)])
			if b[0] == "first-time, skill 0.3" or b[0] == "fighter, skill 0.6":
				wheres.append([b[0], where_rows(t)])
			rise.append([b[0], pct(t["dd"][0], t["dt"][0]), pct(t["dd"][1], t["dt"][1]), pct(t["dd"][2], t["dt"][2]), pct(t["dd"][3], t["dt"][3]),
				pct(t["first_day"][0], seeds), pct(t["first_day"][1], seeds), pct(t["first_day"][2], seeds), pct(t["first_day"][3], seeds)])
		table(["Player", "First terrier down at the first try", "First fight won", "First hound beaten", "Months with no death",
			"First death (median)", "Mornings a month", "Length of a month", "Got out"], rows)
		say("The chance that one morning ends in a death, day by day, and the day of the first death:")
		say("")
		table(["Player", "Day 1 dies", "Day 2 dies", "Day 3 dies", "Last day dies", "First death on day 1", "on day 2", "on day 3", "on the last day"], rise)
		for w: Array in wheres:
			say("Where the deaths of \"%s\" happen:" % w[0])
			say("")
			table(["Where", "Share of its deaths", "Deaths a month"], w[1])


## Where the deaths of a tally happened, most common first.
func where_rows(t: Dictionary, top: int = 8) -> Array:
	var keys: Array = t["at"].keys()
	keys.sort_custom(func(a: String, b: String) -> bool: return int(t["at"][a]) > int(t["at"][b]))
	var rows: Array = []
	for k: String in keys.slice(0, top):
		rows.append(["day " + k, pct(t["at"][k], t["deaths"]), "%.2f" % (float(t["at"][k]) / int(t["n"]))])
	return rows


# ---------------------------------------------------------------- 5. the tastes (run early: it is the overview)

func taste_rows(R: Dictionary, seeds: int) -> Array:
	var rows: Array = []
	var bots: Array = [["first-time 0.3", Bots.make("first", 0.3)], ["roofs 0.6", Bots.make("roofs", 0.6)], ["fighter 0.6", Bots.make("fighter", 0.6)],
		["sneak 0.6", Bots.make("sneak", 0.6)], ["learner 0.6", Bots.make("learner", 0.6)],
		["roofs 0.9", Bots.make("roofs", 0.9)], ["fighter 0.9", Bots.make("fighter", 0.9)], ["sneak 0.9", Bots.make("sneak", 0.9)]]
	for b: Array in bots:
		var t: Dictionary = tally(b[1], R, seeds)
		rows.append([b[0], pct(t["out"], seeds), pct(t["road"], seeds), pct(t["wall"], seeds), pct(t["shutter"], seeds), pct(t["kitten"], seeds),
			pct(t["corner"], seeds), pct(t["gave up"], seeds), "%.1f" % (float(t["deaths"]) / seeds), "%.1f" % (float(t["mornings"]) / seeds),
			"%.1f" % (float(t["bites"]) / seeds), "%.1f" % (float(t["steps_lost"]) / seeds), pct(t["bait"], 3.0 * seeds), "%.1f" % (float(t["lessons"]) / seeds)])
	return rows


func q5() -> void:
	say("## 5. Is one way of playing dominant, and is any loop without risk?")
	say("")
	var seeds: int = n(400)
	say("%d seeds a row, rule set: %s. Each bot builds for the way out its taste suggests (roofs: the wall, fighter and learner: the road, sneak: the shutter) and sleeps beside the cat its day favoured." % [seeds, base["set"]])
	say("")
	var head: Array = ["Bot and skill", "Got out", "by the road", "by the wall", "by the shutter", "Stayed, kitten out", "Stayed, kitten at the corner", "Gave up",
		"Deaths a month", "Mornings", "Hearts lost", "Steps lost to loud fights", "Days the fish was taken by bait", "Kinds the kitten learned"]
	table(head, taste_rows(base, seeds))
	# which taste is best on each seed, at the same skill
	var s2: int = n(200)
	var names: Array = ["roofs", "fighter", "sneak", "learner"]
	var best := {"roofs": 0.0, "fighter": 0.0, "sneak": 0.0, "learner": 0.0}
	var outs := {"roofs": 0.0, "fighter": 0.0, "sneak": 0.0, "learner": 0.0}
	for s in range(1, s2 + 1):
		var sc := {}
		var top := -1.0
		for nm: String in names:
			var v := 0.0
			for salt in 3:
				var r: Dictionary = play(s, Bots.make(nm, 0.6), base, salt)
				v += float(r["score"]) - 0.03 * int(r["deaths"])
				outs[nm] += (1.0 if r["out"] else 0.0) / 3.0
			sc[nm] = v / 3.0
			top = maxf(top, sc[nm])
		var winners: Array = []
		for nm: String in names:
			if sc[nm] >= top - 0.02:
				winners.append(nm)
		for nm: String in winners:
			best[nm] += 1.0 / winners.size()
	say("The same four tastes at skill 0.6 on the same %d seeds, three plays each. \"Best\" is the best ending for the fewest deaths; a tie is shared." % s2)
	say("")
	var rows: Array = []
	for nm: String in names:
		rows.append([nm, pct(best[nm], s2), pct(outs[nm], s2)])
	table(["Taste", "Best on this share of seeds", "Got out"], rows)
	# loops without risk
	say("Loops and dead numbers, measured:")
	say("")
	var lrows: Array = []
	for setname: String in (["notes", "lab"] if base["set"] in ["notes", "lab"] else [base["set"]]):
		var R: Dictionary = Rules.named(setname)
		for hit: int in [0, 1]:
			var w := 0
			var hearts := 0
			var rounds := 0
			var trials: int = n(300)
			for i in trials:
				var o: Dictionary = lone_leader(R, hit, 0.6, i + 1, 20, false)
				if o["won"]:
					w += 1
				hearts += 3 - int(o["hearts"])
				rounds += int(o["rounds"])
			lrows.append(["One cat, Hit %d, against a lone leader of 20 in the open (%s rules)" % [hit, setname], pct(w, trials), "%.1f" % (float(hearts) / trials), "%.1f" % (float(rounds) / trials)])
	table(["The loop", "Won", "Hearts lost", "Rounds"], lrows)
	var frows: Array = []
	var held := {}
	var total := 0
	for b: Dictionary in Bots.cast():
		for s in range(1, n(200) + 1):
			var r: Dictionary = play(s, b, base)
			total += 1
			for id: String in r["row"]:
				held[id] = int(held.get(id, 0)) + 1
	for f: Dictionary in Deal.FINDS:
		frows.append([f["id"], f["mark"], f["cond"] if f["cond"] != "" else "always", pct(held.get(f["id"], 0), total)])
	say("How often each find is in the row at the end of the month (all five bots, %d months; a find is shown in 3 months of 4):" % total)
	say("")
	table(["Find", "Mark", "Counts", "Kept"], frows)


## One cat against one leader on open ground: the test for a loop without risk.
func lone_leader(R: Dictionary, hit: int, skill: float, seed_value: int, number: int, tom: bool) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = Rules.sub(seed_value, 77, 1)
	var known := {}
	for mv: String in Deal.MOVES:
		known["LX|" + mv] = true
	var f := {"dogs": [Deal.leader(number, "bat", "", "", "LX", R)], "more": [], "hearts": 3, "hit": hit, "leap": 0, "push": 2,
		"catnip": false, "bait": false, "tom": tom, "grey": false, "kit2": false, "learned": {},
		"arena": {"perch": 0, "loose": 0, "loose_h": 0, "cloth": -1, "wall": 0.2, "crate": false}, "start": "faceoff", "open_h": 0,
		"known": known, "bot": Bots.make("fighter", skill), "R": R, "rng": rng}
	return Month.Fight.run(f)


# ---------------------------------------------------------------- 2. does every dusk matter

const PLANS: Array[String] = ["OKK", "OKT", "OKG", "OTK", "OTT", "OTG", "OGK", "OGT", "OGG",
	"TKK", "TKT", "TKG", "TTK", "TTT", "TTG", "TGK", "TGT", "TGG",
	"GKK", "GKT", "GKG", "GTK", "GTT", "GTG", "GGK", "GGT", "GGG"]


## The value of every dusk plan on one seed for one bot: the ending, less a little for each death.
func plan_values(seed_value: int, taste: String, skill: float, R: Dictionary, salts: int) -> Dictionary:
	var v := {}
	for p: String in PLANS:
		var s := 0.0
		for salt in salts:
			var r: Dictionary = play(seed_value, Bots.make(taste, skill, "plan:" + p), R, salt)
			s += float(r["score"]) - 0.03 * int(r["deaths"])
		v[p] = s / salts
	return v


func q2() -> void:
	say("## 2. Does every dusk matter?")
	say("")
	var seeds: int = n(120)
	say("Rule set: %s. On each of %d seeds every one of the 27 ways to spend three dusks is played (twice each) by a fighter and by a roof runner of skill 0.6." % [base["set"], seeds])
	say("A cat is the \"best\" choice at a dusk if the best month that starts from that choice is as good as the best month of all. It is \"fair\" within 0.15 of it (0.15 is what one cat walking out beside Tux is worth) and \"poor\" below that.")
	say("")
	var cats := {"O": [0, 0, 0], "T": [0, 0, 0], "G": [0, 0, 0], "K": [0, 0, 0]}   # best, fair, poor over every dusk it can be chosen at
	var per_dusk := {}
	var depth := {"deep": [0, 0, 0], "wide": [0, 0, 0]}
	var deep_cat := {"T": 0.0, "G": 0.0, "K": 0.0, "none": 0.0}
	var flat_seeds := 0
	var count := 0
	for taste: String in ["fighter", "roofs"]:
		for s in range(1, seeds + 1):
			var v: Dictionary = plan_values(s, taste, 0.6, base, 2)
			count += 1
			var top := -9.0
			var low := 9.0
			for p: String in PLANS:
				top = maxf(top, v[p])
				low = minf(low, v[p])
			if top - low < 0.02:
				flat_seeds += 1
			for d in 3:
				for c: String in (["O", "T", "G"] if d == 0 else ["K", "T", "G"]):
					var bc := -9.0
					for p: String in PLANS:
						if p.substr(d, 1) == c:
							bc = maxf(bc, v[p])
					var cls: int = 0 if bc >= top - 0.02 else (1 if bc >= top - 0.15 else 2)
					cats[c][cls] += 1
					var key: String = "%d%s" % [d, c]
					if not per_dusk.has(key):
						per_dusk[key] = [0, 0, 0]
					per_dusk[key][cls] += 1
			var bd := -9.0
			var bw := -9.0
			var dc := {"T": -9.0, "G": -9.0, "K": -9.0}
			for p: String in PLANS:
				var deep: String = ""
				for c: String in ["T", "G", "K"]:
					if p.count(c) >= 2:
						deep = c
				if deep == "":
					bw = maxf(bw, v[p])
				else:
					bd = maxf(bd, v[p])
					dc[deep] = maxf(dc[deep], v[p])
			depth["deep"][0 if bd >= top - 0.02 else (1 if bd >= top - 0.15 else 2)] += 1
			depth["wide"][0 if bw >= top - 0.02 else (1 if bw >= top - 0.15 else 2)] += 1
			var winners: Array = []
			for c: String in ["T", "G", "K"]:
				if dc[c] >= top - 0.02:
					winners.append(c)
			if bw >= top - 0.02:
				winners.append("none")
			for c: String in winners:
				deep_cat[c] += 1.0 / winners.size()
	var rows: Array = []
	for c: String in ["O", "T", "G", "K"]:
		var tot: int = cats[c][0] + cats[c][1] + cats[c][2]
		rows.append([Month.CAT_NAME[c], pct(cats[c][0], tot), pct(cats[c][1], tot), pct(cats[c][2], tot)])
	table(["Cat", "Best choice", "Fair", "Poor"], rows)
	say("The same, dusk by dusk:")
	say("")
	rows = []
	for d in 3:
		for c: String in (["O", "T", "G"] if d == 0 else ["K", "T", "G"]):
			var a: Array = per_dusk["%d%s" % [d, c]]
			rows.append(["Dusk %d" % (d + 1), Month.CAT_NAME[c], pct(a[0], count), pct(a[1], count), pct(a[2], count)])
	table(["Dusk", "Cat", "Best choice", "Fair", "Poor"], rows)
	say("On %s of the seeds all 27 plans end the same (within 0.02): there the dusk does not matter at all." % pct(flat_seeds, count))
	say("")
	say("A second night with one cat (a gift, and a cat that walks out) against one night each with three cats:")
	say("")
	table(["Plan", "Best choice", "Fair", "Poor"], [
		["Two nights with one cat", pct(depth["deep"][0], count), pct(depth["deep"][1], count), pct(depth["deep"][2], count)],
		["One night each", pct(depth["wide"][0], count), pct(depth["wide"][1], count), pct(depth["wide"][2], count)]])
	table(["Whose second night makes the best month (ties shared)", "Share of seeds"], [
		["the big tomcat", pct(deep_cat["T"], count)], ["the grey cat", pct(deep_cat["G"], count)],
		["the kitten", pct(deep_cat["K"], count)], ["nobody: one night each", pct(deep_cat["none"], count)]])


# ---------------------------------------------------------------- 3. does the seed change the fit of a build

const BUILDS := [
	["Hit, the tomcat three nights, fights", "fighter", "road", "TTT"],
	["Hit, the old cat then the grey cat twice, fights", "fighter", "road", "OGG"],
	["Hit, the old cat then the kitten twice, fights", "fighter", "road", "OKK"],
	["Hit, one night each (tomcat, grey, kitten), fights", "fighter", "road", "TGK"],
	["Leap, the grey cat three nights, roofs", "roofs", "wall", "GGG"],
	["Leap, the old cat then the kitten twice, roofs", "roofs", "wall", "OKK"],
	["Leap, the tomcat twice then the grey cat, fights", "fighter", "wall", "TTG"],
	["Push, the old cat then the kitten twice, sneaks", "sneak", "shutter", "OKK"],
	["Push, the tomcat three nights, sneaks", "sneak", "shutter", "TTT"],
	["Push, the old cat, the tomcat, the grey cat, fights", "fighter", "shutter", "OTG"],
]


func q3() -> void:
	say("## 3. Does the seed change the fit of a build?")
	say("")
	var seeds: int = n(200)
	say("Rule set: %s. Ten fixed builds, each played three times on each of %d seeds at skill 0.6. A build is a scar and a mark to collect, a plan for the three dusks, and a way of crossing the town." % [base["set"], seeds])
	say("")
	var rows: Array = []
	for b: Array in BUILDS:
		var never := 0
		var always := 0
		var some := 0
		var out := 0.0
		var ways := {"road": 0, "wall": 0, "shutter": 0}
		var deaths := 0
		for s in range(1, seeds + 1):
			var w := 0
			for salt in 3:
				var r: Dictionary = play(s, Bots.make(b[1], 0.6, "plan:" + b[3], {"way": b[2]}), base, salt)
				deaths += int(r["deaths"])
				if r["out"]:
					w += 1
					ways[r["ending"]] += 1
			out += w / 3.0
			if w == 0:
				never += 1
			elif w == 3:
				always += 1
			else:
				some += 1
		rows.append([b[0], pct(out, seeds), pct(never, seeds), pct(some, seeds), pct(always, seeds),
			"road %s, wall %s, shutter %s" % [pct(ways["road"], 3.0 * seeds), pct(ways["wall"], 3.0 * seeds), pct(ways["shutter"], 3.0 * seeds)],
			"%.1f" % (deaths / (3.0 * seeds))])
	table(["Build", "Got out", "Seeds it never gets out of", "Seeds it sometimes gets out of", "Seeds it always gets out of", "By which way", "Deaths a month"], rows)


# ---------------------------------------------------------------- 4. a month that cannot be won by fighting

## What the deal alone allows: can a row of finds open this way, whatever the player does?
static func way_open(M: Dictionary, way: String, R: Dictionary) -> bool:
	var mark: String = Deal.MARK_OF[way]
	var avail := 0
	for d in 3:
		for f: Dictionary in M["days"][d]["finds"]:
			if f["mark"] != mark:
				continue
			var c: String = f["cond"]
			if c == "wet" and not M["wet"][3]:
				continue
			if c == "dry" and M["wet"][3]:
				continue
			avail += 1                                  # "alone" and "pack" are the player's to arrange
	avail = mini(3, avail)
	var marked: bool = M["mark"] == way
	if way == "wall":
		if marked:
			return avail >= 3 and float(R["bounce"]) + int(R["set_worth"][3]) + int(R["scar"]) >= float(R["wall_marked"])
		return avail >= 2 and float(R["bounce"]) + int(R["set_worth"][avail]) + int(R["scar"]) >= float(R["wall"])
	if marked:
		return avail >= 3 and int(R["push0"]) + int(R["set_worth"][3]) + int(R["scar"]) >= int(R["shutter_marked"])
	return avail >= 2 and int(R["push0"]) + int(R["set_worth"][avail]) + int(R["scar"]) >= int(R["shutter"])


func q4() -> void:
	say("## 4. How often can a month not be won by fighting, and is there then another way to an ending?")
	say("")
	var seeds: int = n(300)
	say("Rule set: %s, %d seeds. \"Won by fighting\" is the road. The fighting builds tried on every seed: Hit finds with the tomcat three nights, with the grey cat twice, and with one night each, three plays apiece." % [base["set"], seeds])
	say("")
	var rows: Array = []
	for skill: float in [0.3, 0.6, 0.9]:
		var never := 0
		var open_else := 0
		var kitten_else := 0
		var wall := 0
		var corner := 0
		var road_all := 0.0
		for s in range(1, seeds + 1):
			var M: Dictionary = Deal.deal(s, base)
			var won := 0
			var plays := 0
			var kitten := false
			for p: String in ["TTT", "OGG", "TGK"]:
				for salt in 3:
					var r: Dictionary = play(s, Bots.make("fighter", skill, "plan:" + p), base, salt)
					plays += 1
					if r["ending"] == "road":
						won += 1
					if r["ending"] == "kitten":
						kitten = true
			road_all += float(won) / plays
			if won == 0:
				never += 1
				var other: bool = way_open(M, "wall", base) or way_open(M, "shutter", base)
				if other:
					open_else += 1
				elif kitten:
					kitten_else += 1
				else:
					corner += 1
			if not way_open(M, "wall", base) and not way_open(M, "shutter", base):
				wall += 1
		rows.append(["%.1f" % skill, pct(road_all, seeds), pct(never, seeds), pct(open_else, seeds), pct(kitten_else, seeds), pct(corner, seeds), pct(wall, seeds)])
	table(["Skill of the fighter", "Road won (all plays)", "Seeds where the road is never won", "of those: the wall or the shutter can be opened",
		"of those: neither, and the kitten got out", "of those: nothing but the corner", "Seeds where no row of finds opens the wall or the shutter"], rows)


# ---------------------------------------------------------------- 6. what a death buys

func q6() -> void:
	say("## 6. What does a death buy?")
	say("")
	var seeds: int = n(400)
	say("Rule set: %s, %d seeds a row. The two bots are the same fighter, except that the second spends the first morning of every day, and of the last day, dying among the dogs to read it." % [base["set"], seeds])
	say("")
	var rows: Array = []
	for skill: float in [0.3, 0.6]:
		for nm: String in ["fighter", "learner"]:
			var t: Dictionary = tally(Bots.make(nm, skill), base, seeds)
			rows.append(["%s, skill %.1f" % ["never dies on purpose" if nm == "fighter" else "dies to learn", skill], pct(t["out"], seeds),
				"%.2f" % (t["score"] / seeds), "%.1f" % (float(t["deaths"]) / seeds), "%.1f" % (float(t["blanks"]) / seeds),
				"%.1f" % (float(t["mornings"]) / seeds), "%d min" % int(t["minutes"] / seeds), "%.1f" % (float(t["finds"]) / seeds),
				"%.1f" % (float(t["lessons"]) / seeds), "%.1f" % (float(t["bites"]) / seeds), "%.1f" % (float(t["steps_lost"]) / seeds), pct(t["with"], seeds)])
	table(["Bot", "Got out", "Ending (0 to 1.15)", "Deaths", "Blank receipts", "Mornings", "Length", "Finds kept", "Kinds the kitten learned",
		"Hearts lost", "Steps lost", "A cat walked out too"], rows)


# ---------------------------------------------------------------- 7. the three ways out

func q7() -> void:
	say("## 7. The three ways out")
	say("")
	var seeds: int = n(300)
	var open := {"wall": 0, "shutter": 0}
	for s in range(1, seeds + 1):
		var M: Dictionary = Deal.deal(s, base)
		for w: String in ["wall", "shutter"]:
			if way_open(M, w, base):
				open[w] += 1
	say("Rule set: %s, %d seeds. From the deal alone, a row of finds that opens the wall exists on %s of seeds and one that opens the shutter on %s." % [base["set"], seeds, pct(open["wall"], seeds), pct(open["shutter"], seeds)])
	say("Each row below is a build aimed at one way, played at skill 0.6. The columns say by which way it got out.")
	say("")
	var rows: Array = []
	for b: Array in [["fighter", "road", "TTT"], ["fighter", "wall", "TTT"], ["fighter", "shutter", "TTT"],
			["roofs", "road", "GGG"], ["roofs", "wall", "GGG"], ["roofs", "shutter", "GGG"],
			["sneak", "road", "OKK"], ["sneak", "wall", "OKK"], ["sneak", "shutter", "OKK"]]:
		var t: Dictionary = tally(Bots.make(b[0], 0.6, "plan:" + b[2], {"way": b[1]}), base, seeds)
		rows.append(["%s, collects for the %s, dusks %s" % [b[0], b[1], b[2]], pct(t["road"], seeds), pct(t["wall"], seeds), pct(t["shutter"], seeds),
			pct(t["kitten"], seeds), pct(t["corner"] + t["gave up"], seeds), "%.1f" % (float(t["deaths"]) / seeds)])
	table(["Build", "Out by the road", "by the wall", "by the shutter", "Stayed, kitten out", "Corner or gave up", "Deaths a month"], rows)


# ---------------------------------------------------------------- 8. which numbers move the results most

const KNOBS := [
	["thrown", "How high a dog throws Tux (terrier, hound, leader)", "6, 9, 11",
		[["0 (no bounce)", {"thrown": {"terrier": 0, "hound": 0, "whippet": 0, "bulldog": 0, "leader": 0}, "thrown_timed": 0}],
		["3, 4, 5", {"thrown": {"terrier": 3, "hound": 4, "whippet": 3, "bulldog": 5, "leader": 5}}]]],
	["up_is_turn", "Getting up is a dog's whole turn", "yes", [["no: it gets up and makes its move", {"up_is_turn": false, "leader_up_acts": true}]]],
	["dog_scale", "The dogs' numbers (terrier 4, hound 8, leaders 12 to 20)", "as written", [["half as much again", {"dog_scale": 1.5}], ["doubled", {"dog_scale": 2.0}]]],
	["last_leader", "The last leader", "20, or 24 marked", [["28, or 34", {"last_leader": 28, "last_leader_marked": 34}], ["36, or 44", {"last_leader": 36, "last_leader_marked": 44}]]],
	["set_worth", "Worth of one, two, three finds of a mark", "1, 4, 7", [["1, 2, 3", {"set_worth": [0, 1, 2, 3]}], ["1, 3, 5", {"set_worth": [0, 1, 3, 5]}]]],
	["dodge_costs_jump", "A dodge costs the next turn's jump", "no", [["yes", {"dodge_costs_jump": true}]]],
	["bait_any_leader", "Any leader puts the big fish down for bait", "yes", [["only a Hungry one", {"bait_any_leader": false}]]],
	["pack", "The pack on the way home, day by day", "3, 4, 5", [["2, 3, 4", {"pack": [2, 3, 4]}], ["4, 6, 8", {"pack": [4, 6, 8]}]]],
	["hearts", "Tux's hearts", "3", [["2", {"hearts": 2}], ["4", {"hearts": 4}]]],
	["pile", "The pile-on adds, for each cat", "3", [["6", {"pile_tux": 6, "pile_tom": 6, "pile_grey": 6}], ["9", {"pile_tux": 9, "pile_tom": 9, "pile_grey": 9}]]],
	["wall", "The sea wall", "9, or 11 marked", [["8, or 10", {"wall": 8, "wall_marked": 10}], ["10, or 12", {"wall": 10, "wall_marked": 12}]]],
	["shutter", "The shutter", "7, or 9 marked", [["6, or 8", {"shutter": 6, "shutter_marked": 8}], ["8, or 10", {"shutter": 8, "shutter_marked": 10}]]],
	["leaders", "The three days' leaders", "12, 15, 18", [["16, 22, 28", {"leaders": [16, 22, 28]}], ["10, 12, 14", {"leaders": [10, 12, 14]}]]],
	["bounce_on_back", "A dog put on its back throws Tux, as a flat one does", "yes", [["no", {"bounce_on_back": false}]]],
	["tag", "The Tag bonus", "2, 3, 4", [["0", {"tag": [0, 0, 0]}], ["4, 6, 8", {"tag": [4, 6, 8]}]]],
	["bite", "[A] The chance a dog in reach bites", "0.65 to 0.9", [["all 0.5", {"bite": {"terrier": 0.5, "hound": 0.5, "whippet": 0.5, "bulldog": 0.5, "leader": 0.5}}],
		["all 1.0", {"bite": {"terrier": 1.0, "hound": 1.0, "whippet": 1.0, "bulldog": 1.0, "leader": 1.0}}]]],
	["jump_p", "[A] The chance of one hard jump at skill 0.6", "0.75", [["0.6", {"jump_p": [0.30, 0.50]}], ["0.9", {"jump_p": [0.60, 0.50]}]]],
]


func q8() -> void:
	say("## 8. Which numbers move the results most?")
	say("")
	var seeds: int = n(160)
	var bots: Array = [Bots.make("first", 0.3), Bots.make("roofs", 0.6), Bots.make("fighter", 0.6), Bots.make("sneak", 0.6)]
	var base_out: Array = []
	var base_deaths: Array = []
	for b: Dictionary in bots:
		var t: Dictionary = tally(b, base, seeds)
		base_out.append(float(t["out"]) / seeds)
		base_deaths.append(float(t["deaths"]) / seeds)
	say("Rule set: %s, %d seeds for each bot and each value. One number is changed at a time. \"Moves\" adds up, over the four bots, how far the share of months got out of moved (in points) and half of how far the deaths a month moved (times ten)." % [base["set"], seeds])
	say("With the numbers as they are: first-time 0.3 gets out of %s, roofs 0.6 of %s, fighter 0.6 of %s, sneak 0.6 of %s." % [pct(base_out[0], 1), pct(base_out[1], 1), pct(base_out[2], 1), pct(base_out[3], 1)])
	say("")
	var rows: Array = []
	for k: Array in KNOBS:
		for alt: Array in k[3]:
			var R: Dictionary = Rules.with(base, alt[1])
			var move := 0.0
			var cells: Array = []
			for i in bots.size():
				var t: Dictionary = tally(bots[i], R, seeds)
				var o: float = float(t["out"]) / seeds
				var dth: float = float(t["deaths"]) / seeds
				move += absf(o - base_out[i]) * 100.0 + absf(dth - base_deaths[i]) * 5.0
				cells.append("%s, %.1f" % [pct(o, 1), dth])
			rows.append([move, [k[1], k[2], alt[0], "%d" % int(round(move)), cells[0], cells[1], cells[2], cells[3]]])
	rows.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	var out_rows: Array = []
	for r: Array in rows:
		out_rows.append(r[1])
	table(["Number", "In the notes", "Tried", "Moves", "First-time 0.3: got out, deaths", "Roofs 0.6", "Fighter 0.6", "Sneak 0.6"], out_rows)


# ---------------------------------------------------------------- the targets ([ASSUMPTION] for the owner to approve or change)

## Plays what each target needs and returns [measure, target, value text, passed, miss in points].
func targets(R: Dictionary, seeds: int) -> Array:
	var rows: Array = []
	var first: Dictionary = tally(Bots.make("first", 0.3), R, seeds)
	var g0: float = 100.0 * first["g0"] / seeds
	var g1: float = 100.0 * first["g1"] / seeds
	rows.append(_row("T1 first-time: first terrier flat in one jump", "60% or more", g0, 60, 100))
	rows.append(_row("T2 first-time: first fight won", "85 to 95%", g1, 85, 95))
	var dd: Array = []
	for d in 3:
		dd.append(100.0 * first["dd"][d] / maxf(1.0, first["dt"][d]))
	rows.append(_row("T3 first-time: a day 1 morning ends in a death", "10 to 25%", dd[0], 10, 25))
	rows.append(_row("T4a first-time: a day 2 morning ends in a death", "40 to 65%", dd[1], 40, 65))
	rows.append(_row("T4b first-time: a day 3 morning ends in a death", "40 to 65%", dd[2], 40, 65))
	rows.append(_row("T12 first-time: minutes for a month", "35 to 60", first["minutes"] / seeds, 35, 60, ""))
	var lead := 0
	var all_deaths := 0
	var after_w := 0
	var after_t := 0
	for skill: float in [0.6, 0.9]:
		var no_death := 0
		var each: Array = []
		for taste: String in ["fighter", "roofs", "sneak"]:
			var t: Dictionary = tally(Bots.make(taste, skill), R, seeds)
			no_death += int(t["no_death"])
			each.append("%s %s" % [taste, pct(t["no_death"], seeds)])
			for k: String in t["at"]:
				if k.ends_with("the leader") or k.ends_with("the road"):
					lead += int(t["at"][k])
			all_deaths += int(t["deaths"])
			after_w += int(t["after_won"])
			after_t += int(t["after_met"])
		var cap: int = 35 if skill < 0.7 else 50
		var row: Array = _row("T5 skill %.1f, deal unknown: months with no death" % skill, "%d%% or less" % cap, 100.0 * no_death / (3.0 * seeds), 0, cap)
		row[2] += " (%s)" % ", ".join(each)
		rows.append(row)
	rows.append(_row("T6 skilled: deaths that come at a leader", "50% or more", 100.0 * lead / maxf(1.0, all_deaths), 50, 100))
	rows.append(_row("T7 skilled: wins that leader when he next meets it", "80% or more", 100.0 * after_w / maxf(1.0, after_t), 80, 100))
	var out_blind := 0.0
	var out_read := 0.0
	for taste: String in ["fighter", "roofs", "sneak"]:
		out_blind += float(tally(Bots.make(taste, 0.6, "favoured", {"planner": false}), R, seeds)["out"])
		out_read += float(tally(Bots.make(taste, 0.6), R, seeds)["out"])
	rows.append(_row("T8 build made without reading the mark: gets out", "45 to 65%", 100.0 * out_blind / (3.0 * seeds), 45, 65))
	rows.append(_row("T9 build made after reading the mark: gets out", "90% or more", 100.0 * out_read / (3.0 * seeds), 90, 100))
	# single plans
	var plans: Array = [["all tomcat", Bots.make("fighter", 0.6, "plan:TTT")], ["all grey", Bots.make("fighter", 0.6, "plan:GGG")],
		["Hit finds", Bots.make("fighter", 0.6, "favoured", {"way": "road"})], ["Leap finds", Bots.make("fighter", 0.6, "favoured", {"way": "wall"})],
		["Push finds", Bots.make("fighter", 0.6, "favoured", {"way": "shutter"})],
		["roofs only", Bots.make("roofs", 0.6)], ["ground only", Bots.make("sneak", 0.6)]]
	var outs: Array = []
	for p: Array in plans:
		outs.append(100.0 * tally(p[1], R, seeds)["out"] / seeds)
	var worst := -100.0
	var worst_name := ""
	for i in outs.size():
		var others := 0.0
		for j in outs.size():
			if i != j:
				others += outs[j]
		var lift: float = outs[i] - others / (outs.size() - 1)
		if lift > worst:
			worst = lift
			worst_name = plans[i][0]
	var r10: Array = _row("T10 best single plan over the average of the others", "15 points or less", worst, -100, 15, " points")
	r10[2] += " (%s)" % worst_name
	rows.append(r10)
	# each cat's line gets out where the other two do not
	var alone := {"TTT": 0, "GGG": 0, "OKK": 0}
	for s in range(1, seeds + 1):
		var got := {}
		for p: String in alone:
			got[p] = play(s, Bots.make("fighter", 0.6, "plan:" + p), R)["out"]
		for p: String in alone:
			var others_out := false
			for q: String in alone:
				if q != p and got[q]:
					others_out = true
			if got[p] and not others_out:
				alone[p] += 1
	for p: Array in [["TTT", "the tomcat's"], ["GGG", "the grey cat's"], ["OKK", "the kitten's"]]:
		rows.append(_row("T11 %s line gets out alone on this share of seeds" % p[1], "15% or more", 100.0 * alone[p[0]] / seeds, 15, 100))
	return rows


static func _row(measure: String, target: String, v: float, lo: float, hi: float, unit: String = "%") -> Array:
	var miss: float = maxf(0.0, maxf(lo - v, v - hi))
	return [measure, target, "%d%s" % [int(round(v)), unit], miss < 0.5, miss]


func q0() -> void:
	say("## 0. The targets, passed or failed")
	say("")
	var seeds: int = n(600)
	var shown: Array = []
	var passed := 0
	for r: Array in targets(base, seeds):
		passed += 1 if r[3] else 0
		shown.append([r[0], r[1], r[2], "pass" if r[3] else "FAIL"])
	say("Rule set: %s, %d seeds. %d of %d pass. Every \"gets out\" figure is a ceiling: the scripted players choose better than a person does." % [base["set"], seeds, passed, shown.size()])
	say("")
	table(["Measure", "Target", "Measured", ""], shown)
