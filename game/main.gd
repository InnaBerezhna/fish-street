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
const Marks := preload("res://look/marks/marks.gd")
const Keys := preload("res://game/input.gd")
const Bonds := preload("res://game/bonds/bonds.gd")
const Build := preload("res://game/build/build.gd")
const Goal := preload("res://game/goal/goal.gd")
const Hints := preload("res://game/hints/hints.gd")
const Track := preload("res://game/stay/track.gd")
const Stay := preload("res://game/stay/stay.gd")
const Hazards := preload("res://game/hazards/hazards.gd")
const Veil := preload("res://game/camera/veil.gd")
const Feel := preload("res://game/feel/feel.gd")
const M := preload("res://levels/metrics.gd")
const Cat := preload("res://game/cat/cat.gd")
const Pack := preload("res://game/dogs/pack.gd")
const Flow := preload("res://game/fight/flow.gd")
const Things := preload("res://game/things/things.gd")
const Gates := preload("res://game/gates/gates.gd")
const Screens := preload("res://game/screens/screens.gd")
const Month := preload("res://game/month/month.gd")
const Cats := preload("res://game/cats/cats.gd")
const Lessons := preload("res://game/lessons/lessons.gd")
const Day := preload("res://game/day/day.gd")
const Ways := preload("res://game/end/ways.gd")
const Dusk := preload("res://game/end/dusk.gd")
const Film := preload("res://look/ui/cutscene.gd")

const NAMES := {"tom": "the big tomcat", "grey": "the grey cat", "kitten": "the kitten", "old": "the old cat"}
const STAYS := {       # the-end rule 16: one line for each cat who did not walk out, from that cat's own rule
	"tom": "The big tomcat never goes where he cannot walk back down.",
	"grey": "The grey cat never goes into a place with one door.",
}
const WALK_HOME := "WALK THE OLD CAT HOME"      # [ASSUMPTION] the words
const PACK_HEARS := M.HEAR_CRASH  # [ASSUMPTION] dusk note, rule 6, "the pack comes": every dog this near Tux runs to him. The note gives no reach: as far as a crash
const FIRST_STOP_FREE := true     # [ASSUMPTION] the doors show nothing until a gate wears its "?": that stop of the old cat costs no light
const NOT_KEPT := "%s had fewer than two of your nights."     # [ASSUMPTION] the words. The end, rule 6: only the cat with two nights follows
# [ASSUMPTION] every word of the goal's two lines: what to do now, and under it the next useful step. The owner read the old ones and saw no goal
const STEAL := "STEAL THE BIG FISH"
const PICK_UP := "GRAB THE BIG FISH"
const FIND := "RUN INTO IT: %s GROWS, FOR ONE SUN"
const EAT := "EAT THE HAM"
const HAM := "THE GATE ON THE WAY NEEDS %d, YOU PUSH %d. RUN INTO THE HAM"
const DROP_IT := "BEAT IT, OR LURE IT OFF WITH A SMALL FISH"
const GATE_SHUT := "GATE NEEDS %d, YOU PUSH %d · "         # and one of the next three
const GATE_HAM := "EAT THE HAM: YOU PUSH 10 MORE"
const GATE_NOT_NOW := "NOT TODAY. TOMORROW A HAM MAKES YOU STRONG ENOUGH"
const GATE_HOLE := "ONLY THE BIG TOMCAT CAN: MILK IS BEHIND IT"
# [ASSUMPTION] near a way out before the last day: what it is, and which of his three numbers opens it. The owner: "this 20 is nothing?"
const LATER := {"road": "A WAY OUT, FOR THE LAST DAY: BEAT A LEADER OF %d. HIT HELPS",
	"wall": "A WAY OUT, FOR THE LAST DAY: BOUNCE UP %d. LEAP HELPS",
	"shutter": "A WAY OUT, FOR THE LAST DAY: PUSH %d, FROM FINDS ALONE"}
const GROWS := {"hit": "HIT %d: YOUR LANDINGS AND CLAWS HIT HARDER", "leap": "LEAP %d: AWNINGS THROW YOU HIGHER", "push": "PUSH %d: YOU OPEN HEAVIER GATES"}
const WHILE := {"alone": "IT COUNTS WHILE NO CAT WALKS WITH YOU", "pack": "IT COUNTS WHILE A CAT WALKS WITH YOU", "wet": "IT COUNTS ON A WET DAY", "dry": "IT COUNTS ON A DRY DAY"}
const GATE_OPENS := "THIS GATE NEEDS %d, YOU HAVE %d: WALK INTO IT"
const WAY_OUT := {"road": "ROAD: FLATTEN THE LAST LEADER, ITS NUMBER IS %d", "wall": "SEA WALL: BOUNCE UP FROM ITS AWNING, %d TILES HIGH", "shutter": "SHUTTER: IT NEEDS A PUSH OF %d, YOU HAVE %d"}
const FULL := "EVERY HEART IS WHOLE: IT CAN WAIT"
const GREY := "ONLY MILK BRINGS BACK A GREY HEART"
const MOUTHFUL := "%d SMALL FISH IS ALL HE CAN CARRY"
const KEEPS := "YOU KEEP "
const HUNGRY := "THE HAMS ARE FORGOTTEN. YOU KEEP "
const MEET := "THE LEADER: %d"
# [ASSUMPTION] how far the camera stands off, as a share of the note's: near the cat in the street, further on a high roof, where a jump has to be judged
const STREET_ZOOM := 0.78
const ROOF_ZOOM := 0.98
const MEET_R := 10.0              # [ASSUMPTION] this near the day's leader for the first time, the view goes to it for MEET_T seconds
const MEET_T := 1.3
const HOLD := 0.35        # [ASSUMPTION] seconds the bait button is held to eat a small fish; a shorter press lays it down
const FILM: Dictionary = preload("res://cutscene/demo/stage.gd").MARKS
const AT_GATE := "PUSH THE GATE"
const SHOWS := "STAY BESIDE HIM: HE SHOWS YOU THE PACK, FOR ONE SUN"
const SHOWS_GATE := "THE BIG NUMBER IS WHAT THE GATE NEEDS. PUSH IS WHAT YOU HAVE"
const FIND_NEAR := 5.0            # [ASSUMPTION] this near a find, the second line says how to take it
const NEAR_CAT := 7.0             # [ASSUMPTION] this near a cat, the second line says what it wants
const GREY_WAY := "TOUCH HER: SHE COMES, FOR ONE SUN"      # [ASSUMPTION] the words. The owner: "grey cat does nothing?"
const TOM_WAY := "BRING HIM A SMALL FISH: HE COMES, FOR ONE SUN"
const KEEP_UP := "KEEP UP WITH THE OLD CAT"
const PACK := "THE PACK IS COMING"
const SAYS := "Keep up. I'll show you once."      # story, the first day
const SAYS_T := [1.4, 2.0, 1.2]     # [ASSUMPTION] seconds: he lies there while the film melts away, he gets up and says it, and it stays to be read while Tux can already run
const SAYS_LOW := Vector3.DOWN * 0.9     # the view aims this far under him, so that his words stand below him and not on his face
const SAYS_FACE := Vector3(1, 0, 0.8)      # the way he will go, and his face is seen
const SAYS_ZOOM := 0.22          # [ASSUMPTION] near enough that he is the picture. At 0.42 a terrier was, and the owner said his frames were lost
const POINTS := ["THE LEADER", "HOME", "WAY OUT"]       # the word on the pointer
const TONIGHT := "TAKE THE FISH TO %s"
const BEDS := {"old": "THE OLD CAT", "tomcat": "THE BIG TOMCAT", "grey": "THE GREY CAT", "kitten": "THE KITTEN"}
const LEAN := 0.5                 # build rule 2: walking into a gate for this long pushes it, also with the big fish in his mouth
const LEAD := 0.35                # the camera looks this many seconds ahead of the cat
const PACK_COMES := 15.0          # [ASSUMPTION] the noise brings the pack after this long, and the pack ends the opening. It was 40: the owner walked about, saw no dog and fell into the sea
const OPENING_WIDE := 1.0         # [ASSUMPTION] the opening is seen from a little further off than the street, so the dogs round home are on screen
const TITLE_ZOOM := 0.5            # [ASSUMPTION] the title looks at the two cats from near by, and draws back when play begins
const DIED_OF := {"sea": "Last day of the month. Tux fell into the sea."}     # [ASSUMPTION] the words. The film's first caption, where the dogs did not kill him
const BITES_APART := 0.8          # [ASSUMPTION] two bites of the pack are at least this far apart, so the end is seen and not one flash
const WAITS := 2.5                # [ASSUMPTION] how long the kitten is seen alone before the month runs back

