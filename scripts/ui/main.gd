extends Control
## App shell. Owns the screen stack, the safe-area insets and the toast layer.

const HomeScreen := preload("res://scripts/ui/screens/home_screen.gd")

var _host: MarginContainer
var _layers: Control
var _toast_box: VBoxContainer
var _stack: Array[Control] = []
var _busy: bool = false


func _ready() -> void:
	add_to_group("nav")
	theme = PalimKit.theme()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	Progress.badge_unlocked.connect(_on_badge_unlocked)

	var bg := ColorRect.new()
	bg.color = PalimKit.INK
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	_host = MarginContainer.new()
	_host.set_anchors_preset(Control.PRESET_FULL_RECT)
	_host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_host)

	_layers = Control.new()
	_layers.set_anchors_preset(Control.PRESET_FULL_RECT)
	_layers.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_layers)

	_toast_box = PalimKit.stack(8)
	_toast_box.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_toast_box.offset_top = -240
	_toast_box.offset_bottom = -24
	_toast_box.offset_left = 22
	_toast_box.offset_right = -22
	_toast_box.alignment = BoxContainer.ALIGNMENT_END
	_toast_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layers.add_child(_toast_box)

	_apply_safe_area()
	get_viewport().size_changed.connect(_apply_safe_area)
	push(HomeScreen.new(), false)


func _apply_safe_area() -> void:
	if _host == null:
		return
	var safe: Rect2i = DisplayServer.get_display_safe_area()
	var screen: Vector2i = DisplayServer.screen_get_size()
	if screen.y <= 0:
		return
	var viewport_height: float = get_viewport_rect().size.y
	var scale_y: float = viewport_height / float(screen.y)
	var top: int = int(maxf(float(safe.position.y) * scale_y, 0.0))
	var bottom_gap: int = maxi(screen.y - (safe.position.y + safe.size.y), 0)
	var bottom: int = int(maxf(float(bottom_gap) * scale_y, 0.0))
	# Clamp to sane values so a bad safe-area report can never eat the screen.
	_host.add_theme_constant_override("margin_top", clampi(top, 0, 96))
	_host.add_theme_constant_override("margin_bottom", clampi(bottom, 0, 72))


# --------------------------------------------------------------------------
# Navigation
# --------------------------------------------------------------------------

func push(screen: Control, animate: bool = true) -> void:
	while _busy:
		await get_tree().process_frame
	_busy = true
	var previous: Control = null
	if not _stack.is_empty():
		previous = _stack.back()
	screen.modulate.a = 0.0 if animate else 1.0
	_host.add_child(screen)
	_stack.append(screen)
	if previous != null:
		previous.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if animate:
		var t := create_tween()
		t.tween_property(screen, "modulate:a", 1.0, 0.18)
		if previous != null:
			t.parallel().tween_property(previous, "modulate:a", 0.0, 0.12)
		await t.finished
		if previous != null:
			previous.visible = false
	_busy = false


func pop() -> void:
	while _busy:
		await get_tree().process_frame
	if _stack.size() <= 1:
		return
	_busy = true
	var top: Control = _stack.pop_back()
	var under: Control = _stack.back()
	under.visible = true
	under.mouse_filter = Control.MOUSE_FILTER_STOP
	under.modulate.a = 0.0
	var t := create_tween()
	t.tween_property(top, "modulate:a", 0.0, 0.12)
	t.parallel().tween_property(under, "modulate:a", 1.0, 0.16)
	await t.finished
	top.queue_free()
	_busy = false


func replace(screen: Control) -> void:
	while _busy:
		await get_tree().process_frame
	var old: Array[Control] = _stack.duplicate()
	_stack.clear()
	_host.add_child(screen)
	_stack.append(screen)
	screen.modulate.a = 0.0
	var t := create_tween()
	t.tween_property(screen, "modulate:a", 1.0, 0.18)
	for s in old:
		if s != screen:
			s.queue_free()
	await t.finished


func current_screen() -> Control:
	if _stack.is_empty():
		return null
	return _stack.back()


func go_home() -> void:
	while _stack.size() > 1:
		var top: Control = _stack.pop_back()
		top.queue_free()
	var home: Control = HomeScreen.new()
	_host.add_child(home)
	_stack.append(home)


# --------------------------------------------------------------------------
# Feedback
# --------------------------------------------------------------------------

func toast(message: String, tone: String = "lime") -> void:
	var accent: Color = PalimKit.LIME
	if tone == "violet":
		accent = PalimKit.VIOLET.lightened(0.25)
	elif tone == "clay":
		accent = PalimKit.CLAY
	var card := PalimKit.card(PalimKit.INK_3, 16, 16)
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var row := PalimKit.row(12)
	var pip := ColorRect.new()
	pip.color = accent
	pip.custom_minimum_size = Vector2(6, 34)
	pip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(pip)
	var label := PalimKit.txt(message, 15, PalimKit.PAPER, 500)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(label)
	card.add_child(row)
	card.modulate.a = 0.0
	_toast_box.add_child(card)
	var t := create_tween()
	t.tween_property(card, "modulate:a", 1.0, 0.15)
	t.tween_interval(2.2)
	t.tween_property(card, "modulate:a", 0.0, 0.3)
	t.tween_callback(card.queue_free)


func _on_badge_unlocked(badge: Dictionary) -> void:
	toast("Badge \u00b7 " + str(badge.get("name", "Unlocked")), "violet")


# --------------------------------------------------------------------------
# Input
# --------------------------------------------------------------------------

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		pop()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		pop()
