extends PalimScreen
## One district's mission board: the giver, the board, every run in the section.

const EpisodeScreen := preload("res://scripts/ui/screens/episode_screen.gd")
const RoomScreen := preload("res://scripts/ui/screens/room_screen.gd")

var _body: VBoxContainer


func build() -> void:
	var subject: Dictionary = Content.subject(subject_id)
	if subject.is_empty():
		page("District missing", "PALIM", true)
		return
	var district: Dictionary = Content.district(subject_id)
	var tint: Color = PalimKit.subject_color(subject_id)
	var box := page(str(district.get("name", subject.get("name", ""))), str(district.get("codename", "DISTRICT")), true)
	_body = PalimKit.stack(18)
	box.add_child(_body)
	Progress.changed.connect(_render)
	_render()


func _render() -> void:
	if _body == null:
		return
	for child in _body.get_children():
		child.queue_free()
	var subject: Dictionary = Content.subject(subject_id)
	if subject.is_empty():
		return
	var district: Dictionary = Content.district(subject_id)
	var tint: Color = PalimKit.subject_color(subject_id)
	_body.add_child(_hero(subject, district, tint))

	var next: Dictionary = Progress.next_up_topic(subject_id)
	if not next.is_empty():
		_body.add_child(_next_run(next, tint))

	for section in subject.get("sections", []):
		var section_name: String = str(section.get("name", ""))
		var ids: Array = section.get("topic_ids", [])
		if ids.is_empty():
			continue
		_body.add_child(_section_head(section_name, ids, tint))
		var card := PalimKit.card(PalimKit.INK_2, 10, 22)
		var list := PalimKit.stack(4)
		for raw_id in ids:
			var topic: Dictionary = Content.topic(str(raw_id))
			if topic.is_empty():
				continue
			list.add_child(_mission_row(topic, tint))
		card.add_child(list)
		_body.add_child(card)

	_body.add_child(_crew_card(district, tint))
	_body.add_child(_exam_file(subject))
	_body.add_child(PalimKit.spacer(8))


func _hero(subject: Dictionary, district: Dictionary, tint: Color) -> Control:
	var info: Dictionary = Progress.district_progress(subject_id)
	var card := PalimKit.card(PalimKit.INK_2, 12, 26)
	var col := PalimKit.stack(12)
	var art := PalimDistrictArt.new()
	art.setup(str(district.get("art", "market")), tint)
	art.custom_minimum_size = Vector2(0, 150)
	col.add_child(art)

	var inner := PalimKit.stack(10)
	inner.add_child(PalimKit.txt(str(district.get("blurb", "")), 14, PalimKit.PAPER, 450))
	var quote := PalimKit.card(Color(tint.r, tint.g, tint.b, 0.10), 14, 16)
	var qcol := PalimKit.stack(4)
	var giver: Dictionary = Content.character(str(district.get("mentor", "")))
	qcol.add_child(PalimKit.eyebrow(str(giver.get("name", "")), tint))
	qcol.add_child(PalimKit.txt("\u201c%s\u201d" % _first_line(giver), 13, PalimKit.PAPER, 500))
	quote.add_child(qcol)
	inner.add_child(quote)

	var stats := PalimKit.row(10)
	stats.add_child(PalimKit.stat("TRUST", "%d%%" % int(info.get("mastery", 0)), tint))
	stats.add_child(PalimKit.stat("KEPT", "%d/%d" % [int(info.get("done", 0)), int(info.get("total", 0))]))
	var crew: Dictionary = Content.character(str(district.get("crew", "")))
	var bond_col := PalimKit.stat("BOND", "%d" % Progress.bond(str(district.get("crew", ""))))
	stats.add_child(bond_col)
	inner.add_child(stats)
	inner.add_child(PalimKit.meter(float(info.get("mastery", 0)), tint, 7))
	inner.add_child(PalimKit.txt(
		"%s \u00b7 %d episodes on this board \u00b7 crew: %s" % [
			str(subject.get("exam", "")), int(info.get("total", 0)), str(crew.get("name", ""))],
		10, PalimKit.MUTED, 450))
	col.add_child(inner)
	card.add_child(col)
	return card


func _first_line(character: Dictionary) -> String:
	var lines: Dictionary = character.get("lines", {})
	var open: Array = lines.get("open", [])
	if open.is_empty():
		return ""
	return str(open[0])


func _next_run(topic: Dictionary, tint: Color) -> Control:
	var mission: Dictionary = topic.get("mission", {})
	var card := PalimKit.glass(tint, 18)
	var row := PalimKit.row(12)
	var info := PalimKit.stack(4)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_child(PalimKit.eyebrow("NEXT ON THE BOARD", tint))
	info.add_child(PalimKit.txt(str(mission.get("codename", "")), 10, PalimKit.MUTED, 700))
	info.add_child(PalimKit.display(str(topic.get("title", "")), 22))
	row.add_child(info)
	var open := PalimKit.button("Brief", "primary")
	open.custom_minimum_size = Vector2(104, 54)
	open.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	open.pressed.connect(func() -> void: _open_topic(str(topic.get("id", ""))))
	row.add_child(open)
	card.add_child(row)
	return card


