extends PalimScreen
## The playable district. A SubViewport hosts the native 2D level; this screen
## owns the touch controls, the lock puzzles, pause and the run summary.

const EpisodeScreen := preload("res://scripts/ui/screens/episode_screen.gd")

var _container: SubViewportContainer
var _viewport: SubViewport
var _level: PalimLevel
var _play_hud: Control
var _objective_label: Label
var _hint_label: Label
var _artifact_label: Label
var _interact_button: TouchButton
var _left_button: TouchButton
var _right_button: TouchButton
var _up_button: TouchButton
var _down_button: TouchButton
var _jump_button: TouchButton
var _overlay: Control
var _paused: bool = false
var _finished: bool = false
var _axis_left: bool = false
var _axis_right: bool = false

var _summary: Dictionary = {}
var _hint_timer: float = 0.0


func build() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	if topic_id.is_empty():
		page("No mission", "PALIM", true)
		return
	if app != null and app.has_method("set_immersive"):
		app.call("set_immersive", true)

	_viewport = SubViewport.new()
	_viewport.size = Vector2i(1280, 720)
	_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_viewport.handle_input_locally = false
	_viewport.msaa_2d = Viewport.MSAA_DISABLED
	_viewport.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_LINEAR
	add_child(_viewport)

	_level = PalimLevel.new()
	_level.setup(topic_id)
	_level.hint_changed.connect(_on_hint)
	_level.objective_changed.connect(_on_objective)
	_level.gate_prompt.connect(_open_gate)
	_level.npc_prompt.connect(_open_npc)
	_level.gate_opened.connect(_on_gate_opened)
	_level.pickup_taken.connect(_on_pickup)
	_level.checkpoint_reached.connect(_on_checkpoint)
	_level.completed.connect(_on_completed)
	_level.camera_shake.connect(_on_shake)
	_viewport.add_child(_level)

	_container = SubViewportContainer.new()
	_container.stretch = true
	_container.set_anchors_preset(Control.PRESET_FULL_RECT)
	_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_container)
	_container.add_child(_viewport)

	_build_hud()
	resized.connect(_resize_viewport)
	_resize_viewport()
	_show_controls_hint()


func _resize_viewport() -> void:
	if _viewport == null:
		return
	var size_now: Vector2 = get_viewport_rect().size
	if size_now.x < 32.0 or size_now.y < 32.0:
		return
	_viewport.size = Vector2i(int(size_now.x), int(size_now.y))


func _exit_tree() -> void:
	if app != null and app.has_method("set_immersive"):
		app.call("set_immersive", false)


# --------------------------------------------------------------------------
# HUD
# --------------------------------------------------------------------------

func _build_hud() -> void:
	_play_hud = Control.new()
	_play_hud.set_anchors_preset(Control.PRESET_FULL_RECT)
	_play_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_play_hud)

	var top := MarginContainer.new()
	top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top.add_theme_constant_override("margin_left", 14)
	top.add_theme_constant_override("margin_right", 14)
	top.add_theme_constant_override("margin_top", 12)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_play_hud.add_child(top)

	var panel := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.03, 0.04, 0.07, 0.82)
	sb.set_corner_radius_all(18)
	sb.border_color = Color(tint_color().r, tint_color().g, tint_color().b, 0.35)
	sb.set_border_width_all(1)
	sb.content_margin_left = 14
	sb.content_margin_right = 12
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	panel.add_theme_stylebox_override("panel", sb)
	top.add_child(panel)

	var col := PalimKit.stack(6)
	var head := PalimKit.row(8)
	var name_label := PalimKit.eyebrow(str(Content.district(str(Content.topic(topic_id).get("subject", ""))).get("name", "")), tint_color())
	head.add_child(name_label)
	head.add_child(PalimKit.grow())
	_artifact_label = PalimKit.txt("0 carried", 10, PalimKit.MUTED, 700)
	_artifact_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	_artifact_label.size_flags_horizontal = Control.SIZE_SHRINK_END
	head.add_child(_artifact_label)
	var pause := PalimKit.small_button("II", "quiet")
	pause.custom_minimum_size = Vector2(40, 32)
	pause.add_theme_font_size_override("font_size", 12)
	pause.pressed.connect(_toggle_pause)
	head.add_child(pause)
	col.add_child(head)

	_objective_label = PalimKit.txt("", 12, PalimKit.PAPER, 650)
	col.add_child(_objective_label)

	_hint_label = PalimKit.txt("", 10, tint_color(), 600)
	_hint_label.visible = false
	col.add_child(_hint_label)
	panel.add_child(col)

	_build_controls()


