extends RefCounted
## The marks the game draws on the town itself: what a dog sees, what it will do, the cat's reach, the ring
## under the cat, a dog's learned round and the three faded numbers at the edge of town.
##     const Marks := preload("res://look/marks/marks.gd")
##     var fan := Marks.sight(dog_body, Marks.arc(7.0, 1.1))      # a child of the dog, so it turns with it
##     Marks.sight(dog_body, clipped_points, fan)                  # the same node, filled again
## Marigold is what a dog sees. Coral is danger and nothing else, and always has teeth or an arrow as well.
## Teal is the cat's own side. Every mark is one flat colour: see-through inside, a solid rim, no dots.
## Shapes point along +x, the way an animal's nose points at heading 0; turn the node to aim them.

const Look := preload("res://look/look.gd")
const Flat := preload("res://look/marks/flat.gd")

const PAW := 0.22             # the width of one mark of a round, in metres: a paw
const RIM := 0.07             # the width of a solid rim
const SEE := 0.24             # how solid the inside of a sight fan is
const FADED := 0.34           # how solid a faded number is


## The far edge of a fan `reach` metres long and `spread` radians wide, to hand to sight(). A game that cuts
## the fan at walls makes its own row of points instead.
static func arc(reach: float, spread: float, n := 24) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in n + 1:
		out.append(Vector2.from_angle(lerpf(-spread * 0.5, spread * 0.5, float(i) / n)) * reach)
	return out


static func _put(f: Flat, parent: Node3D, tint: Color, layer: int, into: MeshInstance3D) -> MeshInstance3D:
	if into == null:
		return f.ground(parent, tint, 0.04 + layer * 0.004, layer)
	f.mesh(into.mesh)
	into.material_override = Flat.mat(tint, layer)
	return into


static func _teeth(f: Flat, radius: float, count: int, long: float) -> void:
	for i in count:
		var a := TAU * i / count
		var half := 0.5 * TAU / count * 0.55
		f.tri(Vector2.from_angle(a - half) * radius, Vector2.from_angle(a + half) * radius, Vector2.from_angle(a) * (radius - long))


## What a dog sees: a see-through marigold fan with a solid rim. The player stays out of it, or walks into it
## on purpose. `points` is the far edge, from arc() or cut at walls.
static func sight(parent: Node3D, points: PackedVector2Array, into: MeshInstance3D = null) -> MeshInstance3D:
	var f := Flat.new()
	f.colour = Color(1, 1, 1, SEE)
	f.fan(points)
	f.colour = Color.WHITE
	var rim := PackedVector2Array([Vector2.ZERO])
	rim.append_array(points)
	f.path(rim, RIM, true)
	return _put(f, parent, Look.MARIGOLD, 0, into)


## The way a cat will fly: a teal band through the air from `from` to `to`, `over` tiles higher in the middle, with an arrow at its end. In the world:
## the node stays at the origin. The player sees where the move goes before it is made.
static func flight(parent: Node3D, from: Vector3, to: Vector3, over: float, into: MeshInstance3D = null) -> MeshInstance3D:
	var f := Flat.new()
	var a := Vector2(from.x, -from.z)
	var b := Vector2(to.x, -to.z)
	var n := (b - a).orthogonal().normalized()
	var last := a
	var low := from.y
	for i in range(1, 25):
		var u := i / 24.0
		var p := a.lerp(b, u)
		var high := lerpf(from.y, to.y, u) + over * 4.0 * u * (1.0 - u)
		var wide := 0.15 if i < 21 else 0.42 * (24 - i) / 3.0      # the last of it is the arrow's head
		var was := 0.15 if i < 21 else 0.42 * (25 - i) / 3.0
		f.slope(last - n * was, last + n * was, low, p + n * wide, p - n * wide, high)
		last = p
		low = high
	return _put(f, parent, Look.TEAL, 3, into)


## How far the cat can walk this turn: one thin teal ring. The player plans the turn inside it.
static func reach(parent: Node3D, radius := 6.0, into: MeshInstance3D = null) -> MeshInstance3D:
	var f := Flat.new()
	f.ring(Vector2.ZERO, radius - RIM * 0.5, radius + RIM * 0.5, 0.0, TAU, 96)
	return _put(f, parent, Look.TEAL, 1, into)


