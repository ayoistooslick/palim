class_name PalimGameHud
extends CanvasLayer
## The in-run HUD and the landscape touch pad. Rings are the guard, shards are
## the optional knowledge collectible, trials are the subject mechanics. Every
## control respects the device's safe area so a notch never eats the jump button.

signal axis_changed(value: float)
signal jump_changed(held: bool)
signal roll_changed(held: bool)
signal interact_pressed
signal pause_pressed

var accent: Color = Color(0.85, 1.0, 0.4)
var hero: PalimHero = null

var _rings_label: Label
var _shard_label: Label
var _gate_label: Label
var _trial_label: Label
var _time_label: Label
var _charge_bar: ProgressBar
var _charge_box: Control
var _prompt: Label
var _prompt_panel: PanelContainer
var _toast: Label
var _toast_tween: Tween
var _touch: Control
var _left: Button
var _right: Button
var _jump: Button
var _roll: Button
var _rings_chip: PanelContainer
var _rings_tween: Tween
var _insets: Vector4 = Vector4.ZERO


func _ready() -> void:
	layer = 12
	_insets = _safe_insets()
	_build_top()
	_build_touch()
	_build_charge()
	_build_prompt()
	_build_toast()
	get_viewport().size_changed.connect(_on_resized)


func _on_resized() -> void:
	_insets = _safe_insets()
	_place_touch()


## Safe-area insets in viewport coordinates (left, top, right, bottom).
func _safe_insets() -> Vector4:
	var screen: Vector2 = Vector2(DisplayServer.screen_get_size())
	var safe: Rect2i = DisplayServer.get_display_safe_area()
	if screen.x <= 0.0 or screen.y <= 0.0 or safe.size.x <= 0:
		return Vector4.ZERO
	var view: Vector2 = Vector2(1280, 720)
	var scale: Vector2 = Vector2(view.x / screen.x, view.y / screen.y)
	var left: float = float(safe.position.x) * scale.x
	var top: float = float(safe.position.y) * scale.y
	var right: float = (screen.x - float(safe.position.x + safe.size.x)) * scale.x
	var bottom: float = (screen.y - float(safe.position.y + safe.size.y)) * scale.y
	return Vector4(maxf(left, 0.0), maxf(top, 0.0), maxf(right, 0.0), maxf(bottom, 0.0))


func _build_top() -> void:
	var bar := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.05, 0.07, 0.12, 0.78)
	style.border_color = Color(1, 1, 1, 0.08)
	style.border_width_bottom = 1
	style.content_margin_left = 20
	style.content_margin_right = 20
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	bar.add_theme_stylebox_override("panel", style)
	bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	bar.offset_top = _insets.y
	bar.offset_left = _insets.x
	bar.offset_right = -_insets.z
	add_child(bar)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	bar.add_child(row)

	# Rings: the health guard, so it gets its own chip and pulse.
	_rings_chip = PalimKit.glass(accent, 8)
	var ring_box := HBoxContainer.new()
	ring_box.add_theme_constant_override("separation", 8)
	_rings_chip.add_child(ring_box)
	ring_box.add_child(_icon("hud_coin"))
	_rings_label = _label("0", 22, PalimKit.PAPER)
	ring_box.add_child(_rings_label)
	row.add_child(_rings_chip)

	row.add_child(_gap(4))
	row.add_child(_icon("gem_blue"))
	_shard_label = _label("0", 18)
	row.add_child(_shard_label)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(spacer)

	_trial_label = _label("TRIALS 0/0", 14, accent)
	row.add_child(_trial_label)
	row.add_child(_gap(6))
	_gate_label = _label("GATES 0/0", 14, accent)
	row.add_child(_gate_label)
	row.add_child(_gap(8))
	_time_label = _label("0:00", 17)
	row.add_child(_time_label)
	row.add_child(_gap(6))

	var pause := PalimKit.small_button("II", "quiet")
	pause.custom_minimum_size = Vector2(56, 42)
	pause.pressed.connect(func() -> void: pause_pressed.emit())
	row.add_child(pause)


func _build_touch() -> void:
	_touch = Control.new()
	_touch.set_anchors_preset(Control.PRESET_FULL_RECT)
	_touch.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_touch)

	_left = _pad_button("\u25c0", 108, Color(0.95, 0.97, 1.0))
	_right = _pad_button("\u25b6", 108, Color(0.95, 0.97, 1.0))
	_jump = _pad_button("JUMP", 112, accent)
	_roll = _pad_button("ROLL", 92, accent.lightened(0.25))
	for node in [_left, _right]:
		var button: Button = node
		button.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
		button.grow_horizontal = Control.GROW_DIRECTION_END
		button.grow_vertical = Control.GROW_DIRECTION_BEGIN
		_touch.add_child(button)
	for node in [_jump, _roll]:
		var button: Button = node
		button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
		button.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		button.grow_vertical = Control.GROW_DIRECTION_BEGIN
		_touch.add_child(button)

	_left.button_down.connect(func() -> void: axis_changed.emit(-1.0))
	_left.button_up.connect(func() -> void: axis_changed.emit(0.0))
	_right.button_down.connect(func() -> void: axis_changed.emit(1.0))
	_right.button_up.connect(func() -> void: axis_changed.emit(0.0))
	_jump.button_down.connect(func() -> void: jump_changed.emit(true))
	_jump.button_up.connect(func() -> void: jump_changed.emit(false))
	_roll.button_down.connect(func() -> void: roll_changed.emit(true))
	_roll.button_up.connect(func() -> void: roll_changed.emit(false))
	_place_touch()