static var next_seed := 1234      # the end card and the title's seed deal a new month through these two
static var skip_title := false
static var hinted := {}           # the hints already shown: each shows once, not once a day

var seed_value := 1234
var opening := false              # the last day, played once before the month: it ends with the first death
var clock := 0.0                  # seconds of the opening
var hunted := false               # the opening's pack is out for him
var _bit_at := -INF
var _met_leader := false          # today's leader has had its entrance
var _holds := -1.0                 # how long the bait button has been down, or -1
var _leaned := 0.0                # seconds he has walked into a shut gate
var watch: Node3D                 # the camera looks at this and not at Tux: the kitten, when the opening is over
var ways: Node3D                  # the three ways out and their numbers
var films := false                # a test that wants the night films without the title sets this
var with_title := true            # a test sets it false before the scene enters the tree
var feel: Node
var track: Node                   # how the month was played: roofs, ground or dogs
var hints: Node                   # one line about a button, the first time it matters
var goal: Control                 # the goal of the day and a pointer to it
var hazards: Node3D               # the troubles of the roofs: pigeons, a crow, loose tiles, wet tin, wires
var veil: Node                    # a house between the camera and a cat turns pale
var bonds := Bonds.new()          # whose nights the dusks were, and what they give
var build := Build.new()          # the three finds Tux keeps
var fish := 0                     # small fish carried out of the days that are over
var index := 1                    # the stage being played: 0 the opening, 1 to 3 the days, 4 the last day
var screens: Node                 # the title, the pause card, the morning card and the end card
var memory: Node                  # what the month remembers: receipts, fear, the scar; and it plays the cut-scenes
var seen: Array = []              # the ids of the dogs the player has watched, kept through deaths, emptied on a new day
var met: Array = []               # the kinds of dog fought
var deaths: Array = []            # where a dog killed him this month: the marks stay (regression rule 6)
var again := 0                    # the deaths of the day being played
var walk_home := false            # the hollow is the old cat's only when he walked home (dusk note, rules 4 and 6). shortcut: it holds
                                  # only once the dogs have their calm rule, or his night could not be reached without a fight
var pack_seen := false            # a death came after today's pack was out: its rounds are written
var written: Node3D               # what his deaths wrote on the town
var days_left := 30
var month: Dictionary
var stage: Dictionary             # the day being played, as the deal made it
var town: TownScript
var cam: Camera3D
var cat: CharacterBody3D
var pack: Node3D                  # the dogs in the street
var flow: Node                    # hits and fights
var things: Node3D                # the loose things a cat can bat
var gates: Node3D                 # the shut gates a paw can open
var solid_gates: Array = []       # their solid leaves
var beside: Array = []            # the bodies of the grown cats that walk and fight beside Tux now
var cats: Node3D                  # the kitten, the big tomcat and the old cat in the street
var lessons: Node                 # what the kitten has learned this month
var today: Node3D                 # the day: its light, its fish and finds, and winning it
var sun: DirectionalLight3D
var _built: Array = []            # the nodes of the stage that stands now
var dressed: Dictionary           # what the dresser made: the town's drawn pieces
var street: Control               # the street display
var labels: CanvasLayer           # numbers over dogs, and the fight display
var eye := Vector3.ZERO           # where the camera looks, trailing the cat
var lead := Vector3.ZERO          # how far ahead of him it looks now
var slept := {}                   # the row of the place where he lay down last night
var _abed := false                # he has not left the place he woke at
var zoom := 1.0
var tilt := 0.0                   # how much more it looks down: a fight is a board


