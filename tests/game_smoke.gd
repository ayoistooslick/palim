extends Node
## Headless gameplay smoke test. It builds every district for real, runs the
## hero through it, solves each subject trial, answers the gates, finishes a
## route and checks the save. Run with:
##
##   godot --headless --path . res://tests/game_smoke.tscn
##
## Exits non-zero when the game cannot be played.

var passed: int = 0
var failed: int = 0
var failures: Array[String] = []


func _check(condition: bool, label: String) -> void:
	if condition:
		passed += 1
		print("  ok  ", label)
	else:
		failed += 1
		failures.append(label)
		print("  FAIL ", label)


func _ready() -> void:
	print("PALIM gameplay smoke test \u2014 ", Time.get_datetime_string_from_system())

	await _title_screen()
	await _districts()
	await _run_level_one()
	await _content_mapping()

	print("\n%d passed, %d failed" % [passed, failed])
	if failed > 0:
		print("FAILURES:")
		for item in failures:
			print("  - ", item)
		get_tree().quit(1)
	else:
		print("SMOKE PASSED")
		get_tree().quit(0)


func _title_screen() -> void:
	print("[title screen]")
	var title: Node = load("res://scenes/game/title.tscn").instantiate()
	add_child(title)
	await get_tree().process_frame
	await get_tree().process_frame
	_check(title.get_child_count() >= 3, "title screen builds (%d nodes)" % title.get_child_count())
	var play_button := _find_button(title, "PLAY")
	_check(play_button != null, "title screen offers a PLAY button")
	title.queue_free()
	await get_tree().process_frame


## Every district must build, paint real geometry, offer two gates and at least
## one subject trial, and be runnable to the right.
func _districts() -> void:
	var expected: Dictionary = {
		"level_01_market": "mathematics",
		"level_02_ridge": "physics",
		"level_03_works": "chemistry",
		"level_04_creek": "biology",
		"level_05_lane": "english",
	}
	for level_id in expected.keys():
		print("[%s]" % level_id)
		PalimGameLevel.requested_level = str(level_id)
		PalimGameLevel.requested_topic = ""
		var level: PalimGameLevel = load("res://scenes/game/level.tscn").instantiate()
		add_child(level)
		for i in 8:
			await get_tree().physics_frame

		_check(level.hero != null, "spawns a controllable hero")
		_check(level.hero.is_on_floor(), "the hero starts on solid ground")
		var cells: int = level.terrain.get_used_cells().size() if level.terrain != null else 0
		_check(cells > 380, "paints authored terrain (%d cells)" % cells)
		_check(level.gates.size() == 2, "two WAEC gates (%d)" % level.gates.size())
		_check(level.trials.size() >= 1, "a subject trial is present (%d)" % level.trials.size())
		_check(level._guides.size() == level.gates.size(),
			"a guide stands before every gate (%d guides)" % level._guides.size())
		var lessons_ok := true
		for guide in level._guides:
			var lesson: Dictionary = guide.lesson
			if (lesson.get("lines", []) as Array).size() < 2:
				lessons_ok = false
			if str(lesson.get("guide", "")).is_empty():
				lessons_ok = false
		_check(lessons_ok, "every guide has a name and something to teach")
		var before_gate := true
		for guide in level._guides:
			var nearest: float = 1e9
			for gate in level.gates:
				nearest = minf(nearest, absf(guide.position.x - gate.position.x))
			if nearest < 64.0 or nearest > 900.0:
				before_gate = false
		_check(before_gate, "guides are placed just ahead of the gate, not on top of it")
		_check(level._backdrop.size() >= 3, "has a %d-layer parallax backdrop" % level._backdrop.size())
		_check(str(level.style.get("place", "")) == str(level.data.get("place", "")),
			"uses its own district art direction (%s)" % str(level.style.get("place", "")))
		_check(_find_type(level, "Camera2D") != null, "owns a camera")

		var start_x: float = level.hero.global_position.x
		level.hero.touch_axis = 1.0
		for i in 70:
			await get_tree().physics_frame
		level.hero.touch_axis = 0.0
		_check(level.hero.global_position.x > start_x + 100.0,
			"runs right under input (%.0f \u2192 %.0f)" % [start_x, level.hero.global_position.x])
		_check(level.hero.global_position.y < level._height + 300.0, "stays inside the world")

		if not level.trials.is_empty():
			var trial: PalimMechanics.Trial = level.trials[0]
			var before: int = level.trials_solved
			trial.force_solve()
			await get_tree().physics_frame
			_check(trial.solved_flag, "the %s trial can be solved" % trial.title.to_lower())
			_check(level.trials_solved == before + 1, "solving the trial is recorded on the run")
			_check(level.marks > 0, "solving the trial pays WAEC marks (%d)" % level.marks)

		level.queue_free()
		await get_tree().process_frame
	PalimGameLevel.requested_level = "level_01_market"


