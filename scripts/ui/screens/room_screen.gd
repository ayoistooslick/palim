extends PalimScreen
## Crew board. Real rooms travel over Supabase (anon auth + RPC + Realtime).
## Without credentials the same screen runs a solo practice room, so the
## feature never dead-ends.

var _body: VBoxContainer
var _mode: String = "lobby"
var _subject_id: String = "mathematics"
var _join_input: LineEdit
var _status_label: Label
var _quiz: PalimQuiz
var _question_topic_ids: Array[String] = []
var _round_bank: Array = []
var _start_ms: int = 0


func build() -> void:
	page("Crew board", "NIGHTLINE CREW")
	_body = PalimKit.stack(16)
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_child(_body)
	Net.room_changed.connect(_on_room_changed)
	Net.players_changed.connect(_on_players_changed)
	Net.failure.connect(_on_failure)
	Net.connection.connect(_on_connection)
	_subject_id = str(Content.subjects[0].get("id", "mathematics")) if not Content.subjects.is_empty() else "mathematics"
	_render()


func _render() -> void:
	for child in _body.get_children():
		child.queue_free()
	scroll_to_top()
	if _mode == "round":
		_render_round()
		return
	if _mode == "result":
		_render_result()
		return
	if Net.room.is_empty():
		_render_lobby()
	else:
		_render_room()


# --------------------------------------------------------------------------
# Lobby
# --------------------------------------------------------------------------

func _render_lobby() -> void:
	var hero := PalimKit.glass(PalimKit.VIOLET.lightened(0.25), 18)
	var col := PalimKit.stack(10)
	col.add_child(PalimKit.eyebrow("RIDE WITH SOMEBODY", PalimKit.VIOLET.lightened(0.3)))
	col.add_child(PalimKit.display("Same road. Same clock.", 28))
	col.add_child(PalimKit.txt(
		"Open a room, read the six-character code to a friend, and both of you answer the same exam questions. No chat, no free text: just scores.",
		13, PalimKit.PAPER, 460))
	var faces := PalimKit.row(4)
	for district in Content.districts():
		var tint: Color = PalimKit.subject_color(str(district.get("id", "")))
		var avatar := PalimAvatar.new()
		avatar.setup(str(district.get("crew", "")), tint)
		avatar.custom_minimum_size = Vector2(0, 64)
		avatar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		faces.add_child(avatar)
	col.add_child(faces)
	hero.add_child(col)
	_body.add_child(hero)

	var status := PalimKit.card_outlined(PalimKit.INK_4, 12)
	var status_row := PalimKit.row(10)
	var dot := ColorRect.new()
	dot.custom_minimum_size = Vector2(7, 7)
	dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	dot.color = PalimKit.MINT if Net.is_online() else PalimKit.MUTED
	status_row.add_child(dot)
	_status_label = PalimKit.txt(Net.display_status(), 12, PalimKit.PAPER, 550)
	_status_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status_row.add_child(_status_label)
	status.add_child(status_row)
	_body.add_child(status)

	_body.add_child(section("PICK A DISTRICT", "the room draws from its missions"))
	var chips := GridContainer.new()
	chips.columns = 2
	chips.add_theme_constant_override("h_separation", 8)
	chips.add_theme_constant_override("v_separation", 8)
	for subject in Content.subjects:
		var sid: String = str(subject.get("id", ""))
		var tint: Color = PalimKit.subject_color(sid)
		var district: Dictionary = Content.district(sid)
		var chip_button := PalimKit.small_button(str(district.get("name", subject.get("name", sid))), "primary" if sid == _subject_id else "quiet")
		chip_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		chip_button.add_theme_font_size_override("font_size", 12)
		if sid == _subject_id:
			var sb: StyleBoxFlat = chip_button.get_theme_stylebox("normal")
			sb.bg_color = tint
		chip_button.pressed.connect(func() -> void:
			_subject_id = sid
			_render())
		chips.add_child(chip_button)
	_body.add_child(chips)

	var district_doc: Dictionary = Content.district(_subject_id)
	var open := PalimKit.button("Open a room \u00b7 %s" % district_doc.get("name", ""), "primary")
	open.pressed.connect(_on_open)
	_body.add_child(open)

	_body.add_child(PalimKit.divider())
	_body.add_child(section("OR JOIN WITH A CODE", "six characters"))
	_join_input = LineEdit.new()
	_join_input.placeholder_text = "SIX-CHARACTER CODE"
	_join_input.max_length = 6
	_join_input.custom_minimum_size = Vector2(0, 56)
	_join_input.add_theme_font_override("font", PalimKit.ui_font(750))
	_join_input.add_theme_font_size_override("font_size", 22)
	_join_input.text_changed.connect(func(value: String) -> void:
		var upper: String = value.to_upper()
		if _join_input.text != upper:
			_join_input.text = upper
			_join_input.caret_column = upper.length())
	_body.add_child(_join_input)
	var join := PalimKit.button("Join the room", "violet")
	join.pressed.connect(func() -> void: Net.join(_join_input.text))
	_body.add_child(join)

	if not Net.is_online():
		_body.add_child(PalimKit.txt(
			"No live project configured: this runs as a solo room and queues every answer for later.",
			11, PalimKit.MUTED, 450))


