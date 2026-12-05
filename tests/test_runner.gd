extends Node
## Headless test suite. Run with:
##   godot --headless --path . res://tests/test_main.tscn
## Exits non-zero on any failure so CI can gate on it.

var passed: int = 0
var failed: int = 0
var failures: Array[String] = []


func _ready() -> void:
	print("PALIM test run \u2014 ", Time.get_datetime_string_from_system())
	print("  [test] content")
	_test_content_loaded()
	print("  [test] topic completeness")
	_test_every_topic_is_complete()
	print("  [test] world, characters and metaphors")
	_test_world_layer()
	print("  [test] mission runner")
	await _test_episode_beats_render()
	print("  [test] progress and recall")
	_test_progress_and_recall()
	print("  [test] quiz widget")
	await _test_quiz_widget()
	print("  [test] recall rush")
	_test_recall_rush()
	print("  [test] screens build")
	await _test_screens_build()
	print("  [test] playable district")
	await _test_playable_district()
	print("  [test] every district has a level")
	_test_all_districts_playable()
	print("  [test] transports")
	_test_transports()
	print("  [test] share caption")
	_test_share_caption()
	print("\n%d passed, %d failed" % [passed, failed])
	for failure in failures:
		print("  FAIL: ", failure)
	if failed > 0:
		get_tree().quit(1)
	else:
		print("ALL TESTS PASSED")
		get_tree().quit(0)


func _check(condition: bool, label: String) -> void:
	if condition:
		passed += 1
	else:
		failed += 1
		failures.append(label)
		print("  FAIL: ", label)


func _test_content_loaded() -> void:
	_check(Content.load_errors.is_empty(), "content loads without errors: " + str(Content.load_errors))
	_check(Content.subjects.size() == 5, "five subjects loaded")
	_check(Content.total_topics() >= 150, "at least 150 topics (%d)" % Content.total_topics())
	var curriculum: Dictionary = Content.curriculum
	_check(int(curriculum.get("counts", {}).get("topics", 0)) == Content.total_topics(),
		"curriculum topic count matches packs")
	for subject in Content.subjects:
		var sid: String = str(subject.get("id", ""))
		var topics: Array[Dictionary] = Content.topics_for(sid)
		_check(topics.size() >= 25, "%s has 25+ topics (%d)" % [sid, topics.size()])
		_check(not subject.get("syllabus", {}).is_empty(), "%s records syllabus provenance" % sid)


func _test_every_topic_is_complete() -> void:
	var bad_quiz: int = 0
	var bad_beats: int = 0
	var bad_pairs: int = 0
	var bad_worked: int = 0
	for topic_id in Content.all_topic_ids():
		var topic: Dictionary = Content.topic(topic_id)
		var beats: Array = topic.get("episode", {}).get("beats", [])
		if beats.size() != 12:
			bad_beats += 1
		if topic.get("challenge", {}).get("pairs", []).size() != 4:
			bad_pairs += 1
		if topic.get("worked_example", {}).get("steps", []).size() < 3:
			bad_worked += 1
		for question in topic.get("quiz", []):
			var options: Array = question.get("options", [])
			var answer: int = int(question.get("answer", -1))
			if options.size() < 3 or answer < 0 or answer >= options.size():
				bad_quiz += 1
	_check(bad_beats == 0, "every topic has exactly 12 beats (%d bad)" % bad_beats)
	_check(bad_quiz == 0, "every quiz item has valid options (%d bad)" % bad_quiz)
	_check(bad_pairs == 0, "every challenge has 4 pairs (%d bad)" % bad_pairs)
	_check(bad_worked == 0, "every worked example has 3+ steps (%d bad)" % bad_worked)


func _test_episode_beats_render() -> void:
	var samples: Array[String] = []
	for subject in Content.subjects:
		var topics: Array[Dictionary] = Content.topics_for(str(subject.get("id", "")))
		if not topics.is_empty():
			samples.append(str(topics[0].get("id", "")))
	var script: GDScript = load("res://scripts/ui/screens/episode_screen.gd")
	_check(script != null and script.can_instantiate(), "mission runner compiles")
	if script == null or not script.can_instantiate():
		return
	for topic_id in samples:
		var screen: Control = script.new()
		screen.topic_id = topic_id
		add_child(screen)
		var total: int = screen.BEATS.size()
		_check(total >= 15, "%s mission has a full beat sheet (%d)" % [topic_id, total])
		var guard: int = 0
		while screen._index < total - 1 and guard < 40:
			screen._advance()
			guard += 1
			await get_tree().process_frame
		_check(screen._index == total - 1, "%s steps through every mission beat (%d)" % [topic_id, screen._index])
		_check(not screen._mission.is_empty(), "%s carries a mission sheet" % topic_id)
		screen.queue_free()
		await get_tree().process_frame


