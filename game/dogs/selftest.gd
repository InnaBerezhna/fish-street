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
var _whole: TownScript      # with every post: a dealt town keeps only the day's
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
	_whole = town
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
	await noise_brings()
	await barks()
	await hides()
	await beside_the_old_cat()
	await gives_up()
	await cuts_off()
	await way_in_a_fight()
	await bait()
	await traits()
	await under_cover()
	await never_alone()
	await pack_comes()
	await the_pack_hunts()
	await follows_the_fish()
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
	pack.bit.connect(func(dog: Node) -> void:
		bites += 1
		if pack._hunting:                              # as the game does in the opening
			dog.frozen = false)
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
	ok(left.size() >= 4 and left.values().all(func(a: Array) -> bool: return a.is_empty()), "%d walking dogs pass every corner and come back to the start %s" % [left.size(), left])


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
	await fresh()
	g = pack.dogs.filter(func(d: Node) -> bool: return d.kind == "hound")[0]
	g.position = Vector3(107.5, 0.05, 27.5)            # the longest level lane in town
	g._set_mind("chase", "chase")
	cat.position = g.position + Vector3(1.5, 0, 0)
	cat.velocity = Vector3(M.RUN * M.CARRY_RUN, 0, 0)
	for i in 100:
		await physics_frame
		cat.position += cat.velocity * DT
	cat.velocity = Vector3.ZERO
	ok(bites == 1, "a hound catches a cat that runs straight with the big fish")


func the_pack_hunts() -> void:
	var home: Dictionary = town.things_of(["home"])[0]
	var roof := Vector3(home.x + 0.5, home.y, home.z + 0.5)
	var lane := dog("yard-1").position
	for where: Array in [[roof, "on the laundromat roof, %d up" % home.y], [lane + Vector3.UP * 0.05, "in a lane"]]:
		await fresh()
		cat.position = where[0]
		pack.hunt()
		ok(pack.dogs.filter(func(g: Node) -> bool: return g.hunt).size() == pack.HUNTERS, "%d dogs come and the rest walk their rounds" % pack.HUNTERS)
		var air := {"most": 0, "far": 0.0, "high": 0.0}      # the owner's pictures: "like dogs fly in space, millions of them"
		var t := await until(func() -> bool:
			var up: Array = pack.dogs.filter(func(g: Node) -> bool: return g.mind == "spring")
			air.most = maxi(air.most, up.size())
			for g: Node3D in up:
				air.far = maxf(air.far, Vector2(g._to.x - g._from.x, g._to.z - g._from.z).length())
				air.high = maxf(air.high, g._to.y - g._from.y)
			return bites >= 3, 30.0)
		ok(air.most <= 1 and air.far <= 7.0 and air.high <= 6.5, "no dog flies: %d in the air at once, %.1f tiles far and %.1f up at most" % [air.most, air.far, air.high])
		var leader: Node3D = pack.dogs.filter(func(g: Node) -> bool: return g.kind == "leader")[0]
		ok(t >= 0.0 and leader.mind == "sit", "the hunting pack bites a cat %s three times in %.1f s, and the leader keeps its post" % [where[1], t])
		var flat := func(a: Vector3, b: Vector3) -> float: return Vector2(a.x - b.x, a.z - b.z).length()
		var over := {}                               # the third playtest: "dogs spawned on me", standing on or inside Tux. One that comes down on him steps off at once
		for k in 180:
			await physics_frame
			for g: Node3D in pack.dogs:
				over[g] = over.get(g, 0) + 1 if g.hunt and g.mind != "spring" and g.position.distance_to(cat.position) < 3.0 and flat.call(g.position, cat.position) < 0.6 else 0
				air.on = maxi(air.get("on", 0), over[g])
		var round_him: Array = pack.dogs.filter(func(g: Node) -> bool: return g.hunt and g.mind != "spring" and g.position.distance_to(cat.position) < 3.0)
		var crowd: Array = round_him.filter(func(g: Node) -> bool: return round_him.any(func(o: Node) -> bool: return o != g and flat.call(o.position, g.position) < 0.4))
		ok(not round_him.is_empty() and air.on <= 30 and crowd.is_empty(), "%d dogs stand round him %s: the longest on him %d ticks, %d in another dog" % [round_him.size(), where[1], air.on, crowd.size()])
	await fresh()                                        # the owner: "now I was able to run away from the pack"
	cat.position = roof
	pack.hunt()
	var first: Array = pack.dogs.filter(func(g: Node) -> bool: return g.hunt)
	var way := {"to": 1.0}
	var caught := await until(func() -> bool:
		cat.velocity = Vector3(M.RUN * way.to, 0, 0)
		cat.position += cat.velocity * DT
		if absf(cat.position.x - roof.x) > 2.5:
			way.to = -signf(cat.position.x - roof.x)
		return bites >= 3, 45.0)
	cat.velocity = Vector3.ZERO
	ok(caught >= 0.0, "a cat that runs to and fro on the roof is caught too, in %.1f s" % caught)
	first[0].set_down("flat")
	await secs(pack.MUSTER * 1.5)
	var now: Array = pack.dogs.filter(func(g: Node) -> bool: return g.hunt and g.down == "")
	ok(now.size() == mini(pack.HUNTERS, pack.dogs.size() - 2), "and when one is flat another takes its place: %d hunt" % now.size())
	cat.position = FAR
	pack.hunt(false)
	await secs(0.2)
	var still: Array = pack.dogs.filter(func(g: Node) -> bool: return g.hunt or g.frozen or not g.mind in ["return", "sit", "round", "sleep"] and g.down == "")
	ok(still.is_empty(), "called off, every dog goes back %s" % [still.map(func(g: Node) -> String: return "%s %s" % [g.name, g.mind])])


