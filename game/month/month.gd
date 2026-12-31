extends Node
## The month's memory: receipts, fear, the scar, and the cut-scenes played in the game's own town.
## Rules: features/regression-and-seed/design.md, 5 to 12. See README.md for how the game calls it.

const Look := preload("res://look/look.gd")
const Deal := preload("res://levels/deal.gd")
const TownScript := preload("res://levels/town.gd")
const Months := preload("res://cutscene/months.gd")
const Director := preload("res://cutscene/director.gd")
const Link := preload("res://sound/cutscene_link.gd")
const Collide := preload("res://levels/collide/collide.gd")
const FilmTown := preload("res://game/month/film_town.gd")

const LAST_DAY := 4
const SCARS := {"road": "ear", "wall": "limp", "shutter": "claw"}                   # build note, rule 6
const BANDS := ["90%", "50%", "25%", "less than 5%", "less than 1%"]                 # rule 10, by how many short
const ROW := [0, 1, 4, 7]                                                            # build note, rule 9: what 0 to 3 finds of a mark add
# [ASSUMPTION] the opening's death is the first receipt, and these are its words: what the scar adds (build note, rule 5)
const SCAR_LINES := {"ear": "the torn ear: every hit counts 1 more", "limp": "the limp: every awning throws 1 higher", "claw": "the split claw: every push counts 1 more"}
# [ASSUMPTION] what meeting a new kind buys: its move in a fight, from the table in the dogs note
const FIGHTS := {
	"terrier": "the terrier runs to the nearest cat on the ground",
	"hound": "the hound charges in a line",
	"whippet": "the whippet runs down the cat furthest from the others",
	"bulldog": "the bulldog bites what ends its turn within 2 tiles",
	"leader": "the leader rams what a cat stands on",
}

## Where Tux, the bare place beside him and the kitten are when the night was nobody's, by the tag of the place.
const ALONE := {
	"old": ["hollow_side", "hollow", "tux_in"], "tomcat": ["tom_wall_tux", "tom_wall", "tom_wall_kitten"],
	"grey": ["perch", "perch_road", "perch_step_tux"], "kitten": ["alone_tux", "alone_bare", "alone_kitten"],
}

signal receipt(line: String)

var receipts: Array = []          # every line so far, a blank as ""
var mornings := 0
var scar := ""                    # "", "ear", "limp" or "claw"

var _dealt := {}                  # the deal's month
var _plan: TownScript             # the town's rows, for what a dog's round is called
var _known := {}                  # what the player knew when this morning began
var _blanks := 0                  # in a row
var _day := 1
var _director: Director


func start(seed_value: int) -> void:
	receipts = []
	mornings = 0
	scar = ""
	_known = {}
	_blanks = 0
	_day = 1
	_plan = TownScript.new()
	_plan.load_places()
	_dealt = Deal.month(seed_value, _plan)


func opening_death(way: String) -> void:
	scar = SCARS[way]
	receipts.append(SCAR_LINES[scar])             # story: "The first death gave you the month"
	receipt.emit(SCAR_LINES[scar])


func morning(snapshot: Dictionary) -> void:
	mornings += 1
	_known = snapshot.duplicate(true)             # the fight goes on writing in its own


func died(how: Dictionary) -> String:
	_day = how.day
	var line := ""
	if how.by != "chosen" and _day != LAST_DAY:   # rule 9, and the edge case of the last day
		line = _news(how)
	_blanks = _blanks + 1 if line == "" else 0
	receipts.append(line)
	receipt.emit(line)
	return line


## Hearts that are grey this morning: one after a blank and never more. The owner stood before a leader with one heart left:
## "the death must be a learning, not a toll".
func grey() -> int:
	return mini(_blanks, 1)


## Fear is gone: milk, catnip, or a day that was won.
func calm() -> void:
	_blanks = 0


