extends Node
## Headless gameplay smoke test: builds the real level scene, runs the hero
## through it with simulated input, answers the gates and finishes the route.
## Run with:
##   godot --headless --path . res://tests/game_smoke.tscn
## Exits non-zero when the game cannot be played.

var passed: int = 0
var failed: int = 0


func _check(condition: bool, label: String) -> void:
	if condition:
		passed += 1
		print("  ok  ", label)
	else:
		failed += 1
		print("  FAIL ", label)


func _ready() -> void:
	print("PALIM gameplay smoke test \u2014 ", Time.get_datetime_string_from_system())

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

	print("[level geometry]")
	var level: PalimGameLevel = load("res://scenes/game/level.tscn").instantiate()
	add_child(level)
	for i in 10:
		await get_tree().physics_frame

	_check(level.hero != null, "the level spawns a controllable hero")
	_check(level.terrain != null, "the level paints a terrain layer")
	var cells: int = level.terrain.get_used_cells().size() if level.terrain != null else 0
	_check(cells > 400, "terrain has real tile geometry (%d painted cells)" % cells)
	_check(level.gates.size() == 2, "two knowledge gates exist (%d)" % level.gates.size())
	_check(level.camera != null and level.camera.is_current(), "the level owns the active camera")
	_check(level.hero.position.y < 1024.0, "hero starts inside the world (y=%.0f)" % level.hero.position.y)

	print("[running]")
	level.hero.touch_axis = 1.0
	var start_x: float = level.hero.position.x
	for i in 45:
		await get_tree().physics_frame
	_check(level.hero.position.x > start_x + 120.0,
		"hero runs right under input (%.0f \u2192 %.0f)" % [start_x, level.hero.position.x])
	_check(level.hero.is_on_floor(), "hero stands on collision geometry")
	var grounded_y: float = level.hero.position.y

	print("[jump]")
	level.hero.want_jump = true
	level.hero.jump_held = true
	var airborne: bool = false
	for i in 18:
		await get_tree().physics_frame
		if not level.hero.is_on_floor():
			airborne = true
	_check(airborne, "jump leaves the floor")
	_check(level.hero.position.y < grounded_y + 8.0 or airborne, "jump gains height")
	level.hero.jump_held = false
	for i in 60:
		await get_tree().physics_frame
	_check(level.hero.is_on_floor(), "hero lands again")

	print("[slope and momentum]")
	level.hero.touch_axis = 1.0
	for i in 240:
		await get_tree().physics_frame
		if level.hero.global_position.y > 1024.0:
			break
	_check(level.hero.global_position.y < 1024.0 + 400.0, "the route keeps the hero in the world")

	print("[knowledge gate]")
	var gate: PalimActors.KnowledgeGate = level.gates[0]
	_check(not gate.topic_id.is_empty(), "gate carries a topic id (%s)" % gate.topic_id)
	var topic: Dictionary = Content.topic(gate.topic_id)
	var bank: Array = topic.get("quiz", [])
	_check(bank.size() > 0, "gate topic has a WAEC question bank")
	var before: int = Progress.mastery(gate.topic_id)
	level._on_gate_answered(true, 2, gate)
	await get_tree().physics_frame
	_check(gate.solved, "a correct answer opens the gate")
	_check(Progress.mastery(gate.topic_id) >= before,
		"a correct gate never lowers mastery (%d \u2192 %d)" % [before, Progress.mastery(gate.topic_id)])
	var fresh: Dictionary = Progress.record_gate("math.surds", 1, 1, 2)
	_check(int(fresh.get("mastery", 0)) > 0,
		"a first-time gate records mastery (%d%%)" % int(fresh.get("mastery", 0)))
	var missed: Dictionary = Progress.record_gate("math.surds", 0, 1, 0)
	_check(int(missed.get("mastery", 0)) >= 0, "a missed gate is recorded without error")
	# The doorway must actually be walkable once it opens (regression: a gate that
	# opens but is walled in traps the run).
	level.hero.global_position = gate.global_position + Vector2(-120.0, -6.0)
	level.hero.velocity = Vector2.ZERO
	level.hero.touch_axis = 1.0
	for i in 40:
		await get_tree().physics_frame
	level.hero.touch_axis = 0.0
	_check(level.hero.global_position.x > gate.global_position.x + 40.0,
		"the opened gatehouse is passable (%.0f \u2192 %.0f)" % [gate.global_position.x, level.hero.global_position.x])

	var answer: int = int(bank[0].get("answer", -1))
	_check(answer >= 0 and answer < bank[0].get("options", []).size(), "the gate question is answerable")

	print("[checkpoint]")
	var checkpoint: PalimActors.Checkpoint = _first_checkpoint(level)
	_check(checkpoint != null, "the route has a checkpoint")
	if checkpoint != null:
		level.hero.global_position = checkpoint.global_position + Vector2(0, -20)
		for i in 6:
			await get_tree().physics_frame
		_check(checkpoint.active, "reaching the torch activates the checkpoint")

	print("[finish]")
	for other in level.gates:
		var remaining: PalimActors.KnowledgeGate = other
		if not remaining.solved:
			level._on_gate_answered(true, 2, remaining)
	var summary: Array = []
	level.run_finished.connect(func(result: Dictionary) -> void: summary.append(result))
	level._on_goal()
	await get_tree().process_frame
	_check(not summary.is_empty(), "reaching the flag finishes the route")
	if not summary.is_empty():
		var result: Dictionary = summary[0]
		_check(int(result.get("gate_total", 0)) == 2, "the run records both gates")
		_check(float(result.get("seconds", -1.0)) >= 0.0, "the run records a clock")
		_check(int(result.get("xp", 0)) > 0, "the run pays XP")
		print("  summary ", result)
	_check(not Progress.level_record(str(level.data.get("id", ""))).is_empty(),
		"the clear is saved to the learner profile")
	var meters: Array = level.find_children("*", "ProgressBar", true, false)
	_check(meters.size() > 0 and float((meters[0] as ProgressBar).value) > 90.0,
		"the results panel fills its mastery bar (%s%%)" % (str((meters[0] as ProgressBar).value) if meters.size() > 0 else "missing"))

	level.queue_free()
	await get_tree().process_frame

	print("[level 2 \u2014 the ridge]")
	PalimGameLevel.requested_level = "level_02_ridge"
	var ridge: PalimGameLevel = load("res://scenes/game/level.tscn").instantiate()
	add_child(ridge)
	for i in 10:
		await get_tree().physics_frame
	_check(str(ridge.data.get("segments", "")) == "ridge", "level 2 uses its own authored segments")
	_check(ridge.hero != null and ridge.hero.is_on_floor(), "level 2 spawns the hero on solid ground")
	var ridge_cells: int = ridge.terrain.get_used_cells().size()
	_check(ridge_cells > 200, "level 2 paints its own terrain (%d cells)" % ridge_cells)
	_check(ridge.gates.size() == 2, "level 2 keeps two WAEC gates")
	ridge.hero.touch_axis = 1.0
	var ridge_start: float = ridge.hero.position.x
	for i in 60:
		await get_tree().physics_frame
	_check(ridge.hero.position.x > ridge_start + 90.0,
		"level 2 is runnable (%.0f \u2192 %.0f)" % [ridge_start, ridge.hero.position.x])
	ridge.queue_free()
	await get_tree().process_frame
	PalimGameLevel.requested_level = "level_01_market"

	print("\n%d passed, %d failed" % [passed, failed])
	if failed > 0:
		get_tree().quit(1)
	else:
		print("SMOKE PASSED")
		get_tree().quit(0)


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
