extends "res://levels/checks/challenge/measure.gd"
## A quick look at the layout while building it: the data errors, the times that matter and the ways taken.
##   godot --headless --path . --script res://levels/tools/routes.gd -- [--map place_id] [--way]
## --map prints the place as text (tops, ground, things). --way prints the tiles of each way.

func _initialize() -> void:
	town = TownScript.new()
	town.load_places()
	for e: String in town.errors:
		print("DATA ", e)
	var args := OS.get_cmdline_user_args()
	if "--map" in args:
		var id: String = args[args.find("--map") + 1]
		for p: Dictionary in town.places:
			if p.id == id:
				for mode: String in ["tops", "ground", "things"]:
					print("--- ", mode)
					for l: String in town.ascii(p.ox, p.oz, p.ox + p.w, p.oz + p.d, mode):
						print(l)
	nav = NavScript.new()
	nav.build(town)
	N = nav.n
	var home := thing_node("home")
	var out := dij([home], {})
	for th: Dictionary in town.things:
		if th.type in ["leader", "way_out", "sleep", "find"]:
			_say("home > %s %s" % [th.type, th.tag], out, nav.node_at(th.x, th.z), args)
	for th: Dictionary in town.things:
		if th.type != "leader":
			continue
		var r := dij([thing_node("leader", th.tag)], {"fish": true})
		for s: Dictionary in town.things:
			if s.type == "sleep":
				_say("fish %s > %s" % [th.tag, s.tag], r, thing_node("sleep", s.tag), args)
	var lost := 0
	for a in N:
		if out.dist[a] < 0 and town.block_name(nav.n_cell[a]) != "seawall":
			lost += 1
			if lost <= 12:
				print("LOST ", loc(a), " y", nav.n_y[a])
	print("LOST tops: ", lost)
	quit()


func _say(what: String, r: Dictionary, to: int, args: PackedStringArray) -> void:
	if to < 0 or r.dist[to] < 0:
		print("WAY %s: none" % what)
		return
	var t := ""
	if "--way" in args:
		var p := nav.path(r.prev, to)
		for k in p.size():
			if k == 0 or k == p.size() - 1 or nav.n_y[p[k]] != nav.n_y[p[k - 1]] or k % 6 == 0:
				t += " %d,%d^%d" % [xz(p[k]).x, xz(p[k]).y - 2, nav.n_y[p[k]]]
	print("WAY %s: %.1f s%s" % [what, r.dist[to] / 1000.0, t])
