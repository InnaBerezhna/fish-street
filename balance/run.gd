extends SceneTree
## Runs every table of the balance report and ends with one line that begins RESULT.
##   godot --headless --path . --script res://balance/run.gd
##   ... -- --quick        a quarter of the seeds, for a look within a minute
##   ... -- --only 3       one question only (0 to 8; 0 is the pass or fail table)
##   ... -- --rules lab    the fight lab's rule set for every table (the default is the notes)
## The tables are printed, and also written to docs/last-run.md.

const Rules := preload("res://balance/rules.gd")
const Deal := preload("res://balance/deal.gd")
const Month := preload("res://balance/month.gd")
const Bots := preload("res://balance/bots.gd")
const Questions := preload("res://balance/questions.gd")


func _initialize() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var quick: bool = args.has("--quick")
	var only := -1
	var rules: String = "story"
	for i in args.size() - 1:
		if args[i] == "--only":
			only = int(args[i + 1])
		if args[i] == "--rules":
			rules = args[i + 1]
	var t0: int = Time.get_ticks_msec()
	var q := Questions.new()
	q.quick = quick
	q.base = Rules.named(rules)
	q.say("# The last run of the balance model")
	q.say("")
	q.say("Rule set for the main tables: %s. Seeds for each table: %s." % [rules, "a quarter (quick)" if quick else "full"])
	var months := 0
	for n in range(0, 9):
		if only < 0 or only == n:
			q.call("q%d" % n)
	months = q.months
	var secs: float = (Time.get_ticks_msec() - t0) / 1000.0
	var f := FileAccess.open("res://docs/last-run-%s%s.md" % [rules, "" if only < 0 and not quick else "-part"], FileAccess.WRITE)
	if f != null:
		f.store_string("\n".join(q.lines) + "\n")
		f.close()
	print("RESULT months=%d seconds=%.1f questions=%s rules=%s failed=%d" % [months, secs, "all" if only < 0 else str(only), rules, q.failed])
	quit(1 if q.failed > 0 else 0)
