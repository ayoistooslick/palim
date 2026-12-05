extends Control
## App shell: night backdrop, screen stack, bottom navigation and toasts.

const HomeScreen := preload("res://scripts/ui/screens/home_screen.gd")
const RecallScreen := preload("res://scripts/ui/screens/recall_screen.gd")
const RoomScreen := preload("res://scripts/ui/screens/room_screen.gd")
const ProfileScreen := preload("res://scripts/ui/screens/profile_screen.gd")

const TABS: Array[String] = ["route", "recall", "crew", "you"]

var _host: MarginContainer
var _layers: Control
var _toast_box: VBoxContainer
var _nav: PanelContainer
var _tab_buttons: Dictionary = {}
var _stack: Array[Control] = []
var _busy: bool = false
var _active_tab: String = "route"
var _immersive: bool = false


func _ready() -> void:
	add_to_group("nav")
	theme = PalimKit.theme()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	Progress.badge_unlocked.connect(_on_badge_unlocked)

	var backdrop := PalimBackdrop.new()
	add_child(backdrop)

	_host = MarginContainer.new()
	_host.set_anchors_preset(Control.PRESET_FULL_RECT)
	_host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_host)

	_layers = Control.new()
	_layers.set_anchors_preset(Control.PRESET_FULL_RECT)
	_layers.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_layers)

	_build_nav()

	_toast_box = PalimKit.stack(8)
	_toast_box.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_toast_box.offset_top = -260
	_toast_box.offset_bottom = -96
	_toast_box.offset_left = 18
	_toast_box.offset_right = -18
	_toast_box.alignment = BoxContainer.ALIGNMENT_END
	_toast_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_box.visible = false
	_layers.add_child(_toast_box)

	_apply_safe_area()
	get_viewport().size_changed.connect(_apply_safe_area)
	push(HomeScreen.new(), false)


func _build_nav() -> void:
	_nav = PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("0B0E18")
	sb.border_color = Color(1, 1, 1, 0.07)
	sb.border_width_top = 1
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	_nav.add_theme_stylebox_override("panel", sb)
	_nav.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_nav.offset_top = -72
	_nav.offset_bottom = 0
	_nav.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_nav)
	var row := PalimKit.row(6)
	row.add_theme_constant_override("separation", 6)
	var labels := {"route": "ROUTE", "recall": "RECALL", "crew": "CREW", "you": "YOU"}
	var glyphs := {"route": "\u25c8", "recall": "\u21bb", "crew": "\u25cf\u25cf", "you": "\u25b2"}
	for tab in TABS:
		var b := Button.new()
		b.text = "%s  %s" % [glyphs[tab], labels[tab]]
		b.focus_mode = Control.FOCUS_NONE
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 54)
		b.add_theme_font_override("font", PalimKit.ui_font(700))
		b.add_theme_font_size_override("font_size", 10)
		b.add_theme_color_override("font_color", PalimKit.MUTED)
		b.add_theme_color_override("font_hover_color", PalimKit.PAPER)
		b.add_theme_color_override("font_pressed_color", PalimKit.PAPER)
		var normal := StyleBoxFlat.new()
		normal.bg_color = Color(0, 0, 0, 0)
		normal.set_corner_radius_all(14)
		b.add_theme_stylebox_override("normal", normal)
		var active := StyleBoxFlat.new()
		active.bg_color = Color(1, 1, 1, 0.06)
		active.set_corner_radius_all(14)
		b.add_theme_stylebox_override("hover", active)
		b.add_theme_stylebox_override("pressed", active)
		b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		b.pressed.connect(func() -> void: _select_tab(tab))
		row.add_child(b)
		_tab_buttons[tab] = b
	_nav.add_child(row)


func _select_tab(tab: String) -> void:
	if tab == _active_tab and _stack.size() == 1:
		return
	_active_tab = tab
	_sync_nav()
	var screen: Control
	match tab:
		"recall":
			screen = RecallScreen.new()
		"crew":
			screen = RoomScreen.new()
		"you":
			screen = ProfileScreen.new()
		_:
			screen = HomeScreen.new()
	replace(screen)


