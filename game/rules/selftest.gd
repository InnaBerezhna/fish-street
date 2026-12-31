extends SceneTree
## Headless checks of the fight's rules. Exits 1 on any failure.
##   godot --headless --path . --script res://game/rules/selftest.gd

const Rules := preload("res://game/rules/rules.gd")
const Players := preload("res://game/rules/players.gd")
const Budget := preload("res://game/rules/budget.gd")
const TESTS := ["test_data", "test_hits", "test_extras", "test_amounts", "test_start", "test_again", "test_tag",
	"test_guard", "test_faces", "test_leader_moves", "test_tiles", "test_players", "test_budget", "test_a_dog_that_is_hit_stays", "test_yowl", "test_pile", "test_kitten", "test_shown", "test_bites", "test_dodge", "test_height", "test_tom", "test_grey",
	"test_reach", "test_close_in", "test_choice", "test_low_box", "test_give_up", "test_loud", "test_charge", "test_leader", "test_traits", "test_bait", "test_over"]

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
		geo = {"dodges": func(_d: Dictionary, _c: Dictionary) -> bool: return false}.merged(geo, true)      # and nobody presses in time
	f.end_cats_side()
	return f.dogs_side(geo)


func test_data() -> bool:
	for kind: String in ["terrier", "whippet", "bulldog", "leader"]:                   # the owner: "the surviving circle is smaller than the hit? you thinking it is fair?"
		check(float(Rules.M.DOG[kind].get("move", 0.0)) < Rules.M.TURN_RANGE, "a turn takes Tux out of a %s's ring" % kind)      # a hound has a line, and he steps off it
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
	var a := Rules.apply(d, "claw", 2)
	eq([a.result, d.n, a.again], ["hit", 2, false], "half is not enough: a Claw of 2 leaves a terrier of 4 standing, and it bites")
	d.n = 4
	a = Rules.apply(d, "pounce", 3)
	eq([a.result, d.n, a.again], ["back", 1, true], "more than half puts it on its back")
	d.n = 4
	a = Rules.apply(d, "claw", 2)
	eq([a.dealt, a.result, a.again], [4, "flat", true], "the next 2 counts double and flattens it")
	d = Rules.new_dog("hound")
	eq(Rules.preview(d, "pounce", 5).words, "5 on 8: on its back", "the chip's words for on its back")
	eq(Rules.preview(d, "pounce", 3).result, "hit", "less than half leaves it standing")
	a = Rules.apply(Rules.new_dog("terrier"), "yowl", 1)
	eq([a.result, a.weak, a.words], ["back", true, "weak point"], "a Yowl on a terrier is a weak point")
	d = Rules.new_dog("bulldog", {"state": "back"})
	a = Rules.apply(d, "claw", 2)
	eq([a.dealt, a.result, a.again, d.state], [4, "hit", false, "back"], "a hit on a dog already down gives no Again")
	return true


## A leader on its feet stands guarded. The owner beat the first ones in two turns without being bitten once.
func test_guard() -> bool:
	var l := Rules.new_dog("leader", {"weak": "claw", "shrug": "yowl"})
	var p := Rules.preview(l, "pounce", 5)
	eq([p.dealt, p.result, p.guarded, p.pieces, p.words], [2, "hit", true, 2, "2 on 12, breaks 2"], "a guarded leader takes half, and a hit of 4 or more breaks two pieces")
	eq([Rules.preview(l, "claw", 2).dealt, Rules.preview(l, "claw", 2).pieces], [2, 3], "its weak point goes through the guard whole and breaks three")
	eq([Rules.preview(l, "yowl", 1).pieces, Rules.preview(l, "yowl", 0).pieces], [1, 1], "a voice always breaks one, also when it shrugs it off or it is a growl")
	eq(Rules.preview(Rules.new_dog("leader", {"weak": "bat", "shrug": "claw"}), "claw", 2).pieces, 0, "any other blow it shrugs off breaks nothing")
	Rules.apply(l, "claw", 2)
	p = Rules.apply(l, "bat", 2)
	eq([p.result, p.again, l.state, l.guard, l.down], ["back", true, "back", 0, 1], "the last piece puts it on its back, for a whole round")
	l.merge({"n": 12, "state": "up", "guard": 4, "down": 0}, true)
	l.open = true
	p = Rules.preview(l, "pounce", 5)
	eq([p.dealt, p.pieces, p.guarded], [5, 3, false], "open, it takes the whole hit and loses a piece more")
	l.open = false
	l.state = "back"
	eq(Rules.preview(l, "pounce", 5).dealt, 5, "on its back it takes the whole hit, and not double")
	l.state = "up"
	l.eating = true
	check(Rules.preview(l, "pounce", 5).guarded, "a leader that eats still watches him")
	l["trait"] = "hungry"
	eq(Rules.preview(l, "pounce", 5).dealt, 5, "a hungry one does not")
	l = Rules.new_dog("leader", {"n": 12, "state": "back", "angry_moves": ["leap", "lunge"]})
	var cat := Rules.new_cat("tux")
	var by := Rules.new_dog("terrier")
	var f := fight([cat], [l, by])
	f.spend(cat, "paw")
	check(not f.strike(cat, l, "claw", 5).angry and not l.angry, "a leader with more than half of its number is not angry")
	eq([f.strike(cat, l, "claw", 1).angry, l.moves, f.strike(cat, l, "claw", 1).angry], [true, ["leap", "lunge"], false], "at half it gets angry, once, and has other moves")
	l.state = "back"
	f.strike(cat, l, "claw", 6)
	eq([l.state, by.state, f.over()], ["flat", "up", "won"], "flat is flat: it never stands up again, and with it the fight is won, whoever stood beside it")
	var h := Rules.new_dog("hound", {"open": true})
	eq(Rules.preview(h, "claw", 2).result, "back", "any hit floors a dog that is open")
	return true


