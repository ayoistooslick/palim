extends PalimScreen
## The learner's own record. Everything here is stored on the device.

var _body: VBoxContainer
var _name_input: LineEdit


func build() -> void:
	page("Profile", "YOUR RECORD", true)
	_body = PalimKit.stack(18)
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_child(_body)
	Progress.changed.connect(_render)
	_render()


func _render() -> void:
	for child in _body.get_children():
		child.queue_free()
	_body.add_child(_identity_card())
	_body.add_child(_stats_card())
	_body.add_child(_badges_card())
	_body.add_child(_privacy_card())
	_body.add_child(_reset_card())


func _identity_card() -> Control:
	var card := PalimKit.card(PalimKit.INK_2, 20, 22)
	var col := PalimKit.stack(10)
	col.add_child(PalimKit.eyebrow("PSEUDONYM", PalimKit.LIME))
	col.add_child(PalimKit.txt(Progress.profile_id(), 13, PalimKit.MUTED, 500))
	_name_input = LineEdit.new()
	_name_input.text = Progress.display_name()
	_name_input.max_length = 24
	_name_input.custom_minimum_size = Vector2(0, 52)
	col.add_child(_name_input)
	var save := PalimKit.button("Save name", "primary")
	save.pressed.connect(func() -> void:
		Progress.set_display_name(_name_input.text)
		toast("Name saved"))
	col.add_child(save)
	col.add_child(PalimKit.txt(
		"Your name is a display label only. There is no email, phone number or location anywhere in this profile.",
		12, PalimKit.MUTED, 450))
	card.add_child(col)
	return card


func _stats_card() -> Control:
	var card := PalimKit.card(PalimKit.INK_2, 20, 22)
	var col := PalimKit.stack(12)
	var top := PalimKit.row(14)
	var level_col := PalimKit.stack(2)
	level_col.add_child(PalimKit.txt("LEVEL", 11, PalimKit.MUTED, 700))
	level_col.add_child(PalimKit.display(str(Progress.level()), 38, PalimKit.LIME))
	top.add_child(level_col)
	var xp_col := PalimKit.stack(6)
	xp_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	xp_col.add_child(PalimKit.txt("%d XP" % Progress.xp(), 13, PalimKit.PAPER, 600))
	xp_col.add_child(PalimKit.meter(Progress.level_progress() * 100.0, PalimKit.LIME, 8))
	xp_col.add_child(PalimKit.txt("Next level at %d XP" % (int(pow(float(Progress.level()), 2.0) * 120.0)), 11, PalimKit.MUTED, 450))
	top.add_child(xp_col)
	col.add_child(top)
	col.add_child(PalimKit.divider())

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	var stats: Array = [
		["Episodes kept", str(Progress.completed_episodes())],
		["Day streak", str(Progress.streak_days())],
		["Best streak", str(Progress.best_streak())],
		["Average mastery", "%d%%" % Progress.retention()],
		["Recall due", str(Progress.due_count())],
		["Co-op rounds", str(int(Progress.profile.get("coop", {}).get("rounds", 0)))],
	]
	for stat in stats:
		var tile := PalimKit.card(PalimKit.INK_3, 14, 14)
		var tile_col := PalimKit.stack(2)
		tile_col.add_child(PalimKit.txt(str(stat[0]).to_upper(), 10, PalimKit.MUTED, 700))
		tile_col.add_child(PalimKit.display(str(stat[1]), 24, PalimKit.PAPER))
		tile.add_child(tile_col)
		grid.add_child(tile)
	col.add_child(grid)
	card.add_child(col)
	return card


func _badges_card() -> Control:
	var card := PalimKit.card(PalimKit.INK_2, 20, 22)
	var col := PalimKit.stack(12)
	var head := PalimKit.row(10)
	head.add_child(PalimKit.eyebrow("BADGES", PalimKit.VIOLET.lightened(0.35)))
	head.add_child(PalimKit.grow())
	var unlocked: Array[String] = Progress.unlocked_badges()
	head.add_child(PalimKit.txt("%d unlocked" % unlocked.size(), 11, PalimKit.MUTED, 500))
	col.add_child(head)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	for raw in Content.badge_catalog():
		var badge: Dictionary = raw
		var badge_id: String = str(badge.get("id", ""))
		var earned: bool = unlocked.has(badge_id)
		var tile := PalimKit.card(PalimKit.LIME.darkened(0.55) if earned else PalimKit.INK_3, 12, 14)
		var tile_col := PalimKit.stack(3)
		tile_col.add_child(PalimKit.txt(str(badge.get("name", "")), 13, PalimKit.PAPER if earned else PalimKit.MUTED, 650))
		tile_col.add_child(PalimKit.txt(str(badge.get("note", "")), 10, PalimKit.MUTED, 450))
		tile.add_child(tile_col)
		grid.add_child(tile)
	col.add_child(grid)
	card.add_child(col)
	return card


func _privacy_card() -> Control:
	var card := PalimKit.card(PalimKit.INK_2, 20, 20)
	var col := PalimKit.stack(8)
	col.add_child(PalimKit.eyebrow("PRIVACY", PalimKit.MUTED))
	col.add_child(PalimKit.txt(
		"PALIM stores one profile file on this device. Rooms use an anonymous Supabase session with no email, and every table is protected by row level security. There is no public chat, no direct messages, no advertising and no gambling mechanic.",
		13, PalimKit.MUTED, 450))
	card.add_child(col)
	return card


func _reset_card() -> Control:
	var card := PalimKit.card_outlined(PalimKit.CLAY.darkened(0.2), 20)
	var col := PalimKit.stack(8)
	col.add_child(PalimKit.eyebrow("START AGAIN", PalimKit.CLAY))
	col.add_child(PalimKit.txt(
		"This erases the local profile: mastery, streak, recall schedule and badges.",
		13, PalimKit.MUTED, 450))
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
