class_name PalimTitleScreen
extends Control
## The game's front door. It opens into a route, not into a dashboard.

var _sprite: AnimatedSprite2D
var _art: Control
var _help: Control


func _ready() -> void:
	if _qa_launch():
		return
	theme = PalimKit.theme()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_sky()
	_build_menu()
	_build_art()
	resized.connect(_place_art)
	_place_art()


## A build-and-look hook for QA: ?level=level_03_works&auto=1 opens a district
## directly. It does nothing in an exported game without those parameters.
func _qa_launch() -> bool:
	if not OS.has_feature("web"):
		return false
	var hub: Variant = JavaScriptBridge.eval(
		"new URLSearchParams(location.search).get('hub')", true)
	if typeof(hub) == TYPE_STRING and str(hub) == "1":
		get_tree().change_scene_to_file.call_deferred("res://scenes/game/hub.tscn")
		return true
	var requested: Variant = JavaScriptBridge.eval(
		"new URLSearchParams(location.search).get('level')", true)
	if typeof(requested) != TYPE_STRING or str(requested).is_empty():
		return false
	PalimGameLevel.requested_level = str(requested)
	PalimGameLevel.requested_topic = ""
	PalimGameLevel.requested_stage = ""
	var auto: Variant = JavaScriptBridge.eval(
		"new URLSearchParams(location.search).get('auto')", true)
	if typeof(auto) == TYPE_STRING and str(auto) == "1":
		get_tree().change_scene_to_file.call_deferred("res://scenes/game/level.tscn")
		return true
	return false


func _build_sky() -> void:
	add_child(PalimGameUI.style_sky("mathematics"))

	var clouds := TextureRect.new()
	clouds.texture = load("res://assets/palim/bg/mathematics_clouds.png")
	clouds.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	clouds.stretch_mode = TextureRect.STRETCH_TILE
	clouds.set_anchors_preset(Control.PRESET_TOP_WIDE)
	clouds.offset_bottom = 240
	clouds.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(clouds)

	_add_band("mathematics_far", 0.72, 0.8)
	_add_band("mathematics_mid", 0.68, 0.92)
	_add_band("mathematics_near", 0.86, 0.7)


func _add_band(file: String, scale: float, alpha: float) -> void:
	var texture: Texture2D = load("res://assets/palim/bg/%s.png" % file)
	var band := TextureRect.new()
	band.texture = texture
	band.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	band.stretch_mode = TextureRect.STRETCH_TILE
	band.custom_minimum_size = Vector2(0, float(texture.get_height()) * scale)
	band.modulate = Color(1, 1, 1, alpha)
	band.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	band.offset_top = -float(texture.get_height()) * scale
	band.offset_bottom = 0
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(band)


func _build_art() -> void:
	_art = Control.new()
	_art.set_anchors_preset(Control.PRESET_FULL_RECT)
	_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_art)

	_sprite = AnimatedSprite2D.new()
	_sprite.sprite_frames = PalimAtlas.hero_frames()
	if _sprite.sprite_frames.has_animation("victory"):
		_sprite.play("victory")
	_sprite.scale = Vector2(2.7, 2.7)
	_art.add_child(_sprite)

	var coin := PalimActors.sprite("tiles", "coin_gold", 86.0)
	coin.position = Vector2(-40, -150)
	_art.add_child(coin)
	var bob := create_tween().set_loops()
	bob.tween_property(coin, "position:y", -170.0, 0.9).set_trans(Tween.TRANS_SINE)
	bob.tween_property(coin, "position:y", -150.0, 0.9).set_trans(Tween.TRANS_SINE)

	var gem := PalimActors.sprite("tiles", "gem_blue", 74.0)
	gem.position = Vector2(120, -70)
	_art.add_child(gem)
	var spin := create_tween().set_loops()
	spin.tween_property(gem, "rotation", 0.3, 1.2).set_trans(Tween.TRANS_SINE)
	spin.tween_property(gem, "rotation", -0.3, 1.2).set_trans(Tween.TRANS_SINE)


func _place_art() -> void:
	if _sprite == null or _art == null:
		return
	_art.position = Vector2.ZERO
	_sprite.position = Vector2(size.x * 0.78, size.y * 0.7)