## The teeth are in front. The owner: "I want much deeper turn-based combat".
func test_faces() -> bool:
	var tux := Rules.new_cat("tux", at(1))
	var grey := Rules.new_cat("grey", at(-1))
	var h := Rules.new_dog("hound", {"n": 20})
	var f := fight([tux, grey], [h])
	eq(h.face, Vector3.RIGHT, "it looks at the cat its shown move goes for")
	f.spend(tux, "paw")
	var out := f.strike(tux, h, "claw", 2)
	eq([out.dealt, out.answer], [2, true], "a Claw to its teeth is answered")
	var e := f.answer(tux, h, out)
	eq([e.word, e.chances.size()], ["bites back", 1], "with his jump kept he has the moment to dodge it")
	f.settle(e, false)
	eq([tux.hearts, h.open], [2, false], "too late is a heart")
	eq(f.answer(tux, h, f.strike(tux, h, "claw", 1)), {}, "a dog bites back once a side")
	f.spend(grey, "paw")
	out = f.strike(grey, h, "claw", 2)
	eq([out.dealt, out.answer, h.face], [3, false, Vector3.LEFT], "from behind it is 1 more and not answered, and the dog turns to her")
	check(f.from_behind(tux, h, "claw") and not f.from_behind(grey, h, "claw"), "now he is at its back")
	check(not f.from_behind(tux, h, "pounce"), "a fall comes from above")
	tux = Rules.new_cat("tux", at(1))
	f = fight([tux], [Rules.new_dog("terrier")])
	eq(f.strike(tux, f.dogs[0], "claw", 2).answer, false, "half of what a dog has leaves it no bite: a terrier does not answer")
	var tom := Rules.new_cat("tom", at(1))
	f = fight([tom], [Rules.new_dog("bulldog")])
	eq(f.strike(tom, f.dogs[0], "claw", 3).answer, false, "nobody bites back at the big tomcat's shoulder")
	grey = Rules.new_cat("grey", at(1, 4))
	f = fight([grey], [Rules.new_dog("bulldog")])
	eq(f.strike(grey, f.dogs[0], "claw", 2).answer, false, "nor at a cat above its bite")
	# a dodge in time
	tux = Rules.new_cat("tux", at(1))
	h = Rules.new_dog("hound")
	f = fight([tux], [h])
	out = f.strike(tux, h, "claw", 2)
	f.settle(f.answer(tux, h, out), true)
	eq([tux.hearts, h.open], [3, false], "in time he keeps his heart, and the dog is no more open than before")
	# a leader watches one cat
	var l := Rules.new_dog("leader", {"n": 20})
	tux = Rules.new_cat("tux", at(2))
	tom = Rules.new_cat("tom", at(-2))
	f = fight([tux, tom], [l])
	l.eyes = tux
	tux.pos = at(0, 0, 2).pos
	f.watch()
	check(not f.from_behind(tux, l, "claw") and Rules.flat_dist(l.face, at(0, 0, 1).pos) < 0.01, "a leader turns with the cat it watches")
	tux.pos = at(2).pos
	f.watch()
	out = f.strike(tom, l, "claw", 3)
	eq([out.dealt, out.pieces], [4, 2], "and the other one has its back: whole, 1 more, and two pieces")
	return true