func tint_color() -> Color:
	return PalimKit.subject_color(str(Content.topic(topic_id).get("subject", "")))


func _build_controls() -> void:
	var layer := Control.new()
	layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_play_hud.add_child(layer)

	_left_button = TouchButton.new("\u25c0", tint_color())
	_right_button = TouchButton.new("\u25b6", tint_color())
	_up_button = TouchButton.new("\u25b2", PalimKit.MINT)
	_down_button = TouchButton.new("\u25bc", PalimKit.MINT)
	_jump_button = TouchButton.new("\u2191", PalimKit.LIME, "JUMP")
	_interact_button = TouchButton.new("\u25c9", PalimKit.MANGO, "WORK IT")

	_left_button.modulate.a = 0.9
	_right_button.modulate.a = 0.9
	layer.add_child(_left_button)
	layer.add_child(_right_button)
	layer.add_child(_up_button)
	layer.add_child(_down_button)
	layer.add_child(_jump_button)
	layer.add_child(_interact_button)

	_left_button.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_place(_left_button, 0.0, 1.0, 16.0, -108.0, 84.0, 84.0)
	_place(_right_button, 0.0, 1.0, 112.0, -108.0, 84.0, 84.0)
	_place(_up_button, 0.0, 1.0, 206.0, -168.0, 62.0, 62.0)
	_place(_down_button, 0.0, 1.0, 206.0, -98.0, 62.0, 62.0)
	_place(_jump_button, 1.0, 1.0, -112.0, -122.0, 96.0, 96.0)
	_place(_interact_button, 1.0, 1.0, -214.0, -118.0, 88.0, 88.0)
	_interact_button.visible = false

	_left_button.down.connect(func() -> void: _axis_left = true; _sync_axis())
	_left_button.up.connect(func() -> void: _axis_left = false; _sync_axis())
	_right_button.down.connect(func() -> void: _axis_right = true; _sync_axis())
	_right_button.up.connect(func() -> void: _axis_right = false; _sync_axis())
	_up_button.down.connect(func() -> void: _set_climb(1.0))
	_up_button.up.connect(func() -> void: _set_climb(0.0))
	_down_button.down.connect(func() -> void: _set_climb(-1.0))
	_down_button.up.connect(func() -> void: _set_climb(0.0))
	_jump_button.down.connect(func() -> void: _set_jump(true))
	_jump_button.up.connect(func() -> void: _set_jump(false))
	_interact_button.down.connect(_interact)


func _place(button: Control, ax: float, ay: float, left: float, top: float, w: float, h: float) -> void:
	button.anchor_left = ax
	button.anchor_right = ax
	button.anchor_top = ay
	button.anchor_bottom = ay
	button.offset_left = left
	button.offset_top = top
	button.offset_right = left + w
	button.offset_bottom = top + h


func _sync_axis() -> void:
	if _level == null or _level.runner == null:
		return
	var axis: float = 0.0
	if _axis_left:
		axis -= 1.0
	if _axis_right:
		axis += 1.0
	_level.runner.touch_axis = axis


func _set_climb(value: float) -> void:
	if _level != null and _level.runner != null:
		_level.runner.touch_climb = value


func _set_jump(value: bool) -> void:
	if _level != null and _level.runner != null:
		_level.runner.jump_held = value


func _interact() -> void:
	if _level == null or _finished or _paused:
		return
	_level.interact()


func _show_controls_hint() -> void:
	if _level == null:
		return
	_level.hint_changed.emit("Hold \u25c0 \u25b6 to run \u00b7 \u2191 to jump \u00b7 climb green vines")


# --------------------------------------------------------------------------
# Level events
# --------------------------------------------------------------------------

