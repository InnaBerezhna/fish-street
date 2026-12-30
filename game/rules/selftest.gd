extends SceneTree
## Headless checks of the fight's rules. Exits 1 on any failure.
##   godot --headless --path . --script res://game/rules/selftest.gd

const Rules := preload("res://game/rules/rules.gd")
const TESTS := ["test_data", "test_hits", "test_extras", "test_amounts", "test_start", "test_again", "test_tag",
	"test_yowl", "test_pile", "test_kitten", "test_shown", "test_bites", "test_dodge", "test_height", "test_tom",
	"test_give_up", "test_loud", "test_charge", "test_leader", "test_bait", "test_over"]

var failed := 0


func _initialize() -> void:
	await process_frame                        # the autoloads print first, so RESULT is the last line
	for t: String in TESTS:
		if call(t) != true:                    # a script error ends a test early and returns false
			check(false, t + " ran to its end")
	print("RESULT failed=%d" % failed)
	quit(1 if failed > 0 else 0)


func check(ok: bool, what: String) -> void:
	print("ok   " if ok else "FAIL ", what)
	if not ok:
		failed += 1


func eq(got: Variant, want: Variant, what: String) -> void:
	check(got == want, what if got == want else "%s: got %s, want %s" % [what, got, want])


func at(x: float, y := 0.0, z := 0.0) -> Dictionary:
	return {"pos": Vector3(x, y, z)}


func fight(cats: Array, dogs: Array, start := "faceoff") -> Rules.Fight:
	var f := Rules.Fight.new(cats, dogs, start)
	f.begin_cats_side()
	return f


## Ends the cats' side with nobody keeping a jump, and plays the dogs'.
func dogs_go(f: Rules.Fight, geo := {}, keep_jump := false) -> Array:
	if not keep_jump:
		for c: Dictionary in f.cats:
			c.jump = false
	f.end_cats_side()
	return f.dogs_side(geo)


func test_data() -> bool:
	var h := Rules.new_dog("hound")
	eq([h.n, h.full, h.weak, h.shrug, h.state], [8, 8, "bat", "", "up"], "a hound's numbers come from the metrics")
	var l := Rules.new_dog("leader", {"n": 15, "weak": "claw", "shrug": "pounce"})
	eq([l.n, l.full, l.weak, l.shrug], [15, 15, "claw", "pounce"], "a leader takes what the deal gives it")
	eq([Rules.new_cat("tux").hearts, Rules.new_cat("tom").hearts], [3, 2], "hearts: Tux 3, the big tomcat 2")
	return true


func test_hits() -> bool:
	var d := Rules.new_dog("terrier")
	var p := Rules.preview(d, "pounce", 4)
	eq([p.result, d.n, d.state], ["flat", 4, "up"], "preview says flat and changes nothing")
	eq(p.words, "4 on 4: flat", "the chip's words for flat")
	Rules.apply(d, "pounce", 4)
	eq([d.state, d.n], ["flat", 0], "a 4 on a terrier flattens it")
	eq(Rules.preview(d, "pounce", 4).result, "none", "a flat dog takes nothing")
	d = Rules.new_dog("terrier")
	var a := Rules.apply(d, "pounce", 2)
	eq([a.result, d.n, a.again], ["back", 2, true], "a 2 on a 4 puts it on its back")
	d.n = 4
	a = Rules.apply(d, "claw", 2)
	eq([a.dealt, a.result, a.again], [4, "flat", true], "the next 2 counts double and flattens it")
	d = Rules.new_dog("hound")
	eq(Rules.preview(d, "pounce", 5).words, "5 on 8: on its back", "the chip's words for on its back")
	eq(Rules.preview(d, "pounce", 3).result, "hit", "less than half leaves it standing")
	a = Rules.apply(Rules.new_dog("terrier"), "yowl", 1)
	eq([a.result, a.weak, a.words], ["back", true, "weak point"], "a Yowl on a terrier is a weak point")
	d = Rules.new_dog("leader", {"state": "back"})
	a = Rules.apply(d, "claw", 2)
	eq([a.dealt, a.result, a.again, d.state], [4, "hit", false, "back"], "a hit on a dog already down gives no Again")
	return true