func follows_the_fish() -> void:
	await fresh()
	pack.fish_taken()
	var g := dog("yard-p3")
	var other := dog("yard-1")
	var far := g.position
	for p: Vector3 in g._loop:                         # over the far end of its own round, so a lane goes there
		if gap(p, g.position) > gap(far, g.position):
			far = p
	var roof := far + Vector3(0, 8, 0)                 # 8 up: no dog sees or bites him there
	cat.position = roof
	await secs(2.0)
	ok(g.mind == "round", "the pack walks its rounds while the fish is not carried")
	pack.carried = true
	is_quiet = true
	await secs(2.0)
	ok(g.mind == "round", "and under a cat that carries it and does not run")
	is_quiet = false
	var from := gap(g.position, roof)
	await secs(5.0)
	ok(g.mind == "follow" and gap(g.position, roof) < 2.5 and from > 3.0 and bites == 0 and other.mind != "follow",
		"a dog of the pack comes under a cat that runs with the fish 8 up, and waits: from %.1f to %.1f tiles in 5 s; the day's own dogs do not" % [from, gap(g.position, roof)])
	is_quiet = true
	var t := await until(func() -> bool: return g.mind == "return" or g.mind == "round", M.GIVE_UP_T + 2.0)
	ok(t >= M.GIVE_UP_T - 0.5, "it goes back %.1f s after he stops running" % t)
	pack.carried = false


func heights() -> void:
	await fresh()
	var g := dog("yard-1")
	cat.position = ahead(g, 3.0, 2.0)
	ok(await until(func() -> bool: return g.has_noticed, 5.0) < 0.0, "a cat 2 up is not noticed in 5 seconds")
	await fresh()
	var hound: Dictionary = month.stages[1].dogs.filter(func(d: Dictionary) -> bool: return d.kind == "hound" and d.how == "round")[0]
	g = dog(hound.name)
	cat.position = ahead(g, 1.0)
	await until(func() -> bool: return g.mind == "chase", 2.0)
	cat.position = g.position + Vector3(0.8, 2.0, 0)
	ok(await until(func() -> bool: return bites == 1, 1.0) >= 0.0, "a hound that hunts bites a cat 2 up")


func smell() -> void:
	for row: Array in [[1.2, true, false], [0.7, true, true], [1.2, false, true], [1.8, false, false]]:
		await fresh()
		var g := dog("fm-5")
		await secs(1.0)                                # it turns to the open side first
		is_quiet = row[1]
		cat.position = ahead(g, -float(row[0]))
		ok((await until(func() -> bool: return g.has_noticed, 1.0) >= 0.0) == row[2], "a %s cat %.1f behind is %s" % ["quiet" if row[1] else "moving", row[0], "noticed" if row[2] else "not noticed"])


