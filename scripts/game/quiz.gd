class_name PalimQuiz
extends VBoxContainer
## Runs a bank of questions, one at a time, and explains every answer.
## Emits finished(correct, total, marks, exam_correct, exam_total).

signal finished(correct: int, total: int, marks: int)
signal progressed(index: int, correct: int, total: int)
signal answered(index: int, chosen: int, correct: bool)

var questions: Array = []
var accent: Color = PalimKit.LIME
var index: int = 0
var correct_count: int = 0
var marks: int = 0

var _progress: Label
var _body: VBoxContainer


func setup(bank: Array, tint: Color = PalimKit.LIME) -> void:
	questions = bank
	accent = tint
	add_theme_constant_override("separation", 14)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_render_current()


func _render_current() -> void:
	for child in get_children():
		child.queue_free()
	if questions.is_empty():
		return
	var question: Dictionary = questions[index]

	var head := PalimKit.row(10)
	var chip := PalimKit.chip("%d / %d" % [index + 1, questions.size()], PalimKit.INK_3, PalimKit.PAPER)
	head.add_child(chip)
	var kind: String = str(question.get("kind", "exam"))
	var kind_label: String = "Retrieval" if kind == "retrieval" else ("Exam \u00b7 %d marks" % int(question.get("marks", 2)))
	var tag := PalimKit.chip(kind_label, accent if kind == "retrieval" else PalimKit.VIOLET.lightened(0.3), PalimKit.INK)
	head.add_child(tag)
	head.add_child(PalimKit.grow())
	add_child(head)

	add_child(PalimKit.txt(str(question.get("prompt", "")), 20, PalimKit.PAPER, 550))

	var options: Array = question.get("options", [])
	var letters: Array[String] = ["A", "B", "C", "D", "E"]
	var buttons: Array[Button] = []
	for i in options.size():
		var b := Button.new()
		b.custom_minimum_size = Vector2(0, 58)
		b.focus_mode = Control.FOCUS_NONE
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_override("font", PalimKit.ui_font(500))
		b.add_theme_font_size_override("font_size", 16)
		b.text = "  %s.  %s" % [letters[i] if i < letters.size() else str(i + 1), str(options[i])]
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var sb := StyleBoxFlat.new()
		sb.bg_color = PalimKit.INK_3
		sb.set_corner_radius_all(14)
		sb.content_margin_left = 14
		sb.content_margin_right = 14
		sb.content_margin_top = 12
		sb.content_margin_bottom = 12
		b.add_theme_stylebox_override("normal", sb)
		var hover := sb.duplicate() as StyleBoxFlat
		hover.bg_color = PalimKit.INK_4
		b.add_theme_stylebox_override("hover", hover)
		b.add_theme_stylebox_override("pressed", sb)
		b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		b.add_theme_color_override("font_color", PalimKit.PAPER)
		b.add_theme_color_override("font_hover_color", PalimKit.PAPER)
		b.pressed.connect(_on_answer.bind(i, buttons, question))
		buttons.append(b)
		add_child(b)

	var feedback := VBoxContainer.new()
	feedback.name = "Feedback"
	feedback.add_theme_constant_override("separation", 10)
	add_child(feedback)


func _on_answer(choice: int, buttons: Array[Button], question: Dictionary) -> void:
	var answer: int = int(question.get("answer", -1))
	var is_right: bool = choice == answer
	if is_right:
		correct_count += 1
		marks += int(question.get("marks", 2))
	answered.emit(index, choice, is_right)
	for i in buttons.size():
		var b: Button = buttons[i]
		b.disabled = true
		var sb := StyleBoxFlat.new()
		sb.set_corner_radius_all(14)
		sb.content_margin_left = 14
		sb.content_margin_right = 14
		sb.content_margin_top = 12
		sb.content_margin_bottom = 12
		if i == answer:
			sb.bg_color = PalimKit.LIME
			b.add_theme_color_override("font_disabled_color", PalimKit.INK)
		elif i == choice:
			sb.bg_color = PalimKit.CLAY
			b.add_theme_color_override("font_disabled_color", PalimKit.INK)
		else:
			sb.bg_color = PalimKit.INK_3
			b.add_theme_color_override("font_disabled_color", PalimKit.MUTED)
		b.add_theme_stylebox_override("disabled", sb)

	var feedback: VBoxContainer = get_node_or_null("Feedback")
	if feedback == null:
		return
	var verdict := PalimKit.card(PalimKit.INK_2, 16, 16)
	var inside := PalimKit.stack(6)
	var title := "Kept" if is_right else "Not yet"
	inside.add_child(PalimKit.eyebrow(title, PalimKit.LIME if is_right else PalimKit.CLAY))
	inside.add_child(PalimKit.txt(str(question.get("explain", "")), 15, PalimKit.PAPER, 450))
	verdict.add_child(inside)
	feedback.add_child(verdict)

	var last: bool = index >= questions.size() - 1
	var next := PalimKit.button("Finish the exam" if last else "Next question", "primary")
	next.pressed.connect(_advance)
	feedback.add_child(next)
	progressed.emit(index + 1, correct_count, questions.size())


func _advance() -> void:
	index += 1
	if index >= questions.size():
		finished.emit(correct_count, questions.size(), marks)
		return
	_render_current()


func accuracy() -> float:
	if questions.is_empty():
		return 0.0
	return float(correct_count) / float(questions.size())
