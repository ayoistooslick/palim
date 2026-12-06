extends Control
## The player's own page: nickname, runner, level and XP, each world's progress,
## campaign records and the achievements the profile has actually earned.

signal back

var _body: VBoxContainer
var _name_edit: LineEdit


func _ready() -> void:
	theme = PalimKit.theme()
	set_anchors_preset(Control.PRESET_FULL_RECT)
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
	var scroll := PalimKit.scroll()
	margin.add_child(scroll)
	_body = PalimKit.stack(12)
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_body)
	_render()


func refresh() -> void:
	if _body != null:
		_render()


func _render() -> void:
	for child in _body.get_children():
		child.queue_free()
	var accent := Progress.accent()
	var character := PalimCharacters.get_character(Progress.character_id())

	var head := PalimKit.row(12)
	var back_button := PalimKit.icon_button("\u2190", "quiet")
	back_button.pressed.connect(func() -> void: back.emit())
	head.add_child(back_button)
	var titles := PalimKit.stack(0)
	titles.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	titles.add_child(PalimKit.eyebrow("LEARNER PROFILE", PalimKit.MUTED))
	titles.add_child(PalimKit.display(Progress.display_name(), 30))
	head.add_child(titles)
	head.add_child(PalimGameUI.pill(Progress.profile_id(), accent, false))
	_body.add_child(head)

	var top := PalimKit.row(12)
	var id_card := PalimGameUI.panel(Color("0C111B"), Color(accent.r, accent.g, accent.b, 0.4), 16, 22)
	id_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var id_col := PalimKit.stack(8)
	var avatar_row := PalimKit.row(12)
	var avatar := PalimAvatar.new()
	avatar.setup(Progress.character_id(), accent, Progress.outfit_id())
	avatar.custom_minimum_size = Vector2(86, 86)
	avatar_row.add_child(avatar)
	var who := PalimKit.stack(2)
	who.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	who.add_child(PalimKit.txt(str(character.get("name", "")), 14, PalimKit.PAPER, 700))
	who.add_child(PalimKit.txt(str(character.get("role", "")), 10, PalimKit.MUTED, 600))
	who.add_child(PalimKit.txt("LV %d  \u00b7  %d XP" % [Progress.level(), Progress.xp()], 10, accent, 700))
	avatar_row.add_child(who)
	id_col.add_child(avatar_row)
	id_col.add_child(PalimKit.meter(Progress.level_progress(), accent, 8))
	id_col.add_child(PalimKit.txt("%d of %d stages cleared \u00b7 %d day streak" % [
		Progress.cleared_stage_count(), PalimCampaign.total_stages(), Progress.streak_days()],
		10, PalimKit.MUTED, 550))

	var name_row := PalimKit.row(8)
	_name_edit = LineEdit.new()
	_name_edit.text = Progress.display_name()
	_name_edit.placeholder_text = "Nickname"
	_name_edit.max_length = 24
	_name_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_row.add_child(_name_edit)
	var save_name := PalimKit.small_button("SAVE NAME", "quiet")
	save_name.pressed.connect(func() -> void:
		Progress.set_display_name(_name_edit.text.strip_edges())
		refresh())
	name_row.add_child(save_name)
	id_col.add_child(name_row)
	id_col.add_child(PalimKit.txt(
		"Only this nickname is visible to other players. No phone number, no school, no real name.",
		9, PalimKit.MUTED, 500))
	id_card.add_child(id_col)
	top.add_child(id_card)

	var worlds := PalimGameUI.panel(Color(1, 1, 1, 0.04), Color(1, 1, 1, 0.08), 14, 20)
	worlds.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var wcol := PalimKit.stack(6)
	wcol.add_child(PalimKit.eyebrow("WORLD MASTERY", PalimKit.MUTED))
	for subject in PalimCampaign.SUBJECTS:
		var summary := PalimCampaign.summary(subject)
		var tint: Color = PalimKit.subject_color(subject)
		var row := PalimKit.row(8)
		var name := PalimKit.txt(str(PalimCampaign.NAMES.get(subject, subject)), 10, PalimKit.PAPER, 650)
		name.custom_minimum_size = Vector2(104, 0)
		row.add_child(name)
		var bar := PalimKit.meter(float(summary.get("cleared", 0)) / 5.0, tint, 6)
		bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(bar)
		var count := PalimKit.txt("%d/5" % int(summary.get("cleared", 0)), 9, PalimKit.MUTED, 700)
		count.autowrap_mode = TextServer.AUTOWRAP_OFF
		row.add_child(count)
		row.add_child(PalimGameUI.stars(int(summary.get("stars", 0))))
		wcol.add_child(row)
	worlds.add_child(wcol)
	top.add_child(worlds)
	_body.add_child(top)

	var bottom := PalimKit.row(12)
	bottom.add_child(_records(accent))
	bottom.add_child(_achievements(accent))
	_body.add_child(bottom)

	var sync := PalimKit.row(8)
	sync.add_child(PalimGameUI.pill("SAVED ON DEVICE", PalimKit.MINT))
	sync.add_child(PalimKit.txt(
		"Progress is written locally on every clear, so closing the app mid-run cannot lose a finished stage. "
		+ "The backend receives a copy when the line is up." if Net.is_online() else
		"Offline: progress is saved on this device and will sync when the line comes back.",
		9, PalimKit.MUTED, 500))
	_body.add_child(sync)