func _on_hint(text: String) -> void:
	if _hint_label == null:
		return
	if text.is_empty():
		_hint_label.visible = false
		return
	_hint_label.text = text
	_hint_label.visible = true
	_hint_timer = 3.0


func _on_objective(text: String) -> void:
	if _objective_label != null:
		_objective_label.text = text


func _on_gate_opened(_index: int, opened: int, total: int) -> void:
	_on_hint("Lock %d of %d open" % [opened, total])
	_interact_button.visible = false


func _on_pickup(taken: int, total: int) -> void:
	if _artifact_label != null:
		_artifact_label.text = "%d/%d carried" % [taken, total]


func _on_checkpoint(_index: int, _total: int) -> void:
	_on_hint("Checkpoint lit")


func _on_shake(amount: float) -> void:
	if _level == null or _level.camera == null:
		return
	var cam: Camera2D = _level.camera
	var dir: Vector2 = Vector2(randf_range(-1.0, 1.0), randf_range(-0.6, 0.6)) * 10.0 * amount
	var tween := cam.create_tween()
	tween.tween_property(cam, "offset", dir, 0.05)
	tween.tween_property(cam, "offset", Vector2.ZERO, 0.12)


func _on_completed(summary: Dictionary) -> void:
	_summary = summary
	_finished = true
	if _level != null:
		_level.runner.can_move = false
	_show_result(summary)


func _process(delta: float) -> void:
	if _hint_timer > 0.0:
		_hint_timer -= delta
		if _hint_timer <= 0.0 and _hint_label != null:
			_hint_label.visible = false
	if _interact_button != null and _level != null and not _finished and _overlay == null:
		_interact_button.visible = _level.can_interact()


# --------------------------------------------------------------------------
# Result
# --------------------------------------------------------------------------

func _show_result(summary: Dictionary) -> void:
	var panel := _overlay_panel()
	var col: VBoxContainer = panel.get_meta("col")
	var seconds: int = int(summary.get("seconds", 0))
	col.add_child(PalimKit.eyebrow("DISTRICT CLEARED", PalimKit.LIME))
	col.add_child(PalimKit.display("Route held.", 34))
	col.add_child(PalimKit.txt(
		"%d/%d locks opened \u00b7 %d/%d artifacts carried \u00b7 %d:%02d on the clock" % [
			int(summary.get("gates", 0)), int(summary.get("gates_total", 0)),
			int(summary.get("artifacts", 0)), int(summary.get("artifacts_total", 0)),
			seconds / 60, seconds % 60], 13, PalimKit.MUTED, 500))
	var go := PalimKit.button("Debrief the run", "primary")
	go.pressed.connect(_to_debrief)
	col.add_child(go)
	var replay := PalimKit.button("Run it again", "quiet")
	replay.pressed.connect(func() -> void:
		if app != null:
			var again: PalimScreen = load("res://scripts/ui/screens/play_screen.gd").new()
			again.topic_id = topic_id
			app.call("swap", again))
	col.add_child(replay)


func _to_debrief() -> void:
	var screen: PalimScreen = EpisodeScreen.new()
	screen.topic_id = topic_id
	screen.start_beat = "intel"
	screen.level_summary = _summary
	if app != null and app.has_method("swap"):
		app.call("swap", screen)
	else:
		go(screen)


# --------------------------------------------------------------------------
# Puzzle lock
# --------------------------------------------------------------------------

