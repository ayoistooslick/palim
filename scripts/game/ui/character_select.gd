extends Control
## The roster: real game sprites, real animation, real unlock rules. Selecting a
## runner saves immediately; every runner moves with identical physics.

signal back

var _selected: String = "adaeze"
var _preview: AnimatedSprite2D = null
var _preview_holder: Control = null
var _info: VBoxContainer = null
var _roster: VBoxContainer = null


func _ready() -> void:
	theme = PalimKit.theme()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_selected = Progress.character_id()
	_build()


func _build() -> void:
	for child in get_children():
		child.queue_free()
	var scrim := ColorRect.new()
	scrim.color = Color(0.02, 0.03, 0.05, 0.55)
	scrim.set_anchors_preset(Control.PRESET_FULL_RECT)
	scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(scrim)
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 10)
	add_child(margin)
	var body := PalimKit.row(14)
	margin.add_child(body)

	var tint := PalimCharacters.tint(_selected)
	var stage := PalimGameUI.panel(Color("0A0F18"), Color(tint.r, tint.g, tint.b, 0.4), 14, 24)
	stage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stage.size_flags_stretch_ratio = 1.35
	var col := PalimKit.stack(8)
	stage.add_child(col)

	var head := PalimKit.row(8)
	var back_button := PalimKit.icon_button("\u2190", "quiet")
	back_button.pressed.connect(func() -> void: back.emit())
	head.add_child(back_button)
	head.add_child(PalimKit.eyebrow("THE ROSTER", PalimKit.MUTED))
	head.add_child(PalimKit.grow())
	head.add_child(PalimKit.txt("Same physics for everybody", 9, PalimKit.MUTED, 600))
	col.add_child(head)

	_preview_holder = Control.new()
	_preview_holder.custom_minimum_size = Vector2(0, 268)
	_preview_holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_preview_holder.clip_contents = false
	col.add_child(_preview_holder)

	_info = PalimKit.stack(4)
	col.add_child(_info)

	body.add_child(stage)
	stage.size_flags_vertical = Control.SIZE_EXPAND_FILL

	_roster = PalimKit.stack(4)
	var roster_card := PalimGameUI.panel(Color(1, 1, 1, 0.04), Color(1, 1, 1, 0.08), 12, 20)
	roster_card.custom_minimum_size = Vector2(360, 0)
	roster_card.add_child(_roster)
	body.add_child(roster_card)

	_render()


