extends PalimScreen
## The runner's own file: identity, fit, abilities, kit, crew and badges.

var _body: VBoxContainer
var _name_input: LineEdit


func build() -> void:
	var box := page("Runner file", "PALIM NIGHTLINE", true)
	_body = PalimKit.stack(16)
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_child(_body)
	Progress.changed.connect(_render)
	_render()


func _render() -> void:
	for child in _body.get_children():
		child.queue_free()
	_body.add_child(_identity())
	_body.add_child(_fit_card())
	_body.add_child(_abilities())
	_body.add_child(_kit())
	_body.add_child(_crew())
	_body.add_child(_badges())
	_body.add_child(_privacy())
	_body.add_child(_reset_card())


func _identity() -> Control:
	var card := PalimKit.glass(Progress.accent(), 18)
	var row := PalimKit.row(14)
	var avatar := PalimAvatar.new()
	avatar.setup("player", Progress.accent(), Progress.fit_id())
	avatar.custom_minimum_size = Vector2(108, 108)
	avatar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(avatar)
	var info := PalimKit.stack(5)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_child(PalimKit.eyebrow("RIDER", Progress.accent()))
	_name_input = LineEdit.new()
	_name_input.text = Progress.display_name()
	_name_input.max_length = 24
	_name_input.custom_minimum_size = Vector2(0, 46)
	_name_input.add_theme_font_size_override("font_size", 18)
	info.add_child(_name_input)
	info.add_child(PalimKit.txt(Progress.profile_id(), 10, PalimKit.MUTED, 500))
	var level_row := PalimKit.row(8)
	level_row.add_child(PalimKit.chip("LV %d" % Progress.level(), Progress.accent(), PalimKit.INK))
	level_row.add_child(PalimKit.txt("%d XP" % Progress.xp(), 11, PalimKit.MUTED, 600))
	info.add_child(level_row)
	info.add_child(PalimKit.meter(Progress.level_progress() * 100.0, Progress.accent(), 7))
	var save := PalimKit.small_button("Save name", "quiet")
	save.pressed.connect(func() -> void:
		Progress.set_display_name(_name_input.text)
		toast("Name saved"))
	info.add_child(save)
	row.add_child(info)
	card.add_child(row)
	return card


func _fit_card() -> Control:
	var card := PalimKit.card(PalimKit.INK_2, 18, 22)
	var col := PalimKit.stack(12)
	col.add_child(PalimKit.eyebrow("FIT & AURA", PalimKit.MUTED))
	var accents := PalimKit.row(8)
	for raw in Content.looks().get("accents", []):
		var accent: Dictionary = raw
		var id: String = str(accent.get("id", ""))
		var color := PalimKit.accent_color(id)
		var b := Button.new()
		b.custom_minimum_size = Vector2(0, 40)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.focus_mode = Control.FOCUS_NONE
		var sb := StyleBoxFlat.new()
		sb.bg_color = color if Progress.level() >= int(accent.get("level", 1)) else color.darkened(0.55)
		sb.set_corner_radius_all(99)
		if id == Progress.accent_name():
			sb.border_color = PalimKit.PAPER
			sb.set_border_width_all(2)
		b.add_theme_stylebox_override("normal", sb)
		b.add_theme_stylebox_override("hover", sb)
		b.add_theme_stylebox_override("pressed", sb)
		b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		b.tooltip_text = "%s \u00b7 level %d" % [accent.get("name", id), int(accent.get("level", 1))]
		b.pressed.connect(func() -> void:
			if Progress.set_accent(id):
				toast("Aura set to " + str(accent.get("name", id)))
			else:
				toast("Unlocks at level %d" % int(accent.get("level", 1)), "clay"))
		accents.add_child(b)
	col.add_child(accents)
	col.add_child(PalimKit.divider())
	for raw in Content.looks().get("fits", []):
		var fit: Dictionary = raw
		var id2: String = str(fit.get("id", ""))
		var unlocked: bool = Progress.level() >= int(fit.get("level", 1))
		var row := PalimKit.row(10)
		var dot := ColorRect.new()
		dot.color = Progress.accent() if unlocked else PalimKit.INK_4
		dot.custom_minimum_size = Vector2(6, 32)
		dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(dot)
		var info := PalimKit.stack(2)
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.add_child(PalimKit.txt(str(fit.get("name", "")), 13, PalimKit.PAPER if unlocked else PalimKit.MUTED, 650))
		info.add_child(PalimKit.txt(str(fit.get("note", "")), 10, PalimKit.MUTED, 450))
		row.add_child(info)
		if not unlocked:
			row.add_child(PalimKit.tag("LV %d" % int(fit.get("level", 1)), PalimKit.MUTED))
		elif id2 == Progress.fit_id():
			row.add_child(PalimKit.tag("wearing", Progress.accent()))
		else:
			var wear := PalimKit.small_button("Wear", "quiet")
			wear.pressed.connect(func() -> void:
				if Progress.set_fit(id2):
					toast("Fit changed")
			)
			row.add_child(wear)
		col.add_child(row)
	card.add_child(col)
	return card