func test_extras() -> bool:
	var h := Rules.new_dog("hound")
	eq(Rules.preview(h, "pounce", 1, {"ambush": true}).result, "back", "an ambush pounce of 1 on a hound puts it on its back")
	eq(Rules.preview(h, "pounce", 0, {"ambush": true}).result, "none", "a hit of 0 does not")
	eq(Rules.preview(h, "bat", 0, {"tag": 2, "timed": true}).dealt, 0, "a bonus makes no hit out of a 0")
	eq(Rules.preview(h, "yowl", 1, {"ambush": true}).result, "hit", "a Yowl never opens an ambush")
	eq(Rules.preview(Rules.new_dog("hound", {"wary": true}), "pounce", 1, {"ambush": true}).result, "hit", "a wary dog cannot be ambushed")
	eq(Rules.preview(h, "claw", 1, {"eating": true}).result, "back", "an eating dog takes any hit as its weak point")
	eq(Rules.preview(h, "pounce", 4, {"street": true}).result, "hit", "a jump from the street knocks nothing over")
	eq(Rules.preview(h, "claw", 2, {"timed": true}).dealt, 3, "a timed press adds 1")
	eq(Rules.preview(h, "yowl", 1, {"timed": true}).dealt, 1, "a Yowl has no timed press")
	var l := Rules.new_dog("leader", {"n": 30, "shrug": "claw", "state": "back"})
	eq(Rules.preview(l, "claw", 2, {"tag": 2, "timed": true}).dealt, 4, "bonuses, then half (5 to 2), then double")
	l.state = "up"
	l.n = 4
	var p := Rules.preview(l, "claw", 6)
	eq([p.dealt, p.result, p.shrugged], [3, "hit", true], "a shrugged hit is half and never knocks down")
	l = Rules.new_dog("leader", {"shrug": "pounce"})
	eq(Rules.preview(l, "pounce", 1, {"ambush": true}).result, "back", "an ambush wins over a shrug")
	return true


func test_amounts() -> bool:
	eq(Rules.fall_hit(0.89, 0.0), 0, "a fall under 0.9 is no hit")
	eq(Rules.fall_hit(0.9, 0.0), 1, "a fall of 0.9 is a 1")
	eq(Rules.fall_hit(10.94, 6.0), 5, "a fall counts from the dog's own ground, to the nearest tile")
	var tux := Rules.new_cat("tux", {"hit": 1})
	eq(Rules.move_amount(tux, "pounce", {"top": 4.94}), 6, "Tux's Pounce is the fall plus his Hit")
	eq(Rules.move_amount(tux, "pounce", {"top": 0.5}), 0, "his Hit makes no hit out of a hop")
	eq(Rules.move_amount(tux, "pounce", {"top": 2.94, "street": true}), 2, "a jump from the street is 1 plus Hit")
	eq([Rules.move_amount(tux, "claw"), Rules.move_amount(tux, "yowl")], [3, 1], "Tux: Claw 2 plus Hit, Yowl 1")
	eq([Rules.move_amount(tux, "bat"), Rules.move_amount(tux, "bat", {"fall": 1.0}), Rules.move_amount(tux, "bat", {"fall": 6.0})], [2, 2, 6], "Bat: 2 along the ground, the height off a ledge, at least 2")
	var tom := Rules.new_cat("tom")
	eq([Rules.move_amount(tom, "pounce"), Rules.move_amount(tom, "claw"), Rules.move_amount(tom, "bat"), Rules.move_amount(tom, "yowl")], [2, 3, 4, 0], "the big tomcat: slam 2, shoulder 3, barrel 4, growl 0")
	tom.pos.y = 1.0
	eq(Rules.move_amount(tom, "pounce"), 3, "his slam from a step is 3")
	return true