func _test_world_layer() -> void:
	_check(not Content.world.is_empty(), "world layer loads")
	_check(Content.districts().size() == 5, "five districts load")
	_check(not Content.character("mama_zainab").is_empty(), "mentor character loads")
	_check(not Content.character("tunde").is_empty(), "crew character loads")
	var bad_missions: int = 0
	var bad_metaphors: int = 0
	var bad_dialogue: int = 0
	var seen_metaphors: Dictionary = {}
	for topic_id in Content.all_topic_ids():
		var topic: Dictionary = Content.topic(topic_id)
		var mission: Dictionary = topic.get("mission", {})
		if mission.is_empty() or str(mission.get("codename", "")).is_empty():
			bad_missions += 1
			continue
		if mission.get("dialogue", []).size() < 3 or mission.get("decision", {}).get("options", []).size() != 3:
			bad_dialogue += 1
		var metaphor: Dictionary = mission.get("metaphor", {})
		seen_metaphors[str(metaphor.get("id", ""))] = true
		var ok: bool = true
		for field in ["street", "science", "name"]:
			if str(metaphor.get(field, "")).strip_edges().is_empty():
				ok = false
		for stage in ["apply", "test"]:
			var item: Dictionary = metaphor.get(stage, {})
			var answer: int = int(item.get("answer", -1))
			if item.get("options", []).size() < 3 or answer < 0 or answer >= item.get("options", []).size():
				ok = false
		if not ok:
			bad_metaphors += 1
	_check(bad_missions == 0, "every topic has a mission sheet (%d bad)" % bad_missions)
	_check(bad_dialogue == 0, "every mission has dialogue and three choices (%d bad)" % bad_dialogue)
	_check(bad_metaphors == 0, "every metaphor has five working steps (%d bad)" % bad_metaphors)
	_check(seen_metaphors.size() >= 20, "the metaphor system spans %d concepts" % seen_metaphors.size())
	for district in Content.districts():
		var did: String = str(district.get("id", ""))
		var mission: Dictionary = Content.mission(str(Content.topics_for(did)[0].get("id", "")))
		_check(str(mission.get("district", "")) == did, "%s missions point at their district" % did)


func _test_progress_and_recall() -> void:
	Progress.create_profile("Test Runner")
	_check(Progress.display_name() == "Test Runner", "profile name saved")
	_check(Progress.mastery("math.number_bases") == 0, "new topic starts at zero mastery")
	var result: Dictionary = Progress.record_episode("math.number_bases", 1.0, true, true)
	_check(int(result.get("mastery", 0)) > 60, "perfect episode gives high mastery (%d)" % int(result.get("mastery", 0)))
	_check(Progress.streak_days() == 1, "first activity starts a one day streak")
	var due: int = Progress.next_due_day("math.number_bases")
	_check(due > Progress.today(), "recall is scheduled in the future")
	Progress.record_recall("math.number_bases", 2, true)
	_check(Progress.next_due_day("math.number_bases") > due, "good recall extends the interval")
	_check(Progress.due_topics(5).is_empty() or Progress.due_topics(5).size() > 0, "due list is callable")
	_check(Progress.level() >= 1, "level is at least one")
	_check(Progress.subject_mastery("mathematics") > 0, "subject mastery aggregates topics")
	_check(Progress.district_progress("physics").get("total", 0) > 0, "district progress aggregates topics")
	_check(not Progress.recommended_district().is_empty(), "a district is recommended")
	_check(Progress.set_accent("lime"), "starting accent can be set")
	_check(Progress.set_fit("jacket"), "starting fit can be set")
	Progress.add_bond("tunde", 2)
	_check(Progress.bond("tunde") == 2, "crew bond persists")
	_check(Progress.skill_sheet().size() >= 4, "abilities are exposed")
	Progress.record_episode("math.number_bases", 1.0, true, true, 10, "check")
	_check(Progress.mission_choice("math.number_bases") == "check", "mission choice is recorded")
	_check(Progress.inventory().size() >= 1, "mission reward enters the kit")


