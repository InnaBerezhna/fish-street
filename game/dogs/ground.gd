extends "res://levels/nav.gd"
## The town's graph with a dog's steps only: lanes and stairs, no jumps. search() and path() are the kit's.
## The kit's own edges also hold every jump of a cat and take about 1.5 s to build, too long for each morning.


func _edges_from(a: int) -> void:
	if n_class[a] != 0:
		return
	var x := n_cell[a] % town.w
	var z := n_cell[a] / town.w
	for dz in range(-1, 2):
		for dx in range(-1, 2):
			var b := _dog_node(x + dx, z + dz)
			if b < 0 or b == a:
				continue
			var rise := absi(n_y[b] - n_y[a])
			if dx != 0 and dz != 0:                    # a dog is wide: it cuts a corner only over open lane
				var p := _dog_node(x + dx, z)
				var q := _dog_node(x, z + dz)
				if rise != 0 or p < 0 or q < 0 or n_y[p] != n_y[a] or n_y[q] != n_y[a]:
					continue
			elif rise == 1:
				var sa := town.stair_dir[n_cell[a]]
				var sb := town.stair_dir[n_cell[b]]
				if not ((sa > 0 and (sa <= 2) == (dz != 0)) or (sb > 0 and (sb <= 2) == (dz != 0))):
					continue
			elif rise > 1:
				continue
			adj[a].append_array(PackedInt32Array([b, 1414 if dx != 0 and dz != 0 else 1000, WALK]))


func _dog_node(x: int, z: int) -> int:
	if not town.inside(x, z):
		return -1
	var b := base[town.idx(x, z)]
	return b if b >= 0 and n_class[b] == 0 else -1


func point(a: int) -> Vector3:
	return Vector3(n_cell[a] % town.w + 0.5, n_y[a], n_cell[a] / town.w + 0.5)


## The points a dog walks from one place to another: straight when open lane lies between, else tile by tile.
## A place no dog can reach gives the way to the nearest tile one can.
func way(from: Vector3, to: Vector3) -> PackedVector3Array:
	return PackedVector3Array([to]) if _open(from, to) else way_tiles(from, to)


## The tile a dog at this place walks from, or -1.
func _start(from: Vector3) -> int:
	var start := -1
	for dz in range(-2, 3):
		for dx in range(-2, 3):
			var b := _dog_node(floori(from.x) + dx, floori(from.z) + dz)
			if b >= 0 and (start < 0 or point(b).distance_squared_to(from) < point(start).distance_squared_to(from)):
				start = b
	return start


## How many tiles of road lie between one place, or the lane nearest to it, and each of these. INF where no road joins them.
func gaps(to: Vector3, places: Array) -> Array:
	var goal := -1
	for a in n:
		if n_class[a] == 0 and (goal < 0 or point(a).distance_squared_to(to) < point(goal).distance_squared_to(to)):
			goal = a
	var dist: PackedInt32Array = search([goal]).dist
	return places.map(func(p: Vector3) -> float:
		var a := _start(p)
		return dist[a] / 1000.0 if a >= 0 and dist[a] >= 0 else INF)


func way_tiles(from: Vector3, to: Vector3) -> PackedVector3Array:
	var start := _start(from)
	if start < 0:
		return PackedVector3Array()
	var s := search([start])
	var goal := start
	for a in n:
		if s.dist[a] >= 0 and point(a).distance_squared_to(to) < point(goal).distance_squared_to(to):
			goal = a
	var out := PackedVector3Array()
	for a: int in path(s.prev, goal):
		out.append(point(a))
	if out.size() > 1:
		out.remove_at(0)                               # the tile it stands on: going to its middle first would be a step back
	return out


## Where a dog stands after `far` tiles of its way to a place, or as soon as it is `near` it. For the fight's geo.way.
func along(from: Vector3, to: Vector3, far: float, near: float) -> Vector3:
	var at := from
	for p: Vector3 in way_tiles(from, to):
		far -= at.distance_to(p)
		if far < 0.0 or Vector2(at.x - to.x, at.z - to.z).length() <= near:
			break
		at = p
	return at


## Level lane all the way, half a dog wide on both sides and past the end?
func _open(from: Vector3, to: Vector3) -> bool:
	var a := _dog_node(floori(from.x), floori(from.z))
	var d := Vector2(to.x - from.x, to.z - from.z)
	if a < 0 or absf(to.y - n_y[a]) > 0.5:
		return false
	var u := d.normalized()
	var side := u.orthogonal() * 0.45
	for k in ceili((d.length() + 0.45) / 0.25) + 1:
		var p := Vector2(from.x, from.z) + u * minf(k * 0.25, d.length() + 0.45)
		for q: Vector2 in [p, p + side, p - side]:
			var b := _dog_node(floori(q.x), floori(q.y))
			if b < 0 or n_y[b] != n_y[a]:
				return false
	return true