func test_start() -> bool:
	var h := Rules.new_dog("hound")
	var t := Rules.new_dog("terrier")
	eq(Rules.start_of(h, [h, t], "pounce"), "ambush", "an unseen Pounce is an ambush")
	eq(Rules.start_of(h, [h, t], "yowl"), "faceoff", "an unseen Yowl is a face-off")
	eq(Rules.start_of(h, [h, t], "pounce", true), "caught", "a bite is Caught")
	t.noticed = true
	eq(Rules.start_of(h, [h, t], "pounce"), "faceoff", "one dog that noticed makes a face-off")
	var tux := Rules.new_cat("tux")
	var f := fight([tux], [h], "caught")
	eq([f.can(tux, "jump"), f.can(tux, "paw"), tux.hearts], [false, true, 3], "Caught: no jump on the first turn, and the heart is the street's")
	dogs_go(f)
	f.begin_cats_side()
	check(f.can(tux, "jump"), "the jump is back on the second turn")
	return true


func test_again() -> bool:
	var tux := Rules.new_cat("tux")
	var l := Rules.new_dog("leader", {"n": 12})
	var f := fight([tux], [l])
	check(f.spend(tux, "jump") and not f.can(tux, "jump") and not f.spend(tux, "jump"), "a jump is spent once")
	f.spend(tux, "paw")
	tux.pos = Vector3(4, 0, 0)
	f.strike(tux, l, "pounce", 6)
	check(f.can(tux, "jump") and f.can(tux, "paw"), "Again gives the jump and the paw back")
	eq(tux.start, Vector3(4, 0, 0), "the range is measured from where the cat stands")
	f.spend(tux, "paw")
	f.strike(tux, l, "claw", 2)
	check(not f.can(tux, "paw"), "no Again from a dog already down")
	f.spend(tux, "jump")
	f.strike(tux, l, "pounce", 1)
	check(l.state == "flat" and f.can(tux, "paw"), "Again when the hit flattens it")
	eq(f.over(), "won", "the last dog flat wins the fight")
	return true


func test_tag() -> bool:
	var a := Rules.new_cat("tux")
	var b := Rules.new_cat("tom")
	var c := Rules.new_cat("tom")
	var l := Rules.new_dog("leader", {"n": 99, "weak": "claw"})
	var f := fight([a, b, c], [l])
	check(not f.tag(a, b), "no Tag without an Again")
	f.spend(a, "jump")
	l.weak = "pounce"
	f.strike(a, l, "pounce", 1)
	check(f.tag(a, b), "a cat with Again hands the go on")
	check(not f.can(a, "jump") and f.can(a, "paw"), "the giver keeps only what it had before the Again")
	var got: Array = []
	for pair: Array in [[b, c], [c, a]]:
		l.state = "up"
		f.spend(pair[0], "jump")
		got.append(f.strike(pair[0], l, "pounce", 1).dealt - 1)
		check(f.tag(pair[0], pair[1]), "the go is handed on again")
	l.state = "up"
	f.spend(a, "jump")
	got.append(f.strike(a, l, "pounce", 1).dealt - 1)
	eq(got, [2, 3, 4], "the Tag bonus is 2, then 3, then 4")
	check(not f.tag(a, b), "no cat is handed to twice in one chain")
	f.spend(a, "paw")
	eq(f.strike(a, l, "claw", 1).dealt, 2, "the bonus is for one hit (1, doubled)")
	# a tagged cat keeps its own turn, and a broken chain starts at 2 again
	f.spend(b, "paw")
	check(f.can(b, "jump") and f.can(b, "paw"), "a tagged cat still has its own turn")
	eq(f.tag_bonus, 2, "a hit without Again ends the chain")
	return true


func test_yowl() -> bool:
	var tux := Rules.new_cat("tux")
	var tom := Rules.new_cat("tom")
	var near := Rules.new_dog("terrier", at(3))
	var same := Rules.new_dog("terrier", at(3))
	var far := Rules.new_dog("terrier", at(4.5))
	var f := fight([tux, tom], [near, same, far])
	f.spend(tux, "paw")
	eq(f.yowl(tux).size(), 2, "a Yowl reaches 4 tiles")
	eq([near.state, same.state, far.state], ["back", "back", "up"], "and puts the terriers in it on their backs")
	check(f.can(tux, "paw"), "one Again for the whole Yowl")
	far.pos.x = 1.0
	f.spend(tom, "paw")
	f.yowl(tom)
	eq([far.n, far.state], [4, "up"], "the growl deals nothing")
	var other := Rules.new_dog("hound", at(8))
	var ev := dogs_go(f, {"others": func(_p: Vector3, r: float) -> Array: return [other] if r == 9.0 else []})
	eq(ev[2].word, "backs off", "a growled terrier skips its move")
	eq([ev[-1].word, f.dogs.size()], ["joins", 4], "a dog that heard the Yowl joins")
	return true


