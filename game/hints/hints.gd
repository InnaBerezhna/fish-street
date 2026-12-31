extends Node
## One plain line about a button, at the moment it first matters, once a month. See README.md.
## Rules: features/interface/design.md, 3 and 4. It only reads the game.

const Style := preload("res://look/ui/style.gd")
const Fight := preload("res://look/ui/fight.gd")
const M := preload("res://levels/metrics.gd")

const QUIET := 60.0      # the note: no hint in the first minute. The brief asks for move and jump all the same
const WAIT := 5.0        # the note: met, and not done within 5 seconds
const SHOW := 5.0        # [ASSUMPTION] how long a line stays when the player does not do it; a long one longer, as in the street display
const READ := 35.0       # letters read in that time, the street display's own number
const REST := 1.0        # [ASSUMPTION] between two lines
const NEAR := 4.0        # [ASSUMPTION] "within a few tiles"
const GATE := 5.0        # as the lead's own gate hint had it
const WATCHED := 10.0    # a dog this near counts as met, as in main.gd

## id: [action in Style.NAMES or "" for words alone, words, seconds from the first meeting, in a fight]. The first that is due shows.
## [ASSUMPTION] What would be gone in 5 seconds (a dog below, an Again) does not wait.
## The lines of EARLY do not wait for the first minute: two playtests stood on the first morning with an empty screen.
const EARLY: Array[String] = ["leader", "push", "move", "jump", "step", "aim"]
const LINES := {
	"leader": ["", "The yellow arrow shows the way", 0.0, false],
	"push": ["", "Eat ham, or feed the big tomcat", 0.0, false],
	"old": ["", "Touch the old cat, follow him", 0.0, false],
	"drop": ["pounce", "Jump and land on the dog", 0.0, false],
	"put": ["bat", "Put the fish down, or just fight", 0.0, false],
	"sneak": ["sneak", "Sneak behind dogs. Yellow is their sight", 0.0, false],
	"hide": ["", "Weeds, baskets and boats hide you", 0.0, false],
	"bed": ["bait", "Lay it here to sleep alone", WAIT, false],
	"bait": ["bait", "A small fish lures a dog", 0.0, false],
	"eat": ["bait", "Hold: eat a fish, heal a heart", 0.0, false],
	"gate": ["bat", "Walk into the gate, or push it", 0.0, false],
	"move": ["", "", WAIT, false],                    # its words name the stick or the keys: see _words
	"jump": ["pounce", "Hold it to jump higher", WAIT, false],
	"step": ["", "", 0.0, true],                      # its words name the stick or the keys: see _words
	"aim": ["", "A move button aims. Again: do it", 0.0, true],
	"ring": ["", "Once more as the ring shuts: +1", 0.0, true],
	"block": ["pounce", "Bitten? Press as the ring shuts", 0.0, true],
	"again": ["", "Again! Jump and paw are back", 0.0, true],
	"teeth": ["", "Stand behind it: no bite back", 0.3, true],
	"eyes": ["", "It watches you: drop on it", 0.3, true],
	"mate": ["", "It watches you: use another cat", 0.3, true],
	"howl": ["", "Break its shields: no howl", 0.0, true],
	"guard": ["", "Every hit breaks a shield", 0.5, true],
	"end": ["end", "Nothing left: end your turn", 0.0, true],
}

var game: Node3D
var now := ""            # the id on screen, or ""
var over := {}           # ids shown or done: they never show again this month
var played := 0.0        # seconds the player has had the cat in hand

var _met := {}           # id: when its moment first came
var _left := 0.0
var _rest := 0.0
var _had_big := false
var _refused := false    # a gate has said "not enough"
var _layer := CanvasLayer.new()
var _prompt := Fight.Prompt.new()


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS          # it takes its line away when a card stops the tree
	_layer.layer = 2                                 # as the street display
	_prompt.visible = false
	_prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layer.add_child(_prompt)
	add_child(_layer)