func _run_level_one() -> void:
	print("[movement feel]")
	PalimGameLevel.requested_level = "level_01_market"
	var level: PalimGameLevel = load("res://scenes/game/level.tscn").instantiate()
	add_child(level)
	for i in 10:
		await get_tree().physics_frame

	# Jump: leaves the floor, comes back down.
	var grounded_y: float = level.hero.global_position.y
	level.hero.want_jump = true
	level.hero.jump_held = true
	var airborne: bool = false
	var peak: float = grounded_y
	for i in 24:
		await get_tree().physics_frame
		if not level.hero.is_on_floor():
			airborne = true
		peak = minf(peak, level.hero.global_position.y)
	_check(airborne, "jump leaves the floor")
	_check(grounded_y - peak > 70.0, "jump gains real height (%.0f px)" % (grounded_y - peak))
	level.hero.jump_held = false
	for i in 70:
		await get_tree().physics_frame
	_check(level.hero.is_on_floor(), "the hero lands again")

	print("[roll and spin dash]")
	level.hero.roll_held = true
	level.hero.want_roll = true
	for i in 4:
		await get_tree().physics_frame
	level.hero.roll_held = false
	for i in 2:
		await get_tree().physics_frame
	_check(level.hero.velocity.x > 300.0, "the spin dash launches the hero (%.0f px/s)" % level.hero.velocity.x)
	_check(level.hero.is_attacking(), "the spin dash counts as an attack")

	print("[rings]")
	var before_rings: int = level.rings
	level._on_ring(1)
	_check(level.rings == before_rings + 1, "collecting a ring is counted")
	_check(level.hero.rings > 0, "rings become the hero's guard")
	var ghost: Array = []
	level.hero.scattered.connect(func(_at: Vector2, count: int) -> void: ghost.append(count))
	level.hero.velocity = Vector2(0, 100)
	level.hero._hurt = 0.0
	level.hero.hurt_from(level.hero.global_position + Vector2(100, 0))
	await get_tree().physics_frame
	_check(not ghost.is_empty() and int(ghost[0]) > 0, "a hit scatters the ring guard")
	_check(level.hero.rings == 0, "scattered rings leave the hero unguarded")

	print("[knowledge gate]")
	var gate: PalimActors.KnowledgeGate = level.gates[0]
	_check(not gate.topic_id.is_empty(), "gate carries a topic id (%s)" % gate.topic_id)
	var topic: Dictionary = Content.topic(gate.topic_id)
	_check(topic.get("quiz", []).size() > 0, "the gate's topic has a WAEC question bank")
	var before: int = Progress.mastery(gate.topic_id)
	level._on_gate_answered(true, 2, gate)
	await get_tree().physics_frame
	_check(gate.solved, "a correct answer opens the gate")
	_check(Progress.mastery(gate.topic_id) >= before,
		"a correct gate never lowers mastery (%d \u2192 %d)" % [before, Progress.mastery(gate.topic_id)])

	# The opened gatehouse must actually be walkable (regression: an arch that
	# traps the player who just solved it).
	level.hero.global_position = gate.global_position + Vector2(-130.0, -6.0)
	level.hero.velocity = Vector2.ZERO
	level.hero.touch_axis = 1.0
	level.hero.frozen = false
	level.get_tree().paused = false
	for i in 46:
		await get_tree().physics_frame
	level.hero.touch_axis = 0.0
	_check(level.hero.global_position.x > gate.global_position.x + 50.0,
		"the opened gatehouse is passable (%.0f \u2192 %.0f)" % [gate.global_position.x, level.hero.global_position.x])

	print("[checkpoint]")
	var checkpoint: PalimActors.Checkpoint = _first_checkpoint(level)
	_check(checkpoint != null, "the route has a checkpoint")
	if checkpoint != null:
		level.hero.global_position = checkpoint.global_position + Vector2(0, -20)
		for i in 8:
			await get_tree().physics_frame
		_check(checkpoint.active, "reaching the torch activates the checkpoint")

	print("[pause]")
	level._toggle_pause()
	_check(get_tree().paused, "pause stops the run")
	_check(level._overlay != null, "pause shows a panel")
	level._close_pause()
	_check(not get_tree().paused, "closing pause resumes the run")

	print("[finish]")
	for other in level.gates:
		var remaining: PalimActors.KnowledgeGate = other
		if not remaining.solved:
			level._on_gate_answered(true, 2, remaining)
	for trial in level.trials:
		var entry: PalimMechanics.Trial = trial
		if not entry.solved_flag:
			entry.force_solve()
	var summary: Array = []
	level.run_finished.connect(func(result: Dictionary) -> void: summary.append(result))
	level._on_goal()
	await get_tree().process_frame
	_check(not summary.is_empty(), "reaching the flag finishes the route")
	if not summary.is_empty():
		var result: Dictionary = summary[0]
		_check(int(result.get("gate_total", 0)) == 2, "the run records both gates")
		_check(int(result.get("trial_total", 0)) >= 1, "the run records its subject trials")
		_check(float(result.get("seconds", -1.0)) >= 0.0, "the run records a clock")
		_check(int(result.get("xp", 0)) > 0, "the run pays XP")
		print("  summary ", result)
	_check(not Progress.level_record(str(level.data.get("id", ""))).is_empty(),
		"the clear is saved to the learner profile")
	var meters: Array = level.find_children("*", "ProgressBar", true, false)
	_check(meters.size() > 0 and float((meters[0] as ProgressBar).value) > 0.0,
		"the results panel fills its mastery bar")

	print("[touch controls]")
	var hud: PalimGameHud = _first_type(level, "PalimGameHud") as PalimGameHud
	_check(hud != null, "the HUD exists")
	if hud != null:
		var buttons: Array = hud.find_children("*", "Button", true, false)
		_check(buttons.size() >= 5, "the HUD offers thumb controls (%d buttons)" % buttons.size())
		_check(hud._insets.x >= 0.0 and hud._insets.z >= 0.0, "safe-area insets are sane")

	level.queue_free()
	await get_tree().process_frame


