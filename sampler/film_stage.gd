extends "res://cutscene/demo/stage.gd"
## The cut-scene's stage on the dressed town. It runs the demo stage's own build(), so whatever the scene's owner
## adds to it stays, and replaces only two steps: the plain boxes are not drawn, and in their place stand the town
## kit on the live level data and the stack kit's crates and barrels. Use it where Stage and DemoWorld were used:
##     const FilmStage := preload("res://sampler/film_stage.gd")
##     var stage := FilmStage.new(); vp.add_child(stage); stage.build()
##     var world := FilmStage.Live.new(); world.stage = stage     # then director.play(scene, month, world)

const Dress := preload("res://look/town/dress.gd")
const Levels := preload("res://levels/loader.gd")
const Stack := preload("res://look/stack/stack.gd")
const PLACES: Array[String] = ["road_end", "laundry", "fish_market", "harbour_square", "hill_wall"]
## Spots are the demo stage's numbers unless a "mark" in the level data has the name (hyphens for underscores).
const DATA_NAMES := {"roof": "open"}
const OWN := {"tin": Vector3(85.7, 12, 8.8)}      # further from Tux than the data's, who overlapped it

var live: Object                    # the town from the live level data
var fallbacks := {}                 # spots the level data did not give, for the map helpers


## demo_world, reading the spots from here.
class Live:
	extends "res://cutscene/demo/demo_world.gd"

	func mark(n: String) -> Variant:
		return stage.call("spot", n)

	# A number stays for the whole film; the leader's own must not hang in the sky of a shot at the other end of town.
	func number(key: String, at: Vector3, value: int, pale: float, shown: float) -> void:
		var near: bool = not stage.actors.has(key) or at.distance_to(stage.get_viewport().get_camera_3d().global_position) < 40.0
		super(key, at, value, pale, shown if near else 0.0)


func _box(_b: Dictionary) -> void:
	pass                             # the town kit draws the town, below


func spot(n: String) -> Variant:
	if OWN.has(n):
		return OWN[n]
	var named: String = DATA_NAMES.get(n, n.replace("_", "-"))
	for th: Dictionary in live.things:
		if th.type == "mark" and th.get("tag", "") == named:
			var x := int(th.x)
			var z := int(th.z)
			# the data puts the hollow in a notch of the porch, which walls the old cat off from the camera: a step out
			return Vector3(x + 0.5, float(live.top[live.idx(x, z)]), z + (1.9 if n == "hollow" else 0.6))
	if not MARKS.has(n):
		return null
	fallbacks[n] = true
	return MARKS[n]


## The demo stage calls this where its own extras go: here the live town is dressed, then the worn hollow and the
## fish tin, which the level data only names.
func _things() -> void:
	var plan: Object = load("res://levels/town.gd").new()
	plan.load_places(PLACES)
	# The road out of town steps up 1 m just east of where Tux dies (x 11, z 14..17). From the camera's side the step
	# hides him lying there, so the film's town is level at that spot. The game's town keeps the step.
	for z in range(14, 18):
		var i: int = plan.idx(11, z)
		plan.ground[i] = 6
		plan.top[i] = 6
	var made := Dress.dress(plan, 1, {"skip": ["crate", "barrel"]})
	add_child(made["node"])
	live = made["town"]
	for k: MeshInstance3D in (made["node"] as Node).find_child("Kerb", true, false).get_children():
		var at: AABB = k.transform * k.get_aabb()
		if absf(at.position.z - 17.35) < 0.1 and at.end.x > 9.0 and at.position.x < 1.0:     # the sea kerb hid the kitten once it shrank (beat 3)
			k.scale.x = 7.0
			k.position.x = 3.5
	for b: Dictionary in Levels.boxes(live):
		if not b.thin and b.what != "sea":
			solids.append(AABB(Vector3(b.x0, b.y0, b.z0), Vector3(b.x1 - b.x0, b.y1 - b.y0, b.z1 - b.z0)))
	for s: Dictionary in made["skipped"]:
		if (s["at"] as Vector3).distance_to(spot("hollow")) > 5.0:       # a crate there stands between the camera and the old cat
			_stack(s)
	var hollow: Vector3 = spot("hollow")
	Look.cyl(self, Vector3(1.9, 0.02, 1.25), hollow + Vector3(0, 0.005, 0), Look.STONE.darkened(0.1), {"line": 0.0, "edges": 0, "shadow": false})
	Look.cyl(self, Vector3(1.45, 0.02, 0.9), hollow + Vector3(0, 0.012, 0.03), Look.STONE.darkened(0.2), {"line": 0.0, "edges": 0, "shadow": false})
	var tin := Node3D.new()
	tin.name = "Tin"
	tin.position = spot("tin")
	add_child(tin)
	Look.cyl(tin, Vector3(0.78, 0.5, 0.78), Vector3(0, 0.25, 0), Look.METAL)
	Look.cyl(tin, Vector3(0.8, 0.22, 0.8), Vector3(0, 0.22, 0), Look.TEAL, {"line": 0.0})
	Look.cyl(tin, Vector3(0.66, 0.02, 0.66), Vector3(0, 0.505, 0), Look.INK, {"line": 0.0, "edges": 0})
	_fill = Look.cyl(tin, Vector3(0.64, 0.02, 0.64), Vector3(0, 0.51, 0), Look.FISH, {"line": 0.0, "edges": 0})
	for i in 5:
		var f: Node3D = Animal.fish(0.5, false)
		f.rotation = Vector3(0.0, i * 1.26, 1.25)
		tin.add_child(f)
		_fish.append(f)


func _stack(s: Dictionary) -> void:
	var size: Vector3 = s["size"]
	for x in maxi(1, int(size.x)):
		for z in maxi(1, int(size.z)):
			var y := 0.0
			while true:                              # as many as reach the height the level data gives it
				var thing := Stack.make(s["type"], {"strapped": true})       # fixed in the town, so it wears the strap
				thing.position = (s["at"] as Vector3) + Vector3(x + 0.5, y, z + 0.5)
				add_child(thing)
				y += maxf(0.3, thing.tall)
				if y + thing.tall * 0.5 > size.y:
					break