func _on_open() -> void:
	var subject: Dictionary = Content.subject(_subject_id)
	var ids: Array = subject.get("topic_ids", [])
	var sliced: Array = ids.slice(0, mini(4, ids.size()))
	Net.host(_subject_id, sliced, "duel")


# --------------------------------------------------------------------------
# Room
# --------------------------------------------------------------------------

func _render_room() -> void:
	var room: Dictionary = Net.room
	var subject_id: String = str(room.get("subject", _subject_id))
	var tint: Color = PalimKit.subject_color(subject_id)
	var district: Dictionary = Content.district(subject_id)

	var code_card := PalimKit.glass(tint, 20)
	var col := PalimKit.stack(8)
	col.add_child(PalimKit.eyebrow("ROOM CODE \u00b7 %s" % str(district.get("codename", "")), tint))
	col.add_child(PalimKit.display(Net.room_code(), 48, PalimKit.PAPER, 720))
	col.add_child(PalimKit.txt("Read it to a friend. They join from their own crew board.", 12, PalimKit.MUTED, 450))
	var actions := PalimKit.row(8)
	var copy := PalimKit.small_button("Copy code", "primary")
	copy.pressed.connect(func() -> void:
		DisplayServer.clipboard_set(Net.room_code())
		toast("Room code copied"))
	actions.add_child(copy)
	var leave := PalimKit.small_button("Leave", "quiet")
	leave.pressed.connect(func() -> void:
		Net.leave()
		_mode = "lobby"
		_render())
	actions.add_child(leave)
	col.add_child(actions)
	code_card.add_child(col)
	_body.add_child(code_card)

	_body.add_child(section("IN THE ROOM", "scores only"))
	var players: Array = Net.players if not Net.players.is_empty() else room.get("players", [])
	if players.is_empty():
		players = [{"name": Progress.display_name(), "score": 0, "you": true}]
	for raw in players:
		var player: Dictionary = raw
		var row_card := PalimKit.card_outlined(PalimKit.INK_4, 12)
		var row := PalimKit.row(10)
		var avatar := PalimAvatar.new()
		avatar.setup("player" if bool(player.get("you", false)) else str(district.get("crew", "tunde")), tint)
		avatar.custom_minimum_size = Vector2(38, 38)
		row.add_child(avatar)
		var name_label := PalimKit.txt(str(player.get("name", "Learner")), 14, PalimKit.PAPER, 650)
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(name_label)
		row.add_child(PalimKit.chip("%d pts" % int(player.get("score", 0)), PalimKit.INK_3, PalimKit.PAPER))
		if bool(player.get("you", false)):
			row.add_child(PalimKit.tag("you", tint))
		row_card.add_child(row)
		_body.add_child(row_card)

	var start := PalimKit.button("Start the round", "primary")
	start.pressed.connect(_start_round)
	_body.add_child(start)
	_body.add_child(PalimKit.txt(
		"Six questions from this district. Every answer is sent to the room as you go.",
		11, PalimKit.MUTED, 450))


