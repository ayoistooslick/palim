class_name Hub
extends Control
## The game's front door: a landscape world hub. Five worlds, one route to
## continue, the runners you can take with you, your profile and your settings.
## Everything on this screen is read from the saved profile; nothing is mocked.

const LevelSelect := preload("res://scripts/game/ui/level_select.gd")
const CharacterSelect := preload("res://scripts/game/ui/character_select.gd")
const ProfilePanel := preload("res://scripts/game/ui/profile_panel.gd")

static var open_subject: String = ""

const ROUTES: Dictionary = {
	"mathematics": "level_01_market",
	"physics": "level_02_ridge",
	"chemistry": "level_03_works",
	"biology": "level_04_creek",
	"english": "level_05_lane",
}

var _content: Control
var _chrome: Control
var _view: Control = null
var _scrim: Control = null


func _ready() -> void:
	theme = PalimKit.theme()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	Progress.changed.connect(_on_progress_changed)
	_build()
	if not open_subject.is_empty():
		var target := open_subject
		open_subject = ""
		_open_world(target)
	else:
		show_home()


func _build() -> void:
	var sky := PalimGameUI.style_sky(PalimCampaign.recommend().get("stage", {}).get("subject", "mathematics"))
	add_child(sky)

	var shade := ColorRect.new()
	shade.color = Color(0.03, 0.04, 0.07, 0.30)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 22)
	add_child(margin)

	var column := PalimKit.stack(14)
	margin.add_child(column)
	_chrome = _build_chrome()
	column.add_child(_chrome)

	_content = Control.new()
	_content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_child(_content)


func _build_chrome() -> Control:
	var row := PalimKit.row(14)
	var brand := PalimKit.stack(0)
	brand.add_child(PalimKit.display("PALIM", 34, PalimKit.PAPER, 720))
	var tag := PalimKit.txt("NOTHING LEARNED DISAPPEARS", 9, Progress.accent(), 700)
	tag.autowrap_mode = TextServer.AUTOWRAP_OFF
	brand.add_child(tag)
	row.add_child(brand)
	row.add_child(PalimKit.grow())

	var player := PalimGameUI.panel(Color(1, 1, 1, 0.05), Color(1, 1, 1, 0.10), 8, 18)
	var prow := PalimKit.row(10)
	var avatar := PalimAvatar.new()
	avatar.setup(Progress.character_id(), Progress.accent())
	avatar.custom_minimum_size = Vector2(40, 40)
	prow.add_child(avatar)
	var info := PalimKit.stack(1)
	info.add_child(PalimKit.txt(Progress.display_name(), 12, PalimKit.PAPER, 700))
	var meta := PalimKit.txt("LV %d  \u00b7  %d XP  \u00b7  %d/%d stages" % [
		Progress.level(), Progress.xp(), Progress.cleared_stage_count(), PalimCampaign.total_stages()],
		9, PalimKit.MUTED, 600)
	meta.autowrap_mode = TextServer.AUTOWRAP_OFF
	info.add_child(meta)
	prow.add_child(info)
	player.add_child(prow)
	row.add_child(player)

	row.add_child(_nav_button("RUNNERS", func() -> void: show_characters()))
	row.add_child(_nav_button("PROFILE", func() -> void: show_profile()))
	row.add_child(_nav_button("SETTINGS", func() -> void: _settings()))
	return row


func _nav_button(label: String, action: Callable) -> Button:
	var button := PalimKit.small_button(label, "quiet")
	button.custom_minimum_size = Vector2(118, 42)
	button.pressed.connect(action)
	return button


# --------------------------------------------------------------------------
# Views
# --------------------------------------------------------------------------

func _clear() -> void:
	if _view != null and is_instance_valid(_view):
		_view.queue_free()
	_view = null


func _show(view: Control) -> void:
	_clear()
	for child in _content.get_children():
		child.queue_free()
	_view = view
	view.set_anchors_preset(Control.PRESET_FULL_RECT)
	view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	if view.has_signal("back"):
		view.connect("back", show_home)
	if view.has_signal("play_stage"):
		view.connect("play_stage", play_stage)
	_content.add_child(view)


