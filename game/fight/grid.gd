extends RefCounted
## The tiles of a fight: where the cat in hand may go this turn, and where each dog bites on its side.
## What is drawn and what the dogs do both come from here, so a tile that is not coral is safe, always.
## A set of tiles is a Dictionary: {Vector2i(x, z): the height of the floor there}.

const M := preload("res://levels/metrics.gd")
const Collide := preload("res://levels/collide/collide.gd")
const LANE := 0.8           # half as wide as a charge: a tile whose middle is this near the line is on it
const SAME := 1.1           # a cat within this of a tile's floor stands on that tile


static func tile(at: Vector3) -> Vector2i:
	return Vector2i(floori(at.x), floori(at.z))


static func middle(t: Vector2i, y: float) -> Vector3:
	return Vector3(t.x + 0.5, y, t.y + 0.5)


static func on(tiles: Dictionary, at: Vector3) -> bool:
	var t := tile(at)
	return tiles.has(t) and absf(at.y - float(tiles[t])) < SAME


## The tiles within `far` steps of a place, along a graph of what this cat can walk, climb and jump (game/cats/cats.gd).
static func reach(graph: AStar3D, from: Vector3, far: float) -> Dictionary:
	var out := {tile(from): from.y}
	var first := graph.get_closest_point(from)
	if first < 0:
		return out
	var steps := {first: 0.0}
	var open: Array = [first]
	while not open.is_empty():
		var a: int = open.pop_front()
		var p := graph.get_point_position(a)
		for b: int in graph.get_point_connections(a):
			var q := graph.get_point_position(b)
			var s: float = steps[a] + Vector2(q.x - p.x, q.z - p.z).length()
			if s > far + 0.01 or graph.is_point_disabled(b) or s >= float(steps.get(b, INF)):
				continue
			steps[b] = s
			open.append(b)
	for a: int in steps:
		var p := graph.get_point_position(a)
		var t := tile(p)
		if not out.has(t) or absf(p.y - from.y) < absf(float(out[t]) - from.y):      # one floor to a tile: the one nearest his own height
			out[t] = p.y
	return out


## The three tiles by three round a place, with the floor or the roof nearest its height: where a leader comes down.
static func patch(town: Object, at: Vector3) -> Dictionary:
	var out := {}
	for x in range(-1, 2):
		for z in range(-1, 2):
			var t := tile(at) + Vector2i(x, z)
			var y: float = Collide.height_at(town, t.x + 0.5, t.y + 0.5, at.y + 1.0)
			if not is_nan(y) and absf(y - at.y) < 1.5:
				out[t] = y
	return out


## All round a dog: the lanes it can run in `far` steps, and the low tops beside them, up to `up` over its feet.
static func ring(ground: RefCounted, town: Object, from: Vector3, far: float, up: float) -> Dictionary:
	var out := {}
	var first: int = ground._start(from)
	if first < 0:
		return out
	var steps := {first: 0.0}
	var open: Array = [first]
	while not open.is_empty():
		var a: int = open.pop_front()
		var e: PackedInt32Array = ground.adj[a]
		for k in range(0, e.size(), 3):
			var s: float = steps[a] + e[k + 1] / 1000.0
			if s > far + 0.01 or s >= float(steps.get(e[k], INF)):
				continue
			steps[e[k]] = s
			open.append(e[k])
	for a: int in steps:
		var p: Vector3 = ground.point(a)
		out[tile(p)] = p.y
	for a: int in steps:
		if steps[a] > far - 1.0:
			continue
		var p: Vector3 = ground.point(a)
		for side: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var t := tile(p) + side
			if out.has(t):
				continue
			var y: float = Collide.height_at(town, t.x + 0.5, t.y + 0.5, p.y + up)
			if not is_nan(y) and y > p.y + 0.5:
				out[t] = y
	return out


## The line of a charge: `far` tiles from the dog, as far as what stops it. `up`: how high it bites.
static func line(town: Object, from: Vector3, dir: Vector3, far: float, up: float) -> Dictionary:
	var out := {}
	var end := from + dir * far
	for x in range(floori(minf(from.x, end.x) - 1.0), floori(maxf(from.x, end.x) + 1.0) + 1):
		for z in range(floori(minf(from.z, end.z) - 1.0), floori(maxf(from.z, end.z) + 1.0) + 1):
			var d := Vector3(x + 0.5 - from.x, 0, z + 0.5 - from.z)
			var along := d.dot(dir)
			if along < -0.3 or along > far + 0.3 or (d - dir * along).length() > LANE:
				continue
			var y: float = Collide.height_at(town, x + 0.5, z + 0.5, from.y + up)
			if not is_nan(y):
				out[Vector2i(x, z)] = y
	return out
