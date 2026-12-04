extends PalimScreen
## Home: the daily recall invitation, the five subject campaigns, and the room.

const SubjectScreen := preload("res://scripts/ui/screens/subject_screen.gd")
const RecallScreen := preload("res://scripts/ui/screens/recall_screen.gd")
const RoomScreen := preload("res://scripts/ui/screens/room_screen.gd")
const ProfileScreen := preload("res://scripts/ui/screens/profile_screen.gd")

var _body: VBoxContainer


func build() -> void:
	var box := page()
	_body = PalimKit.stack(18)
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_child(_body)
	Progress.changed.connect(_render)
	_render()


func _render() -> void:
	if _body == null:
		return
	for child in _body.get_children():
		child.queue_free()
	_body.add_child(_brand())
	_body.add_child(_profile_strip())
	_body.add_child(_daily_card())
	_body.add_child(PalimKit.eyebrow("THE CAMPAIGN", PalimKit.MUTED))
	for subject in Content.subjects:
		_body.add_child(_subject_card(subject))
	_body.add_child(_room_card())
	_body.add_child(PalimKit.spacer(6))
	_body.add_child(PalimKit.txt(
		"Pseudonymous by design. No chat, no ads, no streaks that punish you.",
		13, PalimKit.MUTED, 450))


func _brand() -> Control:
	var col := PalimKit.stack(4)
	var mark := PalimKit.row(10)
	var glyph := PalimKit.display("PALIM", 46, PalimKit.PAPER, 640)
	mark.add_child(glyph)
	var dot := ColorRect.new()
	dot.color = PalimKit.CLAY
	dot.custom_minimum_size = Vector2(12, 12)
	dot.size_flags_vertical = Control.SIZE_SHRINK_END
	dot.custom_minimum_size.y = 12
	mark.add_child(dot)
	col.add_child(mark)
	col.add_child(PalimKit.eyebrow("Nothing learned disappears.", PalimKit.LIME))
	return col


func _profile_strip() -> Control:
	var card := PalimKit.card_outlined(PalimKit.INK_4, 16)
	var row := PalimKit.row(14)
	var avatar := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = PalimKit.VIOLET
	sb.set_corner_radius_all(16)
	avatar.add_theme_stylebox_override("panel", sb)
	avatar.custom_minimum_size = Vector2(48, 48)
	var initial := PalimKit.display(Progress.display_name().substr(0, 1).to_upper(), 22, PalimKit.PAPER)
	initial.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	initial.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	avatar.add_child(initial)
	row.add_child(avatar)

	var info := PalimKit.stack(3)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var name_label := PalimKit.txt(Progress.display_name(), 17, PalimKit.PAPER, 620)
	info.add_child(name_label)
	info.add_child(PalimKit.txt("%s \u00b7 level %d" % [Progress.profile_id(), Progress.level()], 12, PalimKit.MUTED, 450))
	row.add_child(info)

	row.add_child(PalimKit.chip("%d day streak" % Progress.streak_days(), PalimKit.INK_3, PalimKit.PAPER))
	var open := PalimKit.small_button("Profile", "quiet")
	open.pressed.connect(func() -> void: go(ProfileScreen.new()))
	row.add_child(open)
	card.add_child(row)
	return card


func _daily_card() -> Control:
	var due: int = Progress.due_count()
	var done: int = Progress.daily_done_today()
	var goal: int = Progress.DAILY_GOAL
	var card := PalimKit.card(PalimKit.INK_2, 22, 24)
	var col := PalimKit.stack(12)
	var top := PalimKit.row(10)
	var title_col := PalimKit.stack(4)
	title_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_col.add_child(PalimKit.eyebrow("DAILY RECALL", PalimKit.LIME))
	title_col.add_child(PalimKit.display("Keep what you learned", 26))
	top.add_child(title_col)
	top.add_child(PalimKit.chip("%d due" % due, PalimKit.LIME, PalimKit.INK))
	col.add_child(top)
	col.add_child(PalimKit.txt(
		"Short, spaced reps. %d of %d done today." % [done, goal],
		14, PalimKit.MUTED, 450))
	col.add_child(PalimKit.meter(float(done) / float(goal) * 100.0, PalimKit.LIME, 8))
	var action := PalimKit.button("Start daily recall" if due > 0 else "Nothing due \u2014 learn something new", "primary")
	action.disabled = due == 0
	action.pressed.connect(func() -> void: go(RecallScreen.new()))
	col.add_child(action)
	card.add_child(col)
	return card


func _subject_card(subject: Dictionary) -> Control:
	var subject_id: String = str(subject.get("id", ""))
	var tint: Color = PalimKit.subject_color(subject_id)
	var mastery: int = Progress.subject_mastery(subject_id)
	var started: int = Progress.subject_started(subject_id)
	var total: int = int(subject.get("topic_count", 0))

	var card := PalimKit.card_outlined(PalimKit.INK_4, 18)
	var row := PalimKit.row(16)

	var glyph_box := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = tint
	sb.set_corner_radius_all(18)
	glyph_box.add_theme_stylebox_override("panel", sb)
	glyph_box.custom_minimum_size = Vector2(56, 56)
	var glyph := PalimKit.display(PalimKit.subject_glyph(subject_id), 26, PalimKit.INK, 700)
	glyph.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	glyph.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	glyph_box.add_child(glyph)
	row.add_child(glyph_box)

	var info := PalimKit.stack(6)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_child(PalimKit.txt(str(subject.get("name", "Subject")), 19, PalimKit.PAPER, 640))
	var exam: String = str(subject.get("exam", ""))
	var exam_label: String = "Core" if exam.to_lower().begins_with("core") else "Elective"
	info.add_child(PalimKit.txt("%s \u00b7 %d of %d episodes \u00b7 %d%% mastery" % [
		exam_label, started, total, mastery], 12, PalimKit.MUTED, 450))
	info.add_child(PalimKit.meter(float(mastery), tint, 6))
	row.add_child(info)

	var arrow := PalimKit.button("\u2192", "quiet")
	arrow.custom_minimum_size = Vector2(48, 48)
	arrow.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	arrow.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	arrow.pressed.connect(func() -> void:
		var screen: PalimScreen = SubjectScreen.new()
		screen.subject_id = subject_id
		go(screen))
	row.add_child(arrow)
	card.add_child(row)
	return card


func _room_card() -> Control:
	var card := PalimKit.card(PalimKit.VIOLET.darkened(0.35), 20, 22)
	var col := PalimKit.stack(10)
	col.add_child(PalimKit.eyebrow("STUDY ROOM", PalimKit.PAPER))
	col.add_child(PalimKit.display("Learn beside someone", 24))
	col.add_child(PalimKit.txt(
		"Open a room, share a six-character code, and race the same questions together. Works offline as solo practice.",
		14, PalimKit.PAPER, 450))
	var button := PalimKit.button("Open a study room", "primary")
	button.pressed.connect(func() -> void: go(RoomScreen.new()))
	col.add_child(button)
	card.add_child(col)
	return card
