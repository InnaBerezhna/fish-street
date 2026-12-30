extends SceneTree
## Checks the dogs' minds in the real town. Exits 1 on failure; scan the log for script errors as well.
##   godot --headless --fixed-fps 60 --path . --script res://game/dogs/selftest.gd

const Pack := preload("res://game/dogs/pack.gd")
const Collide := preload("res://levels/collide/collide.gd")
const Deal := preload("res://levels/deal.gd")
const TownScript := preload("res://levels/town.gd")
const M := preload("res://levels/metrics.gd")

const DT := 1.0 / 60.0
const FAR := Vector3(-50, 0, -50)

var month: Dictionary
var town: TownScript
var world: Node3D
var pack: Pack
var cat: CharacterBody3D
var is_quiet := false
var bites := 0
var failed := 0


func _initialize() -> void:
	physics_frame.connect(OS.delay_msec.bind(2))       # a breath for Jolt's workers, as in levels/collide/selftest.gd
	town = TownScript.new()
	town.load_places()
	month = Deal.month(1234, town)
	cat = CharacterBody3D.new()
	root.add_child(cat)
	await load_stage(1)
	await standing("day 1")
	await rounds()
	await hunt()
	await heights()
	await smell()
	await wall()
	await sleeper()
	await frozen_and_down()
	await noise()
	await gives_up()
	await bait()
	await pack_comes()
	await load_stage(4)
	await standing("the last day")
	print("RESULT failed=%d" % failed)
	quit(1 if failed > 0 else 0)


func ok(good: bool, what: String) -> void:
	print(("ok    " if good else "FAIL  ") + what)
	failed += int(not good)


func load_stage(k: int) -> void:
	if world != null:
		world.free()
	town = TownScript.new()
	town.load_places()
	Deal.apply(town, month.stages[k])
	world = Node3D.new()
	root.add_child(world)
	Collide.build(town, world)
	pack = Pack.new()
	world.add_child(pack)
	pack.watch(cat, func() -> bool: return is_quiet)
	pack.bit.connect(func(_dog: Node) -> void: bites += 1)
	await fresh(k)


## The same morning again: every dog at its post, no cat about.
func fresh(k := 1) -> void:
	cat.position = FAR
	is_quiet = false
	bites = 0
	pack.start(town, month.stages[k])
	await secs(0.1)


func secs(s: float) -> void:
	for i in roundi(s / DT):
		await physics_frame


## Seconds until `what` is true, or -1 after `most` seconds.
func until(what: Callable, most: float) -> float:
	for i in roundi(most / DT):
		if what.call():
			return i * DT
		await physics_frame
	return -1.0


func dog(name: String) -> CharacterBody3D:
	for list: Array in [month.stages[1].dogs, month.stages[1].pack]:
		for d: Dictionary in list:
			if d.name == name:
				return pack.dogs.filter(func(g: Node) -> bool: return g.id == d.row)[0]
	return null


func ahead(g: CharacterBody3D, far: float, up := 0.0) -> Vector3:
	return g.position + Vector3.RIGHT.rotated(Vector3.UP, g.look.feel.heading) * far + Vector3.UP * up


