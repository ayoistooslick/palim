extends PalimScreen
## Night recall: one cue at a time, grade your own memory, and the schedule
## decides when the mission comes back.

var _queue: Array = []
var _index: int = 0
var _reviewed: int = 0
var _body: VBoxContainer
var _header: VBoxContainer


func build() -> void:
	var box := page("Night recall", "KEEP WHAT YOU CARRIED", true)
	_header = PalimKit.stack(4)
	box.add_child(_header)
	_body = PalimKit.stack(16)
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_child(_body)
	_queue = Progress.due_topics(12)
	_render()


func _render() -> void:
	for child in _body.get_children():
		child.queue_free()
	for child in _header.get_children():
		child.queue_free()
	scroll_to_top()
	if _queue.is_empty():
		_header.add_child(PalimKit.eyebrow("THE QUEUE", PalimKit.MUTED))
		_empty_state()
		return
	if _index >= _queue.size():
		_header.add_child(PalimKit.eyebrow("CHECKPOINT CLEARED", PalimKit.MUTED))
		_summary()
		return
	_header.add_child(PalimKit.eyebrow("%d OF %d TONIGHT" % [_index + 1, _queue.size()], Progress.accent()))
	_header.add_child(PalimKit.meter(float(_index) / float(_queue.size()) * 100.0, Progress.accent(), 4))

	var item: Dictionary = _queue[_index]
	var topic: Dictionary = Content.topic(str(item.get("topic_id", "")))
	var subject_id: String = str(item.get("subject", ""))
	var district: Dictionary = Content.district(subject_id)
	var tint: Color = PalimKit.subject_color(subject_id)

	var card := PalimKit.card(PalimKit.INK_2, 20, 24)
	var col := PalimKit.stack(10)
	var tags := PalimKit.row(6)
	tags.add_child(PalimKit.tag(str(district.get("name", subject_id)), tint))
	tags.add_child(PalimKit.tag("mastery %d%%" % int(item.get("mastery", 0)), PalimKit.MUTED))
	tags.add_child(PalimKit.grow())
	col.add_child(tags)
	col.add_child(PalimKit.txt("THE CUE", 10, PalimKit.MUTED, 750))
	col.add_child(PalimKit.display(str(topic.get("episode", {}).get("recall_prompt", topic.get("title", ""))), 26))
	col.add_child(PalimKit.txt("Say the answer out loud before you reveal it. The pause is the practice.", 12, PalimKit.MUTED, 450))
	var reveal := PalimKit.button("Reveal the answer", "primary")
	col.add_child(reveal)
	card.add_child(col)
	_body.add_child(card)

	var answer_box := PalimKit.stack(12)
	_body.add_child(answer_box)
	var revealed := {"done": false}
	reveal.pressed.connect(func() -> void:
		if bool(revealed["done"]):
			return
		revealed["done"] = true
		reveal.disabled = true
		var explanation := PalimKit.card(PalimKit.INK_3, 16, 18)
		var inner := PalimKit.stack(8)
		inner.add_child(PalimKit.txt(str(topic.get("explanation", "")), 14, PalimKit.PAPER, 460))
		var formula: String = str(topic.get("formula", "none"))
		if formula != "none" and not formula.is_empty():
			inner.add_child(PalimKit.mono(formula, 14, tint))
		explanation.add_child(inner)
		answer_box.add_child(explanation)
		answer_box.add_child(PalimKit.eyebrow("HOW DID THAT GO?", PalimKit.MUTED))
		var grades := GridContainer.new()
		grades.columns = 2
		grades.add_theme_constant_override("h_separation", 8)
		grades.add_theme_constant_override("v_separation", 8)
		var options: Array = [
			{"label": "Forgot", "note": "back tomorrow", "grade": 0, "kind": "quiet"},
			{"label": "Hard", "note": "short interval", "grade": 1, "kind": "outline"},
			{"label": "Good", "note": "a little longer", "grade": 2, "kind": "primary"},
			{"label": "Easy", "note": "the long road", "grade": 3, "kind": "violet"},
		]
		for option in options:
			var tile := PalimKit.card(PalimKit.INK_3, 12, 14)
			var tcol := PalimKit.stack(3)
			tcol.add_child(PalimKit.txt(str(option["label"]), 14, PalimKit.PAPER, 700))
			tcol.add_child(PalimKit.txt(str(option["note"]), 10, PalimKit.MUTED, 500))
			tile.add_child(tcol)
			var grade: int = int(option["grade"])
			tile.gui_input.connect(func(event: InputEvent) -> void:
				if event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
					_grade(grade))
			grades.add_child(tile)
		answer_box.add_child(grades))


func _grade(grade: int) -> void:
	var item: Dictionary = _queue[_index]
	Progress.record_recall(str(item.get("topic_id", "")), grade, grade >= 2)
	_reviewed += 1
	_index += 1
	_render()


func _summary() -> void:
	var card := PalimKit.glass(Progress.accent(), 20)
	var col := PalimKit.stack(8)
	col.add_child(PalimKit.eyebrow("CHECKPOINT CLEARED", Progress.accent()))
	col.add_child(PalimKit.display("%d cards reviewed" % _reviewed, 30))
	col.add_child(PalimKit.txt(
		"%d night streak \u00b7 %d%% average mastery across started missions." % [
			Progress.streak_days(), Progress.retention()], 13, PalimKit.MUTED, 450))
	card.add_child(col)
	_body.add_child(card)

	var again := PalimKit.button("Pull the next due card", "quiet")
	again.pressed.connect(func() -> void:
		_queue = Progress.due_topics(12)
		_index = 0
		_reviewed = 0
		_render())
	_body.add_child(again)
	var done := PalimKit.button("Back to the route", "primary")
	done.pressed.connect(func() -> void:
		if app != null and app.has_method("go_home"):
			app.call("go_home")
		else:
			back())
	_body.add_child(done)


func _empty_state() -> void:
	var card := PalimKit.card(PalimKit.INK_2, 20, 22)
	var col := PalimKit.stack(8)
	col.add_child(PalimKit.eyebrow("NOTHING DUE", PalimKit.LIME))
	col.add_child(PalimKit.display("Nothing is ready to fade.", 26))
	col.add_child(PalimKit.txt(
		"Finish a mission and it returns here on a schedule built to catch it just before it goes.",
		13, PalimKit.MUTED, 450))
	card.add_child(col)
	_body.add_child(card)
	var home := PalimKit.button("Find a run on the route", "primary")
	home.pressed.connect(func() -> void:
		if app != null and app.has_method("go_home"):
			app.call("go_home")
		else:
			back())
	_body.add_child(home)