func _ready() -> void:
	Engine.physics_ticks_per_second = 120          # the step levels/metrics.gd measured the jumps with
	seed_value = next_seed
	Keys.setup()
	Look.setup(get_viewport())
	Look.set_freeze(0.0)                           # quitting to the title from a fight leaves the kit frozen: it outlives the scene
	Style.setup(get_viewport())
	add_child(Device.new())
	var first := TownScript.new()
	first.load_places()
	month = Deal.month(seed_value, first)
	memory = Month.new()
	add_child(memory)
	memory.start(seed_value)
	lessons = Lessons.new()
	add_child(lessons)
	lessons.finished.connect(func(kind: String) -> void: track.finished(kind))
	lessons.done.connect(func(dog: Node3D) -> void:    # the kitten pounced: the dog is flat, and drops its fish
		flow.facts[dog].merge({"state": "flat", "n": 0}, true)
		flow._pose(flow.facts[dog])
		Sound.play("dog_flat", dog.position))
	feel = Feel.new()
	add_child(feel)
	written = Node3D.new()
	add_child(written)
	veil = Veil.new()
	add_child(veil)
	track = Track.new()
	add_child(track)
	hints = Hints.new()
	add_child(hints)
	screens = Screens.new()
	add_child(screens)
	screens.done.connect(func() -> void: _deal(randi() % 100000))      # the end card's one prompt: a new month, dealt afresh
	screens.again.connect(func() -> void:
		get_tree().paused = false
		_melt(0.5)
		morning())
	screens.play.connect(func(seed_text: String) -> void:
		if seed_text.strip_edges() != "":
			_deal(int(seed_text) if seed_text.is_valid_int() else absi(hash(seed_text)) % 100000)
			return
		street.visible = true
		labels.visible = true
		get_tree().paused = false)
	screens.resumed.connect(func() -> void: get_tree().paused = false)
	screens.stay.connect(_stay)
	screens.feel_changed.connect(feel.set_option)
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
func day(stage_index: int) -> void:
	if not _built.is_empty():
		_melt(0.6)                                     # the film's last picture is where play begins
	_met_leader = false
	set_process_unhandled_input(true)
	index = stage_index
	hunted = false
	watch = null
	pack_seen = false
	again = 0
	if index > 0:
		days_left = 40 - 10 * index
	var learned: Dictionary = flow.learned if flow != null else {}     # what the fights taught lasts the month
	learned.erase("leader")                            # each day's leader is a new one
	seen = []                                          # the rounds watched are a day's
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
	solid_gates = Collide.build(town, self).gates
	gates = Gates.new()
	add_child(gates)
	gates.opened.connect(func(_gate: Dictionary) -> void:
		cats.gates_moved()
		pack.ground.build(town, {"push": 0})           # [ASSUMPTION] a gate Tux opened is open to the dogs too, or the way home would end at it
		_goal())
	sun = Look.light(self, "noon").sun
	Look.set_grade("noon", sun)
	cam = Look.camera(self, Vector3.ZERO)
	cam.make_current()
	cat = Cat.new()
	cat.town = town
	add_child(cat)
	cat.look.set_scar(memory.scar)
	veil.watch(cam, cat, dressed)
	cat.sea.connect(func() -> void:
		if flow.fight == null:                         # in a fight he climbs out where his turn began (flow.gd)
			_died.call_deferred("sea"))
	cat.touched.connect(func(fallen: float) -> void:
		if fallen > 0.5:
			feel.land(cat.position, fallen)
			Sound.play("land", cat.position, fallen))
	cat.jumped.connect(func() -> void: Sound.play("jump", cat.position))
	cat.look.feel.stepped.connect(func() -> void:
		var x := floori(cat.position.x)
		var z := floori(cat.position.z)
		if not town.inside(x, z):                      # the road out goes on past the town's data
			return
		var up: bool = cat.position.y > town.ground[town.idx(x, z)] + 0.5
		Sound.play("step_cloth" if cat._on_cloth() else ("step_tile" if up else "step_stone"), cat.position))
	labels = CanvasLayer.new()
	add_child(labels)
	var layer := CanvasLayer.new()
	layer.layer = 2
	add_child(layer)
	street = Hud.Town.new()
	street.learned = hinted
	goal = Goal.new()
	goal.cam = cam
	street.add_child(goal)
	layer.add_child(street)
	pack = Pack.new()
	add_child(pack)
	veil.pack = pack
	hazards = Hazards.new()
	add_child(hazards)
	hazards.noise.connect(func(where: Vector3, radius: float) -> void: pack.noise(where, radius))
	hazards.thrown.connect(func(_by: String) -> void: feel.small())
	hazards.hurt.connect(func(_by: String) -> void:
		if flow.tux.hearts > 1:                        # the-day: a live wire never takes the last heart
			flow.tux.hearts -= 1
			feel.hurt(cat.position)
			Sound.play("bite", cat.position)
			_hearts())
	pack.watch(cat, func() -> bool: return cat.sneak or cat.velocity.length() < 0.2)
	walk_home = "calm" in pack
	if walk_home:                                      # the dogs' rule: nothing chases a cat that keeps beside the old cat
		pack.calm = func() -> bool: return cats.calms() or _abed
	flow = Flow.new()
	flow.learned = learned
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
	cats.gives_fish = today.drop_bait
	cats.act_done.connect(func(_who: String) -> void:
		beside = cats.with_tux.duplicate()
		_numbers()
		for at: Vector3 in pack.baits.duplicate():     # the fish he ate is gone from the street and from the dogs' noses
			if at.distance_to(cats.tom.position) <= 2.5:
				pack.eaten(at)
		today.spend("act"))
	cats.act_done.connect(func(_who: String) -> void: _goal())
	cats.sets_off.connect(func(stop: int) -> void:
		if stop > 0:                                   # [ASSUMPTION] the gate he tapped is still shut and he is off to the next stop: he shows how it is done
			gates.try(cats.old.position, Deal.STRENGTH[0]))
	cats.stop_walked.connect(_stop_walked)
	cats.home_lost.connect(func() -> void: pack.noise(cat.position, PACK_HEARS))     # he ran or fell behind on the walk home: the pack comes
	cats.taps.connect(func() -> void: Sound.play("dull_knock", cats.old.position))
	cats.stop_lost.connect(func(i: int) -> void:
		if i > 0 or not FIRST_STOP_FREE:
			today.spend("stop"))                           # the-day rule 19: the step is spent all the same
	cats.kitten_cries.connect(func() -> void: Sound.play("kitten_meow", cats.kitten.position))
	today.light_changed.connect(_light)
	today.dusk.connect(func() -> void:
		_melt(0.8)
		Look.set_grade("dusk", sun))
	today.find_taken.connect(_find)
	today.ham_eaten.connect(func(_ham: Dictionary, where: Vector3) -> void:
		pack.noise(where, M.HEAR_CRASH)                # as loud as a find (build rule 10)
		build.hams += 1
		_numbers()
		goal.say(_grown("push"))
		_goal())
	today.milk_drunk.connect(func() -> void:
		_heal())
	today.fish_changed.connect(func(small: int, big: bool) -> void:
		street.fish.set_fish(small, big)
		if small == 1 and not big:                     # the first playtest of the day: nothing said what a fish is for
			street.set_hint("bait", "Lay a small fish close to a dog, or where it looks: it leaves its post to eat"))
	today.fish_changed.connect(func(_small: int, _big: bool) -> void: _goal.call_deferred())
	today.fish_changed.connect(func(_small: int, big: bool) -> void: pack.carried = big)       # the pack follows the fish
	today.refused.connect(func(what: String) -> void: goal.say(FULL if what == "milk" else MOUTHFUL % today.CARRIES))
	today.big_fish_taken.connect(func() -> void:
		var had: int = pack.dogs.size()
		pack.fish_taken()
		for dog: Node3D in pack.dogs.slice(had):       # the pack that comes out: the fight and Tux's landing must know them too
			flow.know(dog)
			cat.dogs.append(dog))
	today.won.connect(_won)
	today.home_yet = func(whose: String) -> bool: return not alone_at(whose)
	ways = Ways.new()
	add_child(ways)
	flow.dog_flat.connect(func(dog: Node3D) -> void:
		if not last():                                 # the-end rule 2: a flat dog drops no fish on the last day
			today.dog_flat(dog))
	flow.dog_flat.connect(func(dog: Node3D) -> void:
		if index == 4 and dog.kind == "leader":
			ways.leader_flat())                        # the road is open
	flow.dog_flat.connect(func(dog: Node3D) -> void: lessons.saw("flat", dog.kind, dog.position))
	ways.out.connect(func(way: String) -> void:
		if index == 4 and not opening:                 # the-end: until the last day a way out ends nothing
			_out(way))
	flow.opened.connect(func() -> void:
		track.fight()
		hazards.frozen = true
		veil.also = beside.duplicate()
		cats.frozen = true
		today.set_physics_process(false)              # a cat that waits for its turn on a find does not take it
		for d: Dictionary in flow.fight.dogs:
			if not met.has(d.kind):
				met.append(d.kind))
	flow.ended.connect(func(how: String) -> void:
		hazards.frozen = false
		veil.also = []
		cats.frozen = false
		today.set_physics_process(not last())
		if today._holder == today.GROUND:
			today._big_off = true                      # the day stood still in the fight: a fish laid down in it can be picked up at once
		if flow.was_loud and not last():
			today.spend("loud")                        # the-day: a fight that got loud costs a step
		if flow.was_loud and cats.walking_home():
			cats.old_leaves()                          # dusk note, rule 6: a loud fight on that walk loses the old cat and his gift
		for dog: Node3D in flow.facts:
			var d: Dictionary = flow.facts[dog]
			if how != "lost" and d.state == "back":
				lessons.saw("back", dog.kind, dog.position)
				if lessons.left(dog, dog.kind, d.n):
					d.state = "flat"                   # it stays down until the kitten is done with it
		if how == "lost":
			_died.call_deferred("dog"))
	_built = get_children().filter(func(n: Node) -> bool: return not before.has(n))
	morning()