# The first new thing. The note gives no order. [ASSUMPTION] a weak point, a shrug, the round of the kind of
# dog that killed him, any other round, then a kind of dog fought for the first time.
func _news(how: Dictionary) -> String:
	var now: Dictionary = how.get("knows", {})
	var learned: Dictionary = now.get("learned", {})
	for kinds: Array in [[how.get("dog", "")], learned.keys()]:       # what killed him is named first: a leader's kill names that leader
		for what: String in ["weak", "shrug"]:
			for kind: String in kinds:
				for move: String in learned.get(kind, {}):
					if learned[kind][move] == what and _known.get("learned", {}).get(kind, {}).get(move, "") != what:
						return "the %s is weak to %s" % [kind, move.to_upper()] if what == "weak" else "the %s shrugs %s" % [kind, move.capitalize()]
	var walks: Array = []
	for id: int in now.get("seen", []):
		var dog := _dog(id)
		if not id in _known.get("seen", []) and not dog.is_empty():
			walks.append(dog)
	for dog: Dictionary in walks:
		if dog.kind == how.get("dog", ""):
			return _walk(dog)
	if not walks.is_empty():
		return _walk(walks[0])
	for kind: String in now.get("met", []):
		if not kind in _known.get("met", []):
			return FIGHTS[kind]
	return ""


func _dog(id: int) -> Dictionary:
	var s: Dictionary = _dealt.stages[_day]
	for dog: Dictionary in s.dogs + s.last + s.pack + [s.leader]:
		if dog.row == id:
			return dog
	return {}


# "the hound walks round the lamp on the west floor", from the map's own note on the row.
func _walk(dog: Dictionary) -> String:
	var note: String = _plan.things[dog.row].note
	note = note.get_slice(": it ", 1) if ": it " in note else note.get_slice(":", 0)
	if note.begins_with("on ") or note.begins_with("at "):
		note = "stands " + note
	elif note.begins_with("asleep"):
		note = "is " + note
	elif note.begins_with("the "):                # a note about the dog, not about its round
		note = "walks in " + _plan.places[dog.place].name
	return "the %s %s" % [dog.kind, note]


## Rule 10. `finds` are the finds Tux holds (each has "mark"), `tomcat`: he fights beside Tux.
## `day` is the stage being played (4 is the last day); left out, it is the day of the last death.
## shortcut: a find with a condition always counts, until the game keeps conditions.
func chance(finds: Array = [], tomcat := false, day := -1) -> String:
	var n := {"hit": 0, "leap": 0, "push": 0}
	for find: Dictionary in finds:
		n[find.mark] += 1
	var wall := ceili(9.0 - (4.5 + ROW[n.leap] + int(scar == "limp")))
	var shutter: int = 7 - (2 + ROW[n.push] + int(scar == "claw"))
	var road := mini(3 - n.hit, maxi(2 - n.hit, 0) + int(not tomcat))        # three Hit finds, or two and the big tomcat
	var short := maxi(mini(road, mini(wall, shutter)), 0)
	if short > 0 and (_day if day < 0 else day) == LAST_DAY:
		return BANDS[-1]
	return BANDS[mini(short, 4)]


## The story's month for the director. What this node does not know stands as before the first dusk.
func story(days_left: int) -> Dictionary:
	var m := Months.at(1, 0)
	m.scar = scar if scar != "" else "none"
	m.days_left = days_left
	return m


## The film's first caption says what happened: the game hands in its own words where the script's are not true of this death.
static func told(scene: Dictionary, caption: String) -> Dictionary:
	for beat: Dictionary in scene.beats if caption != "" else []:
		if beat.get("text", {}).has("caption"):
			beat.text.caption = caption
			break
	return scene


