extends Node3D
## The game's main scene: the dealt town, Tux in the street, the dogs, the fight, and the morning again.

const Look := preload("res://look/look.gd")
const Dress := preload("res://look/town/dress.gd")
const Collide := preload("res://levels/collide/collide.gd")
const TownScript := preload("res://levels/town.gd")
const Deal := preload("res://levels/deal.gd")
const Style := preload("res://look/ui/style.gd")
const Hud := preload("res://look/ui/hud.gd")
const Device := preload("res://look/ui/device.gd")
const Fx := preload("res://look/fx/fx.gd")
const Keys := preload("res://game/input.gd")
const Cat := preload("res://game/cat/cat.gd")
const Pack := preload("res://game/dogs/pack.gd")
const Flow := preload("res://game/fight/flow.gd")
const Things := preload("res://game/things/things.gd")
const Screens := preload("res://game/screens/screens.gd")
const Month := preload("res://game/month/month.gd")

const HEARTS := 3
const LEAD := 0.25                # the camera looks this many seconds ahead of the cat

var seed_value := 1234
var with_title := true            # a test sets it false before the scene enters the tree
var screens: Node                 # the title, the pause card, the morning card and the end card
var memory: Node                  # what the month remembers: receipts, fear, the scar; and it plays the cut-scenes
var seen: Array = []              # the ids of the dogs the player has watched, kept through deaths, emptied on a new day
var met: Array = []               # the kinds of dog fought
var days_left := 30
var month: Dictionary
var stage: Dictionary             # the day being played, as the deal made it
var town: TownScript
var cam: Camera3D
var cat: CharacterBody3D
var pack: Node3D                  # the dogs in the street
var flow: Node                    # hits and fights
var things: Node3D                # the loose things a cat can bat
var beside: Array = []            # the bodies of the grown cats that walk and fight beside Tux now
var dressed: Dictionary           # what the dresser made: the town's drawn pieces
var street: Control               # the street display
var labels: CanvasLayer           # numbers over dogs, and the fight display
var eye := Vector3.ZERO           # where the camera looks, trailing the cat
var zoom := 1.0


func _ready() -> void:
	Engine.physics_ticks_per_second = 120          # the step levels/metrics.gd measured the jumps with
	Keys.setup()
	Look.setup(get_viewport())
	Style.setup(get_viewport())
	add_child(Device.new())
	var first := TownScript.new()
	first.load_places()
	month = Deal.month(seed_value, first)
	memory = Month.new()
	add_child(memory)
	memory.start(seed_value)
	screens = Screens.new()
	add_child(screens)
	screens.again.connect(func() -> void:
		get_tree().paused = false
		morning())
	screens.play.connect(func(_seed_text: String) -> void:
		street.visible = true
		labels.visible = true
		get_tree().paused = false)      # shortcut: the seed's words are not read yet, every game is seed 1234 until the end card deals a fresh one
	screens.resumed.connect(func() -> void: get_tree().paused = false)
	screens.quit.connect(func() -> void:
		get_tree().paused = false
		if screens.quit_from_pause:
			get_tree().reload_current_scene()
		else:
			Music.quit_game())                         # it stops the music first, or Godot reports its files as left over
	day(1)
	if with_title:
		get_tree().paused = true                       # the town waits behind the title
		street.visible = false
		labels.visible = false
		screens.title()