func test_leader_moves() -> bool:
	# a leap goes for the cat on the roof
	var high := Rules.new_cat("tux", at(3, 6))
	var low := Rules.new_cat("tom", at(-5))
	var l := Rules.new_dog("leader", {"moves": ["leap"], "guard": 5})
	var f := fight([high, low], [l])
	eq([l.plan.word, l.plan.shape, l.plan.to], ["leap", "patch", at(3, 6).pos], "it leaps at the cat highest up")
	high.jump = false
	var ev := dogs_go(f)
	eq([high.hearts, low.hearts, l.pos], [2, 2, Vector3.ZERO], "who stands there still is bitten, and it is back where it stood")
	f.begin_cats_side()
	high.pos = at(8, 6).pos
	dogs_go(f)
	eq([high.hearts, l.open, l.guard], [2, false, 4], "off its tiles nobody is, and the air costs it a shield")
	# a howl is stopped by three pieces, and by two more for a second cat
	l = Rules.new_dog("leader", {"moves": ["howl"], "guard": 5})
	var friend := Rules.new_dog("terrier", at(4))
	var geo := {"howl": func(_d: Dictionary) -> Array: return [friend]}
	var tux := Rules.new_cat("tux", at(2))
	f = fight([tux], [l])
	f.strike(tux, l, "yowl", 1)
	ev = dogs_go(f, geo)
	eq([ev[0].word, l.guard, f.dogs.size(), tux.hearts], ["howl", 5, 2, 3], "a howl mends its guard and calls a dog, and bites nobody")
	l = Rules.new_dog("leader", {"moves": ["howl"], "guard": 5})
	f = fight([tux], [l])
	f.strike(tux, l, "yowl", 1)
	f.strike(tux, l, "bat", 4)
	eq([f.howl_needs(), l.broke], [3, 3], "a hit of 4 breaks two")
	ev = dogs_go(f, geo)
	eq([ev[0].word, l.guard, l.open], ["chokes", 2, true], "three pieces broken before it: no howl, and it is open")
	eq(fight([Rules.new_cat("tux"), Rules.new_cat("tom")], [l]).howl_needs(), 5, "two cats have to break five")
	# broken: it lies for a round, and the cats that kept their Pounce leap on it
	l = Rules.new_dog("leader", {"guard": 1, "n": 20})
	tux = Rules.new_cat("tux", at(1))
	low = Rules.new_cat("tom", at(2, 3))
	f = fight([tux, low], [l, Rules.new_dog("hound", at(9))])
	check(not f.pile_offered(), "no pile-on on a leader that stands")
	f.spend(tux, "paw")
	f.strike(tux, l, "claw", 2)
	eq([l.state, f.can(tux, "paw"), f.stays_down(l), f.pile_sum(l)], ["back", true, true, 3 + 6], "broken, it gives Again and a pile-on: 3 for each cat and its height")
	f.spend(tux, "jump")
	eq(f.pile_sum(l), 6, "a cat without its Pounce does not leap")
	f.pile_on()
	eq([l.n, low.jump], [19 - 6, false], "the leap costs them their dodge")
	dogs_go(f)
	eq(l.state, "back", "it lies through the dogs' side")
	f.begin_cats_side()
	dogs_go(f)
	eq([l.state, l.guard], ["up", 1], "and stands again after the next one, with its guard whole")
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
	var l := Rules.new_dog("bulldog", {"n": 30, "shrug": "claw", "state": "back"})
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
	var l := Rules.new_dog("bulldog", {"n": 11})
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
	var l := Rules.new_dog("whippet", {"n": 99, "weak": "claw", "shrug": ""})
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
	ev.sort_custom(func(a: Dictionary, _b: Dictionary) -> bool: return is_same(a.dog, h))      # a hound with nobody on its line runs last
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
	t = Rules.new_dog("terrier", at(3))
	var spent := fight([tux], [t])
	spent.spend(tux, "jump")
	spent.end_cats_side()
	ev = spent.dogs_side()
	eq([ev[0].blocked.size(), ev[0].dodged.size(), tux.hearts, tux.pos, t.open], [1, 0, 3, Vector3.ZERO, false], "with the Pounce spent he can still block: no heart lost, and he stays where he is")
	tux = Rules.new_cat("tux")
	dogs_go(fight([tux], [Rules.new_dog("terrier", at(3)), Rules.new_dog("terrier", at(-3))]), {}, true)
	eq(tux.hearts, 3, "in time again, he is clear of a second dog too")
	tux = Rules.new_cat("tux")
	t = Rules.new_dog("terrier", at(3))
	var f = fight([tux], [t])
	ev = dogs_go(f, {"dodges": func(_d: Dictionary, _c: Dictionary) -> bool: return false}, true)
	eq([ev[0].chances.size(), tux.hearts, t.open], [1, 2, false], "a jump pressed too early or too late is a bite")
	tux.pos = Vector3.ZERO
	f.begin_cats_side()
	dogs_go(f, {}, true)
	eq([tux.hearts, t.open], [2, true], "in time he is clear, and the dog that bit air stands open")
	f.begin_cats_side()
	eq(Rules.preview(t, "claw", 1).result, "back", "through the cats' next side any hit floors it")
	dogs_go(f)
	check(not t.open, "and then its side is closed again")
	# a dog that runs itself out
	var w := Rules.new_dog("whippet")
	dogs_go(fight([Rules.new_cat("tux", at(9))], [w]))
	check(w.open, "a whippet that catches nobody is open")
	var h := Rules.new_dog("hound")
	f = fight([Rules.new_cat("tux", at(5))], [h])
	f.cats[0].pos = Vector3(0, 0, 4)
	dogs_go(f)
	check(h.open and h.state == "up", "and a hound that charges past him")
	return true