func wall() -> void:
	for up: bool in [true, false]:
		await fresh()
		var g := dog("fm-5")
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
	ok(g.mind == "noise" and others.size() >= 5 and others.all(func(o: Node) -> bool: return o.mind in ["round", "sit", "sleep"]), "a crash wakes the hound 6 away and no dog past 8")
	var t: float = await until(func() -> bool: return gap(g.position, where) < 0.6, 5.0)
	ok(t >= 0.0 and t < 6.0 / g._num.speed + 0.5, "it runs to the noise (6 tiles in %.2f s)" % t)
	var turned := {}
	t = await until(func() -> bool:
		turned[roundi(rad_to_deg(g.look.feel.heading) / 30.0)] = true
		return g.mind == "return", 9.0)
	ok(absf(t - M.GIVE_UP_T) < 0.3 and turned.size() >= 4, "looks round there for 7 s (%.2f, %d ways)" % [t, turned.size()])
	ok(await until(func() -> bool: return g.mind == "sleep", 6.0) >= 0.0 and gap(g.position, post) < 0.3, "and goes back to its place")


## Rule 6: every dog that hears a crash comes to within 2 tiles of it, wherever a dog can walk.
func noise_brings() -> void:
	await fresh()
	var where := dog("yard-1").position
	var near: Array = pack.dogs.filter(func(g: Node3D) -> bool: return g.position.distance_to(where) <= M.HEAR_CRASH)
	var came := {}
	pack.noise(where, M.HEAR_CRASH)
	await until(func() -> bool:
		for g: Node3D in near:
			if gap(g.position, where) <= 2.0:
				came[g] = true
		return came.size() == near.size(), 5.0)
	ok(near.size() >= 2 and came.size() == near.size(), "a crash brings the dogs within 8 to within 2 tiles of it (%d of %d)" % [came.size(), near.size()])
	await fresh()                                      # the opening: the lead calls every dog in town every 2 seconds
	came = {}
	var worst := 0
	for i in 15:
		var from := Time.get_ticks_usec()
		pack.noise(where, 80.0)
		worst = maxi(worst, Time.get_ticks_usec() - from)
		await secs(2.0)
	# a shut gate stops a dog, so one from another valley waits at the end of its way
	var short: Array = pack.dogs.filter(func(g: Node3D) -> bool:
		return g.mind == "noise" and gap(g.position, where) > 2.0 and gap(g.position, pack.ground.way_tiles(g.position, where)[-1]) > 1.0)
	var calm: Array = pack.dogs.filter(func(g: Node3D) -> bool: return g.mind != "noise" and g.position.distance_to(where) <= 80.0)
	print("      a call to the whole town takes %.1f ms" % (worst / 1000.0))
	ok(short.is_empty() and calm.is_empty(), "a noise that goes on for 30 s brings every dog that hears it as near as the gates let it %s" % [(short + calm).map(func(g: Node) -> String: return "%s at %s" % [g.name, g.position])])


## A dog that notices calls the waking dogs near it.
func barks() -> void:
	await fresh()
	var g := dog("yard-1")
	var near := dog("yard-7")
	var far := dog("fm-5")
	var sleeper := dog("yard-2")
	for other: Node3D in [near, far, sleeper]:          # stood where the test needs them, on the caller's own ground
		other.set_physics_process(false)
	near.position = g.position + Vector3(0, 0, -6)
	far.position = g.position + Vector3(0, 0, -10)
	sleeper.position = g.position + Vector3(0, 0, -5)
	cat.position = ahead(g, 4.0)
	await until(func() -> bool: return g.has_noticed, 1.0)
	ok(g.has_noticed and near.mind == "noise" and far.mind != "noise", "a dog that notices calls a calm dog 6 off and none 10 off (%s, %s)" % [near.mind, far.mind])
	ok(sleeper.mind == "sleep", "and a sleeping dog 5 off sleeps on")
	near.set_physics_process(true)
	ok(near._route.is_empty() == false and gap(near._route[-1], g.position) < 2.0, "the called dog runs to the one that barked")
	await fresh()
	g = dog("yard-1")
	near = dog("yard-7")
	near.set_physics_process(false)
	near.position = g.position + Vector3(0, 0, -6)
	pack.hunt()
	near.hunt = false
	cat.position = ahead(g, 4.0)
	await until(func() -> bool: return g.has_noticed, 1.0)
	ok(g.has_noticed and near.mind != "noise", "the opening's hunting pack calls nobody: the leader keeps the road")