func gap(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func standing(day: String) -> void:
	await secs(1.0)
	var bad: Array = pack.dogs.filter(func(g: CharacterBody3D) -> bool:
		var y := Collide.height_at(town, g.position.x, g.position.z, g.position.y + 0.5)
		return not g.is_on_floor() or is_nan(y) or absf(g.position.y - y) > 0.3 or not town.is_dog_ground(town.idx(int(g.position.x), int(g.position.z))))
	ok(bad.is_empty() and pack.dogs.size() >= 10, "%s: all %d dogs stand on a dog's ground %s" % [day, pack.dogs.size(), bad.map(func(g: Node) -> String: return "%s at %s" % [g.name, g.position])])


func rounds() -> void:
	await fresh()
	var g := dog("yard-1")
	var from := g.position
	await secs(1.0)
	ok(absf(gap(g.position, from) - M.DOG.terrier.speed * M.TROT) < 0.2, "a walking terrier covers 0.55 of its run in a second (%.2f)" % gap(g.position, from))
	await fresh()
	var left := {}                                     # dog -> the corners still to pass, there and back
	for d: Dictionary in month.stages[1].dogs:
		if d.how == "round":
			var back: Array = d.round.duplicate()
			back.reverse()
			left[d.name] = d.round + back.slice(1)
	await until(func() -> bool:
		for name: String in left:
			if not left[name].is_empty() and gap(dog(name).position, Vector3(left[name][0].x + 0.5, 0, left[name][0].y + 0.5)) < 0.3:
				left[name].pop_front()
		return left.values().all(func(a: Array) -> bool: return a.is_empty()), 30.0)
	ok(left.size() >= 6 and left.values().all(func(a: Array) -> bool: return a.is_empty()), "%d walking dogs pass every corner and come back to the start %s" % [left.size(), left])


func hunt() -> void:
	await fresh()
	var g := dog("yard-1")
	cat.position = ahead(g, 4.5)
	ok(await until(func() -> bool: return g.has_noticed and g.mind == "alert" and g.look.feel.state == "alert", 0.2) >= 0.0, "a low cat 4.5 in front is noticed")
	var t: float = await until(func() -> bool: return g.mind == "chase", 2.0)
	ok(absf(t - M.ALERT_T) < 0.05, "the alert lasts 0.45 s (%.2f)" % t)
	var from := g.position
	await secs(0.3)
	ok(absf(gap(g.position, from) / 0.3 - g._num.speed) < 0.6, "then it runs at its own speed (%.1f)" % (gap(g.position, from) / 0.3))
	ok(await until(func() -> bool: return g.mind == "crouch", 2.0) >= 0.0 and bites == 0, "it crouches first")
	t = await until(func() -> bool: return bites == 1, 2.0)
	ok(absf(t - M.CROUCH_T) < 0.05 and g.frozen, "and bites after 0.35 s, then waits frozen (%.2f)" % t)
	await fresh()
	g = dog("yard-1")
	cat.position = ahead(g, 3.0)
	await until(func() -> bool: return g.mind == "crouch", 3.0)
	cat.position += Vector3.UP * 2.0
	await secs(1.0)
	ok(g.mind == "chase" and bites == 0, "a cat that leaps up during the crouch is not bitten")


func heights() -> void:
	await fresh()
	var g := dog("yard-1")
	cat.position = ahead(g, 3.0, 2.0)
	ok(await until(func() -> bool: return g.has_noticed, 5.0) < 0.0, "a cat 2 up is not noticed in 5 seconds")
	await fresh()
	g = dog("hs-2")
	cat.position = ahead(g, 1.0)
	await until(func() -> bool: return g.mind == "chase", 2.0)
	cat.position = g.position + Vector3(0.8, 2.0, 0)
	ok(await until(func() -> bool: return bites == 1, 1.0) >= 0.0, "a hound that hunts bites a cat 2 up")


func smell() -> void:
	for row: Array in [[1.2, true, false], [0.7, true, true], [1.2, false, true], [1.8, false, false]]:
		await fresh()
		var g := dog("fm-9")
		await secs(1.0)                                # it turns to the open side first
		is_quiet = row[1]
		cat.position = ahead(g, -float(row[0]))
		ok((await until(func() -> bool: return g.has_noticed, 1.0) >= 0.0) == row[2], "a %s cat %.1f behind is %s" % ["quiet" if row[1] else "moving", row[0], "noticed" if row[2] else "not noticed"])


func wall() -> void:
	for up: bool in [true, false]:
		await fresh()
		var g := dog("fm-9")
		await secs(1.0)
		var w := StaticBody3D.new()
		var shape := BoxShape3D.new()
		shape.size = Vector3(0.5, 3, 0.5)
		var col := CollisionShape3D.new()
		col.shape = shape
		w.add_child(col)
		w.collision_layer = 1 if up else 0
		world.add_child(w)
		w.position = ahead(g, 1.5, 1.0)
		await secs(0.05)                               # the physics world takes the wall in first
		cat.position = ahead(g, 3.0)
		ok((await until(func() -> bool: return g.has_noticed, 2.0) >= 0.0) != up, "a cat 3 in front %s" % ("behind a wall is not seen" if up else "with no wall there is seen"))
		w.free()


func sleeper() -> void:
	await fresh()
	var g := dog("yard-2")
	cat.position = ahead(g, 2.5)
	ok(await until(func() -> bool: return g.has_noticed, 2.0) < 0.0 and g.mind == "sleep" and not g.fan.visible, "a sleeping hound does not see a cat 2.5 in front, and shows no fan")
	cat.position = ahead(g, 1.4)
	ok(await until(func() -> bool: return g.has_noticed, 0.2) >= 0.0, "and wakes to its smell at 1.4")


func frozen_and_down() -> void:
	await fresh()
	var g := dog("yard-1")
	g.frozen = true
	var from := g.position
	cat.position = ahead(g, 2.0)
	await secs(2.0)
	ok(g.position == from and not g.has_noticed and not g.fan.visible, "a frozen dog does not move, notice or show its fan")
	cat.position = FAR
	g.frozen = false
	await secs(1.0)
	ok(gap(g.position, from) > 1.0, "and walks on when it is let go")
	g.set_down("back")
	from = g.position
	await secs(0.5)
	ok(g.position == from and g.look.feel.state == "back", "a dog on its back lies still")
	g.set_down("")
	await secs(0.5)
	ok(gap(g.position, from) > 0.5, "and gets up again")
	g.set_down("flat")
	g.set_down("")
	from = g.position
	await secs(0.5)
	ok(g.position == from and g.look.feel.state == "flat", "a flat dog stays flat")


func noise() -> void:
	await fresh()
	var g := dog("yard-2")                             # asleep at 101, 27
	var post := g.position
	var where := post + Vector3(-6, 0, 0)
	var others: Array = pack.dogs.filter(func(o: Node3D) -> bool: return o.position.distance_to(where) > M.HEAR_CRASH)
	pack.noise(where, M.HEAR_CRASH)
	ok(g.mind == "noise" and others.size() >= 5 and others.all(func(o: Node) -> bool: return o.mind in ["round", "sit"]), "a crash wakes the hound 6 away and no dog past 8")
	ok(await until(func() -> bool: return gap(g.position, where) < 0.6, 5.0) >= 0.0, "it walks to the noise")
	ok(await until(func() -> bool: return g.mind == "sleep", 6.0) >= 0.0 and gap(g.position, post) < 0.3, "and goes back to its place")


func gives_up() -> void:
	await fresh()
	var g := dog("yard-1")
	cat.position = ahead(g, 4.0)
	await until(func() -> bool: return g.mind == "chase", 2.0)
	cat.position = FAR
	var t: float = await until(func() -> bool: return not g.has_noticed, 9.0)
	ok(absf(t - M.GIVE_UP_T) < 0.1 and g.mind == "return", "it gives up after 7 s (%.2f)" % t)
	ok(await until(func() -> bool: return g.mind == "round", 5.0) >= 0.0, "it goes back to its round")
	ok(await until(func() -> bool: return gap(g.position, Vector3(92.5, 0, 20.5)) < 0.3, 10.0) >= 0.0 and await until(func() -> bool: return gap(g.position, Vector3(81.5, 0, 20.5)) < 0.3, 10.0) >= 0.0, "and walks all of it")


func bait() -> void:
	await fresh()
	var g := dog("yard-1")
	var fish := ahead(g, 4.0)
	pack.bait(fish)
	await until(func() -> bool: return g.look.feel.state == "eat", 5.0)
	cat.position = ahead(g, 1.0)
	var t: float = await until(func() -> bool: return pack.baits.is_empty(), 6.0)
	ok(absf(t - M.EAT_T) < 0.1 and gap(g.position, fish) < 0.6 and bites == 0, "a dog walks to a small fish, eats for 4 s and looks at nothing else (%.2f)" % t)


func pack_comes() -> void:
	await fresh()
	var before := pack.dogs.size()
	pack.fish_taken()
	pack.fish_taken()
	ok(pack.dogs.size() == before + month.stages[1].pack.size(), "the pack comes out once when the fish is taken")
	await standing("the pack")
	var g := dog("yard-p3")
	var from := g.position
	await secs(1.0)
	ok(gap(g.position, from) > 1.0, "and walks its rounds")