## Is a fight fair, on paper? The owner: "the dog with 4 can never win, but the 20 dog will win always".
func test_players() -> bool:
	var weak := {"weak": "bat", "shrug": "yowl"}
	var one := Players.fights("careless", [["terrier", {}], ["hound", {}], ["whippet", {}]], {}, 60)
	check(one.lost > 0.8, "three street dogs cost a careless player a heart: %s" % one)
	one = Players.fights("practised", [["terrier", {}], ["hound", {}]], {}, 60)
	check(one.won > 0.95 and one.lost < 0.4, "a practised one gets past a terrier and a hound nearly untouched: %s" % one)
	# the leaders as game/fight/flow.gd deals them: day, Tux's numbers, the cats beside him
	for row: Array in [[1, {}, []], [2, {"hit": 1}, []], [2, {"hit": 4}, []], [2, {"hit": 1}, ["tom"]], [3, {"leap": 7}, []], [3, {"hit": 7}, []], [3, {"hit": 4}, ["tom", "grey"]], [3, {}, ["tom", "grey"]], [4, {"hit": 4}, []]]:
		var foes := Players.leader_of(row[0], row[1], row[2])
		var got := {}
		for who: String in Players.SKILL:
			got[who] = Players.fights(who, foes, row[1], 40, row[2])
		var what := "day %d with %s beside %s" % row
		check(got.careless.lost > 0.9, "%s: the leader costs a careless player: %s" % [what, got.careless])
		check(got.new.won > 0.3 and got.new.lost > 0.8, "%s: a new player can win, and it costs him: %s" % [what, got.new])
		check(got.practised.won > 0.9 and got.practised.rounds > 2.0 and got.practised.rounds < 4.5, "%s: a practised one wins, in about as many rounds as anywhere: %s" % [what, got.practised])
	return true


## The owner: "do math, don't rely on guesses only". budget.gd's sums, against every order of moves the rules allow.
func test_budget() -> bool:
	for mates: Array in [[], ["tom"], ["grey"], ["tom", "grey"]]:
		for facts: Dictionary in [{}, {"hit": 1}, {"leap": 4}, {"hit": 4, "leap": 1}, {"hit": 7}]:
			var kits: Array = ([Rules.new_cat("tux", facts)] + mates.map(func(kind: String) -> Dictionary: return Rules.new_cat(kind))).map(Budget.kit)
			var all := (1 << (kits.size() * 2)) - 1
			eq([_most(kits, all, false, -1, true, {}), _most(kits, all, true, -1, true, {}), _most(kits, all, false, -1, false, {})],
				[Budget.standing(kits), Budget.lying(kits), Budget.pieces(kits)], "the most that Tux with %s and %s can do in a round, standing, lying and in pieces" % [facts, mates])
	var one := Budget.leader(2, [Rules.new_cat("tux", {"hit": 1})], 15)
	var three := Budget.leader(2, [Rules.new_cat("tux", {"hit": 1}), Rules.new_cat("tom"), Rules.new_cat("grey")], 15)
	check(three.n > one.n and three.guard > one.guard and three.dogs > one.dogs, "more cats meet a bigger leader: %s, %s" % [one, three])
	eq([Budget.leader(4, [Rules.new_cat("tux", {"hit": 7})], 20).n, Budget.leader(2, [Rules.new_cat("tux")], 15).n], [20, 15], "the last day's number is the one at the edge of town, and no leader is less than the deal says")
	eq(Budget.leader(3, [Rules.new_cat("tux", {"hit": 4})], 18).side, 13, "a dog it calls takes a Claw of 6 without falling over")
	return true


## The most in one round over every order of moves. `left`: a bit for each Pounce and each Claw. `eyes`: the cat the leader watches; the others stand at its back.
func _most(kits: Array, left: int, lies: bool, eyes: int, by_damage: bool, seen: Dictionary) -> int:
	var key := left * 8 + eyes + 1
	if seen.has(key):
		return seen[key]
	var best := 0
	for i in kits.size() * 2:
		if left & (1 << i):
			var move: String = ["pounce", "claw"][i & 1]
			var out := Rules.preview(Rules.new_dog("leader", {"n": 1000, "guard": 0 if lies else 1000, "state": "back" if lies else "up"}), move, kits[i >> 1][move],
				{"timed": true, "behind": move == "claw" and not lies and eyes >= 0 and eyes != i >> 1})
			best = maxi(best, int(out.dealt if by_damage else out.pieces) + _most(kits, left & ~(1 << i), lies, i >> 1, by_damage, seen))
	seen[key] = best
	return best