func _records(accent: Color) -> Control:
	var card := PalimGameUI.panel(Color(1, 1, 1, 0.04), Color(1, 1, 1, 0.08), 14, 20)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var col := PalimKit.stack(6)
	col.add_child(PalimKit.eyebrow("CAMPAIGN RECORD", PalimKit.MUTED))
	var shown := 0
	for stage_data in PalimCampaign.all_stages():
		var record := Progress.level_record(str(stage_data.get("id", "")))
		if not bool(record.get("cleared", false)):
			continue
		shown += 1
		if shown > 6:
			continue
		var row := PalimKit.row(8)
		var title := PalimKit.txt(str(stage_data.get("title", "")), 10, PalimKit.PAPER, 600)
		title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(title)
		row.add_child(PalimKit.txt(str(stage_data.get("place", "")), 9, PalimKit.MUTED, 500))
		row.add_child(PalimKit.txt(PalimKit.mmss(int(record.get("best_time", 0.0))), 9, accent, 700))
		row.add_child(PalimGameUI.stars(int(record.get("stars", 0))))
		col.add_child(row)
	if shown == 0:
		col.add_child(PalimKit.txt("No stages cleared yet. The first route is open.", 10, PalimKit.MUTED, 500))
	card.add_child(col)
	return card


func _achievements(accent: Color) -> Control:
	var card := PalimGameUI.panel(Color(1, 1, 1, 0.04), Color(1, 1, 1, 0.08), 14, 20)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var col := PalimKit.stack(6)
	col.add_child(PalimKit.eyebrow("EARNED", PalimKit.MUTED))
	var unlocked := Progress.unlocked_badges()
	var catalog := Content.badge_catalog()
	var shown := 0
	for badge in catalog:
		if not (str(badge.get("id", "")) in unlocked):
			continue
		shown += 1
		var row := PalimKit.row(8)
		row.add_child(PalimGameUI.pill("\u2605", accent))
		var info := PalimKit.stack(0)
		info.add_child(PalimKit.txt(str(badge.get("name", "")), 10, PalimKit.PAPER, 650))
		info.add_child(PalimKit.txt(str(badge.get("hint", badge.get("description", ""))), 9, PalimKit.MUTED, 500))
		row.add_child(info)
		col.add_child(row)
	if shown == 0:
		col.add_child(PalimKit.txt("Badges appear here as you keep what you learn.", 10, PalimKit.MUTED, 500))
	var count := PalimKit.txt("%d of %d badges" % [unlocked.size(), catalog.size()], 9, PalimKit.MUTED, 600)
	col.add_child(count)
	card.add_child(col)
	return card
