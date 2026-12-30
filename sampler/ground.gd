extends RefCounted
## Where Tux can walk and where things can stand, read from the level data: the town kit draws and answers neither.

const TownScript := preload("res://levels/town.gd")

var town: TownScript


func tall(t: Vector2i) -> bool:
	return town.inside(t.x, t.y) and town.top[town.idx(t.x, t.y)] > town.ground[town.idx(t.x, t.y)]


func walkable(t: Vector2i) -> bool:
	if not town.inside(t.x, t.y) or tall(t):
		return false
	return not town.cell[town.idx(t.x, t.y)] in [TownScript.VOID, TownScript.SEA, TownScript.CLIFF]


## The height underfoot, with stairs as a slope.
func stand(x: float, z: float) -> Vector3:
	var i := town.idx(int(x), int(z))
	var y := float(town.ground[i])
	if town.cell[i] == TownScript.STAIRS:
		var u := [0.0, 1.0 - fposmod(z, 1.0), fposmod(z, 1.0), fposmod(x, 1.0), 1.0 - fposmod(x, 1.0)][town.stair_dir[i]] as float
		y += u - 1.0
	return Vector3(x, y, z)


## The lane tile near the middle of the place with the most open ground round it.
func start() -> Vector2i:
	var best := Vector2i.ZERO
	var score := -1e9
	for z in town.d:
		for x in town.w:
			var t := Vector2i(x, z)
			if not walkable(t) or town.cell[town.idx(x, z)] != TownScript.LANE:
				continue
			if hidden(t):
				continue
			var room := 0
			for dx in range(-4, 5):
				for dz in range(-1, 3):
					room += 1 if walkable(t + Vector2i(dx, dz)) else 0
			var built := 0                       # a street with a town behind it, not the last lane before the sky
			for dz in range(2, 10):
				built += 1 if tall(t + Vector2i(0, -dz)) else 0
			var s := room + built * 2.0 - Vector2(t).distance_to(Vector2(town.w, town.d) * 0.5) * 0.4 + (6.0 if tall(t + Vector2i(0, -2)) else 0.0)
			if s > score:
				score = s
				best = t
	return best


## True when something south of the tile stands tall enough to hide a cat from the camera, which looks down
## about half a tile for every tile.
func hidden(t: Vector2i) -> bool:
	var floor_y := town.ground[town.idx(t.x, t.y)]
	for dz in range(1, 9):
		for dx in range(-1, 2):
			var q := t + Vector2i(dx, dz)
			if town.inside(q.x, q.y) and town.top[town.idx(q.x, q.y)] - floor_y > (dz - 0.5) * 0.52:
				return true
	return false


## Every tile Tux can walk to from `from`, nearest first.
func reach(from: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = [from]
	var seen := {from: true}
	var head := 0
	while head < out.size() and out.size() < 120:
		var t := out[head]
		head += 1
		for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var q := t + d
			if not seen.has(q) and walkable(q) and absi(town.ground[town.idx(q.x, q.y)] - town.ground[town.idx(t.x, t.y)]) <= 1:
				seen[q] = true
				out.append(q)
	return out


## The nearest tile of `list` at least `gap` tiles from every tile already taken.
func take(list: Array[Vector2i], used: Array[Vector2i], gap: float) -> Vector2i:
	for t: Vector2i in list:
		if used.all(func(u: Vector2i) -> bool: return Vector2(t).distance_to(u) >= gap):
			used.append(t)
			return t
	return list[list.size() - 1]