## A new morning. What was shown or done stays so: the node lives as long as the month.
func start(main: Node3D) -> void:
	game = main
	_had_big = false
	_hide()
	if not _met.has("near leader"):                  # not found yet: this morning says again where it is
		over.erase("leader")
	for action: String in ["pounce", "bait", "bat"]:  # main.gd's own first-time lines: this node says them now
		game.street.learned[action] = true
	if not game.cat.jumped.is_connected(_jumped):    # each day has a new cat
		game.cat.jumped.connect(_jumped)
		game.cat.landed_on.connect(_landed_on)


func _jumped() -> void:
	_done("jump")


func _landed_on(_dog: Node3D, _top: float, _street: bool, _timed: bool) -> void:
	_done("drop")


func _process(dt: float) -> void:
	_refused = _refused or is_instance_valid(game.gates._chip)      # the gate's own line is up now: this one comes after it
	if not _open():
		_hide()
		return
	var fighting: bool = game.flow.fight != null
	if now != "" and LINES[now][3] != fighting:
		_hide()
	played += dt
	_watch(fighting)
	if now != "":
		_left -= dt
		if _left <= 0.0:
			_hide()
		return
	_rest -= dt
	for id: String in LINES:
		if over.has(id) or LINES[id][3] != fighting or (played < QUIET and not id in EARLY) or not _due(id):
			continue
		if not _met.has(id):
			_met[id] = played
		if played - _met[id] >= LINES[id][2] and _rest <= 0.0:
			_show(id)
			return


## The player has a cat in hand: no title, card, film, frame or dogs' side.
func _open() -> bool:
	if get_tree().paused or not game.street.visible or game.street.hint.is_visible_in_tree() or game.flow.hud.card.visible:      # a refused gate speaks through the street's own line, and the result of a fight stands where a hint would
		return false
	return not game.flow.busy if game.flow.fight != null else game.cat.control


# ---------------------------------------------------------------- when

func _due(id: String) -> bool:
	var cat: CharacterBody3D = game.cat
	var flow: Node = game.flow
	var today: Node3D = game.today
	var on: bool = cat.is_on_floor()
	match id:
		"leader":
			return game.index == 1 and not game.opening and not today.has_big
		"push":
			return _refused
		"old":
			return today.light > 0 and not today.has_big and not game.opening and game.cats.old.visible and cat.position.distance_to(game.cats.old.position) <= NEAR
		"move":
			return true
		"jump":
			return over.has("move") and on
		"drop":
			return on and not cat.carry and cat.dogs.any(func(d: Node3D) -> bool:
				return cat.position.y - d.home_y >= M.STOMP_MIN and _flat(d.position) <= NEAR)
		"sneak":
			return game.pack.dogs.any(func(d: Node3D) -> bool:
				return d.fan.visible and absf(cat.position.y - d.position.y) < M.SIGHT_UP and _flat(d.position) <= M.DOG[d.kind].see + NEAR)
		"hide":
			return on and _hide_near() and game.pack.dogs.any(func(d: Node3D) -> bool:
				return d.fan.visible and absf(cat.position.y - d.position.y) < M.SIGHT_UP and _flat(d.position) <= WATCHED)
		"put":
			return today.has_big and game.pack.dogs.any(func(d: Node3D) -> bool: return d.down == "" and _flat(d.position) <= WATCHED)
		"bed":
			return today.has_big and today._beds.any(func(b: Dictionary) -> bool: return game.alone_at(b.tag) and cat.position.distance_to(today._middle(b)) <= NEAR / 2.0)
		"bait":
			return today.small_fish > 0 and not today.has_big and game.pack.dogs.any(func(d: Node3D) -> bool: return d.down == "" and _flat(d.position) <= WATCHED)
		"eat":
			return game.can_eat()
		"gate":
			return game.gates._shut.any(func(g: Dictionary) -> bool:
				return absf(cat.position.y - g.solid[0].position.y) < game.gates.UP and _flat(Vector3(g.gate.x, 0, g.gate.z)) <= GATE)
		"guard":
			return _leader_up(func(_d: Dictionary) -> bool: return true)
		"howl":
			return _leader_up(func(d: Dictionary) -> bool: return d.plan.get("word", "") == "howl")
		"teeth":
			return flow._chips.get("claw", [false]).back() and not _leader_up(func(d: Dictionary) -> bool: return is_same(d.eyes, flow.me))
		"eyes":
			return flow._chips.get("claw", [false]).back() and flow.fight.standing_cats().size() == 1 and _leader_up(func(d: Dictionary) -> bool: return is_same(d.eyes, flow.me))
		"mate":
			return flow._chips.get("claw", [false]).back() and flow.fight.standing_cats().size() > 1 and _leader_up(func(d: Dictionary) -> bool: return is_same(d.eyes, flow.me))
		"step":
			return flow.board.move == "" and not flow.me.planted
		"aim":
			return over.has("step") and flow.board.move == "" and ["pounce", "claw", "bat", "yowl"].any(_chip)
		"ring":
			return flow.board.move in ["pounce", "claw"]
		"block":
			return over.has("aim") and flow.board.move == "" and flow._bitten_here(flow.hand.position)
		"end":
			return not flow._chips.is_empty() and not ["pounce", "claw", "bat", "yowl"].any(_chip)
		"again":
			return not flow.fight._again.is_empty()
	return false


