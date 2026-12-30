extends SceneTree
## Checks the animals: every kind builds, every state and action runs for sixty frames, every piece keeps a
## finite position, and Tux's scars still set. Any script error shows in the log, so count its error lines.
##   From the repository root: godot --headless --fixed-fps 60 --path . --script res://look/animals/selftest.gd

const Animal := preload("res://look/animals/animal.gd")
const Bird := preload("res://look/animals/bird.gd")
const Probe := preload("res://look/anim/probe.gd")

var _fails := 0


func _init() -> void:
	_run()


func _ok(good: bool, what: String) -> void:
	if not good:
		_fails += 1
		printerr("ERROR selftest: ", what)


func _finite(n: Node) -> bool:
	if n is Node3D and not (n as Node3D).transform.is_finite():
		return false
	return n.get_children().all(_finite)


func _run() -> void:
	var all: Array = []
	for k: String in Animal.KINDS:
		var body := Node3D.new()
		root.add_child(body)
		var a := Animal.make(k)
		body.add_child(a)
		a.feel.ray = Probe.flat(0.0)
		a.feel.settle()
		all.append(a)
		_ok(a.get_child_count() > 0, k + " did not build")
	var runs: Array = []
	for s: String in Animal.STATES:
		runs.append([s, ""])
	for act: String in Animal.ACTIONS:
		runs.append(["", act])
	for r: Array in runs:
		for a in all:
			a.feel.state = r[0]
			if r[1] != "":
				a.feel.act(r[1])
		for i in 60:
			await process_frame
		for a in all:
			_ok(_finite(a), "%s has a piece with no finite position in state '%s' action '%s'" % [a.kind, r[0], r[1]])
	var tux: Node3D = all[0]
	for scar: String in Animal.SCARS:
		tux.set_scar(scar)
		await process_frame
		_ok(tux.scar == scar, "scar '%s' did not set" % scar)
	tux.feel.state = ""
	tux.feel.action = ""
	for step: Array in [[5.0, -1.0], [0.9, -15.0], [1.2, 11.0]]:      # a long fall onto a dog, and the throw back up
		tux.get_parent().position.y = step[0]
		tux.feel.feed(Vector3(0, step[1], 0), false)
		await physics_frame
		await physics_frame
	_ok(tux.feel.pose == "jump", "thrown up off a dog he shows '%s'" % tux.feel.pose)
	for k: String in Bird.KINDS:
		var bird := Bird.make(k)
		root.add_child(bird)
		for state: String in Bird.STATES:
			bird.state = state
			for i in 60:
				await process_frame
			_ok(_finite(bird), "%s has a piece with no finite position in state '%s'" % [k, state])
	print("selftest: %d kinds, %d states and actions, %d scars, 3 birds, %d failures" % [all.size(), runs.size(), Animal.SCARS.size(), _fails])
	quit(1 if _fails > 0 else 0)
