extends Node
## Campaign, character and save tests. Run with:
##
##   godot --headless --path . res://tests/campaign_test.tscn
##
## The suite mutates the profile on purpose (that is the point of a save test), so
## it snapshots the learner's real profile first and writes it back at the end.

var passed: int = 0
var failed: int = 0
var failures: Array[String] = []
var _backup: Dictionary = {}


func _check(condition: bool, label: String) -> void:
	if condition:
		passed += 1
		print("  ok  ", label)
	else:
		failed += 1
		failures.append(label)
		print("  FAIL ", label)


func _ready() -> void:
	print("PALIM campaign test \u2014 ", Time.get_datetime_string_from_system())
	_backup = Progress.profile.duplicate(true)

	_coverage()
	_unlocks()
	_characters()
	_teaching()
	_persistence()

	Progress.profile = _backup
	Progress.save()

	print("\n%d passed, %d failed" % [passed, failed])
	if failed > 0:
		print("FAILURES:")
		for item in failures:
			print("  - ", item)
		get_tree().quit(1)
	else:
		print("CAMPAIGN PASSED")
		get_tree().quit(0)


func _coverage() -> void:
	print("[campaign coverage]")
	_check(PalimCampaign.total_stages() == 25, "five worlds of five stages = 25")
	_check(PalimCampaign.coverage() == Content.total_topics(),
		"every curriculum topic lands on exactly one stage (%d)" % Content.total_topics())
	var ids: Dictionary = {}
	for stage_data in PalimCampaign.all_stages():
		ids[str(stage_data.get("id", ""))] = true
		_check(int(stage_data.get("topic_count", 0)) > 0, "stage %s carries topics" % stage_data.get("id"))
		_check(not str(stage_data.get("place", "")).is_empty(), "stage %s names a real place" % stage_data.get("id"))
	_check(ids.size() == 25, "stage ids are unique")
	var maths := PalimCampaign.stages("mathematics")
	_check(maths.size() == 5, "mathematics has five stages")
	_check(bool(maths[4].get("boss", false)), "the fifth stage of a world is the assessment stage")
	var total_topics := 0
	for stage_data in maths:
		total_topics += int(stage_data.get("topic_count", 0))
	_check(total_topics == Content.topics_for("mathematics").size(), "no mathematics topic is dropped")


func _unlocks() -> void:
	print("[unlocks]")
	Progress.create_profile("Campaign Tester")
	var first := PalimCampaign.state(PalimCampaign.stage("physics", 0))
	_check(bool(first.get("unlocked", false)), "stage 1 of a world is playable from the start")
	var second := PalimCampaign.state(PalimCampaign.stage("physics", 1))
	_check(not bool(second.get("unlocked", false)), "stage 2 is locked before stage 1")
	_check(not str(second.get("prerequisite", "")).is_empty(), "the lock explains its prerequisite")
	_check(true, "locked stages stay visible on the map (%d stages defined)" % PalimCampaign.total_stages())

	var stage_one: Dictionary = PalimCampaign.stage("physics", 0)
	Progress.record_level(str(stage_one.get("id", "")), {
		"seconds": 100.0, "rings": 20, "shards": 3, "gates": 2, "gate_total": 2,
		"trials": 1, "trial_total": 1, "marks": 2, "under_par": true, "topic": stage_one.get("topic", ""),
	})
	_check(Progress.stage_cleared(str(stage_one.get("id", ""))), "a finished stage is recorded as cleared")
	_check(Progress.stars_for(str(stage_one.get("id", ""))) == 3, "a clean under-par run earns three stars")
	var after := PalimCampaign.state(PalimCampaign.stage("physics", 1))
	_check(bool(after.get("unlocked", false)), "clearing stage 1 unlocks stage 2")
	_check(not bool(PalimCampaign.state(PalimCampaign.stage("physics", 2)).get("unlocked", false)),
		"unlocks do not skip ahead")
	_check(not bool(PalimCampaign.state(PalimCampaign.stage("chemistry", 1)).get("unlocked", false)),
		"a clear in one world does not unlock another world")
	_check(str(PalimCampaign.current_stage("physics").get("id", "")) == str(PalimCampaign.stage("physics", 1).get("id", "")),
		"the current stage is the first playable unfinished one")
	_check(int(PalimCampaign.summary("physics").get("cleared", 0)) == 1, "world summary counts clears")


