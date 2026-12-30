extends RefCounted
## Looking ahead. The game owns the physics, so the look layer asks "what is along this line?" through one
## function, a ray: ray.call(from, to) returns {} or { "position": Vector3, "normal": Vector3 }.
## Three rays are provided here:
##   Probe.physics(node)      asks Godot's physics world (for games that use colliders)
##   Probe.boxes(list)        asks a plain list of AABB boxes (for games that keep their own boxes, like the kit's "solids")
##   Probe.flat(height)       an endless floor at one height (for tests and simple scenes)

const STEP := 1.0 / 30.0


static func physics(node: Node3D, mask := 0xFFFFFFFF, exclude: Array[RID] = []) -> Callable:
	return func(from: Vector3, to: Vector3) -> Dictionary:
		if not node.is_inside_tree():
			return {}
		var q := PhysicsRayQueryParameters3D.create(from, to, mask, exclude)
		return node.get_world_3d().direct_space_state.intersect_ray(q)


static func boxes(list: Array) -> Callable:
	return func(from: Vector3, to: Vector3) -> Dictionary:
		var best := 2.0
		var normal := Vector3.UP
		var d := to - from
		for b: AABB in list:
			var t0 := 0.0
			var t1 := 1.0
			var n := Vector3.ZERO
			var ok := true
			for axis in 3:
				var lo: float = b.position[axis]
				var hi: float = lo + b.size[axis]
				if absf(d[axis]) < 0.000001:
					if from[axis] < lo or from[axis] > hi:
						ok = false
						break
					continue
				var a: float = (lo - from[axis]) / d[axis]
				var c: float = (hi - from[axis]) / d[axis]
				var enter := minf(a, c)
				if enter > t0:
					t0 = enter
					n = Vector3.ZERO
					n[axis] = -signf(d[axis])
				t1 = minf(t1, maxf(a, c))
				if t0 > t1:
					ok = false
					break
			if ok and t0 < best and n != Vector3.ZERO:
				best = t0
				normal = n
		if best > 1.0:
			return {}
		return {"position": from + d * best, "normal": normal}


static func flat(height := 0.0) -> Callable:
	return func(from: Vector3, to: Vector3) -> Dictionary:
		if from.y < height or to.y > height:
			return {}
		var t := (from.y - height) / maxf(from.y - to.y, 0.000001)
		return {"position": from.lerp(to, t), "normal": Vector3.UP}


## Follows a falling body's arc ahead with short rays. Returns { time, speed, point } for a floor,
## { wall, time, point } if the arc meets a wall first, or {} if nothing is met within `horizon` seconds.
static func landing(ray: Callable, feet: Vector3, velocity: Vector3, gravity: float, horizon := 0.8) -> Dictionary:
	var from := feet + Vector3.UP * 0.05
	var vel := velocity
	var t := 0.0
	while t < horizon:
		var to := from + vel * STEP + Vector3.DOWN * (0.5 * gravity * STEP * STEP)
		var hit: Dictionary = ray.call(from, to)
		if not hit.is_empty():
			var normal: Vector3 = hit["normal"]
			var point: Vector3 = hit["position"]
			var part := STEP * from.distance_to(point) / maxf(from.distance_to(to), 0.000001)
			if normal.y < 0.7:
				return {"wall": true, "time": t + part, "point": point}
			return {"time": t + part, "speed": gravity * part - vel.y, "point": point}
		from = to
		vel.y -= gravity * STEP
		t += STEP
	return {}