## Where the morning of this day finds him: the first beside the old cat, where the film leaves them, the next two where he lay down
## the night before (the owner's word: the days all began on one spot, "like nothing has happened"), the last at home on the roof.
func wakes(day_of := -1) -> Vector3:
	day_of = index if day_of < 0 else day_of
	var row: Dictionary = town.things_of(["home"])[0]
	var home := Vector3(row.x + 0.5, row.y, row.z + 0.5)
	if day_of == 1:
		return FILM.start_tux
	if not day_of in [2, 3] or slept.is_empty():
		return home
	var at := Vector3(slept.x + 0.5, slept.y, slept.z + 0.5)
	# never shut in: from his bed he can open every gate on the way home, and the deal has everything within reach of home
	return at if Deal.needs(month.stages[day_of].gates, floori(at.x), row.x) <= 2 + build.number("push") else home


## The morning again: Tux at home with every heart. The town stays as the day was dealt.
func morning() -> void:
	cat.put(wakes())
	_abed = not opening
	eye = cat.position
	zoom = TITLE_ZOOM if opening else 1.0          # a film ends on this frame, and play draws nearer from it
	feel.calm()
	Look.aim(cam, eye, zoom)                       # the title holds the tree, so the first frame must already look at him
	Engine.time_scale = 1.0
	gates.start(town, stage, dressed, solid_gates)     # before the dogs and the cats: they read from the town which gates are shut
	pack.start(town, stage)
	things.start(town, stage)
	hazards.start(town, stage, cat, dressed)
	Look.set_grade("noon", sun)
	today.set_physics_process(true)                # a death in the middle of a fight left it off
	street.light.visible = true
	street.light.modulate.a = 1.0
	today.start(town, stage, cat, pack, dressed, build.hams)
	cats.start(town, stage, cat, [] if opening else bonds.walks(index))
	pack.passes = [cat, cats.old]
	if index == 1 and not opening:
		cats.lead_on(FILM.start_kitten)
	lessons.start(cats.kitten, cat)
	beside = cats.with_tux.duplicate()             # a cat that had a night walks beside Tux from the morning
	ways.start(town, cat, pack)
	clock = 0.0
	if opening:
		cats.old.visible = false
		cats.tom.visible = false
	if last():                                     # the-end rules 1 and 2: no leader holds a fish, and nothing can be gained
		today._holder = ""
		for dog: Node3D in pack.dogs:
			if dog.kind == "leader":
				dog.look.feel.carry = false
		today.visible = false
		today.set_physics_process(false)
		street.light.visible = false
		street.light.modulate.a = 0.0               # the display shows its plates again by itself; the last day has no light to spend
	cat.dogs = pack.dogs.duplicate()
	_write()
	Music.morning()
	if last():
		Music.set_state("last_day", true)
	flow.morning()
	flow.tux.hearts = bonds.hearts() - memory.grey()         # fear: a death that bought nothing greys a heart for this morning
	_numbers()
	memory.morning(knows())
	_hearts()
	street.receipts.set_receipts(memory.receipts)
	street.light.set_light(3)
	street.days.set_days(0 if last() else days_left)
	_goal()
	hints.start(self)                              # it says the first-time lines below itself, and marks them as said
	if index == 1:
		goal.say(KEEP_UP)
	elif again == 0 and not opening:               # the owner: "why my 4 from previous round did not save?"
		var kept: Array = []
		for one: Array in [["HIT", flow.tux.hit, 0], ["LEAP", int(cat.leap), 0], ["PUSH", 2 + flow.push_more, 2]]:
			if one[1] > one[2]:
				kept.append("%s %d" % [one[0], one[1]])
		if not kept.is_empty():
			goal.say((HUNGRY if last() and build.hams > 0 else KEEPS) + " · ".join(PackedStringArray(kept)))
	if index == 1 and not opening:                 # the first playtest of the day: the goal was never said
		street.set_hint("pounce", "Drop on a dog from above. Take the leader's big fish to a cat before dusk")


func _hearts() -> void:
	street.hearts.set_hearts(flow.tux.hearts, bonds.hearts(), memory.grey())
	today.offer_milk(flow.tux.hearts < bonds.hearts())


## Milk: a heart back, and the grey one is whole again (the owner: "I need to drink milk indeed to ungrey them").
func _heal() -> void:
	memory.calm()
	flow.tux.hearts = mini(flow.tux.hearts + 1, bonds.hearts())
	_hearts()


func can_eat() -> bool:
	return today.small_fish > 0 and flow.tux.hearts < bonds.hearts() - memory.grey()


## [ASSUMPTION] The bait button held: he eats the small fish himself, and has a heart back. A grey one takes milk. In a fight it is his paw move.
func _eat() -> void:
	if not can_eat():
		if today.small_fish > 0:
			goal.say(GREY if memory.grey() > 0 else FULL)
		return
	if flow.fight != null and not flow.eats():
		return
	today.eat()
	flow.tux.hearts += 1
	_hearts()


func _light(left: int) -> void:
	street.light.set_light(left)
	if not last() and left < 3:
		_goal()                                        # the second line says the next step
	if left < 3:
		Music.light_spent(3 - left)
		Sound.play("light_spent")
		cats.light_spent(3 - left, int(FIRST_STOP_FREE))                     # the old cat sets off to his next stop


## A find is taken: it is loud, and one find adds 1 to the number of its mark (build rule 9).
func _find(find: Dictionary, where: Vector3) -> void:
	Sound.play("find_taken", where)
	pack.noise(where, M.HEAR_CRASH)
	build.take(find)                                   # shortcut: with three kept the oldest goes, the player is not asked which
	_numbers()
	goal.say(_grown(find.mark) if build.counts(find, _now()) else WHILE[find.cond])