## With the drawn tiles the tiles decide: on a tile that is not coral nobody is bitten, however near the dog is.
func test_tiles() -> bool:
	var tux := Rules.new_cat("tux", at(2))
	for kind: String in ["terrier", "hound", "whippet", "bulldog", "leader"]:
		for k in 2:
			tux.hearts = 9
			tux.pos = at(2).pos
			dogs_go(fight([tux], [Rules.new_dog(kind, {"beat": -k})]), {"danger": func(_d: Dictionary, _c: Dictionary) -> bool: return false})
			eq(tux.hearts, 9, "a %s bites nobody off its tiles" % kind)
			dogs_go(fight([tux], [Rules.new_dog(kind, {"beat": -k})]), {"danger": func(_d: Dictionary, _c: Dictionary) -> bool: return true})
			eq(tux.hearts, 8, "and bites on them")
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


## How often a dog reaches a cat that ends every turn 2 tiles to the side, or stands still.
func test_reach() -> bool:
	for far: Array in [[1.0, 3.4, 100], [2.0, 6.0, 75]]:       # inside the ring the note leaves a terrier no miss; from further off it needs a side to come near
		for step: float in [0.0, 2.0]:
			var moves := 0
			var bites := 0
			for k in 60:
				seed(k)
				var tux := Rules.new_cat("tux", {"hearts": 99})
				var t := Rules.new_dog("terrier", {"pos": Vector3(randf_range(far[0], far[1]), 0, 0).rotated(Vector3.UP, randf() * TAU)})
				var f := Rules.Fight.new([tux], [t], "faceoff")
				for i in 3:
					f.begin_cats_side()
					tux.pos += Rules._flat_dir(t.pos, tux.pos).cross(Vector3.UP) * step * (1.0 if k % 2 == 0 else -1.0)
					bites += dogs_go(f)[0].bit.size()
					moves += 1
			check(bites * 100 >= moves * int(far[2]), "a terrier that starts %.0f to %.1f away bites a cat that %s on %d of %d sides" % [far[0], far[1], "steps 2 aside" if step > 0.0 else "stands still", bites, moves])
	return true


func test_close_in() -> bool:
	var tux := Rules.new_cat("tux", at(8))
	var t := Rules.new_dog("terrier")
	var f := fight([tux], [t])
	var ev := dogs_go(f)
	eq([ev[0].word, t.pos.x, tux.hearts], ["chase", 4.0, 3], "a dog with no cat in its ring runs its 4 tiles nearer")
	f.begin_cats_side()
	dogs_go(f)
	eq([tux.hearts, t.gone], [2, false], "and bites on the next side")
	t = Rules.new_dog("terrier")
	dogs_go(fight([Rules.new_cat("tux", at(9))], [t]), {"ground": func(_p: Vector3) -> float: return 0.0})
	eq(t.pos, Vector3.ZERO, "in a town that gives no way it stays")
	# round a corner: no clear line, but the way ends beside a cat inside the ring
	var corner := {"ground": func(_p: Vector3) -> float: return 0.0,
		"reach": func(d: Dictionary, c: Dictionary) -> bool: return Rules.flat_dist(d.pos, c.pos) < 1.5,
		"way": func(_a: Vector3, to: Vector3, _far: float, near: float) -> Vector3: return to - Vector3(near, 0, 0)}
	tux = Rules.new_cat("tux", at(4))
	dogs_go(fight([tux], [Rules.new_dog("terrier")]), corner)
	eq(tux.hearts, 2, "a corner does not hide a cat inside the ring")
	tux = Rules.new_cat("tux", at(5.5))
	dogs_go(fight([tux], [Rules.new_dog("terrier")]), corner)
	eq(tux.hearts, 3, "outside the shown ring it is safe")
	var b := Rules.new_dog("bulldog")
	dogs_go(fight([Rules.new_cat("tux", at(9))], [b]))
	eq(b.pos, Vector3.ZERO, "a bulldog does not chase")
	return true


