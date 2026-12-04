class_name OfflineTransport
extends PalimTransport
## Offline fallback. A room still opens, but it is just you: the campaign keeps
## working on a bus with no signal. Answers are queued by Net and replayed the
## moment a live transport is available.

var room: Dictionary = {}
var _answers: Dictionary = {}


func is_configured() -> bool:
	return false


func is_live() -> bool:
	return false


func ensure_session(pseudonym: String, _display_name: String) -> void:
	session_ready.emit("local:" + pseudonym)


func create_room(subject_id: String, topic_ids: Array, display_name: String, mode: String) -> void:
	room = {
		"room_id": "local-" + str(Time.get_ticks_usec()),
		"code": _make_code(),
		"subject": subject_id,
		"topic_ids": topic_ids,
		"mode": mode,
		"status": "lobby",
		"host_name": _pseudonym_of(display_name),
		"offline": true,
		"players": [{"name": _pseudonym_of(display_name), "score": 0, "you": true}],
		"round": 1,
	}
	players_changed.emit(room["players"])
	room_ready.emit(room)
	room_snapshot.emit(room)
	status.emit("Solo practice room. Answers will sync when you are online.")


func join_room(code: String, display_name: String) -> void:
	# No directory exists offline, so joining fails with a useful message.
	failed.emit("Joining a friend needs a connection. You can still open a solo room.")


func leave_room() -> void:
	room = {}


func submit_answer(topic_id: String, question_id: String, correct: bool, _ms: int, _marks: int) -> void:
	if room.is_empty():
		return
	var key: String = topic_id + ":" + question_id
	if _answers.has(key):
		return
	_answers[key] = correct
	var score: int = 0
	for k in _answers.keys():
		if bool(_answers[k]):
			score += 1
	var list: Array = room.get("players", [])
	for player in list:
		var p: Dictionary = player
		if bool(p.get("you", false)):
			p["score"] = score
	room["players"] = list
	room_snapshot.emit(room)


func finish_round(won: bool) -> void:
	if room.is_empty():
		return
	room["status"] = "finished"
	room["you_won"] = won
	room_snapshot.emit(room)


func publish_state(state: Dictionary) -> void:
	room.merge(state, true)
	room_snapshot.emit(room)


func _make_code() -> String:
	const ALPHABET: String = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
	var rng := Crypto.new()
	var bytes: PackedByteArray = rng.generate_random_bytes(6)
	var out: String = ""
	for b in bytes:
		out += ALPHABET[b % ALPHABET.length()]
	return out