func _abilities() -> Control:
	var card := PalimKit.card(PalimKit.INK_2, 18, 22)
	var col := PalimKit.stack(10)
	var head := PalimKit.row(8)
	head.add_child(PalimKit.eyebrow("ABILITIES", PalimKit.SKY))
	head.add_child(PalimKit.grow())
	head.add_child(PalimKit.txt("unlock by levelling", 9, PalimKit.MUTED, 500))
	col.add_child(head)
	for raw in Progress.skill_sheet():
		var skill: Dictionary = raw
		var unlocked: bool = bool(skill.get("unlocked", false))
		var row := PalimKit.row(10)
		var pip := ColorRect.new()
		pip.color = PalimKit.SKY if unlocked else PalimKit.INK_4
		pip.custom_minimum_size = Vector2(8, 8)
		pip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(pip)
		var info := PalimKit.stack(2)
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.add_child(PalimKit.txt(str(skill.get("name", "")), 13, PalimKit.PAPER if unlocked else PalimKit.MUTED, 650))
		info.add_child(PalimKit.txt(str(skill.get("note", "")), 10, PalimKit.MUTED, 450))
		row.add_child(info)
		row.add_child(PalimKit.tag("ready" if unlocked else "LV %d" % int(skill.get("level", 1)),
			PalimKit.SKY if unlocked else PalimKit.MUTED))
		col.add_child(row)
	card.add_child(col)
	return card


func _kit() -> Control:
	var card := PalimKit.card(PalimKit.INK_2, 18, 22)
	var col := PalimKit.stack(10)
	var head := PalimKit.row(8)
	head.add_child(PalimKit.eyebrow("KIT", PalimKit.MANGO))
	head.add_child(PalimKit.grow())
	head.add_child(PalimKit.txt("%d items" % Progress.inventory().size(), 9, PalimKit.MUTED, 500))
	col.add_child(head)
	var items: Array[String] = Progress.inventory()
	if items.is_empty():
		col.add_child(PalimKit.txt(
			"The kit starts empty. Every run pays an item: chalk, wire, seed packets, dye samples.",
			11, PalimKit.MUTED, 450))
	else:
		var wrap := HFlowContainer.new()
		wrap.add_theme_constant_override("h_separation", 6)
		wrap.add_theme_constant_override("v_separation", 6)
		for item in items:
			wrap.add_child(PalimKit.chip(item, PalimKit.INK_4, PalimKit.PAPER))
		col.add_child(wrap)
	card.add_child(col)
	return card


