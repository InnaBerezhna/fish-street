extends Node3D
## The game's main scene: the dealt town, Tux in the street, and the morning again.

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

const HEARTS := 3
const LEAD := 0.25                # the camera looks this many seconds ahead of the cat

var seed_value := 1234
var month: Dictionary
var town: TownScript
var cam: Camera3D
var cat: CharacterBody3D
var street: Control               # the street display
var eye := Vector3.ZERO           # where the camera looks, trailing the cat
var zoom := 1.0
var hearts := HEARTS


func _ready() -> void:
	Engine.physics_ticks_per_second = 120          # the step levels/metrics.gd measured the jumps with
	Keys.setup()
	Look.setup(get_viewport())
	Style.setup(get_viewport())
	add_child(Device.new())
	var first := TownScript.new()
	first.load_places()
	month = Deal.month(seed_value, first)
	day(1)


## Builds the town as one stage of the month holds it, and starts its morning.
func day(stage: int) -> void:
	town = TownScript.new()
	town.load_places()
	Deal.apply(town, month.stages[stage])
	add_child(Dress.dress(town, seed_value).node)
	Collide.build(town, self)
	var sun: DirectionalLight3D = Look.light(self, "noon").sun
	Look.set_grade("noon", sun)
	cam = Look.camera(self, Vector3.ZERO)
	cam.make_current()
	cat = Cat.new()
	cat.town = town
	add_child(cat)
	cat.sea.connect(morning)
	cat.touched.connect(func(fallen: float) -> void:
		if fallen > 0.5:
			Fx.land(self, cat.position, fallen))
	var layer := CanvasLayer.new()
	add_child(layer)
	street = Hud.Town.new()
	layer.add_child(street)
	morning()


## The morning again: Tux at home with every heart. The town stays as the day was dealt.
func morning() -> void:
	var home: Dictionary = town.things_of(["home"])[0]
	cat.put(Vector3(home.x + 0.5, home.y, home.z + 0.5))
	eye = cat.position
	hearts = HEARTS
	street.hearts.set_hearts(hearts, HEARTS)
	street.light.set_light(3)


func _process(dt: float) -> void:
	var to := cat.position + Vector3(cat.velocity.x, 0, cat.velocity.z) * LEAD
	eye.x = lerpf(eye.x, to.x, 1.0 - exp(-8.0 * dt))
	eye.z = lerpf(eye.z, to.z, 1.0 - exp(-8.0 * dt))
	eye.y = lerpf(eye.y, maxf(to.y, 0.0), 1.0 - exp(-4.0 * dt))      # slower, so a jump does not pump the screen; it does not follow him into the sea
	Look.aim(cam, eye, zoom)