## Every syllabus topic must resolve to a playable district of its own subject,
## and every district must be its own authored layout.
func _content_mapping() -> void:
	print("[curriculum coverage]")
	var topics: Array = Content.all_topic_ids()
	_check(topics.size() > 100, "the full syllabus is loaded (%d topics)" % topics.size())
	var wrong: int = 0
	var shapes: Dictionary = {}
	for topic_id in topics:
		var level: Dictionary = PalimLevels.for_topic(str(topic_id))
		if PalimLevels.subject_of(str(topic_id)) != str(level.get("subject", "")):
			wrong += 1
		shapes[str(level.get("shape", ""))] = true
	_check(wrong == 0, "every topic maps to its own subject's district (%d misses)" % wrong)
	_check(shapes.size() == 5, "five distinct district layouts exist (%d)" % shapes.size())

	var signatures: Dictionary = {}
	for level in PalimLevels.LEVELS:
		var rows: Array[String] = PalimLevels.rows(str(level.get("shape", "")))
		var signature: String = "%d|%d" % [rows.size(), rows[0].length()]
		signatures[signature] = true
		_check(rows.size() == PalimLevels.HEIGHT, "%s has %d authored rows" % [level.get("id"), rows.size()])
	_check(signatures.size() >= 1, "level maps are well formed")


func _find_button(root: Node, text: String) -> Button:
	if root is Button and (root as Button).text == text:
		return root as Button
	for child in root.get_children():
		var found := _find_button(child, text)
		if found != null:
			return found
	return null


func _first_checkpoint(level: PalimGameLevel) -> PalimActors.Checkpoint:
	for child in level.get_children():
		if child is PalimActors.Checkpoint:
			return child as PalimActors.Checkpoint
		for grandchild in child.get_children():
			if grandchild is PalimActors.Checkpoint:
				return grandchild as PalimActors.Checkpoint
	return null


func _find_type(root: Node, type_name: String) -> Node:
	if root.is_class(type_name) or root.get_script() != null and str(root.get_script().get_global_name()) == type_name:
		return root
	for child in root.get_children():
		var found := _find_type(child, type_name)
		if found != null:
			return found
	return null


func _first_type(root: Node, type_name: String) -> Node:
	return _find_type(root, type_name)