## Builds the town as one stage of the month holds it, and starts its morning.
func day(index: int) -> void:
	stage = month.stages[index]
	town = TownScript.new()
	town.load_places()
	Deal.apply(town, stage)
	dressed = Dress.dress(town, seed_value)
	add_child(dressed.node)
	for piece: Node in dressed.loose:              # game/things/ stands its own in their place
		piece.queue_free()
	things = Things.new()
	add_child(things)
	Collide.build(town, self)
	var sun: DirectionalLight3D = Look.light(self, "noon").sun
	Look.set_grade("noon", sun)
	cam = Look.camera(self, Vector3.ZERO)
	cam.make_current()
	cat = Cat.new()
	cat.town = town
	add_child(cat)
	cat.sea.connect(func() -> void: _died.call_deferred("sea"))
	cat.touched.connect(func(fallen: float) -> void:
		if fallen > 0.5:
			Fx.land(self, cat.position, fallen)
			Sound.play("land", cat.position, fallen))
	cat.jumped.connect(func() -> void: Sound.play("jump", cat.position))
	labels = CanvasLayer.new()
	add_child(labels)
	var layer := CanvasLayer.new()
	layer.layer = 2
	add_child(layer)
	street = Hud.Town.new()
	layer.add_child(street)
	pack = Pack.new()
	add_child(pack)
	pack.watch(cat, func() -> bool: return cat.sneak or cat.velocity.length() < 0.2)
	flow = Flow.new()
	flow.game = self
	add_child(flow)
	pack.bit.connect(flow.bitten)
	pack.noticed.connect(func(dog: Node3D) -> void: Sound.play("dog_notices", dog.position))
	things.struck.connect(flow.struck)
	things.crashed.connect(flow.crashed)
	flow.hearts_changed.connect(_hearts)
	flow.opened.connect(func() -> void:
		for d: Dictionary in flow.fight.dogs:
			if not met.has(d.kind):
				met.append(d.kind))
	flow.ended.connect(func(how: String) -> void:
		if how == "lost":
			_died.call_deferred("dog"))
	morning()


## The morning again: Tux at home with every heart. The town stays as the day was dealt.
func morning() -> void:
	var home: Dictionary = town.things_of(["home"])[0]
	cat.put(Vector3(home.x + 0.5, home.y, home.z + 0.5))
	eye = cat.position
	Look.aim(cam, eye, zoom)                       # the title holds the tree, so the first frame must already look at him
	Engine.time_scale = 1.0
	pack.start(town, stage)
	things.start(town, stage)
	cat.dogs = pack.dogs.duplicate()
	Music.morning()
	flow.morning()
	flow.tux.hearts -= memory.grey(HEARTS)         # fear: a death that bought nothing greys a heart for this morning
	memory.morning(knows())
	_hearts()
	street.receipts.set_receipts(memory.receipts)
	street.light.set_light(3)


func _hearts() -> void:
	street.hearts.set_hearts(flow.tux.hearts, HEARTS, memory.grey(HEARTS))


## What the player knows now, for the receipt a death writes.
func knows() -> Dictionary:
	return {"learned": flow.learned.duplicate(true), "seen": seen.duplicate(), "met": met.duplicate()}


## Tux died: the death writes its receipt, and the morning starts again.
func _died(by: String) -> void:
	var line: String = memory.died({"by": by, "dog": flow.killer if by == "dog" else "", "place": "", "day": 1, "knows": knows()})
	Music.death()
	if line != "":
		Sound.play("receipt")
	if not with_title:                                 # a test has no card to press
		morning()
		return
	get_tree().paused = true
	screens.morning(line, memory.receipts, memory.chance(), days_left, memory.mornings + 1)


func _process(dt: float) -> void:
	for dog: Node3D in pack.dogs:                      # shortcut: a dog within 10 tiles counts as watched, ask the camera when the receipts read wrong
		if not seen.has(dog.id) and dog.position.distance_to(cat.position) < 10.0:
			seen.append(dog.id)
	var fight: Dictionary = flow.frame()
	var to: Vector3 = fight.get("at", cat.position + Vector3(cat.velocity.x, 0, cat.velocity.z) * LEAD)
	eye.x = lerpf(eye.x, to.x, 1.0 - exp(-8.0 * dt))
	eye.z = lerpf(eye.z, to.z, 1.0 - exp(-8.0 * dt))
	eye.y = lerpf(eye.y, maxf(to.y, 0.0), 1.0 - exp(-4.0 * dt))      # slower, so a jump does not pump the screen; it does not follow him into the sea
	zoom = lerpf(zoom, fight.get("zoom", 1.0), 1.0 - exp(-5.0 * dt))
	Look.aim(cam, eye, zoom)


func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("pause") and not screens.up():
		screens.pause([])