func test_pile() -> bool:
	var tux := Rules.new_cat("tux", {"pos": Vector3(0, 2, 0), "hit": 2})
	var tom := Rules.new_cat("tom")
	var h := Rules.new_dog("hound", {"n": 20, "state": "back"})
	var t := Rules.new_dog("terrier")
	var f := fight([tux, tom], [h, t])
	check(not f.pile_offered() and f.pile_on().is_empty(), "no pile-on while a dog stands")
	t.state = "back"
	check(f.pile_offered(), "the pile-on is offered with two dogs down")
	var ev := f.pile_on()
	eq([ev[0].dealt, h.n, t.state], [8, 12, "flat"], "each dog takes 2+3 and 0+3, not doubled")
	eq([f.side, f.end_cats_side().size()], ["dogs", 0], "the pile-on ends the cats' side")
	check(not fight([tux], [Rules.new_dog("hound", {"state": "back"})]).pile_offered(), "no pile-on against one dog")
	return true


func test_kitten() -> bool:
	var tux := Rules.new_cat("tux")
	var small := Rules.new_dog("terrier", {"n": 2, "state": "back"})
	var three := Rules.new_dog("hound", {"n": 3, "state": "back"})
	var up := Rules.new_dog("terrier", {"n": 2})
	var ev := fight([tux], [small, three, up]).end_cats_side()
	check(ev.size() == 1 and is_same(ev[0].dog, small) and ev[0].word == "kitten", "a dog on its back with 2 left is the kitten's")
	eq([small.state, three.state, up.state], ["flat", "back", "up"], "3 left, or standing, is not")
	small = Rules.new_dog("terrier", {"n": 2, "state": "back"})
	fight([tux], [small]).end_cats_side({"kitten": func(_d: Dictionary) -> bool: return false})
	eq(small.state, "back", "nor one it cannot get to")
	return true


func test_shown() -> bool:
	var tux := Rules.new_cat("tux", at(3))
	var h := Rules.new_dog("hound")
	var down := Rules.new_dog("terrier", {"state": "back"})
	var f := Rules.Fight.new([tux], [h, down], "faceoff")
	var shown := f.begin_cats_side()
	eq(shown.size(), 1, "each standing dog shows a move")
	eq([shown[0].word, shown[0].shape, shown[0].to], ["charge", "line", Vector3(7, 0, 0)], "the hound shows a charge 7 tiles long")
	check(is_same(shown[0].dog, h) and is_same(shown[0].cat, tux), "with the dog and the cat it picked")
	tux.pos = Vector3(3, 0, 4)
	var ev := dogs_go(f)
	eq([ev[0].to, ev[0].bit, tux.hearts], [Vector3(7, 0, 0), [], 3], "it runs the shown line though the cat has left it")
	eq([ev[1].got_up, ev[1].bit, down.state], [true, [], "up"], "getting up is a dog's whole turn")
	return true


func test_bites() -> bool:
	var tux := Rules.new_cat("tux")
	var dogs := [Rules.new_dog("terrier", at(3)), Rules.new_dog("terrier", at(-3)), Rules.new_dog("hound", at(4))]
	dogs_go(fight([tux], dogs))
	eq(tux.hearts, 2, "three dogs cost a cat one heart")
	var f := fight([Rules.new_cat("tux", {"hearts": 1})], [Rules.new_dog("terrier", at(3))])
	dogs_go(f)
	eq(f.over(), "lost", "Tux at no hearts loses the fight")
	var far := Rules.new_cat("tux", at(6))
	dogs_go(fight([far], [Rules.new_dog("terrier")]))
	eq(far.hearts, 3, "a cat outside a terrier's ring is not bitten")
	return true