func _section_head(section_name: String, ids: Array, tint: Color) -> Control:
	var kept: int = 0
	for raw_id in ids:
		if bool(Progress.topic_state(str(raw_id)).get("episode_done", false)):
			kept += 1
	var col := PalimKit.stack(3)
	var row := PalimKit.row(8)
	row.add_child(PalimKit.eyebrow(section_name, PalimKit.MUTED))
	row.add_child(PalimKit.grow())
	row.add_child(PalimKit.txt("%d/%d kept" % [kept, ids.size()], 10, tint, 700))
	col.add_child(row)
	return col


func _mission_row(topic: Dictionary, tint: Color) -> Control:
	var topic_id: String = str(topic.get("id", ""))
	var mission: Dictionary = topic.get("mission", {})
	var state: Dictionary = Progress.topic_state(topic_id)
	var done: bool = bool(state.get("episode_done", false))
	var seen: bool = bool(state.get("seen", false))
	var mastery: int = int(state.get("mastery", 0))

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	var pip := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = tint if done else PalimKit.INK_4
	sb.set_corner_radius_all(99)
	pip.add_theme_stylebox_override("panel", sb)
	pip.custom_minimum_size = Vector2(9, 9)
	pip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(pip)

	var info := PalimKit.stack(2)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_child(PalimKit.txt(str(topic.get("title", "")), 14, PalimKit.PAPER, 650))
	var sub: String = "%s \u00b7 %s" % [mission.get("codename", "RUN"), mission.get("rank", "R1")]
	if done:
		sub = "Kept \u00b7 %d%% mastery \u00b7 %s" % [mastery, mission.get("codename", "")]
	elif seen:
		sub = "In progress \u00b7 %s" % mission.get("codename", "")
	info.add_child(PalimKit.txt(sub, 9, PalimKit.MUTED, 500))
	row.add_child(info)

	var action := PalimKit.small_button("Review" if done else ("Resume" if seen else "Brief"), "quiet" if done else "primary")
	action.custom_minimum_size = Vector2(84, 40)
	action.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	action.pressed.connect(func() -> void: _open_topic(topic_id))
	row.add_child(action)
	var wrap := MarginContainer.new()
	wrap.add_theme_constant_override("margin_left", 6)
	wrap.add_theme_constant_override("margin_right", 6)
	wrap.add_theme_constant_override("margin_top", 7)
	wrap.add_theme_constant_override("margin_bottom", 7)
	wrap.add_child(row)
	return wrap


func _crew_card(district: Dictionary, tint: Color) -> Control:
	var crew_id: String = str(district.get("crew", ""))
	var crew: Dictionary = Content.character(crew_id)
	var card := PalimKit.card(PalimKit.INK_3, 16, 20)
	var row := PalimKit.row(12)
	var avatar := PalimAvatar.new()
	avatar.setup(crew_id, tint)
	avatar.custom_minimum_size = Vector2(54, 54)
	row.add_child(avatar)
	var info := PalimKit.stack(3)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_child(PalimKit.eyebrow("CREW ON THIS ROUTE", tint))
	info.add_child(PalimKit.txt("%s \u00b7 %d bond" % [crew.get("name", ""), Progress.bond(crew_id)], 14, PalimKit.PAPER, 650))
	info.add_child(PalimKit.txt(str(crew.get("role", "")), 10, PalimKit.MUTED, 450))
	row.add_child(info)
	var open := PalimKit.small_button("Crew board", "violet")
	open.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	open.pressed.connect(func() -> void: go(RoomScreen.new()))
	row.add_child(open)
	card.add_child(row)
	return card


func _exam_file(subject: Dictionary) -> Control:
	var syllabus: Dictionary = subject.get("syllabus", {})
	if syllabus.is_empty():
		return PalimKit.spacer(1)
	var card := PalimKit.card(PalimKit.INK_2, 16, 18)
	var col := PalimKit.stack(5)
	col.add_child(PalimKit.eyebrow("EXAM FILE", PalimKit.MUTED))
	col.add_child(PalimKit.txt(
		"%s\nRetrieved %s. %s" % [
			str(syllabus.get("version", "")),
			str(syllabus.get("retrieved", "")),
			str(syllabus.get("status", "")),
		], 10, PalimKit.MUTED, 450))
	var sources: Array = syllabus.get("source", [])
	if not sources.is_empty():
		col.add_child(PalimKit.txt("\n".join(sources), 9, PalimKit.MUTED, 400))
	card.add_child(col)
	return card


func _open_topic(topic_id: String) -> void:
	if topic_id.is_empty():
		return
	var screen: PalimScreen = EpisodeScreen.new()
	screen.topic_id = topic_id
	go(screen)