func _crew() -> Control:
	var card := PalimKit.card(PalimKit.INK_2, 14, 22)
	var col := PalimKit.stack(10)
	col.add_child(PalimKit.eyebrow("CREW BOND", PalimKit.VIOLET.lightened(0.3)))
	var row := PalimKit.row(6)
	for district in Content.districts():
		var crew_id: String = str(district.get("crew", ""))
		var tint: Color = PalimKit.subject_color(str(district.get("id", "")))
		var cell := PalimKit.stack(3)
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var avatar := PalimAvatar.new()
		avatar.setup(crew_id, tint)
		avatar.custom_minimum_size = Vector2(0, 54)
		cell.add_child(avatar)
		var name_label := PalimKit.txt(str(Content.character(crew_id).get("short", crew_id)), 9, PalimKit.PAPER, 700)
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cell.add_child(name_label)
		var bond := PalimKit.txt("%d" % Progress.bond(crew_id), 11, tint, 750)
		bond.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cell.add_child(bond)
		row.add_child(cell)
	col.add_child(row)
	card.add_child(col)
	return card


func _badges() -> Control:
	var card := PalimKit.card(PalimKit.INK_2, 18, 22)
	var col := PalimKit.stack(10)
	var head := PalimKit.row(8)
	head.add_child(PalimKit.eyebrow("BADGES", PalimKit.VIOLET.lightened(0.3)))
	head.add_child(PalimKit.grow())
	var unlocked: Array[String] = Progress.unlocked_badges()
	head.add_child(PalimKit.txt("%d/%d" % [unlocked.size(), Content.badge_catalog().size()], 10, PalimKit.MUTED, 600))
	col.add_child(head)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	for raw in Content.badge_catalog():
		var badge: Dictionary = raw
		var earned: bool = unlocked.has(str(badge.get("id", "")))
		var tile := PalimKit.card(Color(Progress.accent().r, Progress.accent().g, Progress.accent().b, 0.12) if earned else PalimKit.INK_3, 10, 12)
		var tile_col := PalimKit.stack(2)
		tile_col.add_child(PalimKit.txt(str(badge.get("name", "")), 12, PalimKit.PAPER if earned else PalimKit.MUTED, 650))
		tile_col.add_child(PalimKit.txt(str(badge.get("note", "")), 9, PalimKit.MUTED, 450))
		tile.add_child(tile_col)
		grid.add_child(tile)
	col.add_child(grid)
	card.add_child(col)
	return card


func _privacy() -> Control:
	var card := PalimKit.card(PalimKit.INK_2, 16, 18)
	var col := PalimKit.stack(5)
	col.add_child(PalimKit.eyebrow("PRIVACY", PalimKit.MUTED))
	col.add_child(PalimKit.txt(
		"One profile file on this device. Rooms use an anonymous Supabase session with no email. Every table is protected by row level security. No public chat, no DMs, no ads, no gambling.",
		11, PalimKit.MUTED, 450))
	card.add_child(col)
	return card


func _reset_card() -> Control:
	var card := PalimKit.card_outlined(PalimKit.CLAY.darkened(0.25), 16)
	var col := PalimKit.stack(6)
	col.add_child(PalimKit.eyebrow("START AGAIN", PalimKit.CLAY))
	col.add_child(PalimKit.txt("Erases mastery, streak, recall schedule, kit and badges on this device.",
		11, PalimKit.MUTED, 450))
	var reset := PalimKit.button("Erase this profile", "outline")
	reset.pressed.connect(_confirm_reset)
	col.add_child(reset)
	card.add_child(col)
	return card


func _confirm_reset() -> void:
	var dialog := ConfirmationDialog.new()
	dialog.dialog_text = "Erase all local PALIM progress? This cannot be undone."
	dialog.title = "Erase profile"
	dialog.confirmed.connect(func() -> void:
		Progress.reset()
		toast("Profile erased. A new pseudonym was created.")
		if app != null and app.has_method("go_home"):
			app.call("go_home")
		else:
			back())
	add_child(dialog)
	dialog.popup_centered()