func _leader_up(what: Callable) -> bool:
	return game.flow.fight.active().any(func(d: Dictionary) -> bool: return d.kind == "leader" and d.state == "up" and what.call(d))


func _chip(move: String) -> bool:
	return game.flow._chips.get(move, ["", false, false])[1]


## A hide within this many tiles, on the ground he stands on.
func _hide_near(far := int(NEAR)) -> bool:
	var town: RefCounted = game.town
	var at := Vector2i(floori(game.cat.position.x), floori(game.cat.position.z))
	for z in range(at.y - far, at.y + far + 1):
		for x in range(at.x - far, at.x + far + 1):
			if town.inside(x, z) and game.pack.hides.has(town.idx(x, z)) and absf(town.ground[town.idx(x, z)] - game.cat.position.y) < 0.5:
				return true
	return false


func _flat(at: Vector3) -> float:
	return Vector2(at.x - game.cat.position.x, at.z - game.cat.position.z).length()


# ---------------------------------------------------------------- done

## What the player does by himself needs no hint.
func _watch(fighting: bool) -> void:
	var cat: CharacterBody3D = game.cat
	if Input.get_vector("left", "right", "up", "down").length() > 0.05:
		_done("move")
	if not game.opening and game.pack.dogs.any(func(d: Node3D) -> bool: return d.kind == "leader" and _flat(d.position) <= WATCHED):
		_met["near leader"] = played
		_done("leader")
	if cat.sneak:
		_done("sneak")
	if cat.is_on_floor() and _hide_near(0):
		_done("hide")
	if _had_big and not game.today.has_big:
		_done("put")
	_had_big = game.today.has_big
	if not game.pack.baits.is_empty():
		_done("bait")
	if Input.is_action_just_pressed("bat") and not game.gates.near(cat.position).is_empty():
		_done("gate")
	if fighting:
		if Input.get_vector("left", "right", "up", "down").length() > 0.05:
			_done("step")
		if game.flow.me.planted:
			_done("aim")
		if Input.is_action_just_pressed("end_turn"):
			_done("end")


func _done(id: String) -> void:
	over[id] = true
	if now == id:
		_hide()


# ---------------------------------------------------------------- the line

func _words(id: String) -> String:
	if id == "move":                                 # shortcut: the kit has no sign for the stick, give it one in Style.NAMES
		return "The left stick moves Tux" if Style.pad else "The arrow keys move Tux"
	if id == "step":
		return "The stick moves one tile" if Style.pad else "The arrow keys move one tile"
	return LINES[id][1]


func _show(id: String) -> void:
	over[id] = true
	now = id
	_left = SHOW * maxf(1.0, _words(id).length() / READ)
	_prompt.set_prompt(LINES[id][0], _words(id))
	Style.anchor(_prompt, Control.PRESET_BOTTOM_LEFT if LINES[id][3] else Control.PRESET_CENTER_BOTTOM)      # in a fight the chips have the right side
	_prompt.visible = true


func _hide() -> void:
	if now != "":
		_rest = REST
	now = ""
	_prompt.visible = false
