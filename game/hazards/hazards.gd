extends Node3D
## The troubles of the roofs: pigeons, the crow, cracked strips, wet tin, wires and the live one.
## Numbers from features/the-day/design.md, "Roof hazards". See README.md in this folder.

const M := preload("res://levels/metrics.gd")
const Look := preload("res://look/look.gd")
const Bird := preload("res://look/animals/bird.gd")
const Marks := preload("res://look/marks/marks.gd")
const Flat := preload("res://look/marks/flat.gd")
const Kit := preload("res://look/town/kit.gd")
const TownScript := preload("res://levels/town.gd")

# --- the day note's table ---
const FLUSH_R := 2.0
const PIGEONS_THROW := 2.5        # tiles
const CROW_WAIT := [3.0, 5.0]
const CAW := 0.8                  # from the caw to the strike
const CROW_THROW := 3.0
const GIVE := 0.35                # a cracked strip holds this long after the first step
const SPARKS := 1.2
const SAFE := 1.8

# --- what the notes leave open ---
const GRIP := 0.2                 # [ASSUMPTION] a wet roof: a full turn takes five times as long
const RUNNING := M.RUN * 0.5      # [ASSUMPTION] faster than this is a run; a sneak is 0.45 of one
const HOP := 1.0                  # [ASSUMPTION] a throw is that many tiles along the ground, and this high
const CROW_HIT := 1.0             # [ASSUMPTION] the dive strikes this far round the mark
const COVER := 1.0                # [ASSUMPTION] "by a chimney" is within one tile of it
const SHAKE := 0.2                # [ASSUMPTION] a run this long on a wire shakes him off
const SHAKE_OFF := 1.2            # [ASSUMPTION] tiles to the side: just clear of the wire
const SHAKE_HOP := 0.3
const PIT := 2.0                  # [ASSUMPTION] a hole in the middle of a roof is this deep, so a jump leaves it
const SWOOP := 0.35               # the last part of the caw, when the crow is seen coming down
const CIRCLE_UP := 5.0

signal noise(where: Vector3, radius: float)
signal hurt(by: String)
signal thrown(by: String)

var frozen := false: set = _freeze

var town: TownScript
var cat: CharacterBody3D
var flocks: Array[Dictionary] = []    # {box, at, birds, gone}
var crows: Array[Dictionary] = []     # {box, y, bird, ring, mark, wait, caw, back}
var strips: Array[Dictionary] = []    # {box, y, piece, t, broken}
var wires: Array[Dictionary] = []     # {box, y, along_x, run, piece, live, clock, bit, bolts}
var wet: Array[Rect2i] = []           # slippery tops; Rect2i of tiles

var _ground: Node                     # the town's solid ground, whose boxes a broken strip opens
var _made: Array[Node] = []           # shapes a hole added
var _off: Array[CollisionShape3D] = []    # shapes a hole switched off
var _push := Vector2.ZERO             # the throw he is in, tiles a second
var _push_t := 0.0
var _slipping := false


## Each morning: everything stands as the deal put it. `dressed` is what Dress.dress returned.
func start(t: TownScript, stage: Dictionary, tux: CharacterBody3D, dressed: Dictionary) -> void:
	_mend()
	for c in get_children():
		c.free()
	for list: Array in [flocks, crows, strips, wires, wet]:
		list.clear()
	town = t
	cat = tux
	_push_t = 0.0
	_slip(false)
	_ground = cat.get_parent().get_node("Collide/Ground")
	var pieces := {}
	for n: Node in dressed.node.get_children():
		if n.has_meta("thing"):
			pieces[n.get_meta("thing")] = n
	var live := {}
	for e: Dictionary in stage.troubles:
		if e.type == "wire":
			live[e.row] = true
	for th: Dictionary in town.things:         # Deal.apply left only the day's birds and strips here
		var box := Rect2i(th.x, th.z, th.w, th.d)
		match th.type:
			"pigeons": _add_flock(box, th.y)
			"crow": _add_crow(box)
			"tiles": strips.append({"box": box, "y": float(th.y), "piece": pieces.get(th.id), "t": -1.0, "broken": false})
			"puddle": wet.append(box)
			"wire", "rail": _add_wire(box, th, pieces.get(th.id), live.has(th.id))
	if stage.wet:
		_wet_tin()
	frozen = false