func _build_menu() -> void:
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 84)
	margin.add_theme_constant_override("margin_right", 84)
	margin.add_theme_constant_override("margin_top", 56)
	margin.add_theme_constant_override("margin_bottom", 48)
	add_child(margin)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	column.custom_minimum_size = Vector2(660, 0)
	column.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	margin.add_child(column)

	var title := PalimKit.display("PALIM", 96, PalimKit.INK, 700)
	title.add_theme_color_override("font_outline_color", Color(1, 1, 1, 0.7))
	title.add_theme_constant_override("outline_size", 0)
	column.add_child(title)
	column.add_child(PalimKit.txt("NOTHING LEARNED DISAPPEARS.", 15, Color("2b3a2a"), 700))
	column.add_child(PalimKit.spacer(10))

	var level: Dictionary = PalimLevels.get_level(PalimGameLevel.requested_level)
	if level.is_empty():
		level = PalimLevels.level_number(1)
	var topic: Dictionary = Content.topic(str(level.get("topic", "")))
	var subject: Dictionary = Content.subject(str(level.get("district", "")))

	var card := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.06, 0.08, 0.12, 0.92)
	style.set_corner_radius_all(24)
	style.set_border_width_all(2)
	style.border_color = Color(1, 1, 1, 0.12)
	style.content_margin_left = 24
	style.content_margin_right = 24
	style.content_margin_top = 20
	style.content_margin_bottom = 20
	card.add_theme_stylebox_override("panel", style)
	column.add_child(card)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	card.add_child(box)

	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 10)
	head.add_child(PalimKit.chip("ROUTE %02d" % int(level.get("number", 1)), PalimKit.LIME, PalimKit.INK))
	head.add_child(PalimKit.chip(str(subject.get("name", "Subject")), PalimKit.VIOLET.lightened(0.3), PalimKit.PAPER))
	head.add_child(PalimKit.grow())
	var record: Dictionary = Progress.level_record(str(level.get("id", "")))
	if bool(record.get("cleared", false)):
		head.add_child(PalimKit.chip("CLEARED \u00b7 " + PalimKit.mmss(int(record.get("best_time", 0))), PalimKit.INK_3, PalimKit.LIME))
	box.add_child(head)

	box.add_child(PalimKit.display(str(level.get("title", "PALIM")), 34, PalimKit.PAPER, 620))
	box.add_child(PalimKit.txt("%s \u00b7 %s" % [str(level.get("place", "")), str(topic.get("title", ""))], 15, PalimKit.MUTED, 500))

	var play := PalimKit.button("PLAY", "primary")
	play.custom_minimum_size = Vector2(0, 68)
	play.add_theme_font_size_override("font_size", 24)
	play.pressed.connect(func() -> void:
		PalimSfx.play(self, "select", -8.0)
		get_tree().change_scene_to_file("res://scenes/game/hub.tscn"))
	box.add_child(play)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	var help := PalimKit.small_button("How to play", "quiet")
	help.pressed.connect(_toggle_help)
	row.add_child(help)
	var hub := PalimKit.small_button("Study dashboard", "quiet")
	hub.pressed.connect(func() -> void: get_tree().change_scene_to_file("res://scenes/main.tscn"))
	row.add_child(hub)
	box.add_child(row)

	column.add_child(PalimKit.spacer(4))
	var blurb := PalimKit.card(Color(1, 1, 1, 0.16), 14, 16)
	var blurb_box := VBoxContainer.new()
	blurb_box.add_theme_constant_override("separation", 4)
	blurb_box.add_child(PalimKit.txt("Run, jump and roll through Ọjà-Ìlé. Two knowledge gates block the route: answer the WAEC question at each one and the door opens.", 13, Color("16241a"), 520))
	blurb.add_child(blurb_box)
	column.add_child(blurb)


func _unhandled_input(event: InputEvent) -> void:
	if _help != null:
		return
	var pressed: bool = event.is_action_pressed("ui_accept")
	if event is InputEventKey and (event as InputEventKey).pressed:
		var key: int = (event as InputEventKey).physical_keycode
		pressed = pressed or key == KEY_ENTER or key == KEY_SPACE or key == KEY_KP_ENTER
	if pressed:
		get_viewport().set_input_as_handled()
		get_tree().change_scene_to_file("res://scenes/game/hub.tscn")


func _start(level_id: String) -> void:
	PalimGameLevel.requested_level = level_id
	PalimGameLevel.requested_stage = ""
	PalimSfx.play(self, "select", -8.0)
	get_tree().change_scene_to_file("res://scenes/game/level.tscn")


func _toggle_help() -> void:
	if _help != null:
		_help.queue_free()
		_help = null
		return
	_help = Control.new()
	_help.set_anchors_preset(Control.PRESET_FULL_RECT)
	_help.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_help)

	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.04, 0.07, 0.72)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_help.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_help.add_child(center)

	var card := PalimKit.card(PalimKit.INK_2, 26, 24)
	card.custom_minimum_size = Vector2(620, 0)
	center.add_child(card)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	card.add_child(box)

	box.add_child(PalimKit.eyebrow("HOW TO PLAY", PalimKit.LIME))
	box.add_child(PalimKit.display("A route, not a quiz", 30))
	for line in [
		"Left pad and JUMP on the right. ROLL under a fall to keep your speed.",
		"Hold left or right to build momentum. Running down a slope is faster than starting on flat ground.",
		"Walk into a WAEC terminal and press READ. Read the field note, then answer the exam question: a correct answer opens the door.",
		"Torches are checkpoints. They refill your hearts and are where you come back if you fall.",
		"Coins are coins. Blue shards are worth three and usually sit on the harder upper lines.",
	]:
		box.add_child(PalimKit.txt("\u2022  " + line, 14, PalimKit.PAPER, 470))

	var close := PalimKit.button("Got it", "primary")
	close.pressed.connect(_toggle_help)
	box.add_child(close)
