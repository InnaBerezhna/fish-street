extends RefCounted
## Three players on paper, to see whether a fight is fair before anybody plays it: how often each wins, how many hearts it
## costs and how many rounds it takes. The street is flat, with one crate 2 high in reach. Used by selftest.gd.

const Rules := preload("res://game/rules/rules.gd")
const Budget := preload("res://game/rules/budget.gd")
const TOP := 2.0 + 3.0          # a full jump from the crate


## The leader of a day and the dogs beside it, for Tux with these numbers and the cats beside him, for fights().
static func leader_of(day: int, tux := {}, mates := []) -> Array:
	var l: Dictionary = Rules.LEADER[day]
	var fit := Budget.leader(day, [Rules.new_cat("tux", tux)] + mates.map(func(kind: String) -> Dictionary: return Rules.new_cat(kind)), l.n)
	var out: Array = [["leader", {"n": fit.n, "weak": "bat", "shrug": "yowl", "guard": fit.guard, "moves": l.moves, "angry_moves": l.angry}]]
	for k: int in fit.dogs:
		out.append(["terrier", {"n": maxi(5, fit.side)}] if k != 1 else ["hound", {"n": maxi(10, fit.side)}])
	return out


## press: how often he presses in time, for a block or a leap clear. leaps: how often he spends his Pounce and does not keep it for the leap clear.
## crate: he pounces from the crate and not from the street. back: how often he walks round to a dog's back for a Claw. steps: with nothing done
## he ends his turn off the coral. The cats beside him play as he does.
const SKILL := {
	"careless": {"press": 0.0, "leaps": 1.0, "crate": false, "steps": 0.0, "back": 0.0},
	"new": {"press": 0.45, "leaps": 0.6, "crate": false, "steps": 0.3, "back": 0.4},
	"practised": {"press": 0.8, "leaps": 0.7, "crate": true, "steps": 0.5, "back": 0.9},
}


## foes: rows for Rules.new_dog, [kind, opts]. Returns {won, lost: hearts, rounds}, the averages of `times` fights.
static func fights(who: String, foes: Array, tux: Dictionary, times := 200, mates := []) -> Dictionary:
	var sum := {"won": 0.0, "lost": 0.0, "rounds": 0.0}
	for k in times:
		seed(k * 7 + 1)
		var one := _fight(SKILL[who], foes, tux, mates)
		for key: String in sum:
			sum[key] += float(one[key]) / times
	return sum


static func _fight(skill: Dictionary, foes: Array, facts: Dictionary, mates: Array) -> Dictionary:
	var cat := Rules.new_cat("tux", facts)
	var side: Array = [cat] + mates.map(func(kind: String) -> Dictionary: return Rules.new_cat(kind))
	var dogs: Array = []
	for row: Array in foes:
		dogs.append(Rules.new_dog(row[0], row[1].merged({"pos": Vector3(randf_range(2, 4), 0, 0).rotated(Vector3.UP, randf() * TAU)})))
	var f := Rules.Fight.new(side, dogs, "faceoff")
	var full: int = cat.hearts
	for r in 12:
		f.begin_cats_side()
		for c: Dictionary in side:
			if f.over() == "" and not c.out:
				_turn(f, c, skill)
				f.end_turn(c)
		if f.over() != "":
			break
		f.end_cats_side({"kitten": func(_d: Dictionary) -> bool: return false})
		f.dogs_side({"dodges": func(_d: Dictionary, _c: Dictionary) -> bool: return randf() < skill.press})
		if f.over() != "":
			break
	return {"won": int(f.over() == "won"), "lost": full - cat.hearts, "rounds": f.round}


## Walk, then act. A Pounce carries him over the dog, so his Claw comes from behind; the grey cat springs back to where she stood.
static func _turn(f: Rules.Fight, cat: Dictionary, skill: Dictionary) -> void:
	for go in 12:                                          # each Again is one more
		var up := f.active()
		if up.is_empty() or f.over() != "":
			return
		up.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return _worth(a) > _worth(b))
		var d: Dictionary = up[0]
		var front: Vector3 = d.face if d.face != Vector3.ZERO else Vector3.RIGHT
		if f.can(cat, "jump") and (d.open or d.state == "back" or randf() < skill.leaps):
			f.spend(cat, "jump")
			if not cat.planted or go == 0:
				cat.pos = d.pos + front * 2.0
			f.strike(cat, d, "pounce", Rules.move_amount(cat, "pounce", {"top": TOP} if skill.crate else {"street": true}),
				{"timed": randf() < skill.press * 0.7, "street": not skill.crate and cat.kind != "tom"})
			if cat.kind == "tux":
				cat.pos = d.pos - front * 1.0
		elif f.can(cat, "paw"):
			if not cat.planted:
				cat.pos = d.pos + front * (-1.0 if randf() < skill.back else 1.0)
			f.watch()                                      # a leader that watches him turns with him
			f.spend(cat, "paw")
			if not Rules.claw_reaches(cat, d):
				f.yowl(cat)
				continue
			var out := f.strike(cat, d, "claw", Rules.move_amount(cat, "claw"), {"timed": randf() < skill.press * 0.7})
			var e := f.answer(cat, d, out)
			if not e.is_empty():
				f.settle(e, randf() < skill.press)
			if cat.out:
				return
		else:
			break
	if not cat.planted and randf() < skill.steps:          # he walks off every shown move: far from the rings and across the lines
		var away := Vector3.ZERO
		for d: Dictionary in f.active():
			away -= d.pos - cat.pos
		cat.pos += (away.normalized() if away.length() > 0.1 else Vector3.RIGHT) * 5.0


## The dog he goes for: one that is open or down, else the one with the least left.
static func _worth(d: Dictionary) -> float:
	return (100.0 if d.open or d.state == "back" else 0.0) - float(d.n)
