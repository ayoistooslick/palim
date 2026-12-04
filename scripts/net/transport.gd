class_name PalimTransport
extends Node
## Transport boundary. The app's screens only ever talk to Net (the autoload);
## Net talks to one of these. Supabase is the shipping implementation; a Nakama
## transport can replace it without touching any UI or progress code.

signal session_ready(user_id: String)
signal room_ready(room: Dictionary)
signal room_snapshot(room: Dictionary)
signal players_changed(players: Array)
signal round_event(event: Dictionary)
signal failed(message: String)
signal status(text: String)


func is_configured() -> bool:
	return false


func is_live() -> bool:
	return false


func ensure_session(_pseudonym: String, _display_name: String) -> void:
	failed.emit("Transport not implemented")


func create_room(_subject_id: String, _topic_ids: Array, _display_name: String, _mode: String) -> void:
	failed.emit("Transport not implemented")


func join_room(_code: String, _display_name: String) -> void:
	failed.emit("Transport not implemented")


func leave_room() -> void:
	pass


func submit_answer(_topic_id: String, _question_id: String, _correct: bool, _ms: int, _marks: int) -> void:
	pass


func finish_round(_won: bool) -> void:
	pass


func publish_state(_state: Dictionary) -> void:
	pass


func flush() -> void:
	pass


# --------------------------------------------------------------------------
# Shared helpers
# --------------------------------------------------------------------------

func _pseudonym_of(display_name: String) -> String:
	var trimmed: String = display_name.strip_edges()
	if trimmed.length() >= 2:
		return trimmed.substr(0, 18)
	return "Learner"


func _now_ms() -> int:
	return int(Time.get_unix_time_from_system() * 1000.0)