## Rule 7, on the town's own tiles.
func hides() -> void:
	ok(pack.hides.size() > 40, "the town's hides are known: %d tiles" % pack.hides.size())
	for row: Array in [[3.0, true, false], [3.0, false, true], [1.0, true, true]]:
		await fresh()
		var g := dog("yard-1")
		var at := ahead(g, float(row[0]))
		g.set_physics_process(false)
		cat.position = at
		await secs(0.05)
		pack.hides = {town.idx(floori(at.x), floori(at.z)): true} if row[1] else {}
		ok(g._notices() == row[2], "a low cat %.0f in front %s is %s" % [row[0], "in a hide" if row[1] else "in the open", "noticed" if row[2] else "not noticed"])
	await fresh()
	var g := dog("yard-1")
	cat.position = ahead(g, 4.0)
	await until(func() -> bool: return g.mind == "chase", 2.0)
	cat.position = ahead(g, 4.0)
	pack.hides = {town.idx(floori(cat.position.x), floori(cat.position.z)): true}
	await physics_frame
	await physics_frame
	ok(g._lost > 0.0, "a dog in a chase loses a cat that slips into one")


## The game sets pack.calm: Tux walks beside the old cat at his pace.
func beside_the_old_cat() -> void:
	for calm: bool in [true, false]:
		await fresh()
		pack.calm = func() -> bool: return calm
		var g := dog("yard-1")
		cat.position = ahead(g, 3.0)
		await secs(3.0)
		ok(g.has_noticed != calm and (bites == 0) == calm, "beside the old cat a dog that looks at Tux lets him pass" if calm else "without him it does not")
	await fresh()
	var g := dog("yard-1")
	pack.calm = Callable()
	cat.position = ahead(g, 3.0)
	await until(func() -> bool: return g.mind == "crouch", 3.0)
	pack.calm = func() -> bool: return true
	await secs(1.0)
	ok(bites == 0 and not g.has_noticed, "a dog in a chase lets go when he comes beside the old cat")
	pack.calm = Callable()


## A cat that runs across is met ahead of where it is, and followed the way it went when it is lost.
func cuts_off() -> void:
	await fresh()
	var g := dog("yard-1")
	cat.position = ahead(g, 4.0)
	await until(func() -> bool: return g.mind == "chase", 2.0)
	cat.velocity = Vector3(3, 0, 0)
	g._notices()
	g._plan = 0.0
	await physics_frame
	await physics_frame
	var seen := cat.position
	ok(g._route[-1].x > seen.x + 0.8, "a chase aims ahead of a running cat (%.1f)" % (g._route[-1].x - seen.x))
	cat.position = FAR
	await secs(0.2)
	ok(g._route[-1].x > seen.x + 2.0, "and goes on the way it ran when it is lost (%.1f)" % (g._route[-1].x - seen.x))
	cat.velocity = Vector3.ZERO


## ground.along, which the fight uses for a dog with no cat in reach.
func way_in_a_fight() -> void:
	await fresh()
	var g := dog("yard-1")
	var to := dog("yard-2").position                   # another terrace: a way with corners and stairs, or up to its edge
	var full: PackedVector3Array = pack.ground.way_tiles(g.position, to)
	var at: Vector3 = pack.ground.along(g.position, to, 5.0, 1.0)
	ok(full.has(at) and gap(at, g.position) > 1.0 and gap(at, g.position) <= 5.0, "a dog comes up to 5 tiles nearer over a dog's ground (%.1f)" % gap(at, g.position))
	var close := full[mini(3, full.size() - 1)]
	ok(gap(pack.ground.along(g.position, close, 20.0, 1.0), close) <= 1.0, "and stops beside the cat")


