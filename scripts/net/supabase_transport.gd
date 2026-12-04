class_name SupabaseTransport
extends PalimTransport
## Real cooperative multiplayer over Supabase.
##
##  * Anonymous auth (no email, no password) -> pseudonymous auth.uid()
##  * Room creation / joining goes through SECURITY DEFINER RPCs; the join code
##    never grants table access by itself.
##  * Room state lives in public.rooms / room_players / room_results (RLS scoped
##    to members) and is mirrored live over one Realtime channel per room.
##  * Every write is validated server-side; the client cannot award itself marks.

const SESSION_PATH: String = "user://supabase_session.json"

var base_url: String = ""
var anon_key: String = ""
var room_id: String = ""
var code: String = ""
var user_id: String = ""
var access_token: String = ""
var refresh_token: String = ""
var expires_at: int = 0
var joined: Dictionary = {}

var _ws: WebSocketPeer = null
var _ref: int = 0
var _heartbeat: Timer = null
var _want_socket: bool = false


func configure(url: String, key: String) -> void:
	base_url = url.strip_edges().trim_suffix("/")
	anon_key = key.strip_edges()
	_restore_session()


func is_configured() -> bool:
	return base_url.begins_with("http") and not anon_key.is_empty()


func is_live() -> bool:
	return is_configured() and not access_token.is_empty()


func _ready() -> void:
	_heartbeat = Timer.new()
	_heartbeat.wait_time = 25.0
	_heartbeat.timeout.connect(_send_heartbeat)
	add_child(_heartbeat)


# --------------------------------------------------------------------------
# Auth
# --------------------------------------------------------------------------

