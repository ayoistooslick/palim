extends PalimScreen
## One subject's campaign: every syllabus section, every authored episode.

const EpisodeScreen := preload("res://scripts/ui/screens/episode_screen.gd")

var _body: VBoxContainer


func build() -> void:
	var subject: Dictionary = Content.subject(subject_id)
	if subject.is_empty():
		page("Subject missing", "PALIM", true)
		return
	var tint: Color = PalimKit.subject_color(subject_id)
	var exam: String = str(subject.get("exam", ""))
	var exam_label: String = "Core \u00b7 2026/2027" if exam.to_lower().begins_with("core") else "Elective \u00b7 2026/2027"
	var box := page(str(subject.get("name", "Subject")), exam_label, true)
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
	var tint: Color = PalimKit.subject_color(subject_id)

	_body.add_child(_hero(subject, tint))

	for section in subject.get("sections", []):
		var section_name: String = str(section.get("name", ""))
		var ids: Array = section.get("topic_ids", [])
		if ids.is_empty():
			continue
		var header := PalimKit.row(10)
		header.add_child(PalimKit.eyebrow(section_name.to_upper(), PalimKit.MUTED))
		header.add_child(PalimKit.grow())
		header.add_child(PalimKit.txt("%d episodes" % ids.size(), 12, PalimKit.MUTED, 500))
		_body.add_child(header)
		for raw_id in ids:
			var topic: Dictionary = Content.topic(str(raw_id))
			if topic.is_empty():
				continue
			_body.add_child(_topic_row(topic, tint))
		_body.add_child(PalimKit.spacer(4))

	_body.add_child(_syllabus_note(subject))


func _hero(subject: Dictionary, tint: Color) -> Control:
	var card := PalimKit.card(PalimKit.INK_2, 22, 24)
	var col := PalimKit.stack(12)
	var top := PalimKit.row(16)
	var mastery := PalimKit.stack(2)
	mastery.add_child(PalimKit.txt("MASTERY", 11, PalimKit.MUTED, 700))
	mastery.add_child(PalimKit.display("%d%%" % Progress.subject_mastery(subject_id), 40, tint))
	top.add_child(mastery)
	var counts := PalimKit.stack(2)
	counts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	counts.add_child(PalimKit.txt("EPISODES KEPT", 11, PalimKit.MUTED, 700))
	counts.add_child(PalimKit.display("%d / %d" % [Progress.completed_episodes(), int(subject.get("topic_count", 0))], 40))
	top.add_child(counts)
	col.add_child(top)
	col.add_child(PalimKit.txt(str(subject.get("tagline", "")), 14, PalimKit.MUTED, 450))

	var next: Dictionary = Progress.next_up_topic(subject_id)
	if not next.is_empty():
		var start := PalimKit.button("Continue \u00b7 " + str(next.get("title", "")), "primary")
		start.pressed.connect(func() -> void: _open_topic(str(next.get("id", ""))))
		col.add_child(start)
	else:
		var done := PalimKit.card(PalimKit.INK_3, 16, 16)
		done.add_child(PalimKit.txt(
			"Every episode is kept. Recall is what holds it now \u2014 use the daily card on Home.",
			14, PalimKit.PAPER, 450))
		col.add_child(done)
	card.add_child(col)
	return card


func _topic_row(topic: Dictionary, tint: Color) -> Control:
	var topic_id: String = str(topic.get("id", ""))
	var mastery: int = Progress.mastery(topic_id)
	var state: Dictionary = Progress.topic_state(topic_id)
	var done: bool = bool(state.get("episode_done", false))

	var card := PalimKit.card_outlined(PalimKit.INK_4, 16)
	var row := PalimKit.row(14)

	var marker := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = tint if done else PalimKit.INK_4
	sb.set_corner_radius_all(99)
	marker.add_theme_stylebox_override("panel", sb)
	marker.custom_minimum_size = Vector2(12, 12)
	marker.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(marker)

	var info := PalimKit.stack(4)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_child(PalimKit.txt(str(topic.get("title", "")), 16, PalimKit.PAPER, 600))
	var status: String = "Not started"
	if done:
		status = "Kept \u00b7 %d%% mastery" % mastery
	elif bool(state.get("seen", false)):
		status = "In progress \u00b7 %d%% mastery" % mastery
	info.add_child(PalimKit.txt(status, 12, PalimKit.MUTED, 450))
	row.add_child(info)

	var chip_label: String = "Review" if done else ("Resume" if bool(state.get("seen", false)) else "Open")
	var open := PalimKit.small_button(chip_label, "quiet" if done else "primary")
	open.pressed.connect(func() -> void: _open_topic(topic_id))
	row.add_child(open)
	card.add_child(row)
	return card


func _open_topic(topic_id: String) -> void:
	if topic_id.is_empty():
		return
	var screen: PalimScreen = EpisodeScreen.new()
	screen.topic_id = topic_id
	go(screen)


func _syllabus_note(subject: Dictionary) -> Control:
	var syllabus: Dictionary = subject.get("syllabus", {})
	if syllabus.is_empty():
		return PalimKit.spacer(1)
	var card := PalimKit.card(PalimKit.INK_2, 18, 18)
	var col := PalimKit.stack(6)
	col.add_child(PalimKit.eyebrow("SYLLABUS PROVENANCE", PalimKit.MUTED))
	col.add_child(PalimKit.txt(
		"%s\nRetrieved %s. %s" % [
			str(syllabus.get("version", "")),
			str(syllabus.get("retrieved", "")),
			str(syllabus.get("status", "")),
		], 11, PalimKit.MUTED, 450))
	var sources: Array = syllabus.get("source", [])
	if not sources.is_empty():
		col.add_child(PalimKit.txt("\n".join(sources), 11, PalimKit.MUTED, 400))
	card.add_child(col)
	return card