func _place_touch() -> void:
	if _left == null:
		return
	# Thumb-sized targets hugging the bottom corners, clear of the notch on the
	# sides and the gesture bar at the bottom.
	var drop: float = _insets.w + 22.0
	var pad: float = 26.0
	_left.offset_left = _insets.x + pad
	_left.offset_right = _left.offset_left + 104.0
	_left.offset_top = -(drop + 108.0)
	_left.offset_bottom = -drop

	_right.offset_left = _left.offset_right + 10.0
	_right.offset_right = _right.offset_left + 104.0
	_right.offset_top = _left.offset_top
	_right.offset_bottom = _left.offset_bottom

	_jump.offset_right = -(_insets.z + pad)
	_jump.offset_left = _jump.offset_right - 116.0
	_jump.offset_top = -(drop + 124.0)
	_jump.offset_bottom = -drop

	_roll.offset_right = _jump.offset_left - 12.0
	_roll.offset_left = _roll.offset_right - 96.0
	_roll.offset_top = -(drop + 96.0)
	_roll.offset_bottom = -(drop + 4.0)


func _build_charge() -> void:
	_charge_box = Control.new()
	_charge_box.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_charge_box.offset_left = -110
	_charge_box.offset_right = 110
	_charge_box.offset_top = -96
	_charge_box.offset_bottom = -64
	_charge_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_charge_box.visible = false
	add_child(_charge_box)

	_charge_bar = PalimKit.meter(0.0, accent, 10)
	_charge_bar.set_anchors_preset(Control.PRESET_FULL_RECT)
	_charge_box.add_child(_charge_bar)


func _build_prompt() -> void:
	_prompt_panel = PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.06, 0.09, 0.14, 0.92)
	style.set_corner_radius_all(16)
	style.set_border_width_all(2)
	style.border_color = Color(accent.r, accent.g, accent.b, 0.9)
	style.content_margin_left = 20
	style.content_margin_right = 20
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	_prompt_panel.add_theme_stylebox_override("panel", style)
	_prompt_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_prompt_panel.offset_left = -270
	_prompt_panel.offset_right = 270
	_prompt_panel.offset_top = 154 + _insets.y
	_prompt_panel.offset_bottom = 212 + _insets.y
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
	_toast = _label("", 22, accent)
	_toast.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_toast.offset_left = -420
	_toast.offset_right = 420
	_toast.offset_top = 104 + _insets.y
	_toast.offset_bottom = 142 + _insets.y
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast.modulate.a = 0.0
	add_child(_toast)


func _process(_delta: float) -> void:
	if _charge_box == null:
		return
	var charging: bool = hero != null and is_instance_valid(hero) and hero.charge_ratio() > 0.0
	_charge_box.visible = charging
	if charging:
		_charge_bar.value = hero.charge_ratio() * 100.0


func _gap(width: int) -> Control:
	var node := Control.new()
	node.custom_minimum_size = Vector2(width, 0)
	return node


func _icon(sprite: String) -> TextureRect:
	var node := TextureRect.new()
	node.texture = PalimAtlas.tex("tiles", sprite)
	node.custom_minimum_size = Vector2(28, 28)
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	return node


func _label(text: String, size: int, colour: Color = PalimKit.PAPER) -> Label:
	var node := PalimKit.txt(text, size, colour, 620)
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
	normal.bg_color = Color(0.04, 0.05, 0.09, 0.72)
	normal.set_corner_radius_all(size / 2)
	normal.set_border_width_all(2)
	normal.border_color = Color(tint.r, tint.g, tint.b, 0.8)
	button.add_theme_stylebox_override("normal", normal)

	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color(tint.r, tint.g, tint.b, 0.85)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("hover", normal)
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	return button


func set_rings(count: int) -> void:
	_rings_label.text = str(count)
	if _rings_tween != null and _rings_tween.is_valid():
		_rings_tween.kill()
	_rings_chip.modulate = Color(1.4, 1.35, 1.0)
	_rings_tween = create_tween()
	_rings_tween.tween_property(_rings_chip, "modulate", Color(1, 1, 1), 0.18)


func set_shards(count: int) -> void:
	_shard_label.text = str(count)


func set_gates(done: int, total: int) -> void:
	_gate_label.text = "GATES %d/%d" % [done, total]


func set_trials(done: int, total: int) -> void:
	_trial_label.text = "TRIALS %d/%d" % [done, total]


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
	_toast_tween.tween_interval(1.5)
	_toast_tween.tween_property(_toast, "modulate:a", 0.0, 0.5)
