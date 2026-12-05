class_name PalimRecallRush
extends VBoxContainer
## Recall Rush — a 50 second matching game. Tap a term, then its definition.
## Correct pairs lock in lime; a wrong pair costs three seconds.

signal finished(score: int, total: int, passed: bool)

const DURATION: float = 50.0

var accent: Color = PalimKit.LIME
var bonus_seconds: int = 0
var time_left: float = DURATION
var score: int = 0
var total: int = 0
var running: bool = false

var _timer_label: Label
var _score_label: Label
var _term_buttons: Array[Button] = []
var _def_buttons: Array[Button] = []
var _selected_term: int = -1
var _pairs: Array = []


func setup(pairs: Array, tint: Color = PalimKit.LIME, bonus: int = 0) -> void:
	accent = tint
	bonus_seconds = bonus
	_pairs = pairs.duplicate(true)
	total = _pairs.size()
	time_left = DURATION + float(bonus)
	score = 0
	add_theme_constant_override("separation", 14)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var head := PalimKit.row(12)
	var meter := PalimKit.stack(6)
	meter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_timer_label = PalimKit.txt(PalimKit.mmss(int(DURATION) + bonus_seconds), 18, PalimKit.PAPER, 750)
	_score_label = PalimKit.txt("Pairs 0 / %d" % total, 13, PalimKit.MUTED, 500)
	meter.add_child(_timer_label)
	meter.add_child(_score_label)
	head.add_child(meter)
	add_child(head)
	add_child(PalimKit.divider())
	if bonus_seconds > 0:
		add_child(PalimKit.tag("sharp eye +%ds" % bonus_seconds, PalimKit.SKY))

	var columns := PalimKit.row(12)
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var left := PalimKit.stack(10)
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var right := PalimKit.stack(10)
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var order: Array[int] = []
	for i in _pairs.size():
		order.append(i)
	_shuffle(order)
	for idx in order:
		var term_btn := _make_button(str(_pairs[idx].get("term", "")))
		term_btn.pressed.connect(_on_term.bind(int(idx), term_btn))
		left.add_child(term_btn)
		_term_buttons.append(term_btn)
	var def_order: Array[int] = []
	for i in _pairs.size():
		def_order.append(i)
	_shuffle(def_order)
	for idx2 in def_order:
		var def_btn := _make_button(str(_pairs[idx2].get("definition", "")))
		def_btn.pressed.connect(_on_definition.bind(int(idx2), def_btn))
		right.add_child(def_btn)
		_def_buttons.append(def_btn)

	columns.add_child(left)
	columns.add_child(right)
	add_child(columns)
	running = true
	set_process(true)


func _shuffle(list: Array) -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	for i in range(list.size() - 1, 0, -1):
		var j: int = rng.randi_range(0, i)
		var tmp: Variant = list[i]
		list[i] = list[j]
		list[j] = tmp


func _make_button(text: String) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, 62)
	b.focus_mode = Control.FOCUS_NONE
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.add_theme_font_override("font", PalimKit.ui_font(500))
	b.add_theme_font_size_override("font_size", 14)
	b.add_theme_color_override("font_color", PalimKit.PAPER)
	b.add_theme_color_override("font_hover_color", PalimKit.PAPER)
	b.add_theme_color_override("font_pressed_color", PalimKit.INK)
	b.add_theme_color_override("font_disabled_color", PalimKit.INK)
	var sb := StyleBoxFlat.new()
	sb.bg_color = PalimKit.INK_3
	sb.set_corner_radius_all(14)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	b.add_theme_stylebox_override("normal", sb)
	var hover: StyleBoxFlat = sb.duplicate()
	hover.bg_color = PalimKit.INK_4
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", sb)
	b.add_theme_stylebox_override("disabled", sb)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	return b


func _on_term(index: int, button: Button) -> void:
	if not running or button.disabled:
		return
	if _selected_term >= 0 and _selected_term < _term_buttons.size():
		var previous: Button = _term_buttons[_selected_term]
		if not previous.disabled:
			_paint(previous, PalimKit.INK_3, PalimKit.PAPER)
	_selected_term = index
	_paint(button, accent, PalimKit.INK)


func _on_definition(index: int, button: Button) -> void:
	if not running or button.disabled or _selected_term < 0:
		return
	var term_btn: Button = _term_buttons[_selected_term]
	if term_btn.disabled:
		return
	if index == _selected_term:
		term_btn.disabled = true
		button.disabled = true
		_paint(term_btn, accent, PalimKit.INK)
		_paint(button, accent, PalimKit.INK)
		score += 1
		_selected_term = -1
		_update_labels()
		if score >= total:
			_finish(true)
	else:
		time_left = maxf(0.0, time_left - 3.0)
		_paint(button, PalimKit.CLAY, PalimKit.INK)
		_paint(term_btn, PalimKit.INK_4, PalimKit.PAPER)
		_selected_term = -1
		_update_labels()


func _paint(button: Button, color: Color, text_color: Color) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = color
	sb.set_corner_radius_all(14)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	for state in ["normal", "hover", "pressed", "disabled"]:
		button.add_theme_stylebox_override(state, sb)
	button.add_theme_color_override("font_color", text_color)
	button.add_theme_color_override("font_hover_color", text_color)
	button.add_theme_color_override("font_disabled_color", text_color)


func _update_labels() -> void:
	if _timer_label != null:
		_timer_label.text = PalimKit.mmss(int(ceil(time_left)))
	if _score_label != null:
		_score_label.text = "Pairs %d / %d" % [score, total]


func _process(delta: float) -> void:
	if not running:
		return
	time_left -= delta
	_update_labels()
	if time_left <= 0.0:
		_finish(false)


func _finish(cleared: bool) -> void:
	if not running:
		return
	running = false
	set_process(false)
	for b in _term_buttons:
		b.disabled = true
	for b2 in _def_buttons:
		b2.disabled = true
	finished.emit(score, total, cleared and score == total)
