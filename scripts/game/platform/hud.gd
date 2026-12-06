class_name PalimGameHud
extends CanvasLayer
## Compact game HUD and the landscape touch pad. Everything is drawn from the
## same Kenney atlas as the world so the interface belongs to the game.

signal axis_changed(value: float)
signal jump_changed(held: bool)
signal roll_pressed
signal interact_pressed
signal pause_pressed

var _hearts: Array[TextureRect] = []
var _coin_label: Label
var _shard_label: Label
var _gate_label: Label
var _time_label: Label
var _prompt: Label
var _prompt_panel: PanelContainer
var _toast: Label
var _toast_tween: Tween
var _touch: Control


func _ready() -> void:
	layer = 12
	_build_top()
	_build_touch()
	_build_prompt()
	_build_toast()


func _build_top() -> void:
	var bar := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.05, 0.07, 0.12, 0.82)
	style.border_color = Color(1, 1, 1, 0.10)
	style.border_width_bottom = 1
	style.content_margin_left = 18
	style.content_margin_right = 18
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	bar.add_theme_stylebox_override("panel", style)
	bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	add_child(bar)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	bar.add_child(row)

	for i in 3:
		var heart := TextureRect.new()
		heart.texture = PalimAtlas.tex("tiles", "hud_heart")
		heart.custom_minimum_size = Vector2(34, 34)
		heart.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		heart.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		row.add_child(heart)
		_hearts.append(heart)

	row.add_child(_gap(14))
	row.add_child(_icon("hud_coin"))
	_coin_label = _label("0", 20)
	row.add_child(_coin_label)
	row.add_child(_gap(10))
	row.add_child(_icon("gem_blue"))
	_shard_label = _label("0", 20)
	row.add_child(_shard_label)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(spacer)

	_gate_label = _label("GATES 0/0", 15, PalimKit.LIME)
	row.add_child(_gate_label)
	row.add_child(_gap(8))
	_time_label = _label("0:00", 17)
	row.add_child(_time_label)
	row.add_child(_gap(8))

	var pause := PalimKit.small_button("II", "quiet")
	pause.custom_minimum_size = Vector2(52, 40)
	pause.pressed.connect(func() -> void: pause_pressed.emit())
	row.add_child(pause)


func _build_touch() -> void:
	_touch = Control.new()
	_touch.set_anchors_preset(Control.PRESET_FULL_RECT)
	_touch.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_touch)

	var left := _pad_button("\u25c0", 104, Color(0.95, 0.97, 1.0))
	left.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	left.offset_left = 26
	left.offset_top = -140
	left.offset_right = 130
	left.offset_bottom = -36
	left.button_down.connect(func() -> void: axis_changed.emit(-1.0))
	left.button_up.connect(func() -> void: axis_changed.emit(0.0))
	_touch.add_child(left)

	var right := _pad_button("\u25b6", 104, Color(0.95, 0.97, 1.0))
	right.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	right.offset_left = 140
	right.offset_top = -140
	right.offset_right = 244
	right.offset_bottom = -36
	right.button_down.connect(func() -> void: axis_changed.emit(1.0))
	right.button_up.connect(func() -> void: axis_changed.emit(0.0))
	_touch.add_child(right)

	var jump := _pad_button("JUMP", 104, PalimKit.LIME)
	jump.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	jump.offset_left = -142
	jump.offset_top = -152
	jump.offset_right = -38
	jump.offset_bottom = -48
	jump.button_down.connect(func() -> void: jump_changed.emit(true))
	jump.button_up.connect(func() -> void: jump_changed.emit(false))
	_touch.add_child(jump)

	var roll := _pad_button("ROLL", 88, PalimKit.VIOLET)
	roll.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	roll.offset_left = -248
	roll.offset_top = -128
	roll.offset_right = -160
	roll.offset_bottom = -40
	roll.pressed.connect(func() -> void: roll_pressed.emit())
	_touch.add_child(roll)


func _build_prompt() -> void:
	_prompt_panel = PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.06, 0.09, 0.14, 0.92)
	style.set_corner_radius_all(16)
	style.set_border_width_all(2)
	style.border_color = Color(0.84, 0.95, 0.42, 0.9)
	style.content_margin_left = 20
	style.content_margin_right = 20
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	_prompt_panel.add_theme_stylebox_override("panel", style)
	_prompt_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_prompt_panel.offset_left = -270
	_prompt_panel.offset_right = 270
	_prompt_panel.offset_top = 154
	_prompt_panel.offset_bottom = 210
	_prompt_panel.visible = false
	_prompt_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_prompt_panel)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	_prompt_panel.add_child(row)
	_prompt = _label("Read the gate", 16)
	row.add_child(_prompt)
	var read := PalimKit.small_button("READ  \u25b2", "primary")
	read.pressed.connect(func() -> void: interact_pressed.emit())
	row.add_child(read)


func _build_toast() -> void:
	_toast = _label("", 22, PalimKit.LIME)
	_toast.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_toast.offset_left = -400
	_toast.offset_right = 400
	_toast.offset_top = 104
	_toast.offset_bottom = 140
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast.modulate.a = 0.0
	add_child(_toast)


func _gap(width: int) -> Control:
	var node := Control.new()
	node.custom_minimum_size = Vector2(width, 0)
	return node


func _icon(sprite: String) -> TextureRect:
	var node := TextureRect.new()
	node.texture = PalimAtlas.tex("tiles", sprite)
	node.custom_minimum_size = Vector2(30, 30)
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	return node


func _label(text: String, size: int, color: Color = PalimKit.PAPER) -> Label:
	var node := PalimKit.txt(text, size, color, 650)
	node.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return node


func _pad_button(text: String, size: int, tint: Color = PalimKit.INK_3) -> Button:
	var button := Button.new()
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_override("font", PalimKit.ui_font(700))
	button.add_theme_font_size_override("font_size", 15)
	button.add_theme_color_override("font_color", PalimKit.PAPER)
	button.add_theme_color_override("font_pressed_color", PalimKit.INK)
	button.add_theme_color_override("font_hover_color", PalimKit.PAPER)
	button.custom_minimum_size = Vector2(size, size)

	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.04, 0.05, 0.09, 0.82)
	normal.set_corner_radius_all(size / 2)
	normal.set_border_width_all(2)
	normal.border_color = Color(tint.r, tint.g, tint.b, 0.85)
	button.add_theme_stylebox_override("normal", normal)

	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color(tint.r, tint.g, tint.b, 0.85)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("hover", normal)
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	return button


func set_hearts(count: int) -> void:
	for i in _hearts.size():
		var heart := _hearts[i]
		heart.modulate = Color(1, 1, 1, 1) if i < count else Color(0.3, 0.33, 0.4, 1.0)


func set_coins(count: int) -> void:
	_coin_label.text = str(count)


func set_shards(count: int) -> void:
	_shard_label.text = str(count)


func set_gates(done: int, total: int) -> void:
	_gate_label.text = "GATES %d/%d" % [done, total]


func set_time(seconds: float) -> void:
	var whole: int = int(seconds)
	_time_label.text = "%d:%02d" % [whole / 60, whole % 60]


func set_prompt(text: String, visible_now: bool) -> void:
	_prompt.text = text
	_prompt_panel.visible = visible_now


func toast(text: String) -> void:
	_toast.text = text
	if _toast_tween != null and _toast_tween.is_valid():
		_toast_tween.kill()
	_toast.modulate.a = 1.0
	_toast_tween = create_tween()
	_toast_tween.tween_interval(1.4)
	_toast_tween.tween_property(_toast, "modulate:a", 0.0, 0.5)