## Plays cutscene/scenes/<scene_name>.gd in the game's town, and returns when it is over or was skipped.
## world: town, dressed, cam, hide (nodes to still and hide meanwhile), days_left (30 when left out), caption (see told), and for a night
## veil (game/camera/veil.gd: what hides the film's Tux and kitten turns pale), story (bonds.story()), next (tomorrow's stage from the deal), place (the row from day.won), ways (ways.needs).
func play(scene_name: String, world: Dictionary) -> void:
	var path := "res://cutscene/scenes/%s.gd" % scene_name
	if _director != null or not ResourceLoader.exists(path):
		push_error("month: cannot play the cut-scene %s" % scene_name)
		return
	var scene: Dictionary = told(load(path).DATA.duplicate(true), world.get("caption", ""))
	var was: Array = []                           # [node, property, value], put back at the end
	var change := func(node: Node, what: String, value: Variant) -> void:
		was.append([node, what, node.get(what)])
		node.set(what, value)
	for node: Node in world.get("hide", []):
		if "visible" in node:
			change.call(node, "visible", false)
		change.call(node, "process_mode", Node.PROCESS_MODE_DISABLED)
	var grade: String = Look._grade
	var stage := FilmTown.new()
	stage.live = world.town
	stage.drawn = world.dressed.node
	add_child(stage)
	stage.build()
	stage.game_cam.free()                         # the film starts from the game's camera and hands back to it
	stage.game_cam = world.cam
	for node: Node in stage.drawn.get_parent().get_children():       # the film's sun and sky turn: the game's wait
		if node is DirectionalLight3D:
			change.call(node, "visible", false)
		elif node is WorldEnvironment:
			change.call(node, "environment", (stage.find_children("*", "WorldEnvironment", true, false)[0] as WorldEnvironment).environment)
	var tin := stage.drawn.find_child("Tin", true, false)            # the film has its own, which fills
	if tin != null:
		change.call(tin, "visible", false)
	var live := FilmTown.Live.new()
	live.stage = stage
	var home: Dictionary = world.town.things_of(["home"])[0]
	live.day_target = world.get("wakes", Vector3(home.x + 0.5, home.y, home.z + 0.5))
	_deal_into(scene, world, live)
	Director.set_stage(scene, live)
	Engine.time_scale = 1.0
	_director = Director.new()
	add_child(_director)
	var link := Link.new()
	_director.add_child(link)
	link.connect_to(_director)
	var facts := story(world.get("days_left", 30))
	facts.merge(world.get("story", {}), true)
	_director.play(scene, facts, live)
	if world.has("veil"):                         # what stands before the two cats turns pale, as in play: he may die behind a pillar
		world.veil.look_from(_director.camera, [stage.actors.tux, stage.actors.kitten])
	if _director.playing:
		await _director.finished
		if world.has("over"):                     # the film's last picture is still the one on the screen: what melts from it into play starts here
			world.over.call()
		await get_tree().process_frame            # the director lets go of its animals after the signal
	_director.free()
	_director = null
	stage.free()
	for entry: Array in was:
		if is_instance_valid(entry[0]):
			entry[0].set(entry[1], entry[2])
	Look.set_grade(grade)
	world.cam.make_current()
	Engine.time_scale = 1.0


## The places of "A month back" in this month's town, for world.story.marks: where he died, the three ways out, and today's
## leader at its post. `at`: where he died, `kitten`: where it waits, `ways`: game/end/ways.gd, `today`: day 1 from the deal.
static func places(town: Object, at: Vector3, kitten: Vector3, ways: Node, today: Dictionary) -> Dictionary:
	var on := func(p: Vector3) -> Vector3:         # the floor under a point, not the roof over it
		var y: float = Collide.height_at(town, p.x, p.z, p.y + 0.6)
		return p if is_nan(y) else Vector3(p.x, y, p.z)
	var side := Vector3.LEFT * 0.5                # the side he steps back to: level floor for three tiles, and not where the kitten is
	for d: Vector3 in [Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK]:
		if side.length() < 1.0 and (at + d * 2.0).distance_to(kitten) > 1.5 and range(1, 7).all(func(k: int) -> bool: return absf(on.call(at + d * k * 0.5).y - at.y) < 0.1):
			side = d
	if kitten.distance_to(at) > 5.0:              # it had not caught up: one picture has to hold both
		var near: Vector3 = on.call(at - side.normalized() * 1.6)
		kitten = near if absf(near.y - at.y) < 0.6 else at + Vector3(0, 0, 0.8)
	var road: Vector3 = ways.where.road
	var wall: Vector3 = ways.get_node("wall").position
	var door: Vector3 = ways.where.shutter
	var leader: Dictionary = today.leader
	var post: Vector2i = leader.cover if leader.trait == "under cover" and leader.has("cover") else Vector2i(leader.x, leader.z)
	var stands := Vector3(post.x + 0.5, town.ground[town.idx(post.x, post.y)], post.y + 0.5)
	var cloth: Dictionary = ways._awning
	return {"fall": at, "fall_face": at + Vector3(1, 0, 0), "kitten_corner": kitten, "trot_from": kitten,      # shortcut: the film's dogs stay at its own corner, move them when their floor is known
		"mouth": at + side * 1.8, "gutter_up": at + side * 2.2, "gutter_on": at + side * 3.0,
		"under_20": road, "num_20": road + Vector3.UP * 2.9, "by_20": on.call(road + Vector3(2.4, 0, 0.6)),
		"num_9": wall, "by_9": Vector3(cloth.x + cloth.w * 0.5, cloth.y, cloth.z + cloth.d * 0.5), "num_7": door + Vector3.UP * 2.0, "by_7": on.call(door + Vector3(-2.2, 0, 1.4)),
		"leader": stands, "slip": stands, "slip_look": stands + Vector3(-6, 0, 1)}