func show_home() -> void:
	_clear()
	for child in _content.get_children():
		child.queue_free()
	var scroll := PalimKit.scroll()
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	_content.add_child(scroll)
	var body := PalimKit.row(16)
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(body)

	var left := PalimKit.stack(12)
	left.custom_minimum_size = Vector2(420, 0)
	left.add_child(_continue_card())
	left.add_child(_run_stats())
	body.add_child(left)

	var worlds := PalimKit.stack(8)
	worlds.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var head := PalimKit.row(8)
	head.add_child(PalimKit.eyebrow("FIVE WORLDS", PalimKit.MUTED))
	head.add_child(PalimKit.grow())
	head.add_child(PalimKit.txt("Pick a world, pick a stage", 10, PalimKit.MUTED, 600))
	worlds.add_child(head)
	for subject in PalimCampaign.SUBJECTS:
		worlds.add_child(_world_row(subject))
	body.add_child(worlds)


func _continue_card() -> Control:
	var info := PalimCampaign.recommend()
	var stage: Dictionary = info.get("stage", {})
	var subject := str(stage.get("subject", "mathematics"))
	var tint: Color = PalimKit.subject_color(subject)
	var card := PalimGameUI.panel(Color("0D1320"), Color(tint.r, tint.g, tint.b, 0.45), 18, 26)
	card.custom_minimum_size = Vector2(420, 0)
	var col := PalimKit.stack(10)

	var art := PalimDistrictArt.new()
	art.setup(str(Content.district(subject).get("art", "market")), tint)
	art.custom_minimum_size = Vector2(0, 148)
	col.add_child(art)

	var tag := PalimKit.row(8)
	tag.add_child(PalimGameUI.pill("CONTINUE", tint))
	if not stage.is_empty():
		tag.add_child(PalimGameUI.pill("WORLD %d" % (int(stage.get("index", 0)) + 1), tint, false))
	col.add_child(tag)
	col.add_child(PalimKit.display(str(stage.get("title", "Choose a world")), 30))
	col.add_child(PalimKit.txt("%s \u00b7 %s" % [str(stage.get("place", "")), str(stage.get("city", ""))],
		12, PalimKit.MUTED, 600))
	col.add_child(PalimKit.txt(str(stage.get("note", "")), 12, PalimKit.PAPER, 460))
	var topic_row := PalimKit.row(8)
	topic_row.add_child(PalimKit.txt("WAEC \u00b7", 10, PalimKit.MUTED, 700))
	topic_row.add_child(PalimKit.txt(str(stage.get("topic_title", "")), 10, tint, 700))
	col.add_child(topic_row)

	var play := PalimKit.button("Play this stage", "primary")
	play.custom_minimum_size = Vector2(0, 54)
	play.pressed.connect(func() -> void: play_stage(str(stage.get("id", ""))))
	col.add_child(play)
	card.add_child(col)
	return card


func _run_stats() -> Control:
	var card := PalimGameUI.panel(Color(0.03, 0.04, 0.06, 0.78), Color(1, 1, 1, 0.10), 14, 20)
	var row := PalimKit.row(10)
	row.add_child(PalimKit.stat("STAGES", "%d/%d" % [Progress.cleared_stage_count(), PalimCampaign.total_stages()],
		Progress.accent()))
	row.add_child(PalimKit.stat("STREAK", "%d d" % Progress.streak_days()))
	row.add_child(PalimKit.stat("BADGES", "%d" % Progress.unlocked_badges().size()))
	card.add_child(row)
	return card