## What the day asks for now, and where it is: the leader, then the nearest sleeping place; on the last day the nearest way out.
func _goal() -> void:
	if watch != null:                                  # the view is on another animal: that is the whole picture
		goal.set_goal("")
		goal.under = ""
		goal.also = {}
		return
	if opening and hunted:                             # an arrow to each: they are seen coming
		goal.set_goal(PACK, pack.dogs.filter(func(d: Node3D) -> bool: return d.hunt))
	elif last():
		goal.set_goal("GET OUT OF TOWN", ways.where[ways.nearest(cat.position, INF)], POINTS[2])
	elif today.has_big:
		var at := func(b: Dictionary) -> Vector3: return Vector3(b.x + 0.5, b.y, b.z + 0.5)
		var waits: bool = alone_at("old") and cats.old.visible          # the old cat is not home yet: his pointer is on him, where he waits
		var where := func(b: Dictionary) -> Vector3: return cats.old.position if waits and b.tag == "old" else at.call(b)
		var beds: Array = today._beds.duplicate()      # the places open today: a pointer to each, and the line names the cat he is nearest to
		beds.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return where.call(a).distance_to(cat.position) < where.call(b).distance_to(cat.position))
		goal.set_goal(WALK_HOME if waits and beds[0].tag == "old" else TONIGHT % BEDS.get(beds[0].tag, "A CAT"), beds.map(where), POINTS[1])
	elif today._holder == today.GROUND:                # the leader let go of it, or he put it down himself
		goal.set_goal(PICK_UP, today._big.position, "THE FISH")
	elif index == 1 and cats.leads():                  # story, the first day: "Keep up. I'll show you once." He walks to the first gate
		goal.set_goal(KEEP_UP, cats.old, "THE OLD CAT")
	elif index == 1 and cats.at_gate():
		goal.set_goal(AT_GATE, cats.old, "THE GATE")
	elif _wall() > _push() and today.ham() != null:
		goal.set_goal(EAT, today.ham(), "THE HAM")
	else:
		var leaders: Array = pack.dogs.filter(func(d: Node3D) -> bool: return d.kind == "leader")
		goal.set_goal(STEAL, leaders[0] if not leaders.is_empty() else null, POINTS[0])
	goal.under = _next()
	goal.also = _power()


## The second line: the one thing in his way here, or the next useful step.
func _next() -> String:
	if opening:
		return ""
	var push: int = 2 + flow.push_more
	if last():
		var way: String = ways.nearest(cat.position, INF)
		return WAY_OUT[way] % ([ways.needs[way], push] if way == "shutter" else [ways.needs[way]])
	if today.has_big:
		return ""
	push = _push()
	for one: Dictionary in gates._shut:                # only the gates no paw has opened yet
		if Vector2(one.gate.x - cat.position.x, one.gate.z - cat.position.z).length() < 5.0:
			return GATE_OPENS % [one.gate.weight, push] if push >= int(one.gate.weight) else GATE_SHUT % [one.gate.weight, push] + (GATE_HOLE if one.gate.hole else GATE_HAM if today.ham() != null else GATE_NOT_NOW)
	var out: String = ways.nearest(cat.position, 5.0)
	if out != "":
		return LATER[out] % ways.needs[out]
	if today._taken:
		return ""
	if today.light > 0 and index in [1, 2, 3] and not cats.grey in beside and cats.grey.visible and cats.grey.position.distance_to(cat.position) < NEAR_CAT:
		return GREY_WAY
	if index in [1, 2, 3] and not cats.tom in beside and cats.tom.visible and cats.tom.position.distance_to(cat.position) < NEAR_CAT:
		return TOM_WAY
	if index == 1 and cats.leads():
		return "HE SHOWS YOU THE WAY OUT OF THE HOME STREETS"
	if index == 1 and cats.at_gate():
		return SHOWS_GATE
	if index == 1 and cats.shows_pack() and cats.beside_old():
		return SHOWS
	if _wall() > push and today.ham() != null:
		return HAM % [_wall(), push]
	for t: Dictionary in today._things:
		if t.what == "find" and t.at.distance_to(cat.position) < FIND_NEAR:
			return FIND % String(t.find.mark).to_upper()
	return DROP_IT if pack.dogs.any(func(d: Node3D) -> bool: return d.kind == "leader" and d.down == "" and d.position.distance_to(cat.position) < MEET_R) else ""


## Build rule 4: a gate feels the highest Push among Tux and the cats beside him.
func _push() -> int:
	return beside.reduce(func(most: int, body: Node3D) -> int: return maxi(most, {"tom": 6, "grey": 1}.get(body.kind, 0)), 2 + flow.push_more)


## The heaviest shut gate between Tux and today's leader. The walls run from the hill to the sea, so this is a sum of columns.
func _wall() -> int:
	return Deal.needs(gates._shut.map(func(one: Dictionary) -> Dictionary: return one.gate), floori(cat.position.x), stage.leader.x)


## A paw on the gate beside him, or his whole weight.
func _push_gate() -> void:
	var tried: Dictionary = gates.try(cat.position, _push())
	if not tried.get("opened", true):
		hinted.erase("bat")                            # it shows once by itself, and again on every refusal
		street.set_hint("bat", "This gate needs a Push of %d, and yours is %d" % [tried.needed, _push()])


func _now() -> Dictionary:
	return {"beside": not beside.is_empty(), "wet": bool(stage.get("wet", false)), "last": last()}


func _grown(mark: String) -> String:
	return GROWS[mark] % {"hit": flow.tux.hit, "leap": int(cat.leap), "push": 2 + flow.push_more}[mark]


## The nearest thing that makes him stronger, on this side of every gate he cannot open: a second, small arrow (the owner: "how to get
## jump powerups too?"). None while the old cat leads, with the big fish, or where the large arrow is on the ham already.
func _power() -> Dictionary:
	if last() or today.has_big or (index == 1 and (cats.leads() or cats.at_gate())):
		return {}
	var shut: Array = gates._shut.map(func(one: Dictionary) -> Dictionary: return one.gate)
	var near: Array = today._things.filter(func(t: Dictionary) -> bool:
		return (t.what == "find" or (t.what == "ham" and _wall() <= _push())) and Deal.needs(shut, floori(cat.position.x), floori(t.at.x)) <= _push())
	if near.is_empty():
		return {}
	near.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.at.distance_squared_to(cat.position) < b.at.distance_squared_to(cat.position))
	return {"at": near[0].at, "word": ("PUSH" if near[0].what == "ham" else String(near[0].find.mark).to_upper()) + " POWER"}


## Tux's three numbers: what his finds add now, and the scar's 1 (build rules 5 and 9).
func _numbers() -> void:
	var now := _now()
	flow.tux.hit = build.number("hit", now) + int(memory.scar == "ear")
	cat.leap = build.number("leap", now) + int(memory.scar == "limp")
	flow.push_more = build.number("push", now) + int(memory.scar == "claw")
	flow.batted = build.batted(now) + int(memory.scar == "claw")
	street.build.set_build(flow.tux.hit, int(cat.leap), 2 + flow.push_more,
		build.finds.map(func(f: Dictionary) -> String: return String(f.mark).to_lower() + ("" if build.counts(f, now) else "?")), "", {"ear": "hit", "limp": "leap", "claw": "push"}.get(memory.scar, ""))