func _freeze(on: bool) -> void:
	frozen = on
	process_mode = Node.PROCESS_MODE_DISABLED if on else Node.PROCESS_MODE_INHERIT     # the birds are children and hold still too
	if on:
		_push_t = 0.0
		_slip(false)


func _physics_process(dt: float) -> void:
	if cat == null:
		return
	_carry_throw(dt)
	_slip(cat.is_on_floor() and wet.any(func(r: Rect2i) -> bool: return _over(r) and absf(cat.position.y - town.top[town.idx(r.position.x, r.position.y)]) < 0.3))
	for f in flocks:
		_flock(f)
	for c in crows:
		_crow(c, dt)
	for s in strips:
		_strip(s, dt)
	for w in wires:
		_wire(w, dt)


# ---------- the cat ----------

func _pace() -> float:
	return Vector2(cat.velocity.x, cat.velocity.z).length()


## The middle of the cat is over these tiles.
func _over(r: Rect2i) -> bool:
	return r.has_point(Vector2i(floori(cat.position.x), floori(cat.position.z)))


func _slip(on: bool) -> void:
	if on != _slipping and is_instance_valid(cat):
		cat.grip = GRIP if on else 1.0
	_slipping = on


## Knocks him `far` tiles along `dir`. The body has no sideways throw, so for the flight its own run is held at the throw's speed.
func _throw(dir: Vector2, far: float, up: float, by: String) -> void:
	cat.throw(up)
	_push_t = sqrt(2.0 * up / M.G) + sqrt(2.0 * up / (M.G * M.FALL))
	_push = dir.normalized() * far / _push_t
	cat._run = _push
	thrown.emit(by)


func _carry_throw(dt: float) -> void:
	if _push_t <= 0.0:
		return
	_push_t -= dt
	cat._run = _push if _push_t > 0.0 else _push * 0.3      # he comes down with a little of it, and steers again


# ---------- pigeons ----------

func _add_flock(box: Rect2i, y: int) -> void:
	var at := Vector3(box.position.x + box.size.x * 0.5, y, box.position.y + box.size.y * 0.5)
	var birds: Array[Node3D] = []
	for i in 4:
		var b := Bird.make("pigeon")
		b.position = at + Vector3(-0.3 + 0.6 * (i % 2), 0, -0.27 + 0.36 * (i / 2)) + Vector3(0.12 * (i / 2), 0, 0)
		b.rotation.y = i * 2.1
		b.away = Vector3(0.6, 0, -1.0).rotated(Vector3.UP, i * 0.5 - b.rotation.y)
		b.state = "peck" if i % 2 == 0 else "perch"
		add_child(b)
		birds.append(b)
	flocks.append({"box": box, "at": at, "birds": birds, "gone": false})


func _flock(f: Dictionary) -> void:
	if f.gone or cat.sneak or _pace() <= RUNNING or absf(cat.position.y - f.at.y) > 1.0:
		return
	var here := Vector2(cat.position.x, cat.position.z)
	var box := Rect2(f.box)
	if here.distance_to(here.clamp(box.position, box.end)) > FLUSH_R:
		return
	f.gone = true                              # [ASSUMPTION] a flushed flock stays away until the next morning
	for b: Node3D in f.birds:
		b.state = "startle"
	var away := here - Vector2(f.at.x, f.at.z)
	_throw(away if away.length() > 0.1 else -Vector2(cat.velocity.x, cat.velocity.z), PIGEONS_THROW, HOP, "pigeons")
	noise.emit(_below(f.at), M.HEAR_CRASH)


## The ground under a roof: the dogs that hear are down there, and that is where they go to look.
func _below(at: Vector3) -> Vector3:
	return Vector3(at.x, town.ground[town.idx(int(at.x), int(at.z))], at.z)


# ---------- the crow ----------

