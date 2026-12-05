extends Node
## ContentDB — every authored word lives in res://data as JSON, never in this script.
## Stable IDs are the join key between curriculum, story, progress and multiplayer.

const CURRICULUM_PATH: String = "res://data/curriculum.json"
const WORLD_PATH: String = "res://data/world.json"
const SUBJECT_DIR: String = "res://data/subjects"

var curriculum: Dictionary = {}
var world: Dictionary = {}
var subjects: Array[Dictionary] = []
var topics: Dictionary = {}          ## topic_id -> topic dictionary (with "episode")
var load_errors: Array[String] = []


func _ready() -> void:
	reload()


func reload() -> void:
	curriculum = _read_json(CURRICULUM_PATH)
	world = _read_json(WORLD_PATH)
	subjects.clear()
	topics.clear()
	load_errors.clear()

	if curriculum.is_empty():
		load_errors.append("Could not read " + CURRICULUM_PATH)
		return
	if world.is_empty():
		load_errors.append("Could not read " + WORLD_PATH)
	if world.get("districts", []).size() != 5:
		load_errors.append("World layer does not contain five districts")

	for raw_subject in curriculum.get("subjects", []):
		var meta: Dictionary = raw_subject
		var subject_id: String = str(meta.get("id", ""))
		var path: String = "%s/%s.json" % [SUBJECT_DIR, subject_id]
		var pack: Dictionary = _read_json(path)
		if pack.is_empty():
			load_errors.append("Missing subject pack: " + path)
			continue
		var row: Dictionary = meta.duplicate(true)
		var pack_topics: Array = pack.get("topics", [])
		row["sections"] = pack.get("sections", [])
		row["topic_count"] = pack_topics.size()
		subjects.append(row)
		for raw_topic in pack_topics:
			var topic: Dictionary = raw_topic
			var topic_id: String = str(topic.get("id", ""))
			if topic_id.is_empty():
				load_errors.append("Topic without id in " + path)
				continue
			if topics.has(topic_id):
				load_errors.append("Duplicate topic id: " + topic_id)
				continue
			topic["subject"] = subject_id
			topics[topic_id] = topic


func _read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var text := file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		load_errors.append("Invalid JSON: " + path)
		return {}
	return parsed as Dictionary


func subject(subject_id: String) -> Dictionary:
	for s in subjects:
		if str(s.get("id", "")) == subject_id:
			return s
	return {}


func topic(topic_id: String) -> Dictionary:
	return topics.get(topic_id, {})


func has_topic(topic_id: String) -> bool:
	return topics.has(topic_id)


func episode(topic_id: String) -> Dictionary:
	var t: Dictionary = topic(topic_id)
	return t.get("episode", {})


func mission(topic_id: String) -> Dictionary:
	var t: Dictionary = topic(topic_id)
	return t.get("mission", {})


func districts() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for raw in world.get("districts", []):
		out.append(raw)
	return out


func district(district_id: String) -> Dictionary:
	for d in districts():
		if str(d.get("id", "")) == district_id:
			return d
	return {}


func characters() -> Dictionary:
	return world.get("characters", {})


func character(character_id: String) -> Dictionary:
	return characters().get(character_id, {})


func metaphor(metaphor_id: String) -> Dictionary:
	return world.get("metaphors", {}).get(metaphor_id, {})


func looks() -> Dictionary:
	return world.get("looks", {})


func skills() -> Array:
	return world.get("skills", [])


func city() -> Dictionary:
	return world.get("city", {})


func topics_for(subject_id: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for s in subjects:
		if str(s.get("id", "")) != subject_id:
			continue
		for raw_id in s.get("topic_ids", []):
			var t: Dictionary = topic(str(raw_id))
			if not t.is_empty():
				out.append(t)
		break
	if out.is_empty():
		# Fallback: scan all topics by subject tag (keeps order of insertion).
		for id in topics.keys():
			var t2: Dictionary = topics[id]
			if str(t2.get("subject", "")) == subject_id:
				out.append(t2)
	return out


func all_topic_ids() -> Array[String]:
	var out: Array[String] = []
	for s in subjects:
		for raw_id in s.get("topic_ids", []):
			out.append(str(raw_id))
	return out


func total_topics() -> int:
	return topics.size()


func badge_catalog() -> Array[Dictionary]:
	var doc := _read_json("res://data/badges.json")
	var list: Array[Dictionary] = []
	for b in doc.get("badges", []):
		list.append(b)
	return list
