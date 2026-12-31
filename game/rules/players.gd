extends RefCounted
## Three players on paper, to see whether a fight is fair before anybody plays it: how often each wins, how many hearts it
## costs and how many rounds it takes. The street is flat, with one crate 2 high in reach. Used by selftest.gd.

const Rules := preload("res://game/rules/rules.gd")
const TOP := 2.0 + 3.0          # a full jump from the crate

## jump: how often the timed jump comes in time. waits: he keeps his Pounce for the dodge until a dog is open or down.
## crate: he drops from the crate and not from the street. steps: he ends his turn off the coral when he can. back: how often he walks
## round to a dog's back for a Claw. The cats beside him play as he does.
const SKILL := {
	"careless": {"jump": 0.0, "waits": false, "crate": false, "steps": 0.0, "back": 0.0},
	"new": {"jump": 0.4, "waits": true, "crate": false, "steps": 0.3, "back": 0.4},
	"practised": {"jump": 0.8, "waits": true, "crate": true, "steps": 0.5, "back": 0.9},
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
		f.dogs_side({"dodges": func(_d: Dictionary, _c: Dictionary) -> bool: return randf() < skill.jump})
		if f.over() != "":
			break
	return {"won": int(f.over() == "won"), "lost": full - cat.hearts, "rounds": f.round}


static func _turn(f: Rules.Fight, cat: Dictionary, skill: Dictionary) -> void:
	for go in 12:                                          # each Again is one more
		var up := f.active()
		if up.is_empty():
			return
		up.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return _worth(a) > _worth(b))
		var d: Dictionary = up[0]
		cat.pos = d.pos + (d.face if d.face != Vector3.ZERO else Vector3.RIGHT) * (-0.8 if randf() < skill.back else 0.8)
		f.watch()                                          # and a leader that watches him turns with him
		if f.can(cat, "paw"):
			f.spend(cat, "paw")
			var out := f.strike(cat, d, "claw", Rules.move_amount(cat, "claw"), {"timed": randf() < skill.jump * 0.6})
			var e := f.answer(cat, d, out)
			if not e.is_empty():
				f.settle(e, randf() < skill.jump)
			if cat.out:
				return
		elif f.can(cat, "jump") and (not skill.waits or d.open or d.state == "back"):
			f.spend(cat, "jump")
			f.strike(cat, d, "pounce", Rules.move_amount(cat, "pounce", {"top": TOP} if skill.crate else {"street": true}), {"street": not skill.crate and cat.kind != "tom"})
		else:
			break
	if randf() < skill.steps:                              # he walks off every shown move: far from the rings and across the lines
		var away := Vector3.ZERO
		for d: Dictionary in f.active():
			away -= d.pos - cat.pos
		cat.pos += (away.normalized() if away.length() > 0.1 else Vector3.RIGHT) * 5.0


## The dog he goes for: one that is open or down, else the one with the least left.
static func _worth(d: Dictionary) -> float:
	return (100.0 if d.open or d.state == "back" else 0.0) - float(d.n)
