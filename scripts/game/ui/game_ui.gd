class_name PalimGameUI
extends RefCounted
## Shared pieces of the game interface, so the hub, the world maps, the roster
## and the profile are built from one vocabulary and never drift apart.


static func style_sky(subject_id: String) -> Control:
	var holder := Control.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	var sky := GradientTexture2D.new()
	sky.width = 8
	sky.height = 256
	sky.fill_from = Vector2(0, 0)
	sky.fill_to = Vector2(0, 1)
	sky.gradient = PalimStyle.sky_gradient(subject_id)
	var rect := TextureRect.new()
	rect.texture = sky
	rect.stretch_mode = TextureRect.STRETCH_SCALE
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(rect)
	return holder


static func stars(count: int, max_stars: int = 3) -> Control:
	var row := PalimKit.row(3)
	for i in max_stars:
		var filled: bool = i < count
		var label := PalimKit.txt("\u2605", 15,
			PalimKit.MANGO if filled else Color(1, 1, 1, 0.18), 700)
		label.autowrap_mode = TextServer.AUTOWRAP_OFF
		row.add_child(label)
	return row


static func panel(bg: Color = Color("121826"), border: Color = Color(1, 1, 1, 0.10),
		pad: int = 20, radius: int = 22) -> PanelContainer:
	var card := PanelContainer.new()
	var box := StyleBoxFlat.new()
	box.bg_color = bg
	box.border_color = border
	box.set_border_width_all(2)
	box.set_corner_radius_all(radius)
	box.content_margin_left = pad
	box.content_margin_right = pad
	box.content_margin_top = pad
	box.content_margin_bottom = pad
	card.add_theme_stylebox_override("panel", box)
	return card


static func glow_panel(accent: Color, pad: int = 20) -> PanelContainer:
	var card := panel(Color(accent.r * 0.10, accent.g * 0.10, accent.b * 0.12, 0.92),
		Color(accent.r, accent.g, accent.b, 0.55), pad, 24)
	return card


static func icon_tile(glyph: String, accent: Color, size: Vector2 = Vector2(54, 54)) -> Control:
	var tile := panel(Color(accent.r, accent.g, accent.b, 0.16),
		Color(accent.r, accent.g, accent.b, 0.4), 0, 14)
	tile.custom_minimum_size = size
	var label := PalimKit.txt(glyph, int(size.y * 0.42), accent, 700)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	tile.add_child(label)
	return tile


static func pill(text: String, accent: Color, filled: bool = true) -> Control:
	var box := StyleBoxFlat.new()
	box.bg_color = Color(accent.r, accent.g, accent.b, 0.20 if filled else 0.06)
	box.border_color = Color(accent.r, accent.g, accent.b, 0.45 if filled else 0.22)
	box.set_border_width_all(1)
	box.set_corner_radius_all(13)
	box.content_margin_left = 10
	box.content_margin_right = 10
	box.content_margin_top = 2
	box.content_margin_bottom = 2
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", box)
	var label := PalimKit.txt(text, 10, accent if filled else PalimKit.MUTED, 800)
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	p.add_child(label)
	p.custom_minimum_size = Vector2(0, 26)
	p.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	return p