func _sync_nav() -> void:
	for tab in TABS:
		var b: Button = _tab_buttons[tab]
		var on: bool = tab == _active_tab
		b.add_theme_color_override("font_color", PalimKit.PAPER if on else PalimKit.MUTED)
		b.add_theme_color_override("font_hover_color", PalimKit.PAPER)
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(1, 1, 1, 0.07) if on else Color(0, 0, 0, 0)
		sb.set_corner_radius_all(14)
		var accent := Progress.accent()
		if on:
			sb.border_color = Color(accent.r, accent.g, accent.b, 0.5)
			sb.border_width_bottom = 2
		b.add_theme_stylebox_override("normal", sb)
		b.add_theme_stylebox_override("hover", sb)
		b.add_theme_stylebox_override("pressed", sb)


func _apply_safe_area() -> void:
	if _host == null:
		return
	if _immersive:
		_host.add_theme_constant_override("margin_top", 0)
		_host.add_theme_constant_override("margin_bottom", 0)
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
	_host.add_theme_constant_override("margin_top", clampi(top, 0, 96))
	# The nav already sits above the system inset; cap this so a noisy web or
	# desktop safe-area report cannot carve a dead strip out of the page.
	_host.add_theme_constant_override("margin_bottom", clampi(bottom, 0, 24) + 74)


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
		screen.position.y = 16.0
		var t := create_tween()
		t.set_parallel(true)
		t.tween_property(screen, "modulate:a", 1.0, 0.20)
		t.tween_property(screen, "position:y", 0.0, 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		if previous != null:
			t.tween_property(previous, "modulate:a", 0.0, 0.12)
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


## Gameplay screens take the whole screen: no nav, no page inset.
func set_immersive(on: bool) -> void:
	if _immersive == on:
		return
	_immersive = on
	_nav.visible = not on
	_toast_box.visible = not on and _toast_box.get_child_count() > 0
	_apply_safe_area()


## Replace the top screen without touching the stack underneath.
func swap(screen: Control) -> void:
	while _busy:
		await get_tree().process_frame
	if _stack.is_empty():
		push(screen)
		return
	_busy = true
	var top: Control = _stack.pop_back()
	screen.modulate.a = 0.0
	_host.add_child(screen)
	_stack.append(screen)
	var t := create_tween()
	t.set_parallel(true)
	t.tween_property(screen, "modulate:a", 1.0, 0.22)
	t.tween_property(top, "modulate:a", 0.0, 0.16)
	await t.finished
	top.queue_free()
	_busy = false


func go_home() -> void:
	_active_tab = "route"
	_sync_nav()
	replace(HomeScreen.new())


# --------------------------------------------------------------------------
# Feedback
# --------------------------------------------------------------------------

func toast(message: String, tone: String = "lime") -> void:
	var accent: Color = PalimKit.LIME
	if tone == "violet":
		accent = PalimKit.VIOLET.lightened(0.25)
	elif tone == "clay":
		accent = PalimKit.CLAY
	elif tone == "mango":
		accent = PalimKit.MANGO
	var card := PalimKit.card(Color("161B2A"), 14, 18)
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb: StyleBoxFlat = card.get_theme_stylebox("panel")
	sb.border_color = Color(accent.r, accent.g, accent.b, 0.45)
	sb.set_border_width_all(1)
	sb.shadow_color = Color(0, 0, 0, 0.4)
	sb.shadow_size = 8
	var row := PalimKit.row(12)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pip := ColorRect.new()
	pip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pip.color = accent
	pip.custom_minimum_size = Vector2(4, 30)
	pip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(pip)
	var label := PalimKit.txt(message, 14, PalimKit.PAPER, 550)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(label)
	card.add_child(row)
	card.modulate.a = 0.0
	_toast_box.visible = true
	_toast_box.add_child(card)
	var t := create_tween()
	t.tween_property(card, "modulate:a", 1.0, 0.15)
	t.tween_interval(2.4)
	t.tween_property(card, "modulate:a", 0.0, 0.3)
	t.tween_callback(func() -> void:
		card.queue_free()
		if _toast_box.get_child_count() == 0:
			_toast_box.visible = false)


func _on_badge_unlocked(badge: Dictionary) -> void:
	toast("New badge \u00b7 " + str(badge.get("name", "Unlocked")), "violet")


# --------------------------------------------------------------------------
# Input
# --------------------------------------------------------------------------

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		var top: Control = current_screen()
		if top != null and top.has_method("handle_back"):
			top.call("handle_back")
		else:
			pop()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		var top: Control = current_screen()
		if top != null and top.has_method("handle_back"):
			top.call("handle_back")
		else:
			pop()