func test_choice() -> bool:
	var a := Rules.new_cat("tux")
	var b := Rules.new_cat("tux", at(0, 0, 4))
	dogs_go(fight([a, b], [Rules.new_dog("terrier", at(2)), Rules.new_dog("terrier", at(2, 0, 1))]))
	eq([a.hearts, b.hearts], [2, 2], "two dogs spread over two cats")
	a = Rules.new_cat("tux", at(3))
	b = Rules.new_cat("tux", at(-4.5))
	dogs_go(fight([a, b, Rules.new_cat("tux", at(4))], [Rules.new_dog("whippet")]))
	eq([a.hearts, b.hearts], [3, 2], "a whippet takes the cat furthest from the others")
	var h := Rules.new_dog("hound")
	var f := Rules.Fight.new([Rules.new_cat("tux", at(4)), Rules.new_cat("tux", at(0, 0, 5))], [h, Rules.new_dog("terrier", at(2))], "faceoff")
	eq(f.begin_cats_side()[0].dir, Vector3(0, 0, 1), "a hound picks a line with no dog on it")
	a = Rules.new_cat("tux", at(4))
	f = fight([a], [Rules.new_dog("terrier", at(0, 0, 3)), Rules.new_dog("hound")])
	var ev := dogs_go(f)
	eq([ev[0].word, a.hearts], ["charge", 2], "a hound with a cat on its line runs first")
	f = fight([Rules.new_cat("tux", at(4))], [Rules.new_dog("hound"), Rules.new_dog("terrier", at(0, 0, 3))])
	f.cats[0].pos = Vector3(-4, 0, 0)
	eq(dogs_go(f)[1].word, "charge", "one whose line is empty waits for the others")
	return true


## A cat on a box 2 up: the box is the wall at the end of the hound's line, and there is no ground under the cat.
func test_low_box() -> bool:
	var box := {"ground": func(p: Vector3) -> float: return 2.0 if absf(p.x - 4.0) <= 0.5 and absf(p.z) <= 0.5 else 0.0,
		"line": func(from: Vector3, to: Vector3) -> Dictionary: return {"at": 3.5 - from.x, "what": "wall"} if to.x > 3.5 and from.x < 3.5 and absf(to.z) < 0.5 else {}}
	var tux := Rules.new_cat("tux", at(4, 2))
	var h := Rules.new_dog("hound")
	dogs_go(fight([tux], [h]), box)
	eq([tux.hearts, h.state], [2, "back"], "a hound that runs into a low box bites the cat on it")
	tux = Rules.new_cat("tux", at(4))
	dogs_go(fight([tux], [Rules.new_dog("hound")]), box)
	eq(tux.hearts, 3, "and not a cat behind a wall")
	tux = Rules.new_cat("tux", at(4, 2))
	dogs_go(fight([tux], [Rules.new_dog("terrier")]), box)
	eq(tux.hearts, 3, "a terrier cannot reach it")
	var ev := dogs_go(fight([tux], [Rules.new_dog("leader", {"beat": 0})]), box)
	eq([ev[0].shaken.size(), tux.pos.y, tux.hearts], [1, 0.0, 3], "a leader's ram brings it down beside the box")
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
	f.strike(f.cats[0], h, "pounce", 5)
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