func _start_round() -> void:
	var topic_ids: Array = Net.room.get("topic_ids", [])
	if topic_ids.is_empty():
		topic_ids = Content.subject(_subject_id).get("topic_ids", [])
	_question_topic_ids.clear()
	var bank: Array = []
	for raw_id in topic_ids:
		var topic: Dictionary = Content.topic(str(raw_id))
		if topic.is_empty():
			continue
		for question in topic.get("quiz", []):
			if bank.size() >= 6:
				break
			var copy: Dictionary = (question as Dictionary).duplicate(true)
			copy["topic_id"] = str(raw_id)
			bank.append(copy)
			_question_topic_ids.append(str(raw_id))
		if bank.size() >= 6:
			break
	if bank.is_empty():
		toast("No questions available for this room", "clay")
		return
	_round_bank = bank
	_start_ms = Time.get_ticks_msec()
	_mode = "round"
	_render_round()


func _render_round() -> void:
	for child in _body.get_children():
		child.queue_free()
	scroll_to_top()
	_body.add_child(PalimKit.eyebrow("ROUND 1 \u00b7 SAME CLOCK", PalimKit.LIME))
	_body.add_child(PalimKit.txt("Six questions. No chat. Scores only.", 12, PalimKit.MUTED, 450))
	_quiz = PalimQuiz.new()
	_quiz.setup(_round_bank, PalimKit.subject_color(_subject_id))
	_quiz.answered.connect(_on_answered)
	_quiz.finished.connect(_on_round_finished)
	_body.add_child(_quiz)


func _on_answered(index: int, _chosen: int, correct: bool) -> void:
	if index < 0 or index >= _question_topic_ids.size():
		return
	var topic_id: String = _question_topic_ids[index]
	var elapsed: int = Time.get_ticks_msec() - _start_ms
	Net.submit(topic_id, "%s.%d" % [topic_id, index], correct, elapsed, 2 if correct else 0)


func _on_round_finished(correct: int, total: int, _marks: int) -> void:
	var won: bool = float(correct) / float(maxi(total, 1)) >= 0.6
	Progress.record_coop_round(won)
	Net.finish(won)
	_mode = "result"
	for child in _body.get_children():
		child.queue_free()
	_render_result(correct, total)


func _render_result(correct: int = -1, total: int = -1) -> void:
	var card := PalimKit.glass(Progress.accent(), 20)
	var col := PalimKit.stack(8)
	col.add_child(PalimKit.eyebrow("ROUND CLOSED", Progress.accent()))
	if correct >= 0:
		col.add_child(PalimKit.display("%d / %d correct" % [correct, total], 30))
	col.add_child(PalimKit.txt("Crew rounds count towards your streak and recall schedule.", 12, PalimKit.MUTED, 450))
	card.add_child(col)
	_body.add_child(card)

	var players: Array = Net.players if not Net.players.is_empty() else Net.room.get("players", [])
	for raw in players:
		var player: Dictionary = raw
		var row_card := PalimKit.card_outlined(PalimKit.INK_4, 12)
		var row := PalimKit.row(10)
		var name_label := PalimKit.txt(str(player.get("name", "Learner")), 14, PalimKit.PAPER, 650)
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(name_label)
		row.add_child(PalimKit.chip("%d pts" % int(player.get("score", 0)), PalimKit.LIME, PalimKit.INK))
		row_card.add_child(row)
		_body.add_child(row_card)

	var again := PalimKit.button("Another round", "primary")
	again.pressed.connect(func() -> void:
		_mode = "lobby"
		_render())
	_body.add_child(again)
	var out := PalimKit.button("Leave the room", "quiet")
	out.pressed.connect(func() -> void:
		Net.leave()
		_mode = "lobby"
		_render())
	_body.add_child(out)


# --------------------------------------------------------------------------
# Net callbacks
# --------------------------------------------------------------------------

func _on_room_changed(_room: Dictionary) -> void:
	if _mode == "lobby":
		_render()


func _on_players_changed(_players: Array) -> void:
	if _mode == "lobby" and not Net.room.is_empty():
		_render()


func _on_failure(message: String) -> void:
	toast(message, "clay")
	if _status_label != null:
		_status_label.text = message


func _on_connection(message: String) -> void:
	if _status_label != null:
		_status_label.text = message