func _open_gate(index: int) -> void:
	if _paused or _finished:
		return
	var question: Dictionary = _level.gate_question(index)
	if question.is_empty():
		_level.solve_gate(index)
		return
	var options: Array = question.get("options", [])
	var answer: int = int(question.get("answer", -1))
	var panel := _overlay_panel()
	var col: VBoxContainer = panel.get_meta("col")
	var giver: Dictionary = Content.character(str(_level.mission.get("giver", "")))
	var style: String = _gate_style()
	col.add_child(PalimKit.eyebrow("LOCK %d \u00b7 %s" % [index + 1, _gate_label(index)], tint_color()))
	col.add_child(PalimKit.display(_gate_title(style), 24))
	col.add_child(PalimKit.txt(str(question.get("prompt", "")), 15, PalimKit.PAPER, 500))
	if style == "conversation":
		col.add_child(_speaker_note(str(giver.get("name", "")), "waiting on your answer"))
	else:
		col.add_child(_device_strip(style))

	var feedback := PalimKit.stack(8)
	col.add_child(feedback)
	var buttons: Array[Button] = []
	for i in options.size():
		var b := _option_button(i, str(options[i]), style)
		b.pressed.connect(func() -> void: _answer_gate(index, i, answer, buttons, feedback, question))
		buttons.append(b)
		col.add_child(b)

	var leave := PalimKit.small_button("Step back from the lock", "ghost")
	leave.pressed.connect(_close_overlay)
	col.add_child(leave)


func _answer_gate(index: int, picked: int, answer: int, buttons: Array[Button], feedback: VBoxContainer, question: Dictionary) -> void:
	var right: bool = picked == answer
	for i in buttons.size():
		var b: Button = buttons[i]
		b.disabled = true
		if i == answer:
			b.add_theme_stylebox_override("disabled", _pill(tint_color(), tint_color()))
			b.add_theme_color_override("font_disabled_color", PalimKit.INK)
		elif i == picked:
			b.add_theme_stylebox_override("disabled", _pill(PalimKit.CLAY, PalimKit.CLAY))
			b.add_theme_color_override("font_disabled_color", PalimKit.INK)
	var card := PalimKit.card(Color(tint_color().r, tint_color().g, tint_color().b, 0.12) if right else Color(1, 0.48, 0.36, 0.14), 14, 16)
	var col := PalimKit.stack(4)
	col.add_child(PalimKit.eyebrow("THE LOCK OPENS" if right else "THE LOCK HOLDS", tint_color() if right else PalimKit.CLAY))
	col.add_child(PalimKit.txt(str(question.get("why", question.get("explanation", "Look again at the working."))), 13, PalimKit.PAPER, 470))
	card.add_child(col)
	feedback.add_child(card)
	if right:
		var next := PalimKit.button("Open it", "primary")
		next.pressed.connect(func() -> void:
			_close_overlay()
			_level.solve_gate(index))
		feedback.add_child(next)
	else:
		var retry := PalimKit.button("Try the lock again", "primary")
		retry.pressed.connect(func() -> void:
			_close_overlay()
			_open_gate(index))
		feedback.add_child(retry)


func _open_npc(character_id: String) -> void:
	var panel := _overlay_panel()
	var col: VBoxContainer = panel.get_meta("col")
	var character: Dictionary = Content.character(character_id)
	col.add_child(PalimKit.eyebrow("ON THE ROUTE", tint_color()))
	col.add_child(PalimKit.display(str(character.get("name", "Crew")), 28))
	var lines: Array = _level.mission.get("dialogue", [])
	var spoke: int = 0
	for raw in lines:
		var line: Dictionary = raw
		if str(line.get("who", "")) != character_id:
			continue
		col.add_child(_speaker_note(str(character.get("name", "")), str(line.get("line", ""))))
		spoke += 1
	if spoke == 0:
		var doc: Dictionary = character.get("lines", {})
		var open: Array = doc.get("open", [])
		if not open.is_empty():
			col.add_child(_speaker_note(str(character.get("name", "")), str(open[0])))
	var job: String = str(_level.mission.get("objective", ""))
	if not job.is_empty():
		col.add_child(PalimKit.txt("Tonight: " + job, 12, PalimKit.MUTED, 500))
	var close := PalimKit.button("Back to the route", "primary")
	close.pressed.connect(_close_overlay)
	col.add_child(close)


func _speaker_note(who: String, line: String) -> Control:
	var card := PalimKit.card(PalimKit.INK_3, 14, 16)
	var col := PalimKit.stack(4)
	col.add_child(PalimKit.eyebrow(who, tint_color()))
	col.add_child(PalimKit.txt(line, 14, PalimKit.PAPER, 460))
	card.add_child(col)
	return card