func test_grey() -> bool:
	var grey := Rules.new_cat("grey", at(0, 4))
	eq([grey.hearts, Rules.move_amount(grey, "claw"), Rules.move_amount(grey, "bat"), Rules.move_amount(grey, "yowl")], [1, 2, 2, 0], "the grey cat: one heart, Claw 2, Bat 2 along the ground, bell 0")
	eq([Rules.move_amount(grey, "pounce", {"top": 7.94}), Rules.move_amount(grey, "pounce", {"top": 3.94, "street": true}), Rules.move_amount(grey, "bat", {"fall": 6.0})], [8, 1, 6], "her Pounce is her height, 8 from a 4 with her jump of 4, and 1 from the street; off a ledge her Bat is the fall")
	var tux := Rules.new_cat("tux", at(0, 2))
	var tom := Rules.new_cat("tom", at(0, 2))
	var low := Rules.new_dog("terrier", at(1))
	grey.pos.y = 2.05
	eq([Rules.claw_reaches(grey, low), Rules.claw_reaches(tux, low), Rules.claw_reaches(tom, low)], [true, false, false], "only she claws a dog 2 under her perch")
	grey.pos.y = 3.0
	check(not Rules.claw_reaches(grey, low), "and not one 3 under it")
	# the bell: the nearest standing dog follows her for two moves and bites nobody
	tux = Rules.new_cat("tux", {"pos": Vector3(3, 0, 1), "hearts": 9})
	grey = Rules.new_cat("grey", at(0, 6))
	var down := Rules.new_dog("terrier", {"pos": Vector3(1, 0, 0), "state": "back", "down": 9})
	var one := Rules.new_dog("hound", at(5))
	var two := Rules.new_dog("terrier", at(5.5))
	var far := Rules.new_dog("terrier", at(6.5))
	var f := fight([tux, grey], [down, two, one, far])
	f.spend(grey, "paw")
	var rung := f.yowl(grey)
	check(rung.size() == 1 and is_same(rung[0].dog, one), "the bell takes one dog within 6, the nearest that stands")
	eq([one.n, one.state, one.plan.word, one.plan.shape, two.plan.word], [8, "up", "follows", "none", "chase"], "it deals nothing, and the dog now shows that it follows")
	for i in 2:
		for d: Dictionary in [two, far]:
			d.skip = true
		var ev := dogs_go(f)
		eq([ev.filter(func(e: Dictionary) -> bool: return is_same(e.dog, one))[0].word, tux.hearts], ["follows", 9], "move %d: it follows and bites nobody" % (i + 1))
		f.begin_cats_side()
	check(Rules.flat_dist(one.pos, grey.pos) < 1.3, "it came to stand under her")
	eq(one.plan.word, "charge", "then it is itself again")
	# her one heart, and her dodge
	var t := Rules.new_dog("terrier", at(2))
	grey = Rules.new_cat("grey")
	tux = Rules.new_cat("tux", at(20))
	f = fight([tux, grey], [t])
	dogs_go(f, {}, true)
	eq([grey.hearts, grey.out], [1, false], "she jumps, so a jump kept is her dodge")
	f.begin_cats_side()
	f.spend(grey, "paw")
	f.yowl(grey)
	t.follow = 0
	dogs_go(f)
	check(grey.out and f.over() == "", "she leaves at her first bite, and the fight goes on")
	t.follow = 2
	f.begin_cats_side()
	eq(t.plan.word, "chase", "a dog that followed a cat who left is itself again")
	# the pile-on counts her height, and her knock-down is no slam: the dog gets up on the next side
	grey = Rules.new_cat("grey", at(0, 4))
	var pair := [Rules.new_dog("hound", {"n": 20, "state": "back"}), Rules.new_dog("hound", {"n": 20, "state": "back"})]
	eq(fight([grey], pair).pile_on()[0].dealt, 7, "in a pile-on she counts her height plus 3")
	var h := Rules.new_dog("hound", at(1))
	f = fight([Rules.new_cat("grey")], [h])
	f.spend(f.cats[0], "jump")
	f.strike(f.cats[0], h, "pounce", 4)
	dogs_go(f)
	eq(h.state, "up", "a dog she puts down is up after one side")
	return true


func test_give_up() -> bool:
	var tux := Rules.new_cat("tux", at(2, 6))
	var h := Rules.new_dog("hound", {"n": 3, "full": 8})
	var f := fight([tux], [h])
	eq(dogs_go(f)[0].gave_up, false, "one side without reach is not enough")
	h.pos = Vector3.ZERO
	f.begin_cats_side()
	eq(dogs_go(f)[0].gave_up, true, "a dog gives up after two")
	eq([h.n, h.wary, f.over()], [3, true, "left"], "it keeps what it lost, it is wary, and the fight is left")
	var again := Rules.Fight.new([tux], [h], "faceoff")
	again.round = f.round
	again.begin_cats_side()
	eq([again.active().size(), again.loud], [1, true], "a fight begun again keeps its rounds")
	return true


## The owner's play: the fight ended while he was still hitting the dog from a ledge, and a dog hit from outside it lay there for good.
func test_a_dog_that_is_hit_stays() -> bool:
	var tux := Rules.new_cat("tux", at(2, 6))
	var h := Rules.new_dog("hound", {"n": 30})
	var stray := Rules.new_dog("hound", {"n": 9, "pos": Vector3(20, 0, 0)})
	var f := fight([tux], [h])
	for k in 5:
		f.cats[0].pos = Vector3(2, 6, 0)
		f.spend(f.cats[0], "paw")
		f.strike(f.cats[0], h, "claw", 2)
		eq(dogs_go(f)[0].gave_up, false, "round %d: a dog that is being hit does not walk off" % k)
		h.pos = Vector3.ZERO
		f.begin_cats_side()
	f.strike(f.cats[0], stray, "claw", 5)      # more than half of 9
	eq([stray.state, f.active().size()], ["back", 2], "a dog hit from outside the fight is in it")
	return true


func test_loud() -> bool:
	var f := Rules.Fight.new([Rules.new_cat("tux")], [Rules.new_dog("leader", {"n": 99, "state": "back"})], "faceoff")
	f.cats[0].hearts = 9
	var other := Rules.new_dog("terrier", at(8))
	var geo := {"others": func(_p: Vector3, _r: float) -> Array: return [other]}
	var seen: Array = []
	f.loud_round = 3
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
	var f := fight([tux], [Rules.new_dog("leader", {"beat": 0})])
	ev = dogs_go(f)
	eq([ev[0].shaken.size(), tux.hearts, tux.pos.y], [1, 3, 0.0], "its ram reaches 4: shaken to the ground, no heart lost")
	f.begin_cats_side()
	eq([f.can(tux, "jump"), f.can(tux, "paw")], [false, true], "and no jump on the next turn")
	tux = Rules.new_cat("tux", at(2, 5))
	eq(dogs_go(fight([tux], [Rules.new_dog("leader")]))[0].shaken.size(), 0, "5 is over it")
	return true