func traits() -> void:
	for light: bool in [true, false]:
		await fresh()
		var boss: Node3D = pack.dogs.filter(func(g: Node) -> bool: return g.kind == "leader")[0]
		await secs(1.0)
		boss._trait = "light sleeper" if light else "hungry"
		var behind := ahead(boss, -10.0)
		pack.noise(behind, M.HEAR_CRASH)
		await secs(1.0)
		var off := absf(angle_difference(boss.look.feel.heading, boss._angle(behind - boss.position)))
		ok(boss.mind == "sit" and (off < 0.3) == light, "a leader that is %sa light sleeper %s a noise 10 behind" % ["" if light else "not ", "turns to" if light else "stays with its back to"])
	await fresh()
	var g := dog("yard-1")
	g._trait = "hungry"
	pack.bait(ahead(g, 4.0))
	await until(func() -> bool: return g.look.feel.state == "eat", 5.0)
	var t: float = await until(func() -> bool: return pack.baits.is_empty(), 6.0)
	ok(absf(t - M.EAT_T / 2.0) < 0.1, "a hungry leader eats in half the time (%.2f)" % t)


## The same morning with this trait on its leader, at each post a leader can have.
func with_trait(what: String, post: Dictionary) -> Node3D:
	var stage: Dictionary = month.stages[1].duplicate(true)
	stage.leader["trait"] = what
	stage.leader.x = post.x
	stage.leader.z = post.z
	for c: Dictionary in _whole.things_of(["cover"]):
		if c.tag == post.tag:
			stage.leader.cover = Vector2i(c.x, c.z)
	cat.position = FAR
	pack.start(town, stage)
	await secs(0.5)
	return pack.dogs.filter(func(g: Node) -> bool: return g.kind == "leader")[0]


func under_cover() -> void:
	for post: Dictionary in _whole.things_of(["leader"]):
		var boss: Node3D = await with_trait("under cover", post)
		var home := boss.position
		var roofs: Array = town.thin.get(town.idx(floori(home.x), floori(home.z)), [])
		ok(boss.mind == "sit" and roofs.any(func(s: Dictionary) -> bool: return s.y > home.y + 0.5), "at the %s a leader under cover stands under a roof" % post.tag)
		var at := Vector3.INF                          # the nearest open floor 2 or 3 tiles off
		for r: int in [2, 3]:
			for step: Vector2i in [Vector2i.DOWN, Vector2i.UP, Vector2i.RIGHT, Vector2i.LEFT]:
				var t := Vector2i(floori(home.x), floori(home.z)) + step * r
				if at == Vector3.INF and pack.ground._dog_node(t.x, t.y) >= 0 and not town.thin.has(town.idx(t.x, t.y)):
					at = Vector3(t.x + 0.5, town.ground[town.idx(t.x, t.y)], t.y + 0.5)
		pack.bait(at)
		ok(await until(func() -> bool: return gap(boss.position, at) < 0.6, 5.0) >= 0.0, "a small fish draws it out")
		ok(await until(func() -> bool: return boss.mind == "sit" and gap(boss.position, home) < 0.4, 12.0) >= 0.0, "and it walks back under")


func never_alone() -> void:
	for post: Dictionary in _whole.things_of(["leader"]):
		var boss: Node3D = await with_trait("never alone", post)
		var mate: Node3D = pack._beside
		ok(mate != null and mate.kind == "hound" and mate.n == 8 and mate.mind == "sleep" and gap(mate.position, boss.position) < 1.2, "at the %s a hound sleeps beside a leader that is never alone" % post.tag)
	var hound: Node3D = pack._beside
	cat.position = ahead(hound, 2.5)
	await secs(0.5)
	ok(not hound.has_noticed, "it sleeps on while a cat is 2.5 off")
	pack.hides = {}                                    # the quay's nets lie there, and this is about waking
	pack.wake()
	ok(await until(func() -> bool: return hound.has_noticed, 3.0) >= 0.0, "and is up and after the cat once the leader is hit")
	await fresh()
	pack.wake()
	ok(pack._beside == null and pack.dogs.size() == month.stages[1].dogs.size() + month.stages[1].last.size() + 1, "a leader without the trait has no such hound")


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
