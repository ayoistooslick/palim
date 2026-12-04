extends Node
## Net — the only multiplayer surface the UI touches.
## Chooses a transport at boot (Supabase when configured, offline solo otherwise),
## mirrors room snapshots, and keeps an offline write queue in user://.

signal room_changed(room: Dictionary)
signal players_changed(players: Array)
signal connection(text: String)
signal failure(text: String)
signal round_event(event: Dictionary)

const CONFIG_PATH: String = "res://config/supabase.json"
const OVERRIDE_PATH: String = "user://supabase.json"
const QUEUE_PATH: String = "user://sync_queue.json"

var transport: PalimTransport = null
var room: Dictionary = {}
var players: Array = []
var configured: bool = false
var queue: Array[Dictionary] = []
var status_text: String = "Offline"


func _ready() -> void:
	var cfg: Dictionary = _load_config()
	configured = cfg.has("url") and str(cfg.get("url", "")).begins_with("http")
	if configured:
		var supabase := SupabaseTransport.new()
		supabase.configure(str(cfg["url"]), str(cfg.get("anon_key", "")))
		transport = supabase
	else:
		transport = OfflineTransport.new()
	add_child(transport)
	transport.session_ready.connect(_on_session_ready)
	transport.room_ready.connect(_on_room_ready)
	transport.room_snapshot.connect(_on_snapshot)
	transport.players_changed.connect(_on_players)
	transport.failed.connect(_on_failure)
	transport.status.connect(_on_status)
	transport.round_event.connect(func(event: Dictionary) -> void: round_event.emit(event))
	_load_queue()
	status_text = "Online" if configured else "Offline"
	if configured:
		transport.ensure_session(Progress.profile_id(), Progress.display_name())


func _load_config() -> Dictionary:
	for path in [OVERRIDE_PATH, CONFIG_PATH]:
		if not FileAccess.file_exists(path):
			continue
		var file := FileAccess.open(path, FileAccess.READ)
		if file == null:
			continue
		var parsed: Variant = JSON.parse_string(file.get_as_text())
		file.close()
		if typeof(parsed) == TYPE_DICTIONARY:
			return parsed as Dictionary
	return {}


func is_online() -> bool:
	return configured and transport != null and transport.is_live()


func display_status() -> String:
	return status_text


# --------------------------------------------------------------------------
# Session / rooms
# --------------------------------------------------------------------------

func start_session() -> void:
	if transport == null:
		return
	if configured:
		transport.ensure_session(Progress.profile_id(), Progress.display_name())
	else:
		transport.ensure_session(Progress.profile_id(), Progress.display_name())


func host(subject_id: String, topic_ids: Array, mode: String = "duel") -> void:
	if transport == null:
		return
	transport.create_room(subject_id, topic_ids, Progress.display_name(), mode)


func join(code: String) -> void:
	if transport == null:
		return
	var clean: String = code.strip_edges().to_upper()
	if clean.length() < 4:
		failure.emit("Room codes are six characters.")
		return
	transport.join_room(clean, Progress.display_name())


func leave() -> void:
	if transport != null:
		transport.leave_room()
	room = {}
	players = []
	room_changed.emit(room)


func submit(topic_id: String, question_id: String, correct: bool, ms: int, marks: int) -> void:
	if room.is_empty():
		return
	var payload: Dictionary = {
		"kind": "answer",
		"room_id": str(room.get("room_id", "")),
		"topic_id": topic_id,
		"question_id": question_id,
		"correct": correct,
		"ms": ms,
		"marks": marks,
		"at": int(Time.get_unix_time_from_system()),
	}
	if is_online():
		transport.submit_answer(topic_id, question_id, correct, ms, marks)
	else:
		queue.append(payload)
		_save_queue()
		if transport != null:
			transport.submit_answer(topic_id, question_id, correct, ms, marks)


func finish(won: bool) -> void:
	if room.is_empty():
		return
	if is_online():
		transport.finish_round(won)
	elif transport != null:
		transport.finish_round(won)


func publish(state: Dictionary) -> void:
	if transport != null:
		transport.publish_state(state)


func room_code() -> String:
	return str(room.get("code", ""))


func room_id() -> String:
	return str(room.get("room_id", ""))


func is_host() -> bool:
	return bool(room.get("you_are_host", false))


# --------------------------------------------------------------------------
# Transport signal handlers
# --------------------------------------------------------------------------

func _on_session_ready(user_id: String) -> void:
	status_text = "Online"
	connection.emit("Connected as " + user_id.substr(0, 8))
	_flush_queue()


func _on_room_ready(snapshot: Dictionary) -> void:
	room = snapshot
	players = snapshot.get("players", [])
	room_changed.emit(room)
	players_changed.emit(players)


func _on_snapshot(snapshot: Dictionary) -> void:
	if snapshot.has("players"):
		players = snapshot["players"]
		players_changed.emit(players)
	room.merge(snapshot, true)
	room_changed.emit(room)


func _on_players(list: Array) -> void:
	players = list
	players_changed.emit(players)


func _on_failure(message: String) -> void:
	status_text = "Offline"
	failure.emit(message)


func _on_status(message: String) -> void:
	status_text = message
	connection.emit(message)


# --------------------------------------------------------------------------
# Offline queue
# --------------------------------------------------------------------------

func _load_queue() -> void:
	queue.clear()
	if not FileAccess.file_exists(QUEUE_PATH):
		return
	var file := FileAccess.open(QUEUE_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) == TYPE_ARRAY:
		for entry in parsed:
			queue.append(entry)


func _save_queue() -> void:
	var file := FileAccess.open(QUEUE_PATH, FileAccess.WRITE)
	if file == null:
		return
	file.store_string(JSON.stringify(queue))
	file.close()


func _flush_queue() -> void:
	if queue.is_empty() or transport == null or not is_online():
		return
	var pending: Array[Dictionary] = queue.duplicate()
	queue.clear()
	_save_queue()
	for entry in pending:
		if str(entry.get("kind", "")) == "answer":
			transport.submit_answer(
				str(entry.get("topic_id", "")),
				str(entry.get("question_id", "")),
				bool(entry.get("correct", false)),
				int(entry.get("ms", 0)),
				int(entry.get("marks", 1))
			)


func clear_cache() -> void:
	queue.clear()
	_save_queue()
	if FileAccess.file_exists(QUEUE_PATH):
		DirAccess.remove_absolute(QUEUE_PATH)
	if transport is SupabaseTransport:
		var supabase: SupabaseTransport = transport
		supabase.leave_room()
	room = {}
	players = []