func _add_crow(box: Rect2i) -> void:
	var count := {}                            # the roof is the top most of its tiles have
	for z in range(box.position.y, box.end.y):
		for x in range(box.position.x, box.end.x):
			var i := town.idx(x, z)
			if not town.block_name(i) in ["chimney", "wall", "railing"]:
				count[town.top[i]] = count.get(town.top[i], 0) + 1
	var y: int = count.keys().reduce(func(a: int, b: int) -> int: return a if count[a] >= count[b] else b)
	var bird := Bird.make("crow")
	bird.position = Vector3(box.position.x + box.size.x * 0.5, y, box.position.y + box.size.y * 0.5)
	bird.circle_radius = clampf(mini(box.size.x, box.size.y) * 0.5, 1.0, 3.0)
	bird.circle_height = CIRCLE_UP
	bird.state = "circle"
	add_child(bird)
	var f := Flat.new()
	f.colour = Color(1, 1, 1, 0.25)
	f.disc(Vector2.ZERO, 0.5, 24)
	f.colour = Color(1, 1, 1, 0.8)
	f.ring(Vector2.ZERO, 0.42, 0.55)
	var ring := f.ground(self, Look.INK)
	var mark := Marks.bite(self, CROW_HIT)
	mark.visible = false
	var c := {"box": box, "y": float(y), "home": bird.position, "bird": bird, "ring": ring, "mark": mark, "wait": randf_range(CROW_WAIT[0], CROW_WAIT[1]),
		"caw": 0.0, "from": Vector3.ZERO, "back": 0.0}
	crows.append(c)
	_shade(c)


## The cat is on the crow's roof with no chimney beside him.
func _open(c: Dictionary) -> bool:
	return _over(c.box) and cat.position.y > c.y - 0.5 and cat.position.y < c.y + 3.5 and not _covered(c.y)


func _covered(roof: float) -> bool:
	var here := Vector2(cat.position.x, cat.position.z)
	for z in range(floori(here.y - COVER), floori(here.y + COVER) + 1):
		for x in range(floori(here.x - COVER), floori(here.x + COVER) + 1):
			if not town.inside(x, z):
				continue
			var i := town.idx(x, z)
			if town.block_name(i) == "chimney" and town.top[i] > maxf(cat.position.y, roof) + 0.5 \
					and here.distance_to(here.clamp(Vector2(x, z), Vector2(x + 1, z + 1))) <= COVER:
				return true
	return false


func _crow(c: Dictionary, dt: float) -> void:
	var bird: Node3D = c.bird
	if c.back > 0.0:                           # climbing to its ring again
		c.back -= dt
		var a: float = (bird._clock + bird._seed + maxf(c.back, 0.0)) * 0.8         # where the ring will be: bird.gd, "circle"
		var ring_at: Vector3 = c.home + Vector3(cos(a), 0, -sin(a)) * bird.circle_radius + Vector3.UP * CIRCLE_UP
		bird.position = c.from.lerp(ring_at, 1.0 - maxf(c.back, 0.0) / 0.8)
		if c.back <= 0.0:
			bird.position = c.home
			bird.state = "circle"
	elif c.caw > 0.0:
		c.caw -= dt
		if c.caw <= SWOOP:
			if bird.state != "dive":
				c.from = bird.over()
				bird.state = "dive"
				var to: Vector3 = c.mark.position - c.from
				bird.rotation.y = atan2(-to.z, to.x)
			bird.position = c.from.lerp(c.mark.position + Vector3.UP * 0.3, 1.0 - maxf(c.caw, 0.0) / SWOOP)
		if c.caw <= 0.0:
			_strike(c)
	else:
		c.wait -= dt
		if c.wait <= 0.0 and _open(c):         # [ASSUMPTION] once it is ready it waits for a cat in the open
			c.caw = CAW
			c.mark.position = Vector3(cat.position.x, _stand(c.y) + 0.05, cat.position.z)
			c.mark.visible = true
			Sound.play("hiss", bird.over())    # shortcut: the sound kit has no caw, use one when it does
	_shade(c)


func _strike(c: Dictionary) -> void:
	c.mark.visible = false
	var spot: Vector3 = c.mark.position
	var off := Vector2(cat.position.x - spot.x, cat.position.z - spot.z)
	if off.length() <= CROW_HIT and absf(cat.position.y - spot.y) < 1.5 and not _covered(c.y):
		_throw(Vector2(spot.x - c.from.x, spot.z - c.from.z) if Vector2(spot.x - c.from.x, spot.z - c.from.z).length() > 0.1 else Vector2.DOWN, CROW_THROW, HOP, "crow")
	c.from = c.bird.position
	c.back = 0.8
	c.bird.rotation.y = 0.0
	c.bird.state = "fly"
	c.wait = randf_range(CROW_WAIT[0], CROW_WAIT[1])


## The height of the top under the cat, for a mark on the ground.
func _stand(roof: float) -> float:
	return maxf(town.top[town.idx(int(cat.position.x), int(cat.position.z))], roof)


func _shade(c: Dictionary) -> void:
	var at: Vector3 = c.bird.over()
	c.ring.position = Vector3(at.x, c.y + 0.05, at.z)