func _render() -> void:
	if _preview_holder == null:
		return
	for child in _preview_holder.get_children():
		child.queue_free()
	for child in _info.get_children():
		child.queue_free()
	for child in _roster.get_children():
		child.queue_free()

	var character := PalimCharacters.get_character(_selected)
	var tint := PalimCharacters.tint(_selected)
	var accent := PalimCharacters.accent(_selected)

	var sky := PalimGameUI.style_sky(_subject_for(_selected))
	sky.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_preview_holder.add_child(sky)

	var glow := ColorRect.new()
	glow.color = Color(accent.r, accent.g, accent.b, 0.10)
	glow.set_anchors_preset(Control.PRESET_FULL_RECT)
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_preview_holder.add_child(glow)

	_preview = AnimatedSprite2D.new()
	_preview.sprite_frames = PalimAtlas.hero_frames()
	_preview.scale = Vector2(3.4, 3.4)
	_preview_holder.add_child(_preview)
	_place_preview()
	_preview_holder.resized.connect(_place_preview)
	var names := _preview.sprite_frames.get_animation_names()
	_preview.play("run" if "run" in names else names[0])
	_preview.modulate = Color(
		lerpf(1.0, tint.r * 2.2, 0.45),
		lerpf(1.0, tint.g * 2.2, 0.45),
		lerpf(1.0, tint.b * 2.2, 0.45))

	var floor_line := ColorRect.new()
	floor_line.color = Color(0, 0, 0, 0.30)
	floor_line.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	floor_line.offset_top = -34
	floor_line.offset_bottom = -18
	floor_line.offset_left = 40
	floor_line.offset_right = -40
	floor_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_preview_holder.add_child(floor_line)

	_info.add_child(PalimKit.display(str(character.get("name", "")), 30))
	var meta := PalimKit.row(8)
	meta.add_child(PalimGameUI.pill(str(character.get("role", "")), accent))
	meta.add_child(PalimKit.txt(str(character.get("tag", "")), 11, PalimKit.MUTED, 600))
	_info.add_child(meta)
	for line in character.get("lines", []):
		_info.add_child(PalimKit.txt("\u201c%s\u201d" % str(line), 12, PalimKit.PAPER, 470))

	var outfits := PalimKit.row(8)
	outfits.add_child(PalimKit.txt("FIT", 9, PalimKit.MUTED, 700))
	for fit in ["jacket", "hoodie", "kanzu"]:
		var chosen: bool = Progress.outfit_id() == fit
		var chip := PalimKit.small_button(fit.to_upper(), "quiet")
		chip.custom_minimum_size = Vector2(84, 34)
		chip.modulate = Color(1, 1, 1, 1.0) if chosen else Color(1, 1, 1, 0.55)
		chip.pressed.connect(func() -> void:
			Progress.set_outfit(fit)
			_render())
		outfits.add_child(chip)
	_info.add_child(outfits)

	var take := PalimKit.button("Take this runner" if _selected != Progress.character_id() else "Currently riding",
		"primary")
	take.custom_minimum_size = Vector2(0, 48)
	take.disabled = _selected == Progress.character_id()
	take.pressed.connect(func() -> void:
		if Progress.set_character(_selected):
			_render())
	_info.add_child(take)

	_roster.add_child(PalimKit.eyebrow("RUNNERS", PalimKit.MUTED))
	var cleared := Progress.cleared_stage_count()
	for entry in PalimCharacters.all():
		_roster.add_child(_roster_row(entry, cleared))


func _place_preview() -> void:
	if _preview == null or _preview_holder == null:
		return
	_preview.position = Vector2(_preview_holder.size.x * 0.5, _preview_holder.size.y - 168.0)


func _subject_for_character(id: String) -> String:
	for district in Content.districts():
		if str(district.get("crew", "")) == id:
			return str(district.get("id", "mathematics"))
	return "mathematics"


func _subject_for(id: String) -> String:
	return _subject_for_character(id)


func _roster_row(entry: Dictionary, cleared: int) -> Control:
	var id := str(entry.get("id", ""))
	var unlocked := PalimCharacters.unlocked(id, cleared)
	var selected := id == _selected
	var tint := PalimCharacters.accent(id)
	var row := PalimKit.row(10)
	var button := Button.new()
	button.flat = true
	button.focus_mode = Control.FOCUS_ALL
	button.custom_minimum_size = Vector2(0, 54)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.disabled = not unlocked
	var inner := PalimKit.row(10)
	inner.set_anchors_preset(Control.PRESET_FULL_RECT)
	inner.offset_left = 8
	inner.offset_right = -8
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var avatar := PalimAvatar.new()
	avatar.setup(id, tint, Progress.outfit_id())
	avatar.custom_minimum_size = Vector2(42, 42)
	avatar.modulate = Color(1, 1, 1, 1.0) if unlocked else Color(1, 1, 1, 0.35)
	inner.add_child(avatar)
	var info := PalimKit.stack(0)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_child(PalimKit.txt(str(entry.get("name", "")), 12,
		PalimKit.PAPER if unlocked else Color(1, 1, 1, 0.4), 700))
	info.add_child(PalimKit.txt(str(entry.get("role", "")) if unlocked else PalimCharacters.unlock_label(id),
		9, PalimKit.MUTED, 500))
	inner.add_child(info)
	if selected:
		inner.add_child(PalimKit.txt("\u2713", 16, tint, 800))
	button.add_child(inner)
	button.pressed.connect(func() -> void:
		_selected = id
		_render())
	if selected:
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(tint.r, tint.g, tint.b, 0.12)
		sb.border_color = Color(tint.r, tint.g, tint.b, 0.55)
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(14)
		button.add_theme_stylebox_override("normal", sb)
		button.add_theme_stylebox_override("hover", sb)
	row.add_child(button)
	return row
