extends RefCounted
## The dusk frame: Tux lies down and the view pulls back to the whole street. See README.md.

const Look := preload("res://look/look.gd")
const M := preload("res://levels/metrics.gd")
const Collide := preload("res://levels/collide/collide.gd")

const SECONDS := 5.0     # dusk and bonds, rule 12
const PULL := 2.0        # [ASSUMPTION] of those, the time the view takes to pull back
const BESIDE := 0.6      # [ASSUMPTION] how far the other cat's middle is from his
const PURRS := {"kitten": "purr_kitten", "tom": "purr_tomcat", "old": "purr_old", "grey": "purr_grey"}


static func frame(game: Node3D, place: Dictionary, whose: String) -> void:
	var at := Vector3(place.x + 0.5, place.y, place.z + 0.5)
	_lie(game.cat, at)
	var others = game.get("cats")                    # a Dictionary, or game/cats/cats.gd: both answer get("tom")
	var other = others.get(whose) if others != null and whose != "" else null
	if is_instance_valid(other):
		_lie(other, _spot_beside(game.town, at))
	var watched: CharacterBody3D = game.pack.cat
	for dog: Node3D in game.pack.dogs:               # nobody bites a cat that cannot move: they go back to their rounds
		if dog.has_noticed and dog.down == "":
			dog.go_home()
	game.pack.cat = null
	game.set_process(false)                          # the game aims the camera there
	game.street.visible = false
	game.labels.visible = false
	Look.set_grade("dusk", game.find_children("*", "DirectionalLight3D", true, false).back())
	Music.set_state("dusk_frame", true)
	var hush := Sound.hold.bind(PURRS.get(whose, ""), false)
	if whose != "":
		Sound.hold(PURRS[whose], true)                # the kit makes the controller purr with it
		game.tree_exiting.connect(hush)               # the player may quit from the pause card

	# [ASSUMPTION] "the whole street" is as wide as the place he lies in, with Tux in the middle
	var far: float = game.town.places[place.place].w / M.SCREEN_W
	var eye: Vector3 = game.eye
	var zoom: float = game.zoom
	var pull: Tween = game.create_tween()
	pull.tween_method(func(k: float) -> void: Look.aim(game.cam, eye.lerp(at, k), lerpf(zoom, far, k)), 0.0, 1.0, PULL) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	pull.tween_interval(SECONDS - PULL)
	await pull.finished

	if whose != "":
		game.tree_exiting.disconnect(hush)
		hush.call()
	game.eye = at                                    # the game's own camera goes on from the wide view
	game.zoom = far
	game.street.visible = true
	game.labels.visible = true
	game.pack.cat = watched
	game.set_process(true)


## Down, with open eyes: nobody sleeps at dusk. The body stands still until the game gives it back its physics.
static func _lie(body: CharacterBody3D, at: Vector3) -> void:
	body.set_physics_process(false)
	body.put(at)
	body.look.feel.carry = false                     # the fish is down
	body.look.feel.state = "asleep"
	body.look.feel.face_override = "calm"


## A spot at his side on the same floor.
static func _spot_beside(town: RefCounted, at: Vector3) -> Vector3:
	for side: Vector3 in [Vector3.RIGHT, Vector3.LEFT, Vector3.BACK, Vector3.FORWARD]:
		var to := at + side * BESIDE
		var y := Collide.height_at(town, to.x, to.z, at.y + 0.5)
		if not is_nan(y) and absf(y - at.y) < 0.3:
			return to
	return at