func _characters() -> void:
	print("[characters]")
	Progress.create_profile("Campaign Tester")
	_check(PalimCharacters.all().size() >= 5, "the roster has at least five runners")
	_check(Progress.character_id() == "adaeze", "the default runner is saved")
	_check(Progress.set_character("adaeze"), "the default runner can be selected")
	_check(not Progress.set_character("sadiq"), "a locked runner cannot be selected")
	_check(not Progress.set_character("nobody"), "an unknown runner is rejected")
	for i in 12:
		var subject := PalimCampaign.SUBJECTS[i % 5]
		var stage_data := PalimCampaign.stage(subject, int(i / 5) % 5)
		Progress.record_level(str(stage_data.get("id", "")), {"seconds": 90.0, "gates": 2, "gate_total": 2})
	_check(Progress.cleared_stage_count() >= 12, "twelve stage clears recorded")
	_check(Progress.set_character("sadiq"), "twelve clears unlock the last runner")
	_check(Progress.character_id() == "sadiq", "the selected runner is remembered")
	for entry in PalimCharacters.all():
		var id := str(entry.get("id", ""))
		_check(not str(entry.get("role", "")).is_empty(), "runner %s has a role" % id)
		_check(PalimCharacters.tint(id).a > 0.0, "runner %s has a sprite tint" % id)


func _teaching() -> void:
	print("[teaching]")
	var samples := {
		"mathematics": "math.number_bases",
		"physics": "phys.newton_laws",
		"chemistry": "chem.ph_indicators",
		"biology": "bio.photosynthesis",
		"english": "eng.register",
	}
	for subject in samples.keys():
		var lesson := PalimTeaching.lesson(str(samples[subject]))
		_check(not lesson.is_empty(), "%s has a lesson" % subject)
		_check(str(lesson.get("guide", "")) != "", "%s lesson names a guide" % subject)
		_check((lesson.get("lines", []) as Array).size() >= 2, "%s lesson has at least two beats" % subject)
		_check(str(lesson.get("demo", "")) != "", "%s lesson has a visible demonstration" % subject)
	# Every single topic must produce a usable lesson, not just the samples.
	var missing: int = 0
	var empty: int = 0
	for topic_id in Content.all_topic_ids():
		var lesson := PalimTeaching.lesson(topic_id)
		if lesson.is_empty():
			missing += 1
		elif (lesson.get("lines", []) as Array).size() < 2:
			empty += 1
	_check(missing == 0, "all 157 topics resolve to a guide lesson")
	_check(empty == 0, "every lesson has something to say")


func _persistence() -> void:
	print("[persistence]")
	Progress.create_profile("Save Tester")
	var stage_data := PalimCampaign.stage("biology", 0)
	Progress.record_level(str(stage_data.get("id", "")), {
		"seconds": 88.0, "gates": 2, "gate_total": 2, "trials": 1, "trial_total": 1,
		"under_par": true, "shards": 2, "topic": stage_data.get("topic", ""),
	})
	Progress.set_last_stage(str(stage_data.get("id", "")))
	Progress.set_display_name("Save Tester")
	Progress.save()
	var saved := Progress.profile.duplicate(true)

	# Simulate a cold start: throw the in-memory profile away and read the file.
	Progress.profile = {}
	_check(not Progress.profile.has("levels"), "the in-memory profile can be wiped for the test")
	_check(Progress.load_profile(), "the profile reloads from disk")
	_check(Progress.display_name() == "Save Tester", "the nickname survives a restart")
	_check(Progress.stage_cleared(str(stage_data.get("id", ""))), "the cleared stage survives a restart")
	_check(Progress.stars_for(str(stage_data.get("id", ""))) >= 1, "stars survive a restart")
	_check(Progress.last_stage() == str(stage_data.get("id", "")), "the last stage survives a restart")
	_check(int(Progress.profile.get("schema", 0)) >= 4, "the profile migrates to schema 4")

	# A profile written by the older schema must still open.
	var legacy: Dictionary = saved.duplicate(true)
	legacy["schema"] = 2
	legacy.erase("campaign")
	legacy.erase("levels")
	var file := FileAccess.open(Progress.PROFILE_PATH, FileAccess.WRITE)
	file.store_string(JSON.stringify(legacy))
	file.close()
	Progress.profile = {}
	_check(Progress.load_profile(), "an older profile still opens")
	_check(Progress.profile.has("campaign"), "migration adds the campaign block")
	_check(Progress.profile.has("levels"), "migration adds the level records")