## A winding route with level nodes on it. Nodes are real buttons so touch and
## keyboard both work, and every state is legible: cleared, current, locked.
class RouteMap:
	extends Control
	signal stage_chosen(stage_id: String)
	var _stages: Array[Dictionary] = []
	var _states: Array[Dictionary] = []
	var _accent: Color = Color("C6F24E")
	var _buttons: Array[Button] = []

	func setup(stages: Array[Dictionary], states: Array[Dictionary], accent: Color) -> void:
		_stages = stages
		_states = states
		_accent = accent
		mouse_filter = Control.MOUSE_FILTER_PASS
		custom_minimum_size = Vector2(0, 286)
		resized.connect(_build)
		_build()

	func _node_pos(index: int) -> Vector2:
		var count: int = maxi(_stages.size(), 1)
		var w: float = maxf(size.x, 640.0)
		var h: float = maxf(size.y, 280.0)
		var step: float = (w - 120.0) / float(maxi(count - 1, 1))
		var x: float = 60.0 + step * float(index)
		var y: float = h * (0.62 if index % 2 == 0 else 0.34)
		return Vector2(x, y)

	func _build() -> void:
		for button in _buttons:
			button.queue_free()
		_buttons.clear()
		for i in _stages.size():
			var state: Dictionary = _states[i] if i < _states.size() else {}
			var stage: Dictionary = _stages[i]
			var cleared: bool = bool(state.get("cleared", false))
			var unlocked: bool = bool(state.get("unlocked", false))
			var accent: Color = _accent
			var button := Button.new()
			button.focus_mode = Control.FOCUS_ALL
			button.text = ""
			button.custom_minimum_size = Vector2(76, 76)
			button.size = Vector2(76, 76)
			button.position = _node_pos(i) - Vector2(38, 38)
			button.tooltip_text = "%s \u00b7 %s" % [str(stage.get("title", "")), str(stage.get("place", ""))]
			var sb := StyleBoxFlat.new()
			if cleared:
				sb.bg_color = accent
			elif unlocked:
				sb.bg_color = Color("101622")
			else:
				sb.bg_color = Color(1, 1, 1, 0.06)
			sb.border_color = accent if unlocked else Color(1, 1, 1, 0.16)
			sb.set_border_width_all(3 if unlocked else 2)
			sb.set_corner_radius_all(38)
			button.add_theme_stylebox_override("normal", sb)
			var hover: StyleBoxFlat = sb.duplicate() as StyleBoxFlat
			hover.bg_color = sb.bg_color.lightened(0.12)
			button.add_theme_stylebox_override("hover", hover)
			button.add_theme_stylebox_override("pressed", hover)
			button.add_theme_stylebox_override("focus", hover)
			var glyph := "\u2713" if cleared else ("\u25b6" if unlocked else "\u25cf")
			var label := PalimKit.txt(glyph, 26 if cleared else 22,
				PalimKit.INK if cleared else (accent if unlocked else Color(1, 1, 1, 0.3)), 700)
			label.set_anchors_preset(Control.PRESET_FULL_RECT)
			label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			label.autowrap_mode = TextServer.AUTOWRAP_OFF
			button.add_child(label)
			if unlocked:
				button.pressed.connect(_on_pressed.bind(i))
			else:
				button.disabled = true
			add_child(button)
			_buttons.append(button)
		queue_redraw()

	func _on_pressed(index: int) -> void:
		stage_chosen.emit(str(_stages[index].get("id", "")))

	func _draw() -> void:
		if _stages.is_empty():
			return
		var points: Array[Vector2] = []
		for i in _stages.size():
			points.append(_node_pos(i))
		# The road first, so nodes sit on it.
		for i in range(points.size() - 1):
			var from: Vector2 = points[i]
			var to: Vector2 = points[i + 1]
			var cleared_next: bool = i + 1 < _states.size() and bool(_states[i + 1].get("cleared", false))
			var colour: Color = _accent if cleared_next else Color(1, 1, 1, 0.16)
			draw_line(from, to, Color(0, 0, 0, 0.35), 16.0, true)
			draw_line(from, to, colour, 5.0, true)
		# Little platform ticks under each node.
		for i in points.size():
			var p: Vector2 = points[i]
			draw_circle(p + Vector2(0, 52), 26.0, Color(0, 0, 0, 0.20))
			var state: Dictionary = _states[i] if i < _states.size() else {}
			var caption: String = str(_stages[i].get("place", ""))
			var font := PalimKit.ui_font(600)
			var width := font.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
			draw_string(font, p + Vector2(-width * 0.5, 78), caption,
				HORIZONTAL_ALIGNMENT_LEFT, -1, 11,
				Color(1, 1, 1, 0.75) if bool(state.get("unlocked", false)) else Color(1, 1, 1, 0.3))
