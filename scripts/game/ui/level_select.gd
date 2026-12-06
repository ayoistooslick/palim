extends Control
## A world map for one subject: five authored stages on one road, with the
## completed, current and locked states read from the saved profile.

signal back
signal play_stage(stage_id: String)

var subject_id: String = "mathematics"

var _detail: VBoxContainer
var _map_holder: VBoxContainer
var _selected: String = ""


func _ready() -> void:
	theme = PalimKit.theme()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	if subject_id.is_empty():
		subject_id = PalimCampaign.SUBJECTS[0]
	var current := PalimCampaign.current_stage(subject_id)
	_selected = str(current.get("id", ""))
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
	var body := PalimKit.stack(12)
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(body)

	var tint: Color = PalimKit.subject_color(subject_id)
	var world: Dictionary = PalimCampaign.WORLDS.get(subject_id, {})
	var summary := PalimCampaign.summary(subject_id)

	var head := PalimKit.row(12)
	var back_button := PalimKit.icon_button("\u2190", "quiet")
	back_button.tooltip_text = "Back to the hub"
	back_button.pressed.connect(func() -> void: back.emit())
	head.add_child(back_button)
	var titles := PalimKit.stack(0)
	titles.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	titles.add_child(PalimKit.eyebrow("%s \u00b7 %s" % [str(world.get("world", "")), str(world.get("city", ""))], tint))
	titles.add_child(PalimKit.display(str(PalimCampaign.NAMES.get(subject_id, subject_id)), 30))
	head.add_child(titles)
	head.add_child(PalimGameUI.stars(int(summary.get("stars", 0))))
	var cleared := PalimKit.txt("%d/5 cleared" % int(summary.get("cleared", 0)), 11, PalimKit.MUTED, 700)
	cleared.autowrap_mode = TextServer.AUTOWRAP_OFF
	head.add_child(cleared)
	body.add_child(head)

	_map_holder = PalimKit.stack(0)
	body.add_child(_map_holder)
	_detail = PalimKit.stack(10)
	body.add_child(_detail)
	_render()


func _render() -> void:
	for holder in [_map_holder, _detail]:
		if holder == null:
			continue
		for child in holder.get_children():
			child.queue_free()
	var tint: Color = PalimKit.subject_color(subject_id)
	var stages := PalimCampaign.stages(subject_id)
	var states: Array[Dictionary] = []
	for stage_data in stages:
		states.append(PalimCampaign.state(stage_data))

	var map_card := PalimGameUI.panel(Color("0C111B"), Color(tint.r, tint.g, tint.b, 0.32), 12, 22)
	var map := PalimGameUI.RouteMap.new()
	map.setup(stages, states, tint)
	map.custom_minimum_size = Vector2(0, 286)
	map.stage_chosen.connect(_select)
	map_card.add_child(map)
	_map_holder.add_child(map_card)

	_detail.add_child(_stage_card(PalimCampaign.state_of(_selected), tint))

	var list := PalimGameUI.panel(Color(1, 1, 1, 0.04), Color(1, 1, 1, 0.08), 10, 18)
	var rows := PalimKit.stack(4)
	for stage_data in stages:
		rows.add_child(_stage_row(stage_data, tint))
	list.add_child(rows)
	_detail.add_child(list)


func _select(stage_id: String) -> void:
	_selected = stage_id
	_render()


