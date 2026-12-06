class_name PalimChallengePanel
extends Control
## The WAEC terminal behind a knowledge gate. It shows the field note first, then
## one real exam-bank question. Answering correctly is what opens the gate, so the
## route is earned by understanding rather than by touching a collectible.
##
## Two columns so the whole card fits a 1280x720 landscape phone without scrolling.

signal answered(correct: bool, marks: int)
signal closed

var topic_id: String = ""
var quiz_index: int = 0
var gate_label: String = "Gate"
var accent: Color = PalimKit.LIME

var _topic: Dictionary = {}
var _question: Dictionary = {}
var _question_done: bool = false
var _got_it_right: bool = false
var _marks: int = 0
var _root: VBoxContainer
var _options_box: VBoxContainer
var _footer: VBoxContainer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP
	theme = PalimKit.theme()
	var view: Vector2 = get_viewport().get_visible_rect().size
	position = Vector2.ZERO
	size = view
	_topic = Content.topic(topic_id)
	var bank: Array = _topic.get("quiz", [])
	if quiz_index >= 0 and quiz_index < bank.size():
		_question = bank[quiz_index]
	_build()


func _build() -> void:
	for child in get_children():
		child.queue_free()

	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.06, 0.82)
	dim.position = Vector2.ZERO
	dim.size = size
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)

	var center := CenterContainer.new()
	center.position = Vector2.ZERO
	center.size = size
	add_child(center)

	var card := PalimKit.card(PalimKit.INK_2, 22, 22)
	card.custom_minimum_size = Vector2(1120, 0)
	center.add_child(card)

	_root = PalimKit.stack(10)
	card.add_child(_root)

	var head := PalimKit.row(12)
	head.add_child(PalimKit.chip(gate_label.to_upper(), accent, PalimKit.INK))
	head.add_child(PalimKit.chip(str(Content.subject(str(_topic.get("subject", ""))).get("name", "Subject")), PalimKit.VIOLET.lightened(0.3), PalimKit.PAPER))
	head.add_child(PalimKit.grow())
	head.add_child(PalimKit.eyebrow("WAEC \u00b7 FIELD TERMINAL", PalimKit.MUTED))
	_root.add_child(head)

	var title_row := PalimKit.row(12)
	var title := PalimKit.display(str(_topic.get("title", "Knowledge gate")), 30)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_row.add_child(title)
	title_row.add_child(PalimKit.txt(str(_topic.get("section", "")), 13, PalimKit.MUTED, 500))
	_root.add_child(title_row)

	_root.add_child(PalimKit.divider(PalimKit.INK_4))

	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 18)
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_root.add_child(columns)

	# ---- left: the lesson
	var left := VBoxContainer.new()
	left.add_theme_constant_override("separation", 10)
	left.custom_minimum_size = Vector2(470, 0)
	columns.add_child(left)

	var note := PalimKit.card(Color(0.13, 0.16, 0.10, 1.0), 14, 16)
	var note_box := PalimKit.stack(7)
	note.add_child(note_box)
	note_box.add_child(PalimKit.eyebrow("FIELD NOTE", accent))
	for idea in _topic.get("key_ideas", []):
		note_box.add_child(PalimKit.txt("\u2022  " + str(idea), 13, PalimKit.PAPER, 470))
	left.add_child(note)

	var formula: String = str(_topic.get("formula", ""))
	if not formula.is_empty():
		var chip_box := PalimKit.row(8)
		chip_box.add_child(PalimKit.chip(formula, PalimKit.INK_3, PalimKit.LIME))
		chip_box.add_child(PalimKit.grow())
		left.add_child(chip_box)

	var explanation: String = str(_topic.get("explanation", ""))
	if not explanation.is_empty():
		left.add_child(PalimKit.txt(explanation, 13, PalimKit.PAPER.darkened(0.14), 430))

	# ---- right: the question
	var right := VBoxContainer.new()
	right.add_theme_constant_override("separation", 8)
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_child(right)

	var prompt_row := PalimKit.row(10)
	prompt_row.add_child(PalimKit.chip("EXAM \u00b7 %d MARK" % int(_question.get("marks", 2)), PalimKit.VIOLET.lightened(0.35), PalimKit.INK))
	prompt_row.add_child(PalimKit.grow())
	right.add_child(prompt_row)
	right.add_child(PalimKit.txt(str(_question.get("prompt", "No question in the bank.")), 19, PalimKit.PAPER, 560))

	_options_box = VBoxContainer.new()
	_options_box.add_theme_constant_override("separation", 7)
	right.add_child(_options_box)

	var options: Array = _question.get("options", [])
	var letters: Array[String] = ["A", "B", "C", "D"]
	var index := 0
	for option in options:
		var button := PalimKit.button("", "quiet")
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.custom_minimum_size = Vector2(0, 50)
		button.text = "   %s    %s" % [letters[index] if index < letters.size() else str(index + 1), str(option)]
		button.pressed.connect(_on_option.bind(index, button))
		_options_box.add_child(button)
		index += 1

	_footer = VBoxContainer.new()
	_footer.add_theme_constant_override("separation", 8)
	right.add_child(_footer)
	_show_ready_state()


func _show_ready_state() -> void:
	for child in _footer.get_children():
		child.queue_free()
	_footer.add_child(PalimKit.txt("Read the note, then choose. A right answer opens the gate.", 12, PalimKit.MUTED, 460))
	var leave := PalimKit.small_button("Step back from the terminal", "quiet")
	leave.pressed.connect(_close_without_answer)
	_footer.add_child(leave)


func _on_option(choice: int, button: Button) -> void:
	if _question_done:
		return
	_question_done = true
	var answer: int = int(_question.get("answer", -1))
	_got_it_right = choice == answer
	_marks = int(_question.get("marks", 2)) if _got_it_right else 0
	button.text = ("\u2713  " if _got_it_right else "\u2715  ") + button.text
	PalimSfx.play(self, "gem" if _got_it_right else "select", -6.0)

	for child in _footer.get_children():
		child.queue_free()
	var feedback := PalimKit.card(PalimKit.INK_3, 12, 14)
	var box := PalimKit.stack(5)
	box.add_child(PalimKit.eyebrow("CORRECT" if _got_it_right else "NOT YET", accent if _got_it_right else PalimKit.CLAY))
	box.add_child(PalimKit.txt(str(_question.get("explain", "")), 13, PalimKit.PAPER, 460))
	feedback.add_child(box)
	_footer.add_child(feedback)

	var row := PalimKit.row(10)
	if not _got_it_right:
		var retry := PalimKit.small_button("Retry", "quiet")
		retry.pressed.connect(_retry)
		row.add_child(retry)
	var go := PalimKit.button("Open the gate" if _got_it_right else "Leave the gate", "primary")
	go.pressed.connect(_finish)
	row.add_child(go)
	_footer.add_child(row)


func _retry() -> void:
	_question_done = false
	_got_it_right = false
	_marks = 0
	_build()


func _close_without_answer() -> void:
	closed.emit()
	queue_free()


func _finish() -> void:
	answered.emit(_got_it_right, _marks)
	closed.emit()
	queue_free()