## The noise brings the pack (story, "The last day"). It waits for no turn, and each bite takes a heart in the street.
func _hunt() -> void:
	hunted = true
	pack.mustered.connect(func() -> void:
		if opening:
			goal.say(PACK))
	pack.hunt()
	pack.bit.disconnect(flow.bitten)
	pack.bit.connect(func(dog: Node3D) -> void:
		dog.frozen = false
		if not opening or flow.tux.hearts <= 0 or clock - _bit_at < BITES_APART:
			return
		_bit_at = clock
		flow.tux.hearts -= 1
		flow.killer = dog.kind
		flow._hurt()
		if flow.tux.hearts <= 0:
			_died.call_deferred("dog"))
	Sound.play("dog_notices", cat.position)
	Music.set_state("fight")


## Tux kept up with the old cat to the end of a stop (the day, rule 18). At the second, the low wall, today's dogs and
## their leader are drawn true: every round, where the pack will walk, and the leader's weak point and shrug, with no death.
## A death that day takes none of it back.
func _stop_walked(i: int) -> void:
	if i > 0 or not FIRST_STOP_FREE:
		today.spend("stop")
	if i != 1:
		return
	_trick()
	_trick()
	for dog: Node3D in pack.dogs:
		if not seen.has(dog.id):
			seen.append(dog.id)
	pack_seen = true
	_write()
	Sound.play("receipt")


## Story, "The next month": "a leader kills you with a trick you did not know. Each time the game writes the trick down,
## and you get past that leader on the next try." One thing he had not found is known now: its weak point, then its shrug.
func _trick() -> void:
	var known: Dictionary = flow.learned.get_or_add("leader", {})
	for what: String in ["weak", "shrug"]:
		var move := String(stage.leader.get(what, ""))
		if move != "" and known.get(move, "") != what:
			known[move] = what
			return


## What his deaths wrote on the town (regression rule 6): a cross where a dog killed him, cream dots along the round of
## every dog he has watched today, and coral diamonds where today's pack walks, once a death has seen it out.
func _write() -> void:
	for mark: Node in written.get_children():
		mark.free()
	for at: Vector3 in deaths:
		Marks.death(written).position = at
	for dog: Node3D in pack.dogs:
		if seen.has(dog.id):                           # `seen` is emptied on a new day: only a death brings it to a morning
			Marks.round_marks(written, dog._loop)
	if pack_seen:
		for dealt: Dictionary in stage.pack:
			Marks.round_marks(written, pack.round_of(dealt), true)


## The opening's death: how the player chose to die is kept as the scar, the town runs backwards, and day 1 begins.
func _month_back(by := "dog") -> void:
	opening = false
	if cat.is_on_floor():
		deaths.append(cat.position)                    # story: "You will not walk through the lane where you died"
	flow.morning()                                     # it closes a fight that is open
	cat.control = false
	memory.opening_death(ways.nearest(cat.position, INF))
	Music.death()
	feel.calm()
	set_process_unhandled_input(false)                 # interface rule 17: a film takes no input but its own skip
	pack.hunt(false)                                   # story: "the last thing on the screen is the kitten at the corner, alone, waiting"
	cats.frozen = true
	cats.kitten_waits(_ground_under(cats.kitten.position))
	cat.look.feel.state = "asleep"
	cats.kitten.look.feel.state = "sit"
	cats.kitten.look.feel.face_toward(cat.position - cats.kitten.position)
	goal.say("")
	watch = cats.kitten
	veil.also = [cats.kitten]                          # no rock and no house stands before it
	await get_tree().create_timer(WAITS, false).timeout
	var at := cat.position                             # the film opens where he died, with the kitten where it is
	if by != "sea":                                    # a bite can throw him: he lies on what is under him, not in the air
		at = _ground_under(at)
	var today_is: Dictionary = month.stages[1]
	await memory.play("a_month_back", {"town": town, "dressed": dressed, "cam": cam, "veil": veil, "over": _melt.bind(0.6), "days_left": days_left, "caption": DIED_OF.get(by, ""),
		"wakes": FILM.start_tux, "today": today_is, "story": {"marks": Month.places(town, at, cats.kitten.position, ways, today_is)},
		"hide": [cat, pack, things, flow, labels, street, today, cats, ways, hazards, gates, written]})
	flow.morning()                                     # a dog that bit in the wait before the film opened a fight: its grey and rings stayed on day 1 (owner's play)
	day(1)
	_keep_up()


## The film's last beat, in play itself: the old cat gets up, says his one line and goes, and Tux is the player's as he goes.
## The owner: "I would like the gameplay to start seamlessly right after the cat says it".
func _keep_up() -> void:
	var on := cats
	cats.lead_on(FILM.start_kitten, FILM.hollow)
	cats.frozen = true
	var dogs := pack
	dogs.process_mode = Node.PROCESS_MODE_DISABLED     # none walks into his picture
	veil.also = [cats.old]
	cats.old.set_physics_process(false)                # or his own step stands him up
	cats.old.look.feel.state = "asleep"
	cats.old.look.feel.face_toward(SAYS_FACE)
	cat.control = false
	cat.look.feel.face_toward(cats.old.position - cat.position)
	goal.say("")
	watch = cats.old
	eye = cats.old.position + SAYS_LOW
	zoom = SAYS_ZOOM
	Look.aim(cam, eye, zoom)
	await get_tree().create_timer(SAYS_T[0], false).timeout
	if cats != on:                                     # another day began
		return
	cats.old.set_physics_process(true)
	var line := Film.CatLine.new()
	street.add_child(line)
	Style.anchor(line, Control.PRESET_CENTER_BOTTOM, Vector2(0, 120))
	line.set_line("The old cat", SAYS)
	await get_tree().create_timer(SAYS_T[1], false).timeout
	if cats != on:
		return
	cats.old.look.feel.clear_facing()
	cat.look.feel.clear_facing()
	watch = null
	veil.also = []
	dogs.process_mode = Node.PROCESS_MODE_INHERIT
	cat.control = true
	cats.frozen = false
	await get_tree().create_timer(SAYS_T[2], false).timeout
	if cats == on:
		line.queue_free()
		goal.say(KEEP_UP)


func _ground_under(at: Vector3) -> Vector3:
	return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(at + Vector3.UP * 0.5, at + Vector3.DOWN * 40.0, 1)).get("position", at)