func _stage_card(info: Dictionary, tint: Color) -> Control:
	var stage: Dictionary = info.get("stage", {})
	if stage.is_empty():
		return PalimKit.spacer(1)
	var card := PalimGameUI.panel(Color("0C111B"), Color(tint.r, tint.g, tint.b, 0.5), 16, 22)
	var row := PalimKit.row(16)
	var left := PalimKit.stack(4)
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var tags := PalimKit.row(6)
	tags.add_child(PalimGameUI.pill("STAGE %d" % int(stage.get("number", 1)), tint))
	if bool(stage.get("boss", false)):
		tags.add_child(PalimGameUI.pill("ASSESSMENT", PalimKit.MANGO))
	if bool(info.get("cleared", false)):
		tags.add_child(PalimGameUI.pill("CLEARED", PalimKit.MINT))
	left.add_child(tags)
	left.add_child(PalimKit.display(str(stage.get("title", "")), 26))
	left.add_child(PalimKit.txt("%s \u00b7 %s" % [str(stage.get("place", "")), str(stage.get("area", ""))],
		11, PalimKit.MUTED, 650))
	left.add_child(PalimKit.txt(str(stage.get("note", "")), 12, PalimKit.PAPER, 460))
	var topic := PalimKit.row(6)
	topic.add_child(PalimKit.txt("WAEC topic", 9, PalimKit.MUTED, 700))
	topic.add_child(PalimKit.txt(str(stage.get("topic_title", "")), 10, tint, 700))
	if int(stage.get("topic_count", 0)) > 1:
		topic.add_child(PalimKit.txt("+%d more on this route" % (int(stage.get("topic_count", 1)) - 1),
			9, PalimKit.MUTED, 600))
	left.add_child(topic)
	var stats := PalimKit.row(14)
	stats.add_child(PalimKit.stat("DIFFICULTY", "%d/5" % int(stage.get("difficulty", 1)), tint))
	stats.add_child(PalimKit.stat("PAR", PalimKit.mmss(int(stage.get("par_seconds", 150)))))
	if float(info.get("best_time", 0.0)) > 0.0:
		stats.add_child(PalimKit.stat("BEST", PalimKit.mmss(int(info.get("best_time", 0.0)))))
	stats.add_child(PalimGameUI.stars(int(info.get("stars", 0))))
	left.add_child(stats)
	row.add_child(left)

	var action := PalimKit.stack(8)
	action.custom_minimum_size = Vector2(210, 0)
	var unlocked := bool(info.get("unlocked", false))
	var play := PalimKit.button("Play stage" if unlocked else "Locked", "primary")
	play.custom_minimum_size = Vector2(0, 52)
	play.disabled = not unlocked
	play.pressed.connect(func() -> void: play_stage.emit(str(stage.get("id", ""))))
	action.add_child(play)
	if not unlocked:
		action.add_child(PalimKit.txt(str(info.get("prerequisite", "")), 10, PalimKit.MANGO, 600))
	else:
		action.add_child(PalimKit.txt("Runs on %s" % str(stage.get("place", "")), 10, PalimKit.MUTED, 550))
	row.add_child(action)
	card.add_child(row)
	return card


func _stage_row(stage: Dictionary, tint: Color) -> Control:
	var info := PalimCampaign.state(stage)
	var cleared := bool(info.get("cleared", false))
	var unlocked := bool(info.get("unlocked", false))
	var row := PalimKit.row(10)
	var state_tint: Color = tint if unlocked else Color(1, 1, 1, 0.3)
	var badge := PalimKit.txt("%d" % int(stage.get("number", 1)), 13, PalimKit.INK if cleared else state_tint, 800)
	badge.custom_minimum_size = Vector2(26, 0)
	badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	row.add_child(badge)
	var titles := PalimKit.stack(0)
	titles.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	titles.add_child(PalimKit.txt(str(stage.get("title", "")), 11,
		PalimKit.PAPER if unlocked else Color(1, 1, 1, 0.45), 650))
	titles.add_child(PalimKit.txt(str(stage.get("place", "")), 9, PalimKit.MUTED, 500))
	row.add_child(titles)
	row.add_child(PalimGameUI.stars(int(info.get("stars", 0))))
	if not unlocked:
		var lock := PalimKit.txt("\u25cf locked", 9, Color(1, 1, 1, 0.35), 700)
		lock.autowrap_mode = TextServer.AUTOWRAP_OFF
		row.add_child(lock)
	elif _selected == str(stage.get("id", "")):
		row.add_child(PalimKit.txt("selected", 9, tint, 700))
	var pick := PalimKit.small_button("VIEW", "quiet")
	pick.custom_minimum_size = Vector2(72, 34)
	pick.pressed.connect(_select.bind(str(stage.get("id", ""))))
	row.add_child(pick)
	return row
