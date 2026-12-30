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
const M := preload("res://levels/metrics.gd")
const Cat := preload("res://game/cat/cat.gd")
const Pack := preload("res://game/dogs/pack.gd")
const Flow := preload("res://game/fight/flow.gd")
const Things := preload("res://game/things/things.gd")
const Screens := preload("res://game/screens/screens.gd")
const Month := preload("res://game/month/month.gd")
const Cats := preload("res://game/cats/cats.gd")
const Day := preload("res://game/day/day.gd")
const Ways := preload("res://game/end/ways.gd")
const Dusk := preload("res://game/end/dusk.gd")

const HEARTS := 3
const LEAD := 0.25                # the camera looks this many seconds ahead of the cat
const OPENING_LONGEST := 90.0     # [ASSUMPTION] the opening is "one minute long": a player who has not died by now dies where he stands
const PACK_COMES := 20.0          # [ASSUMPTION] in the opening the noise brings the pack after this long

static var next_seed := 1234      # the end card and the title's seed deal a new month through these two
static var skip_title := false

var seed_value := 1234
var opening := false              # the last day, played once before the month: it ends with the first death
var clock := 0.0                  # seconds of the opening
var ways: Node3D                  # the three ways out and their numbers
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
var cats: Node3D                  # the kitten, the big tomcat and the old cat in the street
var today: Node3D                 # the day: its light, its fish and finds, and winning it
var sun: DirectionalLight3D
var _built: Array = []            # the nodes of the stage that stands now
var dressed: Dictionary           # what the dresser made: the town's drawn pieces
var street: Control               # the street display
var labels: CanvasLayer           # numbers over dogs, and the fight display
var eye := Vector3.ZERO           # where the camera looks, trailing the cat
var zoom := 1.0


func _ready() -> void:
	Engine.physics_ticks_per_second = 120          # the step levels/metrics.gd measured the jumps with
	seed_value = next_seed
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
	screens.done.connect(func() -> void: _deal(randi() % 100000))      # the end card's one prompt: a new month, dealt afresh
	screens.again.connect(func() -> void:
		get_tree().paused = false
		morning())
	screens.play.connect(func(seed_text: String) -> void:
		if seed_text.strip_edges() != "":
			_deal(int(seed_text) if seed_text.is_valid_int() else absi(hash(seed_text)) % 100000)
			return
		street.visible = true
		labels.visible = true
		get_tree().paused = false)
	screens.resumed.connect(func() -> void: get_tree().paused = false)
	screens.quit.connect(func() -> void:
		get_tree().paused = false
		if screens.quit_from_pause:
			get_tree().reload_current_scene()
		else:
			Music.quit_game())                         # it stops the music first, or Godot reports its files as left over
	opening = with_title                               # a test starts on day 1
	day(0 if opening else 1)
	if with_title and skip_title:
		skip_title = false
	elif with_title:
		get_tree().paused = true                       # the town waits behind the title
		street.visible = false
		labels.visible = false
		screens.title()


## A new month from this seed, straight into its opening.
func _deal(seed_new: int) -> void:
	next_seed = seed_new
	skip_title = true
	get_tree().paused = false
	get_tree().reload_current_scene()