func _world_row(subject: String) -> Control:
	var summary := PalimCampaign.summary(subject)
	var tint: Color = PalimKit.subject_color(subject)
	var stage: Dictionary = summary.get("current", {})
	var unlocked_here: int = int(summary.get("cleared", 0)) + (0 if bool(summary.get("complete", false)) else 1)
	var row := PalimGameUI.panel(Color(0.03, 0.04, 0.06, 0.72), Color(tint.r, tint.g, tint.b, 0.42), 10, 18)
	var line := PalimKit.row(12)
	var tile := PalimGameUI.icon_tile(PalimKit.subject_glyph(subject), tint, Vector2(46, 46))
	line.add_child(tile)

	var info := PalimKit.stack(2)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var top := PalimKit.row(6)
	var subject_label := PalimKit.txt(str(PalimCampaign.NAMES.get(subject, subject)), 13, PalimKit.PAPER, 700)
	subject_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	subject_label.custom_minimum_size = Vector2(104, 0)
	top.add_child(subject_label)
	var where := PalimKit.txt(str(Content.district(subject).get("name", "")) + " \u00b7 " + str(
		PalimCampaign.WORLDS.get(subject, {}).get("city", "")), 9, PalimKit.MUTED, 600)
	where.autowrap_mode = TextServer.AUTOWRAP_OFF
	top.add_child(where)
	info.add_child(top)
	var status := "Level %d available" % (int(stage.get("number", 1)))
	if bool(summary.get("complete", false)):
		status = "World clear \u00b7 replay any stage"
	info.add_child(PalimKit.txt(status, 10, tint, 650))
	line.add_child(info)

	var meter_col := PalimKit.stack(3)
	meter_col.custom_minimum_size = Vector2(78, 0)
	meter_col.add_child(PalimKit.meter(float(summary.get("cleared", 0)) / 5.0, tint, 6))
	var count := PalimKit.txt("%d/5" % int(summary.get("cleared", 0)), 9, PalimKit.MUTED, 700)
	count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	meter_col.add_child(count)
	line.add_child(meter_col)
	line.add_child(PalimGameUI.stars(int(summary.get("stars", 0))))

	var open := PalimKit.small_button("STAGES", "quiet")
	open.custom_minimum_size = Vector2(92, 40)
	open.pressed.connect(func() -> void: _open_world(subject))
	line.add_child(open)
	row.add_child(line)
	return row


func _open_world(subject: String) -> void:
	var view := LevelSelect.new()
	view.subject_id = subject
	_show(view)


func show_characters() -> void:
	_show(CharacterSelect.new())


func show_profile() -> void:
	_show(ProfilePanel.new())


func play_stage(stage_id: String) -> void:
	var stage := PalimCampaign.stage_of(stage_id)
	if stage.is_empty():
		return
	Progress.set_last_stage(stage_id)
	PalimGameLevel.requested_level = _route_for(str(stage.get("subject", "")))
	PalimGameLevel.requested_topic = str(stage.get("topic", ""))
	PalimGameLevel.requested_stage = stage_id
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/game/level.tscn")


func _route_for(subject: String) -> String:
	return str(ROUTES.get(subject, "level_01_market"))


func _on_progress_changed() -> void:
	if _view == null:
		show_home()
	elif _view.has_method("refresh"):
		_view.call("refresh")


# --------------------------------------------------------------------------
# Settings
# --------------------------------------------------------------------------

func _settings() -> void:
	if _scrim != null:
		return
	_scrim = Control.new()
	_scrim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_scrim.theme = PalimKit.theme()
	add_child(_scrim)
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.05, 0.8)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_scrim.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_scrim.add_child(center)

	var card := PalimGameUI.panel(Color("121826"), Color(1, 1, 1, 0.14), 24, 24)
	card.custom_minimum_size = Vector2(520, 0)
	center.add_child(card)
	var col := PalimKit.stack(12)
	card.add_child(col)
	col.add_child(PalimKit.display("Settings", 28))
	col.add_child(PalimKit.txt("Saved on this device, synced when the line is up.", 11, PalimKit.MUTED, 500))

	var motion := CheckButton.new()
	motion.text = "Reduce motion"
	motion.button_pressed = bool(Progress.profile.get("settings", {}).get("reduce_motion", false))
	motion.toggled.connect(func(on: bool) -> void:
		Progress.profile["settings"]["reduce_motion"] = on
		Progress.save())
	col.add_child(motion)

	var reminder := CheckButton.new()
	reminder.text = "Recall reminders"
	reminder.button_pressed = bool(Progress.profile.get("settings", {}).get("reminder", true))
	reminder.toggled.connect(func(on: bool) -> void:
		Progress.profile["settings"]["reminder"] = on
		Progress.save())
	col.add_child(reminder)

	var net := PalimKit.row(8)
	net.add_child(PalimGameUI.pill("ONLINE" if Net.is_online() else "OFFLINE",
		PalimKit.MINT if Net.is_online() else PalimKit.MUTED))
	net.add_child(PalimKit.txt("Progress is written locally first; the backend is a copy, not the source.",
		10, PalimKit.MUTED, 500))
	col.add_child(net)

	var reset := PalimKit.small_button("Reset this profile", "quiet")
	reset.pressed.connect(func() -> void:
		Progress.reset()
		_close_scrim()
		show_home())
	col.add_child(reset)

	var close := PalimKit.button("Back to the hub", "primary")
	close.pressed.connect(_close_scrim)
	col.add_child(close)


func _close_scrim() -> void:
	if _scrim != null:
		_scrim.queue_free()
		_scrim = null