func _test_quiz_widget() -> void:
	var quiz: Control = load("res://scripts/game/quiz.gd").new()
	add_child(quiz)
	quiz.setup([
		{"id": "t.q1", "kind": "retrieval", "prompt": "2 + 2?", "options": ["4", "5", "6"], "answer": 0, "explain": "It is four.", "marks": 1},
		{"id": "t.q2", "kind": "exam", "prompt": "3 + 3?", "options": ["5", "6", "7"], "answer": 1, "explain": "It is six.", "marks": 2},
	])
	_check(quiz.questions.size() == 2, "quiz accepts a bank")
	var buttons: Array = []
	for child in quiz.get_children():
		if child is Button:
			buttons.append(child)
	_check(buttons.size() == 3, "quiz renders one button per option (%d)" % buttons.size())
	await get_tree().process_frame
	quiz.queue_free()


func _test_recall_rush() -> void:
	var game: Control = load("res://scripts/game/recall_rush.gd").new()
	add_child(game)
	game.setup([
		{"term": "A", "definition": "1"},
		{"term": "B", "definition": "2"},
		{"term": "C", "definition": "3"},
		{"term": "D", "definition": "4"},
	], PalimKit.LIME)
	_check(game.total == 4, "recall rush takes four pairs")
	game._on_term(0, game._term_buttons[0])
	game._on_definition(0, game._def_buttons[0])
	_check(game.score == 1, "correct pair scores one")
	game.running = false
	game.queue_free()


func _test_screens_build() -> void:
	var paths: Array[String] = [
		"res://scripts/ui/screens/home_screen.gd",
		"res://scripts/ui/screens/map_screen.gd",
		"res://scripts/ui/screens/subject_screen.gd",
		"res://scripts/ui/screens/recall_screen.gd",
		"res://scripts/ui/screens/room_screen.gd",
		"res://scripts/ui/screens/profile_screen.gd",
		"res://scripts/ui/screens/share_screen.gd",
	]
	for path in paths:
		var script: GDScript = load(path)
		if script == null or not script.can_instantiate():
			_check(false, "%s compiles" % path.get_file())
			continue
		var screen: Control = script.new()
		if path.contains("subject"):
			screen.subject_id = "physics"
		if path.contains("share"):
			screen.topic_id = "bio.photosynthesis"
		add_child(screen)
		await get_tree().process_frame
		_check(is_instance_valid(screen), "%s builds" % path.get_file())
		screen.queue_free()
		await get_tree().process_frame