func test_dodge() -> bool:
	var tux := Rules.new_cat("tux")
	var t := Rules.new_dog("terrier", at(3))
	var ev := dogs_go(fight([tux], [t]), {}, true)
	eq([ev[0].dodged.size(), ev[0].bit.size(), tux.hearts], [1, 0, 3], "a jump kept is a dodge")
	check(is_equal_approx(Rules.flat_dist(tux.pos, t.pos), 3.0), "it lands 3 tiles from the dog")
	tux = Rules.new_cat("tux")
	dogs_go(fight([tux], [Rules.new_dog("terrier", at(3)), Rules.new_dog("terrier", at(-3))]), {}, true)
	eq(tux.hearts, 2, "a second dog that reaches it still bites")
	return true


func test_height() -> bool:
	var tux := Rules.new_cat("tux", at(2, 2))
	dogs_go(fight([tux], [Rules.new_dog("terrier")]))
	eq(tux.hearts, 3, "a cat on a 2 is over a terrier's reach")
	dogs_go(fight([tux], [Rules.new_dog("hound")]))
	eq(tux.hearts, 2, "and not over a hound's")
	tux.pos.y = 4.0
	dogs_go(fight([tux], [Rules.new_dog("hound")]))
	eq(tux.hearts, 2, "a 4 is over a hound's")
	return true


func test_tom() -> bool:
	var tux := Rules.new_cat("tux")
	var tom := Rules.new_cat("tom", at(0, 0, 3))
	var f := fight([tux, tom], [Rules.new_dog("terrier", at(3)), Rules.new_dog("terrier", at(-3))])
	dogs_go(f)
	eq([tux.hearts, tom.hearts], [2, 1], "the big tomcat takes the first bite within 3 tiles, and only the first")
	tux = Rules.new_cat("tux")
	tom = Rules.new_cat("tom", at(0, 0, 3.1))
	dogs_go(fight([tux, tom], [Rules.new_dog("terrier", at(3))]))
	eq([tux.hearts, tom.hearts], [2, 2], "not from further off")
	tom = Rules.new_cat("tom", {"hearts": 1})
	f = fight([Rules.new_cat("tux", at(20)), tom], [Rules.new_dog("terrier", at(2))])
	dogs_go(f)
	check(tom.out and f.over() == "", "at no hearts he leaves and the fight goes on")
	var h := Rules.new_dog("hound", at(1))
	f = fight([Rules.new_cat("tom")], [h])
	f.spend(f.cats[0], "jump")
	f.strike(f.cats[0], h, "pounce", 4)
	dogs_go(f)
	eq(h.state, "back", "a dog he slams stays down one turn longer")
	f.begin_cats_side()
	dogs_go(f)
	eq(h.state, "up", "and then gets up")
	h = Rules.new_dog("hound", at(1))
	f = fight([Rules.new_cat("tom")], [h])
	f.spend(f.cats[0], "paw")
	check(f.knock(f.cats[0], h) and h.state == "back" and f.can(f.cats[0], "paw"), "a slide into a wall is a knock-down and gives Again")
	return true


func test_give_up() -> bool:
	var tux := Rules.new_cat("tux", at(2, 6))
	var h := Rules.new_dog("hound", {"n": 3, "full": 8})
	var f := fight([tux], [h])
	eq(dogs_go(f)[0].gave_up, false, "one side without reach is not enough")
	h.pos = Vector3.ZERO
	f.begin_cats_side()
	eq(dogs_go(f)[0].gave_up, true, "a dog gives up after two")
	eq([h.n, h.wary, f.over()], [8, true, "left"], "its number comes back, it is wary, and the fight is left")
	var again := Rules.Fight.new([tux], [h], "faceoff")
	again.round = f.round
	again.begin_cats_side()
	eq([again.active().size(), again.loud], [1, true], "a fight begun again keeps its rounds")
	return true