## The picture on the screen melts into the next one. [ASSUMPTION] The owner: "the seams make them feel like a tech demo". Dusk, the
## films and a new morning cut in before.
func _melt(seconds: float) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var over := CanvasLayer.new()
	over.layer = 90
	over.process_mode = Node.PROCESS_MODE_ALWAYS
	var shot := TextureRect.new()
	shot.texture = ImageTexture.create_from_image(get_viewport().get_texture().get_image())
	shot.set_anchors_preset(Control.PRESET_FULL_RECT)
	shot.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	over.add_child(shot)
	get_tree().root.add_child(over)                    # not among the day's nodes: a new day clears those
	for i in 3:                                        # building a day takes a long frame, and the fade must not pass inside it
		await over.get_tree().process_frame
	var fade := over.create_tween()
	fade.tween_property(shot, "modulate:a", 0.0, seconds)
	fade.tween_callback(over.queue_free)


## The first time in a day that he comes near the leader the street holds its breath, and the view goes to it.
func _meet(boss: Node3D) -> void:
	_met_leader = true
	var stood := {}
	for dog: Node3D in pack.dogs:
		stood[dog] = dog.frozen
		dog.frozen = true
	cat.control = false
	cats.frozen = true
	hazards.frozen = true
	watch = boss
	goal.say(MEET % boss.n)
	boss.look.feel.face_toward(cat.position - boss.position)
	boss.look.feel.act("bite")
	Sound.play("dog_notices", boss.position)
	feel.small()
	await get_tree().create_timer(MEET_T, false).timeout
	if watch != boss:                                  # a new day began
		return
	watch = null
	for dog: Node3D in stood:
		if is_instance_valid(dog):
			dog.frozen = stood[dog]
	cat.control = true
	cats.frozen = false
	hazards.frozen = false


## Tux lay down with the big fish at a sleeping place: the day is won. The dusk frame shows who got the fish.
func _won(place: Dictionary) -> void:
	var whose := String(place.get("tag", ""))
	slept = place.duplicate()
	if whose == "old":                                 # his place is empty in the morning, and "the kitten walks his round, calling for him": they wake at his first stop
		var stop: Vector2i = town.things_of(["old"]).filter(func(th: Dictionary) -> bool: return th.name == "stop-1")[0].round[-1]
		slept.merge({"x": stop.x - 3, "y": town.top[town.idx(stop.x - 3, stop.y)], "z": stop.y}, true)
	memory.calm()
	cat.control = false
	cats.frozen = true
	hazards.frozen = true
	var night: Dictionary = bonds.dusk(index, whose, alone_at(whose))    # shortcut: a place emptied by a loud fight still counts, but for the hollow
	build.day_won()
	lessons.night(night.gives if night.cat == "kitten" else [])      # every dusk: it writes down what the kitten finished today
	fish += today.small_fish
	set_process_unhandled_input(false)
	if with_title or films:                            # the night between the days: it holds its own dusk frame
		feel.calm()
		_melt(0.6)
		var story: Dictionary = bonds.story()
		story.kitten_finished = track.kinds.duplicate()
		var bed := wakes(index + 1)                    # the film's last picture is the frame play begins on
		story.marks = Month.bed_marks(bed, _by(bed, 0.9), _by(bed, -1.6))
		await memory.play(["first_ten_days", "second_ten_days", "last_ten_days"][index - 1], {"town": town, "dressed": dressed, "cam": cam,
			"over": _melt.bind(0.6), "days_left": days_left - 10, "story": story, "wakes": bed, "next": month.stages[index + 1], "place": place, "ways": ways.needs,
			"hide": [cat, pack, things, flow, labels, street, today, cats, ways, hazards, gates, written]})
	else:
		await Dusk.frame(self, place, night.cat)       # a test has no time for a film
	day(index + 1)


## A place beside his bed for another cat, `side` tiles to the east or on the nearest side that has a floor: some beds are narrow roofs.
func _by(bed: Vector3, side: float) -> Vector3:
	for off: Vector3 in [Vector3(side, 0, 0.6), Vector3(side, 0, -0.6), Vector3(-side, 0, 0.6), Vector3(-side, 0, -0.6), Vector3(signf(side) * 0.9, 0, -0.6)]:
		var at := bed + off
		if absf(Collide.height_at(town, at.x, at.z, bed.y + 0.5) - bed.y) < 0.1:
			return at
	return bed + Vector3(signf(side) * 0.7, 0, 0.3)


## The opening and the last day: the same town with nothing left to gain.
func last() -> bool:
	return opening or index == 4


## Tux would lie in this place alone. Dusk note, rule 4: only the cat he lies against gets the night, and the old cat is in
## his hollow at dusk only if Tux walked him home (rule 6).
func alone_at(whose: String) -> bool:
	return whose == "old" and walk_home and not cats.old_home()


## The end card's line for a cat that did not walk out (the end, rule 16). Its own rule kept it back only if it had the
## two nights; said of a cat that had fewer, that rule would be the wrong reason.
static func why(who: String, kept: String) -> String:
	return STAYS[who] if who == kept and STAYS.has(who) else NOT_KEPT % (NAMES[who][0].to_upper() + NAMES[who].substr(1))


## Tux is out of town by one of the three ways: the month ends.
func _out(way: String) -> void:
	memory.calm()
	feel.calm()
	cats.frozen = true
	hazards.frozen = true
	flow.morning()                                     # it closes a fight that is open
	cat.control = false                                # after it: closing a fight gives control back
	var who: Array = ["Tux"] + bonds.follows_out(way).map(func(c: String) -> String: return NAMES[c])
	var stayed: Array = bonds.stays_behind(way).map(func(c: String) -> String: return why(c, bonds.kept()))
	set_process_unhandled_input(false)
	if with_title or films:
		_melt(0.8)
		await Dusk.last(self, ["tux"] + bonds.follows_out(way), bonds.stays_behind(way), way)       # the-end rule 15: who is on the road out and who is not
	get_tree().paused = true
	Music.set_state("last_day", true)
	screens.end(", ".join(PackedStringArray(who)) + ": out by the " + way, memory.receipts, memory.mornings, fish, track.played(), str(seed_value), false, stayed)


## "Stay", held on the last day's morning card: the month ends, and the last day plays once more without Tux (the-end rules 9 to 14).
func _stay() -> void:
	get_tree().paused = false
	morning()
	memory.mornings -= 1                               # the day without you is not a morning of his
	var behind: String = bonds.kept()                  # the grown cat with two nights walks behind the kitten
	if behind == "tom":
		cats.tom.visible = false                       # game/stay/ brings its own
	cat.control = false
	var end: Dictionary = await Stay.play(self, track, behind)
	get_tree().paused = true
	var who: String = ("The kitten" + (" and " + NAMES[behind] if behind != "" else "") + ": out by the road") if end.out else "Nobody walked out"
	var stayed: Array = ["Tux stayed."]
	if not end.out:
		stayed.append("The kitten sits at the corner." if String(end.stopped_by) == "" else "The kitten was stopped by a %s it had never finished." % end.stopped_by)
	screens.end(who, memory.receipts, memory.mornings, fish, track.played(), str(seed_value), false, stayed)


## What the player knows now, for the receipt a death writes.
func knows() -> Dictionary:
	return {"learned": flow.learned.duplicate(true), "seen": seen.duplicate(), "met": met.duplicate()}