## The tiles of a fight, `cells` {Vector2i(x, z): height}: teal where the cat in hand may end the turn, coral where a dog bites.
## Each tile is a flat square with a gap round it, and a solid rim runs where the set ends. Teeth stand on the coral rim, so
## the two can be told apart without the colour. The node stays at the world's origin.
static func tiles(parent: Node3D, cells: Dictionary, safe: bool, into: MeshInstance3D = null) -> MeshInstance3D:
	var f := Flat.new()
	for t: Vector2i in cells:
		f.height = cells[t]
		var c := Vector2(t.x + 0.5, -t.y - 0.5)
		f.colour = Color(1, 1, 1, 0.36 if safe else 0.42)
		f.quad(c + Vector2(-0.45, -0.45), c + Vector2(0.45, -0.45), c + Vector2(0.45, 0.45), c + Vector2(-0.45, 0.45))
		f.colour = Color.WHITE
		for side: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			if cells.has(t + side) and absf(float(cells[t + side]) - f.height) < 0.6:
				continue
			var out := Vector2(side.x, -side.y)
			var along := out.orthogonal() * 0.47
			f.line(c + out * 0.46 - along, c + out * 0.46 + along, RIM)
			if not safe:
				f.tri(c + out * 0.46 - along * 0.45, c + out * 0.46 + along * 0.45, c + out * 0.2)
	return _put(f, parent, Look.TEAL if safe else Look.CORAL, 1 if safe else 2, into)


## The ring under the active cat. Teal and whole while the spot is safe. Coral with teeth pointing in while
## ending the turn here would cost a heart. The player moves until the teeth are gone, or stays and pays.
static func stand(parent: Node3D, safe := true, radius := 0.8, into: MeshInstance3D = null) -> MeshInstance3D:
	var f := Flat.new()
	f.ring(Vector2.ZERO, radius - 0.1, radius, 0.0, TAU, 48)
	if not safe:
		_teeth(f, radius - 0.08, 8, radius * 0.42)
	return _put(f, parent, Look.TEAL if safe else Look.CORAL, 3, into)


## The soft side of a dog, behind it (the nose points along +x): a teal wedge with a solid rim. A Claw from in there is not answered and is worth
## 1 more. The player walks a cat into it, or has another cat turn the dog round.
static func back(parent: Node3D, radius := 1.7, into: MeshInstance3D = null) -> MeshInstance3D:
	var f := Flat.new()
	var far := PackedVector2Array()
	for i in 17:
		far.append(Vector2.from_angle(lerpf(deg_to_rad(112), deg_to_rad(248), i / 16.0)) * radius)
	f.colour = Color(1, 1, 1, 0.3)
	f.fan(far)
	f.colour = Color.WHITE
	var rim := PackedVector2Array([Vector2.ZERO])
	rim.append_array(far)
	f.path(rim, RIM, true)
	return _put(f, parent, Look.TEAL, 2, into)


## The ring on the dog the cat would land on: teal, with four marks pointing in. The player steers the fall by it.
static func landing(parent: Node3D, radius := 0.9, into: MeshInstance3D = null) -> MeshInstance3D:
	var f := Flat.new()
	f.ring(Vector2.ZERO, radius - 0.08, radius, 0.0, TAU, 48)
	for i in 4:
		var d := Vector2.from_angle(TAU * i / 4.0 + PI * 0.25)
		f.line(d * (radius - 0.04), d * (radius + 0.3), 0.1)
	return _put(f, parent, Look.TEAL, 3, into)


## Where a dog's bite will reach on its side: a coral ring with teeth, see-through inside. The player ends the
## turn outside it, or higher than the dog can reach.
static func bite(parent: Node3D, radius: float, into: MeshInstance3D = null) -> MeshInstance3D:
	var f := Flat.new()
	f.colour = Color(1, 1, 1, 0.16)
	f.disc(Vector2.ZERO, radius, 48)
	f.colour = Color.WHITE
	f.ring(Vector2.ZERO, radius - RIM, radius, 0.0, TAU, 64)
	_teeth(f, radius - RIM * 0.5, maxi(8, int(radius * 6.0)), 0.34)
	return _put(f, parent, Look.CORAL, 2, into)