func test_traits() -> bool:
	var l := Rules.new_dog("leader", {"trait": "collared", "pos": Vector3(1, 0, 0), "state": "back"})
	var tux := Rules.new_cat("tux", {"hearts": 9})
	var f := fight([tux], [l])
	eq(Rules.preview(l, "claw", 5).words, "2 on 12: still down", "a collar halves the first hit, and the chip says so")
	f.spend(tux, "paw")
	f.strike(tux, l, "claw", 5)
	eq([l.n, l.struck], [10, true], "the first hit of 5 takes 2")
	f.strike(tux, l, "bat", 2)
	eq(l.n, 8, "the second of the same turn counts whole")
	dogs_go(f)
	f.begin_cats_side()
	l.state = "back"
	f.strike(tux, l, "claw", 2)
	eq(l.n, 7, "and the next turn's first is halved again")
	l = Rules.new_dog("leader", {"trait": "collared", "state": "back"})
	eq(Rules.preview(l, "pounce", 5).dealt, 2, "on its back the collar still halves the first hit")
	l.state = "up"
	eq(Rules.preview(l, "pounce", 5).dealt, 2, "and a collar and a guard do not halve it twice")
	l = Rules.new_dog("leader", {"trait": "old", "n": 14, "state": "back"})
	tux = Rules.new_cat("tux", {"pos": Vector3(2, 0, 0), "hearts": 9})
	f = fight([tux], [l])
	check(l.plan.is_empty() and f.stays_down(l), "an old leader that will not get up shows no move")
	eq([dogs_go(f)[0].word, l.state, tux.hearts], ["stays down", "back", 9], "it lies through the first dogs' side")
	check(not f.stays_down(l) and f.begin_cats_side().size() == 1, "then it shows its move")
	eq([dogs_go(f)[0].got_up, l.state, tux.hearts], [true, "up", 8], "and on the second it gets up and acts")
	l.state = "back"
	f.begin_cats_side()
	eq(dogs_go(f)[0].word, "stays down", "the next time it is as slow")
	l = Rules.new_dog("leader", {"state": "back"})
	eq(dogs_go(fight([Rules.new_cat("tux", at(2))], [l]))[0].got_up, true, "a leader with no trait gets up at once")
	return true


func test_bait() -> bool:
	var tux := Rules.new_cat("tux")
	var l := Rules.new_dog("hound", at(3))
	var f := fight([tux], [l])
	check(is_same(f.bait(tux, Vector3(4, 0, 0)), l), "the nearest standing dog takes the bait")
	eq([dogs_go(f)[0].word, tux.hearts], ["eats", 3], "and eats for its whole turn")
	f.begin_cats_side()
	eq(Rules.preview(l, "claw", 1).result, "back", "any hit is its weak point while it eats")
	eq(f.bait(tux, Vector3.ZERO), {}, "each dog takes bait once")
	dogs_go(f)
	eq(tux.hearts, 2, "and then it bites")
	# the nearest standing dog that sees it, along the way the town gives
	tux = Rules.new_cat("tux", at(9))
	var near := Rules.new_dog("terrier", {"pos": Vector3(1, 0, 0), "state": "back"})
	var blind := Rules.new_dog("terrier", at(2))
	var sees := Rules.new_dog("hound", at(4))
	f = fight([tux], [near, blind, sees])
	var geo := {"sees": func(d: Dictionary, _p: Vector3) -> bool: return not is_same(d, blind), "way": func(_a: Vector3, to: Vector3, _far: float, _n: float) -> Vector3: return to + Vector3(0.5, 0, 0)}
	check(is_same(f.bait_dog(tux, Vector3.ZERO, geo), sees) and not tux.baited, "asking who would come lays nothing")
	check(is_same(f.bait(tux, Vector3.ZERO, geo), sees), "a dog on its back and one that does not see it are passed over")
	eq([sees.plan.word, sees.plan.shape], ["eats", "none"], "the dog now shows that it eats")
	eq(f.bait(tux, Vector3.ZERO), {}, "one fish on a cat's turn")
	dogs_go(f, geo)
	eq(sees.pos.x, 0.5, "it stands where its way to the fish ends")
	return true


func test_over() -> bool:
	var flat := Rules.new_dog("terrier")
	var f := fight([Rules.new_cat("tux")], [flat])
	eq(f.over(), "", "a fight with a dog in it is not over")
	f.strike(f.cats[0], flat, "pounce", 4)
	eq(f.over(), "won", "every dog flat is won")
	return true
