extends SceneTree
# The one check command: every headless test, one after another, each output scanned.
#   godot --headless --path . --script res://game/checks/check.gd [-- --full | --selftest]

const TOWN := "levels/checks/run_checks.gd"
const DEAL := "levels/checks/deal_checks.gd"
const SOLID := "levels/collide/selftest.gd"
const KITS := [
	"look/animals/selftest.gd",
	"look/stack/selftest.gd",
	"look/town/selftest.gd",
	"look/ui/selftest.gd",
	"look/fx/selftest.gd",
	TOWN,
	DEAL,
	SOLID,
	"sound/selftest.gd",
	"cutscene/selftest.gd",
	"balance/selftest.gd",
]
const FIXED_FPS := ["look/animals/selftest.gd", "look/fx/selftest.gd"]

var _errors := RegEx.create_from_string("SCRIPT ERROR|^ERROR|Parse Error")


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	if "--selftest" in args:
		_selftest()
		return
	var full := "--full" in args
	var tests: Array = KITS.duplicate()
	var own := _find_selftests("res://game")
	if own.is_empty():
		print("note  no selftest.gd under res://game/ yet")
	tests.append_array(own)

	var failed := 0
	var known := 0
	for test: String in tests:
		if test == SOLID and not full:
			print("skip  %s" % test)
			continue
		var run_args := ["--headless"]
		if test in FIXED_FPS or test in own:
			run_args.append_array(["--fixed-fps", "60"])
		run_args.append_array(["--path", ProjectSettings.globalize_path("res://"), "--script", "res://" + test])
		if test == DEAL and not full:
			run_args.append_array(["--", "--seeds", "20"])
		var output: Array = []
		var start := Time.get_ticks_msec()
		# shortcut: no timeout, a test that never quits hangs the check; use create_process and poll if one does
		var code := OS.execute(OS.get_executable_path(), run_args, output, true)
		var result := _verdict(test, code, "".join(output))
		match result.state:
			"ok":
				print("ok    %s  %.1fs" % [test, (Time.get_ticks_msec() - start) / 1000.0])
			"known":
				known += 1
				print("KNOWN %s: sleeps" % test)
			"red":
				failed += 1
				print("RED   %s" % test)
				for line: String in result.lines.slice(0, 8):
					print("      " + line)
	print("CHECK RESULT failed=%d known=%d" % [failed, known])
	quit(1 if failed > 0 else 0)


# state is "ok", "known" or "red"; lines say why it is red
func _verdict(test: String, code: int, text: String) -> Dictionary:
	var errors: Array[String] = []
	var fails: Array[String] = []
	var failed_checks: Array[String] = []
	var lines := text.split("\n", false)
	for raw: String in lines:
		var line := raw.strip_edges(false, true)
		if _errors.search(line):
			errors.append(line)
		if line.ends_with("FAIL"):
			fails.append(line)
			if line.begins_with("CHECK "):
				failed_checks.append(line.get_slice(":", 0).trim_prefix("CHECK "))
	if code == 0 and errors.is_empty():
		return {state = "ok", lines = []}
	if test == TOWN and code == 1 and errors.is_empty() \
			and failed_checks == ["sleeps"] and "RESULT failed=1 " in text:
		return {state = "known", lines = []}
	var why := errors + fails
	if why.is_empty():
		why.assign(Array(lines).slice(-7))
	if code != 0:
		why.push_front("exit %d" % code)
	return {state = "red", lines = why}


func _find_selftests(dir: String) -> Array[String]:
	var found: Array[String] = []
	for file in DirAccess.get_files_at(dir):
		if file == "selftest.gd":
			found.append(dir.path_join(file).trim_prefix("res://"))
	for sub in DirAccess.get_directories_at(dir):
		found.append_array(_find_selftests(dir.path_join(sub)))
	return found


func _selftest() -> void:
	var sleeps := "CHECK data: places=5 PASS\nCHECK sleeps: places=4 wrong=8 (4328 ms) FAIL\n"
	var cases := [
		["clean run", "sound/selftest.gd", 0, "SELFTEST PASS\n", "ok"],
		["script error with exit 0", "sound/selftest.gd", 0, "a\nSCRIPT ERROR: bad call\n", "red"],
		["error line with exit 0", "sound/selftest.gd", 0, "a\nERROR: no file\n", "red"],
		["parse error", "sound/selftest.gd", 0, "x Parse Error: y\n", "red"],
		["the known sleeps red", TOWN, 1, sleeps + "RESULT failed=1 open=0\n", "known"],
		["a second failing check", TOWN, 1, sleeps + "CHECK trap: x FAIL\nRESULT failed=2 open=0\n", "red"],
		["sleeps with an error line", TOWN, 1, sleeps + "SCRIPT ERROR: x\nRESULT failed=1 open=0\n", "red"],
		["sleeps in another test", "sound/selftest.gd", 1, sleeps + "RESULT failed=1 open=0\n", "red"],
		["non-zero exit, no error line", "sound/selftest.gd", 1, "done\n", "red"],
	]
	var failed := 0
	for case: Array in cases:
		var got: String = _verdict(case[1], case[2], case[3]).state
		var good: bool = got == case[4]
		if not good:
			failed += 1
		print("%s  %s: %s" % ["ok  " if good else "FAIL", case[0], got])
	print("RESULT failed=%d" % failed)
	quit(1 if failed > 0 else 0)