# ---------- cracked strips ----------

func _strip(s: Dictionary, dt: float) -> void:
	if s.broken:
		return
	if s.t < 0.0:
		if cat.is_on_floor() and absf(cat.position.y - s.y) < 0.3 and _over(s.box):
			s.t = GIVE
			Sound.play("step_tin", cat.position)          # "it may slide or give way"
		return
	s.t -= dt
	if s.piece != null:                        # it trembles while it still holds
		s.piece.position = Vector3(s.box.position.x + randf_range(-0.05, 0.05), s.y + 0.03, s.box.position.y + randf_range(-0.05, 0.05))
	if s.t <= 0.0:
		s.broken = true
		_break(s)


func _break(s: Dictionary) -> void:
	var box: Rect2i = s.box
	var mid := Vector3(box.position.x + box.size.x * 0.5, s.y, box.position.y + box.size.y * 0.5)
	if s.piece != null:
		s.piece.visible = false
	Look.slab(self, box.position.x + 0.04, box.end.x - 0.04, s.y, s.y + 0.012, box.position.y + 0.04, box.end.y - 0.04, Look.INK, {"line": 0.0, "edges": 0, "shadow": false})     # the hole
	_open_roof(box, s.y)
	Sound.play("thing_lands_tile", mid)
	noise.emit(_below(mid), M.HEAR_CRASH)


## Takes the strip out of the solid ground. The boxes under it, a wire's end among them, are switched off and stand again as what is left.
func _open_roof(strip: Rect2i, y: float) -> void:
	for cs: Node in _ground.get_children():
		if not cs is CollisionShape3D or cs.disabled or not cs.shape is BoxShape3D:
			continue
		var a: Vector3 = cs.position - cs.shape.size * 0.5
		var b: Vector3 = cs.position + cs.shape.size * 0.5
		var cut := Rect2(strip).intersection(Rect2(a.x, a.z, b.x - a.x, b.z - a.z))
		if absf(b.y - y) > 0.1 or not cut.has_area():
			continue
		cs.disabled = true
		_off.append(cs)
		var p := cut.position
		var e := cut.end
		_solid(a, Vector3(b.x, b.y, p.y))
		_solid(Vector3(a.x, a.y, e.y), b)
		_solid(Vector3(a.x, a.y, p.y), Vector3(p.x, b.y, e.y))
		_solid(Vector3(e.x, a.y, p.y), Vector3(b.x, b.y, e.y))
	for z in range(strip.position.y, strip.end.y):
		for x in range(strip.position.x, strip.end.x):
			_floor(Vector2i(x, z), strip, y)


## Under one tile of a broken strip: a steep chute to the lane beside it, or a pit where the roof goes on all round.
func _floor(t: Vector2i, strip: Rect2i, y: float) -> void:
	var i := town.idx(t.x, t.y)
	var low := float(town.ground[i])
	var out := Vector2i.ZERO
	var deep := y - 3.0
	for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.UP]:
		var n := t + d
		if strip.has_point(n) or not town.inside(n.x, n.y):
			continue
		var j := town.idx(n.x, n.y)
		if town.standable(j) and town.top[j] <= deep:           # never toward the sea: a roof knocks down and does not kill
			deep = town.top[j]
			out = d
	if out == Vector2i.ZERO:
		_solid(Vector3(t.x, low - 0.5, t.y), Vector3(t.x + 1, maxf(y - PIT, low), t.y + 1))
		return
	var shape := ConvexPolygonShape3D.new()    # 63 degrees: too steep to stand on or walk up
	var points := PackedVector3Array()
	var mid := Vector3(t.x + 0.5, 0, t.y + 0.5)
	var o := Vector3(out.x, 0, out.y) * 0.5
	var side := Vector3(out.y, 0, out.x) * 0.5
	for s: float in [-1.0, 1.0]:
		for p: Vector3 in [mid - o + Vector3.UP * (y - 1.0), mid + o + Vector3.UP * (y - 3.0), mid - o + Vector3.UP * low, mid + o + Vector3.UP * low]:
			points.append(p + side * s)
	shape.points = points
	_shape(shape, Vector3.ZERO)


func _solid(a: Vector3, b: Vector3) -> void:
	if b.x - a.x < 0.01 or b.z - a.z < 0.01 or b.y - a.y < 0.01:
		return
	var shape := BoxShape3D.new()
	shape.size = b - a
	_shape(shape, (a + b) * 0.5)