func _restore_session() -> void:
	if not FileAccess.file_exists(SESSION_PATH):
		return
	var file := FileAccess.open(SESSION_PATH, FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	var doc: Dictionary = parsed
	access_token = str(doc.get("access_token", ""))
	refresh_token = str(doc.get("refresh_token", ""))
	user_id = str(doc.get("user_id", ""))
	expires_at = int(doc.get("expires_at", 0))


func _store_session(payload: Dictionary) -> void:
	access_token = str(payload.get("access_token", access_token))
	refresh_token = str(payload.get("refresh_token", refresh_token))
	expires_at = int(Time.get_unix_time_from_system()) + int(payload.get("expires_in", 3600))
	var user: Dictionary = payload.get("user", {})
	if not user.is_empty():
		user_id = str(user.get("id", user_id))
	var file := FileAccess.open(SESSION_PATH, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify({
			"access_token": access_token,
			"refresh_token": refresh_token,
			"user_id": user_id,
			"expires_at": expires_at,
		}))
		file.close()


func ensure_session(pseudonym: String, display_name: String) -> void:
	if not is_configured():
		failed.emit("Multiplayer is not configured on this build.")
		return
	if not access_token.is_empty() and int(Time.get_unix_time_from_system()) < expires_at - 60:
		session_ready.emit(user_id)
		return
	if not refresh_token.is_empty():
		status.emit("Reconnecting")
		var refreshed: Dictionary = await _http(HTTPClient.METHOD_POST, "/auth/v1/token?grant_type=refresh_token",
			{"refresh_token": refresh_token}, true)
		if int(refreshed.get("code", 0)) == 200:
			_store_session(refreshed.get("body", {}))
			ensure_session(pseudonym, display_name)
			return
	status.emit("Creating a seat")
	var signup: Dictionary = await _http(HTTPClient.METHOD_POST, "/auth/v1/signup", {
		"data": {"palim_id": pseudonym, "display_name": display_name.substr(0, 18)},
	}, true)
	var body: Dictionary = signup.get("body", {})
	if int(signup.get("code", 0)) in [200, 201] and body.has("access_token"):
		_store_session(body)
		session_ready.emit(user_id)
		return
	failed.emit(_friendly_error(signup, "Could not open a multiplayer session"))


func _friendly_error(response: Dictionary, fallback: String) -> String:
	var code: int = int(response.get("code", 0))
	var body: Dictionary = response.get("body", {})
	var detail: String = str(body.get("msg", body.get("message", body.get("error_description", ""))))
	if code == 0:
		return fallback + " (network unreachable)"
	if detail.is_empty():
		return "%s (%d)" % [fallback, code]
	return "%s: %s" % [fallback, detail]


# --------------------------------------------------------------------------
# Rooms via RPC
# --------------------------------------------------------------------------

func create_room(subject_id: String, topic_ids: Array, display_name: String, mode: String) -> void:
	if access_token.is_empty():
		ensure_session("PALIM", display_name)
		await session_ready
	var response: Dictionary = await _rpc("palim_create_room", {
		"p_subject": subject_id,
		"p_topic_ids": topic_ids,
		"p_display_name": _pseudonym_of(display_name),
		"p_mode": mode,
	})
	if not _apply_room_response(response, "Could not open the room"):
		return
	room_ready.emit(joined)
	_open_socket()


func join_room(join_code: String, display_name: String) -> void:
	if access_token.is_empty():
		ensure_session("PALIM", display_name)
		await session_ready
	var response: Dictionary = await _rpc("palim_join_room", {
		"p_code": join_code.strip_edges().to_upper(),
		"p_display_name": _pseudonym_of(display_name),
	})
	if not _apply_room_response(response, "That code did not open a room"):
		return
	room_ready.emit(joined)
	_open_socket()


func _apply_room_response(response: Dictionary, fallback: String) -> bool:
	var code_num: int = int(response.get("code", 0))
	var body: Variant = response.get("body", {})
	if code_num != 200 or typeof(body) != TYPE_DICTIONARY:
		failed.emit(_friendly_error(response, fallback))
		return false
	var doc: Dictionary = body
	if doc.has("error"):
		failed.emit(str(doc["error"]))
		return false
	joined = doc
	room_id = str(doc.get("room_id", ""))
	code = str(doc.get("code", ""))
	room_snapshot.emit(doc)
	return true


func leave_room() -> void:
	_want_socket = false
	if _ws != null:
		_ws.close()
		_ws = null
	if _heartbeat != null:
		_heartbeat.stop()
	if not room_id.is_empty():
		var _r = await _rpc("palim_leave_room", {"p_room_id": room_id})
	room_id = ""
	code = ""
	joined = {}


func submit_answer(topic_id: String, question_id: String, correct: bool, ms: int, marks: int) -> void:
	if room_id.is_empty():
		return
	await _rpc("palim_submit_answer", {
		"p_room_id": room_id,
		"p_topic_id": topic_id,
		"p_question_id": question_id,
		"p_correct": correct,
		"p_ms": ms,
		"p_marks": marks,
	})


func finish_round(won: bool) -> void:
	if room_id.is_empty():
		return
	await _rpc("palim_finish_round", {"p_room_id": room_id, "p_won": won})


func publish_state(state: Dictionary) -> void:
	if _ws != null and _ws.get_ready_state() == WebSocketPeer.STATE_OPEN:
		_send("broadcast", {
			"type": "broadcast",
			"event": "room_state",
			"payload": state,
		})


# --------------------------------------------------------------------------
# Realtime
# --------------------------------------------------------------------------

func _open_socket() -> void:
	if room_id.is_empty() or not is_configured():
		return
	_want_socket = true
	var ref_part: String = base_url.replace("https://", "").replace("http://", "")
	ref_part = ref_part.split(".")[0]
	var url: String = "wss://%s.supabase.co/realtime/v1/websocket?apikey=%s&vsn=1.0.0" % [ref_part, anon_key]
	_ws = WebSocketPeer.new()
	_ws.connect_to_url(url)
	status.emit("Joining the room signal")
	if _heartbeat != null:
		_heartbeat.start()


func _process(_delta: float) -> void:
	if _ws == null:
		return
	_ws.poll()
	var state: int = _ws.get_ready_state()
	if state == WebSocketPeer.STATE_OPEN and not _ws.was_string_packet_just_received():
		if _ws.get_current_out_packet_count() == 0 and _ws.get_available_packet_count() == 0:
			pass
	if state == WebSocketPeer.STATE_OPEN:
		if not _channel_joined:
			_join_channel()
		while _ws.get_available_packet_count() > 0:
			_handle_packet(_ws.get_packet().get_string_from_utf8())
	elif state == WebSocketPeer.STATE_CLOSED:
		if _want_socket and not room_id.is_empty():
			_want_socket = false
			status.emit("Room signal lost, reconnecting")
			_reconnect_later()


var _channel_joined: bool = false


func _join_channel() -> void:
	_channel_joined = true
	_send("phx_join", {
		"config": {
			"broadcast": {"ack": false, "self": true},
			"presence": {"key": user_id},
			"private": true,
		},
		"access_token": access_token,
	}, "realtime:room:" + room_id)


func _send(event: String, payload: Dictionary, topic_override: String = "") -> void:
	if _ws == null or _ws.get_ready_state() != WebSocketPeer.STATE_OPEN:
		return
	_ref += 1
	var topic: String = topic_override if topic_override != "" else ("realtime:room:" + room_id)
	var message: Dictionary = {
		"topic": topic,
		"event": event,
		"payload": payload,
		"ref": str(_ref),
	}
	_ws.send_text(JSON.stringify(message))


func _send_heartbeat() -> void:
	if _ws == null or _ws.get_ready_state() != WebSocketPeer.STATE_OPEN:
		return
	_ref += 1
	_ws.send_text(JSON.stringify({"topic": "phoenix", "event": "heartbeat", "payload": {}, "ref": str(_ref)}))


func _handle_packet(text: String) -> void:
	var parsed: Variant = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	var msg: Dictionary = parsed
	var event: String = str(msg.get("event", ""))
	var payload: Dictionary = msg.get("payload", {})
	match event:
		"presence_state":
			players_changed.emit(_presence_list(payload))
		"presence_diff":
			players_changed.emit(_presence_list(payload))
		"broadcast":
			var inner: Dictionary = payload.get("payload", {})
			var kind: String = str(payload.get("event", inner.get("kind", "")))
			if kind == "room_state":
				room_snapshot.emit(inner)
			else:
				round_event.emit(inner)
		"phx_reply":
			var response: Dictionary = payload.get("response", {})
			if str(response.get("status", "")) != "ok":
				# A private channel is refused unless the room policies allow this user.
				var reason: String = str(response.get("reason", "Room signal rejected"))
				_channel_joined = false
				status.emit(reason)
				failed.emit("Room signal: " + reason)
		"system":
			var message: String = str(payload.get("message", ""))
			if message != "":
				status.emit(message)
		_:
			pass


func _presence_list(payload: Dictionary) -> Array:
	var out: Array = []
	for key in payload.keys():
		var entry: Dictionary = payload[key]
		var metas: Array = entry.get("metas", [])
		for meta in metas:
			out.append(meta)
	return out


func _reconnect_later() -> void:
	await get_tree().create_timer(3.0).timeout
	if not room_id.is_empty():
		_channel_joined = false
		_open_socket()


# --------------------------------------------------------------------------
# HTTP
# --------------------------------------------------------------------------

func _rpc(function_name: String, args: Dictionary) -> Dictionary:
	var response: Dictionary = await _http(HTTPClient.METHOD_POST, "/rest/v1/rpc/" + function_name, args, false)
	if int(response.get("code", 0)) == 401:
		access_token = ""
		refresh_token = ""
		return await _http(HTTPClient.METHOD_POST, "/rest/v1/rpc/" + function_name, args, false)
	return response


func _http(method: int, path: String, body: Variant, auth_only: bool) -> Dictionary:
	var request := HTTPRequest.new()
	request.timeout = 25.0
	add_child(request)
	var headers: PackedStringArray = [
		"apikey: " + anon_key,
		"Content-Type: application/json",
		"Accept: application/json",
	]
	var token: String = access_token
	if not token.is_empty():
		headers.append("Authorization: Bearer " + token)
	var payload: String = ""
	if body != null:
		payload = JSON.stringify(body)
	var err: int = request.request(base_url + path, headers, method, payload)
	if err != OK:
		request.queue_free()
		failed.emit("Network unavailable (%d)" % err)
		return {"code": 0, "body": {}, "text": ""}
	var result: Array = await request.request_completed
	request.queue_free()
	var code: int = int(result[1])
	var bytes: PackedByteArray = result[3]
	var text: String = bytes.get_string_from_utf8()
	var parsed: Variant = null
	if not text.strip_edges().is_empty():
		parsed = JSON.parse_string(text)
	var out_body: Dictionary = {}
	if typeof(parsed) == TYPE_DICTIONARY:
		out_body = parsed
	elif typeof(parsed) == TYPE_ARRAY:
		out_body = {"data": parsed}
	return {"code": code, "body": out_body, "text": text}
