extends SceneTree
## The level checks. Each prints one line of numbers and PASS or FAIL. The run exits 1 if any fails.
##   godot --headless --path . --script res://levels/checks/run_checks.gd
##   ... -- --places laundry,fish_market     only these places
##   ... -- --ascii laundry                  also print the place as text
##   ... -- --only reach,lanes                only these checks
##   ... -- --seeds 20                        how many seeds the dealt checks try (default 20)

const TownScript := preload("res://levels/town.gd")
const NavScript := preload("res://levels/nav.gd")
const M := preload("res://levels/metrics.gd")
const Lib := preload("res://levels/checks/check_lib.gd")

var failed := 0
var open_items := 0                # rules of the notes that this town cannot meet: printed, listed in the review, and not a failure


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var ids: Array = TownScript.PLACES
	var only: Array = []
	var ascii := ""
	var seeds := 20
	for k in args.size():
		if args[k] == "--places" and k + 1 < args.size():
			ids = Array(args[k + 1].split(","))
		if args[k] == "--only" and k + 1 < args.size():
			only = Array(args[k + 1].split(","))
		if args[k] == "--ascii" and k + 1 < args.size():
			ascii = args[k + 1]
		if args[k] == "--seeds" and k + 1 < args.size():
			seeds = int(args[k + 1])
	var t0 := Time.get_ticks_msec()
	var town := TownScript.new()
	town.load_places(ids)
	for e in town.errors:
		print("  DATA " + e)
	_line("data", "places=%d tiles=%dx%d things=%d errors=%d" % [town.places.size(), town.w, town.d, town.things.size(), town.errors.size()], town.errors.is_empty())
	if ascii != "":
		for p: Dictionary in town.places:
			if p.id == ascii or ascii == "all":
				for mode in ["tops", "ground", "things"]:
					print("--- %s: %s ---" % [p.id, mode])
					for l in town.ascii(p.ox, p.oz, p.ox + p.w, p.oz + p.d, mode):
						print(l)
	var nav := NavScript.new()
	nav.build(town, {"push": Lib.Deal.STRENGTH[3], "closed": Lib.Deal.NO_WAY})              # a cat that has eaten both hams: the whole town is open to it
	print("  graph: %d tops, %d walks, %d jumps, built in %d ms" % [nav.n, nav.walk_edges, nav.jump_edges, Time.get_ticks_msec() - t0])
	var lib := Lib.new()
	lib.setup(town, nav, seeds)
	for name: String in lib.CHECKS:
		if not only.is_empty() and not (name in only):
			continue
		var t1 := Time.get_ticks_msec()
		var r: Dictionary = lib.call("check_" + name)
		for note: String in r.get("notes", []):
			print("  " + note)
		if r.get("open", "") != "":
			open_items += 1
			print("OPEN %s: %s" % [name, r.open])
		_line(name, "%s (%d ms)" % [r.text, Time.get_ticks_msec() - t1], r.ok)
	print("RESULT failed=%d open=%d" % [failed, open_items])
	quit(1 if failed > 0 else 0)


func _line(name: String, text: String, ok: bool) -> void:
	if not ok:
		failed += 1
	print("CHECK %s: %s %s" % [name, text, "PASS" if ok else "FAIL"])