## The bed a night's film ends on, for world.story.marks: he wakes where he lay down, and not always on the roof the scripts name.
## Only the last beats may use these four: "the kitten climbs on the old cat" shared one, and its camera went to tomorrow's bed.
static func bed_marks(bed: Vector3, kitten: Vector3, tomcat: Vector3) -> Dictionary:
	return {"tux_roof": bed, "tux_roof_face": bed + Vector3(0, 0, 4), "kitten_by": kitten, "bed_tomcat": tomcat}


# What the script cannot know: where Tux lay down, tomorrow's leader and the numbers of the three ways.
func _deal_into(scene: Dictionary, world: Dictionary, live: FilmTown.Live) -> void:
	var alone: Array = ALONE.get(world.get("place", {}).get("tag", ""), [])
	for i in alone.size():
		scene.marks[["alone_tux", "alone_bare", "alone_kitten"][i]] = Director.mark_of(scene, live, alone[i])
	var next: Dictionary = world.get("next", {})
	for beat: Dictionary in scene.beats:
		if beat.id == "todays-leader" and world.has("today"):
			beat.numbers[0].value = world.today.leader.n
		elif beat.id == "tomorrows-leader" and not next.is_empty():
			var post := _floor(world.town, next.leader.x, next.leader.z)
			beat.numbers[0].value = next.leader.n
			scene.marks.next_leader = post
			scene.marks.next_leader_look = post + Vector3(-6, 0, 1)
			scene.marks.next_dog_a = _floor(world.town, next.leader.x + 2, next.leader.z - 1)
			scene.marks.next_dog_b = _floor(world.town, next.leader.x + 3, next.leader.z + 1)
			if world.town.top[world.town.idx(next.leader.x, next.leader.z + 2)] > post.y + 1:
				beat.shot.stand = [19, 50]                 # the terrace has a wall in front: the camera looks over it
		elif beat.id == "the-last-leader" and world.has("ways"):
			for i in 3:
				beat.numbers[i].value = int(world.ways[["road", "wall", "shutter"][i]])


func _floor(town: Object, x: int, z: int) -> Vector3:
	return Vector3(x + 0.5, town.ground[town.idx(x, z)], z + 0.5)


# Holding pause for the kit's second skips the film, a tap pauses it.
func _process(_dt: float) -> void:
	if _director != null and _director.playing:
		_director.press(Input.is_action_pressed("pause") if InputMap.has_action("pause")
			else Input.is_action_pressed("ui_cancel") or Input.is_joy_button_pressed(0, JOY_BUTTON_START))


# The game quits or pauses on the same button: it does not hear it during a film.
func _input(e: InputEvent) -> void:
	if _director != null and (e.is_action("ui_cancel") or (InputMap.has_action("pause") and e.is_action("pause"))
			or (e is InputEventJoypadButton and e.button_index == JOY_BUTTON_START)):
		get_viewport().set_input_as_handled()