func _device_strip(style: String) -> Control:
	var card := PalimKit.card(Color(0.03, 0.04, 0.07, 0.9), 12, 14)
	var row := PalimKit.row(10)
	var glyphs: Array = {
		"ledger": ["\u00f7", "=", "\u03a3"],
		"gauge": ["\u26a1", "V", "A"],
		"specimen": ["\u2698", "\u25ce", "O\u2082"],
		"reagent": ["\u2697", "\u25c8", "pH"],
	}.get(style, ["\u25c6", "\u25c6", "\u25c6"])
	for i in glyphs.size():
		var cell := PalimKit.stack(2)
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var g := PalimKit.display(str(glyphs[i]), 22, tint_color(), 700)
		g.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cell.add_child(g)
		var bar := ColorRect.new()
		bar.color = Color(tint_color().r, tint_color().g, tint_color().b, 0.25 + 0.2 * float(i))
		bar.custom_minimum_size = Vector2(0, 3)
		cell.add_child(bar)
		row.add_child(cell)
	card.add_child(row)
	return card


func _gate_title(style: String) -> String:
	match style:
		"ledger":
			return "Balance the tally"
		"conversation":
			return "Say the right thing"
		"gauge":
			return "Read the instrument"
		"specimen":
			return "Name what you see"
		"reagent":
			return "Pick the right reagent"
		_:
			return "Work the lock"


func _gate_style() -> String:
	match str(Content.topic(topic_id).get("subject", "")):
		"physics":
			return "gauge"
		"chemistry":
			return "reagent"
		"biology":
			return "specimen"
		"english":
			return "conversation"
		_:
			return "ledger"


func _gate_label(index: int) -> String:
	match str(Content.topic(topic_id).get("subject", "")):
		"mathematics":
			return ["TALLY", "RATIO", "PROOF"][index % 3]
		"english":
			return ["HEARING", "MEANING", "TONE"][index % 3]
		"physics":
			return ["CURRENT", "FORCE", "WAVE"][index % 3]
		"biology":
			return ["SPECIMEN", "CELL", "SYSTEM"][index % 3]
		"chemistry":
			return ["MEASURE", "BOND", "SEPARATE"][index % 3]
		_:
			return "LOCK"


func _option_button(index: int, text: String, style: String) -> Button:
	var b := Button.new()
	var prefix: String = ["A", "B", "C", "D"][index] if index < 4 else str(index + 1)
	b.text = "  %s.  %s" % [prefix, text]
	b.custom_minimum_size = Vector2(0, 54)
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", PalimKit.ui_font(500))
	b.add_theme_font_size_override("font_size", 14)
	b.add_theme_color_override("font_color", PalimKit.PAPER)
	b.add_theme_color_override("font_hover_color", PalimKit.INK)
	b.add_theme_stylebox_override("normal", _pill(PalimKit.INK_3, PalimKit.INK_4))
	b.add_theme_stylebox_override("hover", _pill(tint_color(), tint_color()))
	b.add_theme_stylebox_override("pressed", _pill(tint_color().darkened(0.2), tint_color()))
	b.add_theme_stylebox_override("disabled", _pill(PalimKit.INK_3, PalimKit.INK_4))
	b.add_theme_color_override("font_disabled_color", PalimKit.MUTED)
	return b


func _pill(bg: Color, border: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(14)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 9
	sb.content_margin_bottom = 9
	return sb


# --------------------------------------------------------------------------
# Overlay and pause
# --------------------------------------------------------------------------

func _overlay_panel() -> PanelContainer:
	_close_overlay()
	_overlay = Control.new()
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_play_hud.add_child(_overlay)

	var dim := ColorRect.new()
	dim.color = Color(0.01, 0.02, 0.04, 0.72)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_overlay.add_child(dim)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 24)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.add_child(margin)

	var scroll := PalimKit.scroll()
	scroll.mouse_filter = Control.MOUSE_FILTER_PASS
	margin.add_child(scroll)

	var panel := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("0C101A")
	sb.set_corner_radius_all(22)
	sb.border_color = Color(tint_color().r, tint_color().g, tint_color().b, 0.35)
	sb.set_border_width_all(1)
	sb.content_margin_left = 18
	sb.content_margin_right = 18
	sb.content_margin_top = 18
	sb.content_margin_bottom = 18
	panel.add_theme_stylebox_override("panel", sb)
	panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	scroll.add_child(panel)

	var col := PalimKit.stack(10)
	panel.add_child(col)
	panel.set_meta("col", col)
	if _level != null and _level.runner != null:
		_level.runner.touch_axis = 0.0
		_level.runner.jump_held = false
	return panel