## Tux died: the death writes its receipt, and the morning starts again.
func _died(by: String) -> void:
	if not is_processing_unhandled_input():            # a film or a frame is playing: the day is already won or left
		return
	if opening:
		_month_back(by)
		return
	if by == "dog":
		deaths.append(cat.position)
	again += 1
	pack_seen = pack_seen or today._taken
	if by == "dog" and flow.killer == "leader" and index < 4:
		_trick()
	build.died()
	lessons.died()
	var line: String = memory.died({"by": by, "dog": flow.killer if by == "dog" else "", "place": "", "day": index, "knows": knows()})
	Music.death()
	if line != "":
		Sound.play("receipt")
	if not with_title:                                 # a test has no card to press
		morning()
		return
	feel.calm()                                        # a bite's hit-stop would leave the card running at a twentieth of its speed
	screens.morning(line, memory.receipts, memory.chance(build.finds, "tom" in bonds.walks(index), index), days_left, memory.mornings + 1, index == 4, flow.fell if by == "dog" else "")
	get_tree().paused = true                           # after the card: a pause card it closes would unpause the tree


func _process(dt: float) -> void:
	if _holds >= 0.0:
		_holds += dt
		if _holds >= HOLD:
			_holds = -1.0
			_eat()
	if not hinted.has("bat") and not last():           # the first playtest of the day: a gate's number explained nothing
		for gate: Dictionary in stage.gates:
			if not gate.open and int(gate.weight) <= _push() and Vector2(gate.x - cat.position.x, gate.z - cat.position.z).length() < 5.0:
				street.set_hint("bat", "A shut gate wears its weight: %d, and Tux's Push is %d. Walk into it" % [gate.weight, 2 + flow.push_more])
	_goal()                                            # the cat, the way out or the gate he is nearest to changes as he goes, and a leader drops the fish
	if (with_title or films) and not _met_leader and not last() and again == 0 and flow.fight == null and not today._taken and cat.control and cat.is_on_floor():
		for dog: Node3D in pack.dogs:
			if dog.kind == "leader" and dog.down == "" and dog.position.distance_to(cat.position) < MEET_R:
				_meet(dog)
				break
	# is_on_wall() alone is true beside any house: he has to be on his feet at the gate, with the stick held into it
	var into: bool = cat.control and flow.fight == null and cat.is_on_floor() and cat.is_on_wall() and not gates.near(cat.position).is_empty()
	_leaned = _leaned + dt if into and cat.get_wall_normal().dot(cat.wish()) < -0.5 else 0.0
	if _leaned >= LEAN and _leaned - dt < LEAN:        # once for each time he walks into it
		_push_gate()
	if _abed and cat.position.distance_to(wakes()) > 2.5:      # [ASSUMPTION] no dog goes for a cat that has not left his bed yet
		_abed = false
	if opening and not get_tree().paused:
		clock += dt
		if clock > PACK_COMES and not hunted:
			_hunt()
		if hunted and flow.fight != null and not flow.busy:
			flow._close("left")                        # the pack waits for no turn: a drop still hits, and the street does not stop
	for dog: Node3D in pack.dogs:                      # shortcut: a dog within 10 tiles counts as watched, ask the camera when the receipts read wrong
		if not seen.has(dog.id) and dog.position.distance_to(cat.position) < 10.0:
			seen.append(dog.id)
	var fight: Dictionary = flow.frame()
	lead = lead.lerp(Vector3(cat.velocity.x, 0, cat.velocity.z) * LEAD, 1.0 - exp(-4.0 * dt))      # [ASSUMPTION] eased, so a tap of the stick does not swing the view
	var to: Vector3 = fight.get("at", cat.position + lead)
	if watch != null:
		to = watch.position + (SAYS_LOW if watch == cats.old else Vector3.ZERO)
	elif fight.is_empty():                               # on a high edge it looks lower, or the street he would drop to is under the screen
		var low := to.y
		for ahead in range(1, 5):                      # the four tiles on the sea side of him
			var tile := Vector2i(floori(cat.position.x), floori(cat.position.z) + ahead)
			if town.inside(tile.x, tile.y) and town.standable(town.idx(tile.x, tile.y)):
				low = minf(low, town.top[town.idx(tile.x, tile.y)])
		to.y = clampf(low + 7.0, to.y - 5.0, to.y)     # [ASSUMPTION] a drop of 7 fits under him as it is; 5 lower still keeps a jump on screen
	eye.x = lerpf(eye.x, to.x, 1.0 - exp(-8.0 * dt))
	eye.z = lerpf(eye.z, to.z, 1.0 - exp(-8.0 * dt))
	eye.y = lerpf(eye.y, maxf(to.y, 0.0), 1.0 - exp(-4.0 * dt))      # slower, so a jump does not pump the screen; it does not follow him into the sea
	var here := Vector2i(floori(cat.position.x), floori(cat.position.z))
	var over: float = cat.position.y - town.ground[town.idx(here.x, here.y)] if town.inside(here.x, here.y) else 0.0
	var walk := OPENING_WIDE if opening else lerpf(STREET_ZOOM, ROOF_ZOOM, clampf((over - 2.0) / 4.0, 0.0, 1.0))
	zoom = lerpf(zoom, fight.get("zoom", (SAYS_ZOOM if watch == cats.old else 0.6) if watch != null else walk), 1.0 - exp((-5.0 if watch != null or not fight.is_empty() else -2.0) * dt))
	tilt = lerpf(tilt, fight.get("tilt", 0.0), 1.0 - exp(-5.0 * dt))
	Look.aim(cam, eye + feel.offset, zoom + feel.kick, 0.0, tilt)


func _unhandled_input(e: InputEvent) -> void:
	# A trigger sends an event for every small move: only the pull itself counts, or one pull lays down every fish.
	if e.is_action_pressed("bait") and Input.is_action_just_pressed("bait") and cat.control and flow.fight == null:      # in a fight the button is the flow's
		street.hint_done("bait")
		if today.has_big:
			today.put_down()                           # fight rule 22: it costs nothing. [ASSUMPTION] the bait button lays it down: no note names a button
		else:
			_holds = 0.0
	if e.is_action_released("bait") and _holds >= 0.0:
		_holds = -1.0
		if not cat.control or flow.fight != null:
			pass
		elif today.drop_bait() and not opening and cats.tom.position.distance_to(cat.position) <= 2.0:
			cats.fed_tom()                             # shortcut: within 2 tiles of him, not checked to be in front
	if e.is_action_pressed("bat") and today.has_big and cat.control and not flow.busy:
		today.put_down()                               # the interface note's table: Bat also puts the fish down
		return
	if e.is_action_pressed("bat") and flow.fight == null and cat.control and not ways.at_shutter(cat.position):
		_push_gate()
	if e.is_action_pressed("bat") and flow.fight == null and cat.control and ways.at_shutter(cat.position):
		ways.try_shutter(2 + flow.push_more)           # build: Push is 2 plus the finds and the scar
	if e.is_action_pressed("pause") and not screens.up():
		screens.pause(memory.receipts)