## The line a dog will charge along: a coral arrow, see-through with a solid rim and a solid head. The player
## steps off it, or puts a wall or another dog on it.
static func charge(parent: Node3D, length: float, wide := 1.0, into: MeshInstance3D = null) -> MeshInstance3D:
	var f := Flat.new()
	var h := wide * 0.5
	var neck := length - wide * 1.1
	f.colour = Color(1, 1, 1, 0.2)
	f.quad(Vector2(0, -h), Vector2(neck, -h), Vector2(neck, h), Vector2(0, h))
	f.colour = Color.WHITE
	f.path(PackedVector2Array([Vector2(neck, -h), Vector2(0, -h), Vector2(0, h), Vector2(neck, h)]), RIM)
	f.tri(Vector2(neck, -h * 1.9), Vector2(length, 0), Vector2(neck, h * 1.9))
	return _put(f, parent, Look.CORAL, 2, into)


## A dog's learned round: one round mark the size of a paw every `step` metres along the way it walks, cream
## with an ink rim. With `pack` true the marks are coral diamonds: where the pack walks once the fish is taken.
## The player reads the round to time a crossing. `path` is in the world: the marks climb steps with it.
static func round_marks(parent: Node3D, path: PackedVector3Array, pack := false, step := 0.9) -> MeshInstance3D:
	var f := Flat.new()
	var left := 0.0
	for i in path.size() - 1:
		var a := path[i]
		var b := path[i + 1]
		var long := Vector2(a.x, a.z).distance_to(Vector2(b.x, b.z))
		while left <= long:
			var p := a.lerp(b, left / maxf(long, 0.001))
			f.height = p.y
			_mark(f, Vector2(p.x, -p.z), pack)
			left += step
		left -= long
	return _put(f, parent, Color.WHITE, 1, null)


static func _mark(f: Flat, c: Vector2, pack: bool) -> void:
	var r := PAW * 0.5
	if pack:
		for pair: Array in [[r + 0.07, Look.INK], [r + 0.02, Look.CORAL]]:
			var k: float = pair[0]
			f.colour = pair[1]
			f.quad(c + Vector2(k, 0), c + Vector2(0, k), c + Vector2(-k, 0), c + Vector2(0, -k))
	else:
		f.colour = Look.INK
		f.disc(c, r + 0.04, 16)
		f.colour = Look.PAPER
		f.disc(c, r, 16)


## Where Tux died: a coral cross with an ink rim. The player does not stand there again without a plan.
static func death(parent: Node3D, wide := 0.9) -> MeshInstance3D:
	var f := Flat.new()
	var h := wide * 0.5
	for pair: Array in [[0.3, Look.INK], [0.18, Look.CORAL]]:
		f.colour = pair[1]
		f.line(Vector2(-h, -h), Vector2(h, h), pair[0])
		f.line(Vector2(-h, h), Vector2(h, -h), pair[0])
	return _put(f, parent, Color.WHITE, 2, null)


## One of the three numbers at the edge of town (the road 20, the wall 9, the shutter 7). Faded, it is a see-through
## cream number with a thin ink line. Lit, it is marigold with an ink line and a teal block: the month's mark, shown by the old cat.
## The player measures the build against it from the first morning. `cap` is the height of a digit in metres.
static func way_number(parent: Node3D, value: int, lit := false, cap := 2.2) -> Node3D:
	var n := Node3D.new()
	parent.add_child(n)
	if lit:
		Flat.text(n, str(value), cap, Look.TEAL, Vector2(cap * 0.07, -cap * 0.07), Look.TEAL, 1)
		Flat.text(n, str(value), cap, Look.MARIGOLD, Vector2.ZERO, Look.INK, 2)
	else:
		Flat.text(n, str(value), cap, Color(Look.PAPER, 0.8), Vector2.ZERO, Color(Look.INK, 0.55), 1)
	return n