## Builds the town as one stage of the month holds it, and starts its morning.
func day(index: int) -> void:
	for old: Node in _built:                           # the stage before: out of the tree at once, freed when the frame ends
		remove_child(old)
		old.queue_free()
	var before := get_children()
	stage = month.stages[index]
	town = TownScript.new()
	town.load_places()
	Deal.apply(town, stage)
	dressed = Dress.dress(town, seed_value)
	add_child(dressed.node)
	for piece: Node in dressed.loose + dressed.numbers.values():      # game/things/ and game/end/ stand their own in their place
		piece.queue_free()
	things = Things.new()
	add_child(things)
	Collide.build(town, self)
	sun = Look.light(self, "noon").sun
	Look.set_grade("noon", sun)
	cam = Look.camera(self, Vector3.ZERO)
	cam.make_current()
	cat = Cat.new()
	cat.town = town
	add_child(cat)
	cat.look.set_scar(memory.scar)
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
	cats = Cats.new()
	add_child(cats)
	today = Day.new()
	add_child(today)
	cats.act_done.connect(func(_who: String) -> void:
		beside = cats.with_tux.duplicate()
		for at: Vector3 in pack.baits.duplicate():     # the fish he ate is gone from the street and from the dogs' noses
			if at.distance_to(cats.tom.position) <= 2.5:
				pack.eaten(at)
		today.spend("act"))
	cats.stop_walked.connect(func(_i: int) -> void: today.spend("stop"))
	cats.stop_lost.connect(func(_i: int) -> void: today.spend("stop"))       # the-day rule 19: the step is spent all the same
	cats.kitten_cries.connect(func() -> void: Sound.play("kitten_meow", cats.kitten.position))
	today.light_changed.connect(_light)
	today.dusk.connect(func() -> void: Look.set_grade("dusk", sun))
	today.find_taken.connect(_find)
	today.milk_drunk.connect(func() -> void:
		flow.tux.hearts += 1
		_hearts())
	today.big_fish_taken.connect(func() -> void:
		var had: int = pack.dogs.size()
		pack.fish_taken()
		for dog: Node3D in pack.dogs.slice(had):       # the pack that comes out: the fight and Tux's landing must know them too
			flow.know(dog)
			cat.dogs.append(dog))
	today.won.connect(_won)
	ways = Ways.new()
	add_child(ways)
	flow.dog_flat.connect(today.dog_flat)
	flow.opened.connect(func() -> void:
		cats.frozen = true
		today.set_physics_process(false)              # a cat that waits for its turn on a find does not take it
		for d: Dictionary in flow.fight.dogs:
			if not met.has(d.kind):
				met.append(d.kind))
	flow.ended.connect(func(how: String) -> void:
		cats.frozen = false
		today.set_physics_process(true)
		if flow.was_loud:
			today.spend("loud")                        # the-day: a fight that got loud costs a step
		if how == "lost":
			_died.call_deferred("dog"))
	_built = get_children().filter(func(n: Node) -> bool: return not before.has(n))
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
	Look.set_grade("noon", sun)
	flow.push_more = 0
	today.set_physics_process(true)                # a death in the middle of a fight left it off
	cat.leap = 0.0                                 # shortcut: a find is lost with the death that follows it, keep the three finds when the month has more than one day
	today.start(town, stage, cat, pack, dressed)
	cats.start(town, stage, cat)
	beside = []
	ways.start(town, cat, pack)
	clock = 0.0
	if opening:                                    # the-end rules 1 and 2: the old cat is gone, and nothing can be gained
		cats.old.visible = false
		cats.tom.visible = false
		today.visible = false
		today.set_physics_process(false)
		street.light.visible = false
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
	today.offer_milk(flow.tux.hearts < HEARTS - memory.grey(HEARTS))


func _light(left: int) -> void:
	street.light.set_light(left)
	if left < 3:
		Music.light_spent(3 - left)
		Sound.play("light_spent")
		cats.light_spent(3 - left)                     # the old cat sets off to his next stop


## A find is taken: it is loud, and one find adds 1 to the number of its mark (build rule 9).
func _find(find: Dictionary, where: Vector3) -> void:
	Sound.play("find_taken", where)
	pack.noise(where, M.HEAR_CRASH)
	match String(find.mark).to_lower():
		"hit": flow.tux.hit += 1
		"leap": cat.leap += 1.0
		"push": flow.push_more += 1


## The opening's death: how the player chose to die is kept as the scar, the town runs backwards, and day 1 begins.
func _month_back() -> void:
	opening = false
	flow.morning()                                     # it closes a fight that is open
	cat.control = false
	memory.opening_death(ways.nearest(cat.position, INF))
	Music.death()
	await memory.play("a_month_back", {"town": town, "dressed": dressed, "cam": cam, "days_left": days_left,
		"hide": [cat, pack, things, flow, labels, street, today, cats, ways]})
	day(1)


## Tux lay down with the big fish at a sleeping place: the day is won. The dusk frame shows who got the fish.
func _won(place: Dictionary) -> void:
	var whose := String(place.get("tag", ""))
	memory.calm()
	cat.control = false
	cats.frozen = true
	await Dusk.frame(self, place, "tom" if whose == "tomcat" else whose)
	get_tree().paused = true
	screens.end(whose, memory.receipts, memory.mornings, today.small_fish, [], str(seed_value))


## What the player knows now, for the receipt a death writes.
func knows() -> Dictionary:
	return {"learned": flow.learned.duplicate(true), "seen": seen.duplicate(), "met": met.duplicate()}


## Tux died: the death writes its receipt, and the morning starts again.
func _died(by: String) -> void:
	if opening:
		_month_back()
		return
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
	if opening and not get_tree().paused:
		clock += dt
		if clock > PACK_COMES and fmod(clock, 2.0) < dt:
			pack.noise(cat.position, 80.0)             # the noise brings the pack
		if clock > OPENING_LONGEST and flow.fight == null:
			_died("dog")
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
	if e.is_action_pressed("bait") and cat.control and not flow.busy:
		if today.has_big:
			today.put_down()                           # fight rule 22: it costs nothing. [ASSUMPTION] the bait button lays it down: no note names a button
		elif flow.fight == null and today.drop_bait() and not opening and cats.with_tux.is_empty() and cats.tom.position.distance_to(cat.position) <= 2.0:
			cats.fed_tom()                             # shortcut: within 2 tiles of him, not checked to be in front
	if e.is_action_pressed("pause") and not screens.up():
		screens.pause([])