func _shape(shape: Shape3D, at: Vector3) -> void:
	var cs := CollisionShape3D.new()
	cs.shape = shape
	cs.position = at
	_ground.add_child(cs)
	_made.append(cs)


## Every broken strip whole again. After a new day the old town is already gone.
func _mend() -> void:
	for n: Variant in _made:
		if is_instance_valid(n):
			n.free()
	for cs: Variant in _off:
		if is_instance_valid(cs):
			cs.disabled = false
	for s in strips:
		if is_instance_valid(s.piece):
			s.piece.visible = true
			s.piece.position = Vector3(s.box.position.x, s.y, s.box.position.y)
	_made.clear()
	_off.clear()


# ---------- wet tin ----------

func _wet_tin() -> void:
	for z in town.d:
		var x := 0
		while x < town.w:
			var from := x
			while x < town.w and town.block_name(town.idx(x, z)) == "tin" and town.top[town.idx(x, z)] == town.top[town.idx(from, z)]:
				x += 1
			if x == from:
				x += 1
				continue
			wet.append(Rect2i(from, z, x - from, 1))
			var water := Kit.puddle(x - from, 1, from + z)
			water.position = Vector3(from, town.top[town.idx(from, z)], z)
			add_child(water)


# ---------- wires ----------

func _add_wire(box: Rect2i, th: Dictionary, piece: Node3D, live: bool) -> void:
	var along_x := box.size.x >= box.size.y
	var w := {"box": box, "y": float(th.y), "along_x": along_x, "type": th.type, "run": 0.0, "piece": piece, "live": live, "clock": 0.0, "bit": false, "bolts": []}
	if live:
		if piece != null:
			Kit.set_live(piece, false)         # a death in the middle of a burst left its sparks on
		for end: Vector2i in [box.position, box.end - Vector2i.ONE]:
			var f := Flat.new(true)            # a coral bolt over each post: this wire is live
			f.colour = Look.INK
			f.poly(_bolt(1.25))
			f.colour = Look.CORAL
			f.poly(_bolt(1.0))
			var sign := f.sign(self)
			sign.position = Vector3(end.x + 0.5, th.y + 1.6, end.y + 0.5)
			w.bolts.append(sign)
	wires.append(w)


static func _bolt(s: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p: Vector2 in [Vector2(0.12, 0.5), Vector2(-0.24, -0.06), Vector2(-0.02, -0.06), Vector2(-0.12, -0.5), Vector2(0.24, 0.08), Vector2(0.02, 0.08)]:
		out.append(p * s)
	return out


func sparking(w: Dictionary) -> bool:
	return w.live and w.clock >= SAFE


func _wire(w: Dictionary, dt: float) -> void:
	var on := _on_wire(w)
	if w.live:
		var was := sparking(w)
		w.clock = fmod(w.clock + dt, SAFE + SPARKS)
		var now := sparking(w)
		for b: Node3D in w.bolts:              # it grows through the safe time and is full as the sparks start
			b.scale = Vector3.ONE * (1.3 if now else 0.5 + 0.5 * w.clock / SAFE)
		if now != was:
			w.bit = false
			if w.piece != null:
				Kit.set_live(w.piece, now)
			if now:
				Sound.play("hiss", Vector3(w.box.position.x + w.box.size.x * 0.5, w.y, w.box.position.y + w.box.size.y * 0.5))
		if now and on and not w.bit:           # one heart for one burst
			w.bit = true
			hurt.emit("wire")
	w.run = w.run + dt if on and not cat.sneak and _pace() > RUNNING else 0.0
	if w.run >= SHAKE:
		w.run = 0.0
		var side: float = cat.position.z - w.box.position.y - 0.5 if w.along_x else cat.position.x - w.box.position.x - 0.5
		var to := signf(side) if absf(side) > 0.02 else 1.0
		_throw(Vector2(0, to) if w.along_x else Vector2(to, 0), SHAKE_OFF, SHAKE_HOP, w.type)


## On the wire itself, between the two tops that hold it. A rail lies on its tiles from end to end.
func _on_wire(w: Dictionary) -> bool:
	if not cat.is_on_floor() or absf(cat.position.y - w.y) > 0.3 or not _over(w.box):
		return false
	var i := town.idx(int(cat.position.x), int(cat.position.z))
	return town.top[i] < w.y - 0.5