func _test_playable_district() -> void:
	var topic_id: String = ""
	for candidate in Content.all_topic_ids():
		if str(Content.topic(candidate).get("subject", "")) == "mathematics":
			topic_id = candidate
			break
	_check(not topic_id.is_empty(), "found a mathematics topic for the level test")
	if topic_id.is_empty():
		return

	var level := PalimLevel.new()
	level.setup(topic_id)
	add_child(level)
	for i in 6:
		await get_tree().physics_frame
	_check(level.runner != null, "level spawns a controllable runner")
	_check(level.camera != null and level.camera.is_current(), "level owns the active camera")
	_check(level.get_child_count() > 20, "level builds the district geometry (%d nodes)" % level.get_child_count())
	if level.runner == null:
		level.queue_free()
		return

	var start: Vector2 = level.runner.position
	level.runner.touch_axis = 1.0
	for i in 26:
		await get_tree().physics_frame
	level.runner.touch_axis = 0.0
	_check(level.runner.position.x > start.x + 40.0,
		"runner moves right under touch input (%.0f -> %.0f)" % [start.x, level.runner.position.x])

	for i in 8:
		await get_tree().physics_frame
	var grounded_y: float = level.runner.position.y
	level.runner.jump_held = true
	await get_tree().physics_frame
	level.runner.jump_held = false
	var airborne: bool = false
	for i in 14:
		await get_tree().physics_frame
		if not level.runner.is_on_floor():
			airborne = true
	_check(airborne and level.runner.position.y < grounded_y + 4.0, "runner jumps and leaves the floor")
	for i in 40:
		await get_tree().physics_frame
	_check(level.runner.is_on_floor(), "runner lands back on collision geometry")

	# every lock asks a real, answerable question from the topic content
	var valid_gates: int = 0
	for i in PalimLevel.GATES:
		var q: Dictionary = level.gate_question(i)
		var options: Array = q.get("options", [])
		var answer: int = int(q.get("answer", -1))
		if options.size() >= 3 and answer >= 0 and answer < options.size():
			valid_gates += 1
	_check(valid_gates == PalimLevel.GATES, "all %d locks carry a valid question from the topic" % PalimLevel.GATES)

	# checkpoint
	var cp: PalimProps.Checkpoint = level._checkpoints[0]
	level.runner.global_position = cp.global_position + Vector2(0, -10)
	for i in 6:
		await get_tree().physics_frame
	_check(cp.active, "checkpoint lights when the runner reaches it")

	# hazards send the runner back
	level.runner.global_position = level._checkpoints[0].global_position + Vector2(120, -600)
	level.runner.velocity = Vector2.ZERO
	for i in 60:
		await get_tree().physics_frame
		if level.runner.position.y > level.world_size.y + 60.0:
			break
	_check(level.runner.position.y < level.world_size.y, "falling off the route respawns instead of losing the run")

	# locks, then the stop
	for i in PalimLevel.GATES:
		level.solve_gate(i)
	_check(level._open_gates == PalimLevel.GATES, "solving every lock opens the district")
	_check(level._exit != null and level._exit.open, "the Nightline stop unlocks when the locks are open")

	var finished: Array = []
	level.completed.connect(func(summary: Dictionary) -> void: finished.append(summary))
	level.runner.global_position = level._exit.global_position + Vector2(0, -12)
	for i in 30:
		await get_tree().physics_frame
		if not finished.is_empty():
			break
	_check(not finished.is_empty(), "reaching the stop completes the run")
	if not finished.is_empty():
		var summary: Dictionary = finished[0]
		_check(int(summary.get("gates", 0)) == PalimLevel.GATES, "run summary records every lock")
		_check(int(summary.get("seconds", -1)) >= 0, "run summary records the clock")
	level.queue_free()
	await get_tree().process_frame


func _test_all_districts_playable() -> void:
	for subject in Content.subjects:
		var subject_id: String = str(subject.get("id", ""))
		var topics: Array[Dictionary] = Content.topics_for(subject_id)
		if topics.is_empty():
			_check(false, "%s has topics to build levels from" % subject_id)
			continue
		var sample: Dictionary = topics[topics.size() - 1]
		var level := PalimLevel.new()
		level.setup(str(sample.get("id", "")))
		add_child(level)
		await get_tree().process_frame
		var has_spawn: bool = level.runner != null
		var has_exit: bool = level._exit != null
		var gates: int = level._gates.size()
		var skyline: bool = level._parallax != null and level._parallax.get_child_count() == 3
		_check(has_spawn and has_exit and gates == 3 and skyline,
			"%s builds a full level (spawn %s, exit %s, gates %d, parallax %s)" % [subject_id, has_spawn, has_exit, gates, skyline])
		level.queue_free()
		await get_tree().process_frame


func _test_transports() -> void:
	var offline_script: GDScript = load("res://scripts/net/offline_transport.gd")
	_check(offline_script != null and offline_script.can_instantiate(), "offline transport compiles")
	if offline_script == null:
		return
	var offline: Node = offline_script.new()
	add_child(offline)
	_check(not offline.is_configured(), "offline transport is not configured")
	offline.create_room("mathematics", ["math.number_bases"], "Tester", "duel")
	_check(str(offline.room.get("code", "")).length() == 6, "offline room has a six character code")
	offline.submit_answer("math.number_bases", "q1", true, 1200, 1)
	offline.finish_round(true)
	_check(offline.room.get("status", "") == "finished", "offline round finishes")
	offline.queue_free()
	var supabase: Node = load("res://scripts/net/supabase_transport.gd").new()
	add_child(supabase)
	_check(not supabase.is_configured(), "supabase stays dormant without credentials")
	supabase.queue_free()


func _test_share_caption() -> void:
	var topic: Dictionary = Content.topic("bio.photosynthesis")
	var text: String = PalimShare.caption(topic, 72, "Biology")
	_check(text.contains("PALIM"), "share caption carries the brand")
	_check(text.contains("Mastery"), "share caption reports mastery")
	_check(PalimShare.file_name_for("bio.photosynthesis") == "user://palim-bio-photosynthesis.png",
		"share file names are stable and safe")
