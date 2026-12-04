extends PalimScreen
## Daily recall. Each card asks for one idea, then you grade your own memory.
## The grade reschedules the topic: forgot tomorrow, easy in weeks.

var _queue: Array = []
var _index: int = 0
var _reviewed: int = 0
var _body: VBoxContainer


func build() -> void:
	page("Daily recall", "SPACED REPS")
	_body = PalimKit.stack(18)
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_child(_body)
	_queue = Progress.due_topics(12)
	_render()


func _render() -> void:
	for child in _body.get_children():
		child.queue_free()
	scroll_to_top()
	if _queue.is_empty():
		_empty_state()
		return
	if _index >= _queue.size():
		_summary()
		return
	var item: Dictionary = _queue[_index]
	var topic: Dictionary = Content.topic(str(item.get("topic_id", "")))
	var subject_id: String = str(item.get("subject", ""))
	var tint: Color = PalimKit.subject_color(subject_id)

	var header := PalimKit.row(10)
	header.add_child(PalimKit.chip("%d / %d" % [_index + 1, _queue.size()], PalimKit.INK_3, PalimKit.PAPER))
	header.add_child(PalimKit.chip(str(item.get("title", "")), tint, PalimKit.INK))
	_body.add_child(header)

	var card := PalimKit.card(PalimKit.INK_2, 22, 24)
	var col := PalimKit.stack(12)
	col.add_child(PalimKit.eyebrow("RECALL THIS", tint))
	var cue: String = str(topic.get("episode", {}).get("recall_prompt", topic.get("title", "")))
	col.add_child(PalimKit.display(cue, 28))
	col.add_child(PalimKit.txt("Say the answer out loud before you reveal it.", 14, PalimKit.MUTED, 450))
	var reveal := PalimKit.button("Reveal the answer", "primary")
	col.add_child(reveal)
	card.add_child(col)
	_body.add_child(card)

	var answer_box := PalimKit.stack(12)
	_body.add_child(answer_box)
	reveal.pressed.connect(func() -> void:
		reveal.disabled = true
		var explanation := PalimKit.card(PalimKit.INK_3, 18, 18)
		var inner := PalimKit.stack(8)
		inner.add_child(PalimKit.txt(str(topic.get("explanation", "")), 15, PalimKit.PAPER, 450))
		var formula: String = str(topic.get("formula", "none"))
		if formula != "none" and not formula.is_empty():
			inner.add_child(PalimKit.mono(formula, 16, tint))
		explanation.add_child(inner)
		answer_box.add_child(explanation)
		answer_box.add_child(PalimKit.eyebrow("HOW DID THAT GO?", PalimKit.MUTED))
		var grades := PalimKit.row(8)
		var options: Array = [
			{"label": "Forgot", "grade": 0, "kind": "quiet"},
			{"label": "Hard", "grade": 1, "kind": "outline"},
			{"label": "Good", "grade": 2, "kind": "primary"},
			{"label": "Easy", "grade": 3, "kind": "violet"},
		]
		for option in options:
			var b := PalimKit.small_button(str(option["label"]), str(option["kind"]))
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.custom_minimum_size = Vector2(0, 50)
			var grade: int = int(option["grade"])
			b.pressed.connect(func() -> void: _grade(grade))
			grades.add_child(b)
		answer_box.add_child(grades))


func _grade(grade: int) -> void:
	var item: Dictionary = _queue[_index]
	Progress.record_recall(str(item.get("topic_id", "")), grade, grade >= 2)
	_reviewed += 1
	_index += 1
	_render()


func _summary() -> void:
	var card := PalimKit.card(PalimKit.INK_2, 24, 24)
	var col := PalimKit.stack(10)
	col.add_child(PalimKit.eyebrow("RECALL KEPT", PalimKit.LIME))
	col.add_child(PalimKit.display("%d cards reviewed" % _reviewed, 30))
	col.add_child(PalimKit.txt(
		"%d day streak \u00b7 %d%% average mastery across started topics." % [
			Progress.streak_days(), Progress.retention()], 15, PalimKit.MUTED, 450))
	card.add_child(col)
	_body.add_child(card)

	var again := PalimKit.button("Review the next due card", "quiet")
	again.pressed.connect(func() -> void:
		_queue = Progress.due_topics(12)
		_index = 0
		_reviewed = 0
		_render())
	_body.add_child(again)
	var done := PalimKit.button("Back to home", "primary")
	done.pressed.connect(func() -> void:
		if app != null and app.has_method("go_home"):
			app.call("go_home")
		else:
			back())
	_body.add_child(done)


func _empty_state() -> void:
	var card := PalimKit.card(PalimKit.INK_2, 22, 22)
	var col := PalimKit.stack(10)
	col.add_child(PalimKit.eyebrow("NOTHING DUE", PalimKit.LIME))
	col.add_child(PalimKit.display("Nothing is ready to forget.", 26))
	col.add_child(PalimKit.txt(
		"Finish an episode and it will come back here on a schedule built to catch it just before it fades.",
		15, PalimKit.MUTED, 450))
	card.add_child(col)
	_body.add_child(card)
	var home := PalimKit.button("Learn something new", "primary")
	home.pressed.connect(func() -> void:
		if app != null and app.has_method("go_home"):
			app.call("go_home")
		else:
			back())
	_body.add_child(home)