func test_loud() -> bool:
	var f := Rules.Fight.new([Rules.new_cat("tux")], [Rules.new_dog("leader", {"n": 99, "state": "back"})], "faceoff")
	f.cats[0].hearts = 9
	var other := Rules.new_dog("terrier", at(8))
	var geo := {"others": func(_p: Vector3, _r: float) -> Array: return [other]}
	var seen: Array = []
	for i in 3:
		f.begin_cats_side()
		seen.append(f.loud)
		dogs_go(f, geo)
		seen.append(f.dogs.size())
	eq(seen, [false, 1, false, 1, true, 2], "the third round is loud, and only then do the others come")
	return true


func test_charge() -> bool:
	var h := Rules.new_dog("hound")
	var ev := dogs_go(fight([Rules.new_cat("tux", at(6))], [h]), {"line": func(_a: Vector3, _b: Vector3) -> Dictionary: return {"at": 4.0, "what": "wall"}})
	eq([h.state, h.pos.x, ev[0].bit.size()], ["back", 4.0, 0], "a charge into a wall ends there, on its back")
	h = Rules.new_dog("hound")
	dogs_go(fight([Rules.new_cat("tux", at(6))], [h]), {"line": func(_a: Vector3, _b: Vector3) -> Dictionary: return {"at": 9.0, "what": "wall"}})
	eq(h.state, "up", "a wall past the end of the line is not met")
	h = Rules.new_dog("hound")
	var t := Rules.new_dog("terrier", at(3))
	var tux := Rules.new_cat("tux", at(6))
	var f := Rules.Fight.new([tux], [h, t], "faceoff")
	f.begin_cats_side()
	ev = dogs_go(f)
	eq([h.state, ev[0].knocked.size(), tux.hearts], ["back", 2, 3], "another dog on the line: both go on their backs")
	h = Rules.new_dog("hound")
	f = fight([Rules.new_cat("tux", at(20))], [h])
	dogs_go(f, {"line": func(_a: Vector3, _b: Vector3) -> Dictionary: return {"at": 5.0, "what": "sea"}})
	eq([h.state, f.over()], ["flat", "won"], "a charge off the quay is flat")
	return true


func test_leader() -> bool:
	var tux := Rules.new_cat("tux", at(2))
	var l := Rules.new_dog("leader", {"state": "back"})
	var ev := dogs_go(fight([tux], [l]))
	eq([ev[0].got_up, tux.hearts], [true, 2], "a leader gets up and still acts")
	tux = Rules.new_cat("tux", at(2, 4))
	var f := fight([tux], [Rules.new_dog("leader")])
	ev = dogs_go(f)
	eq([ev[0].shaken.size(), tux.hearts, tux.pos.y], [1, 3, 0.0], "its ram reaches 4: shaken to the ground, no heart lost")
	f.begin_cats_side()
	eq([f.can(tux, "jump"), f.can(tux, "paw")], [false, true], "and no jump on the next turn")
	tux = Rules.new_cat("tux", at(2, 5))
	eq(dogs_go(fight([tux], [Rules.new_dog("leader")]))[0].shaken.size(), 0, "5 is over it")
	return true


func test_bait() -> bool:
	var tux := Rules.new_cat("tux")
	var l := Rules.new_dog("leader", at(3))
	var f := fight([tux], [l])
	check(is_same(f.bait(tux, Vector3(4, 0, 0)), l), "the nearest standing dog takes the bait")
	eq([dogs_go(f)[0].word, tux.hearts], ["eats", 3], "and eats for its whole turn")
	f.begin_cats_side()
	eq(Rules.preview(l, "claw", 1).result, "back", "any hit is its weak point while it eats")
	eq(f.bait(tux, Vector3.ZERO), {}, "each dog takes bait once")
	dogs_go(f)
	eq(tux.hearts, 2, "and then it bites")
	return true


func test_over() -> bool:
	var flat := Rules.new_dog("terrier")
	var f := fight([Rules.new_cat("tux")], [flat])
	eq(f.over(), "", "a fight with a dog in it is not over")
	f.strike(f.cats[0], flat, "pounce", 4)
	eq(f.over(), "won", "every dog flat is won")
	return true
