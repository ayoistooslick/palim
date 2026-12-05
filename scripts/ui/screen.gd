class_name PalimScreen
extends Control
## Base class for every full-screen view. Subclasses implement build().
## Navigation goes through the "nav" group so screens never import each other.

var app: Node = null
var scroll: ScrollContainer = null
var box: VBoxContainer = null
## Optional arguments set by the caller before the screen enters the tree.
var subject_id: String = ""
var topic_id: String = ""


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_PASS
	app = get_tree().get_first_node_in_group("nav")
	build()


func build() -> void:
	pass


## Padded, scrollable page frame with the runner HUD and an optional title bar.
func page(title_text: String = "", kicker: String = "", show_back: bool = true, show_hud: bool = true) -> VBoxContainer:
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_top", 8)
	margin.add_theme_constant_override("margin_bottom", 8)
	add_child(margin)

	scroll = PalimKit.scroll()
	margin.add_child(scroll)

	box = PalimKit.stack(16)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.custom_minimum_size = Vector2(_content_width(), 0)
	scroll.add_child(box)
	resized.connect(_sync_width)

	if show_hud:
		box.add_child(_hud())

	if title_text != "":
		var head := PalimKit.row(12)
		if show_back:
			var b := PalimKit.icon_button("\u2190", "quiet")
			b.tooltip_text = "Back"
			b.pressed.connect(back)
			head.add_child(b)
		var titles := PalimKit.stack(3)
		titles.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if kicker != "":
			titles.add_child(PalimKit.eyebrow(kicker, PalimKit.MUTED))
		titles.add_child(PalimKit.display(title_text, 32))
		head.add_child(titles)
		box.add_child(head)
	return box


func _content_width() -> float:
	return maxf(get_viewport_rect().size.x - 36.0, 300.0)


func _sync_width() -> void:
	if box != null:
		box.custom_minimum_size.x = _content_width()


func _hud() -> Control:
	var card := PalimKit.card(Color("0D101B"), 10, 20)
	var row := PalimKit.row(12)
	var avatar := PalimAvatar.new()
	avatar.setup("player", Progress.accent(), Progress.fit_id())
	avatar.custom_minimum_size = Vector2(46, 46)
	row.add_child(avatar)

	var info := PalimKit.stack(5)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var name_row := PalimKit.row(8)
	name_row.add_child(PalimKit.txt(Progress.display_name(), 15, PalimKit.PAPER, 700))
	name_row.add_child(PalimKit.chip("LV %d" % Progress.level(), Progress.accent(), PalimKit.INK))
	name_row.add_child(PalimKit.grow())
	info.add_child(name_row)
	var xp_row := PalimKit.row(8)
	var bar := PalimKit.meter(Progress.level_progress() * 100.0, Progress.accent(), 6)
	xp_row.add_child(bar)
	var xp_label := PalimKit.txt("%d XP" % Progress.xp(), 10, PalimKit.MUTED, 600)
	xp_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	xp_label.size_flags_horizontal = Control.SIZE_SHRINK_END
	xp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	xp_row.add_child(xp_label)
	info.add_child(xp_row)
	row.add_child(info)

	var right := PalimKit.stack(3)
	right.size_flags_horizontal = Control.SIZE_SHRINK_END
	right.alignment = BoxContainer.ALIGNMENT_CENTER
	var streak := PalimKit.row(5)
	streak.size_flags_horizontal = Control.SIZE_SHRINK_END
	var flame := PalimKit.txt("\u25c6", 12, PalimKit.MANGO, 700)
	flame.autowrap_mode = TextServer.AUTOWRAP_OFF
	flame.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	streak.add_child(flame)
	var streak_value := PalimKit.txt(str(Progress.streak_days()), 15, PalimKit.PAPER, 750)
	streak_value.autowrap_mode = TextServer.AUTOWRAP_OFF
	streak_value.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	streak.add_child(streak_value)
	right.add_child(streak)
	var nights := PalimKit.eyebrow("NIGHTS", PalimKit.MUTED)
	nights.autowrap_mode = TextServer.AUTOWRAP_OFF
	nights.size_flags_horizontal = Control.SIZE_SHRINK_END
	right.add_child(nights)
	row.add_child(right)
	card.add_child(row)
	card.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
			_open_profile())
	return card


func _open_profile() -> void:
	var screen: Control = load("res://scripts/ui/screens/profile_screen.gd").new()
	go(screen)


func go(screen: Control) -> void:
	if app != null and app.has_method("push"):
		app.call("push", screen)


func back() -> void:
	if app != null and app.has_method("pop"):
		app.call("pop")


func toast(message: String, tone: String = "lime") -> void:
	if app != null and app.has_method("toast"):
		app.call("toast", message, tone)


func scroll_to_top() -> void:
	if scroll != null:
		scroll.scroll_vertical = 0


func scroll_to_bottom() -> void:
	await get_tree().process_frame
	if scroll != null:
		var bar := scroll.get_v_scroll_bar()
		scroll.scroll_vertical = int(bar.max_value)


func section(title: String, caption: String = "", color: Color = PalimKit.LIME) -> Control:
	var col := PalimKit.stack(3)
	var row := PalimKit.row(8)
	row.add_child(PalimKit.eyebrow(title, color))
	row.add_child(PalimKit.grow())
	if caption != "":
		var caption_label := PalimKit.txt(caption, 10, PalimKit.MUTED, 500)
		caption_label.autowrap_mode = TextServer.AUTOWRAP_OFF
		caption_label.size_flags_horizontal = Control.SIZE_SHRINK_END
		caption_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		row.add_child(caption_label)
	col.add_child(row)
	return col


func player_line(text: String) -> Control:
	var card := PalimKit.card(Progress.accent().darkened(0.55), 14, 18)
	var col := PalimKit.stack(4)
	col.add_child(PalimKit.eyebrow("YOU", Progress.accent()))
	col.add_child(PalimKit.txt(text, 15, PalimKit.PAPER, 500))
	card.add_child(col)
	return card