func _close_overlay() -> void:
	if _overlay != null and is_instance_valid(_overlay):
		_overlay.queue_free()
	_overlay = null


func _toggle_pause() -> void:
	if _finished:
		return
	_paused = not _paused
	if _level != null:
		_level.process_mode = Node.PROCESS_MODE_DISABLED if _paused else Node.PROCESS_MODE_INHERIT
	if not _paused:
		_close_overlay()
		return
	var panel := _overlay_panel()
	var col: VBoxContainer = panel.get_meta("col")
	col.add_child(PalimKit.eyebrow("PAUSED", tint_color()))
	col.add_child(PalimKit.display("Hold up.", 30))
	col.add_child(PalimKit.txt("The night can wait. Your progress on this run is kept.", 12, PalimKit.MUTED, 480))
	var resume := PalimKit.button("Keep moving", "primary")
	resume.pressed.connect(_toggle_pause)
	col.add_child(resume)
	var restart := PalimKit.button("Restart the run", "quiet")
	restart.pressed.connect(func() -> void:
		if app != null:
			var again: PalimScreen = load("res://scripts/ui/screens/play_screen.gd").new()
			again.topic_id = topic_id
			app.call("swap", again))
	col.add_child(restart)
	var leave := PalimKit.button("Back to the board", "ghost")
	leave.pressed.connect(func() -> void:
		if app != null:
			app.call("pop"))
	col.add_child(leave)


func handle_back() -> void:
	if _overlay != null:
		_close_overlay()
		return
	_toggle_pause()


# --------------------------------------------------------------------------
# Touch button
# --------------------------------------------------------------------------

class TouchButton extends Control:
	signal down
	signal up
	var glyph: String = "\u25b6"
	var tint: Color = PalimKit.LIME
	var caption: String = ""
	var held: bool = false

	func _init(text: String = "\u25b6", color: Color = PalimKit.LIME, label: String = "") -> void:
		glyph = text
		tint = color
		caption = label
		focus_mode = Control.FOCUS_NONE
		mouse_filter = Control.MOUSE_FILTER_STOP

	func _ready() -> void:
		resized.connect(queue_redraw)
		queue_redraw()

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventScreenTouch:
			if event.pressed:
				_press()
			else:
				_release()
			accept_event()
		elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				_press()
			else:
				_release()
			accept_event()

	func _press() -> void:
		if held:
			return
		held = true
		down.emit()
		queue_redraw()

	func _release() -> void:
		if not held:
			return
		held = false
		up.emit()
		queue_redraw()

	func _notification(what: int) -> void:
		if what == NOTIFICATION_VISIBILITY_CHANGED and not visible and held:
			_release()

	func _draw() -> void:
		var radius: float = minf(size.x, size.y) * 0.5
		var center: Vector2 = size * 0.5
		var bg := Color(0.05, 0.06, 0.10, 0.72 if not held else 0.9)
		draw_circle(center, radius, bg)
		draw_arc(center, radius - 1.5, 0, TAU, 36,
			Color(tint.r, tint.g, tint.b, 0.75 if held else 0.4), 2.4, true)
		if held:
			draw_circle(center, radius - 4.0, Color(tint.r, tint.g, tint.b, 0.18))
		var font: Font = PalimKit.ui_font(700)
		draw_string(font, Vector2(0, center.y + radius * 0.36 + 4.0), glyph,
			HORIZONTAL_ALIGNMENT_CENTER, size.x, int(radius * 0.9), tint.lightened(0.25))
		if not caption.is_empty():
			draw_string(PalimKit.ui_font(800), Vector2(0, size.y - 10.0), caption,
				HORIZONTAL_ALIGNMENT_CENTER, size.x, 9, Color(1, 1, 1, 0.65))
