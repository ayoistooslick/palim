extends PalimScreen
## The motor park at night: tonight's run, the route, side jobs and the crew.

const SubjectScreen := preload("res://scripts/ui/screens/subject_screen.gd")
const EpisodeScreen := preload("res://scripts/ui/screens/episode_screen.gd")
const RecallScreen := preload("res://scripts/ui/screens/recall_screen.gd")
const RoomScreen := preload("res://scripts/ui/screens/room_screen.gd")
const ProfileScreen := preload("res://scripts/ui/screens/profile_screen.gd")
const MapScreen := preload("res://scripts/ui/screens/map_screen.gd")

var _body: VBoxContainer


func build() -> void:
	var box := page("", "", false)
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
	_body.add_child(_hero())
	_body.add_child(_map_card())
	_body.add_child(_side_jobs())
	_body.add_child(_crew_strip())
	_body.add_child(PalimKit.txt(
		"Pseudonymous by design. No chat, no ads, no streak that punishes you for resting.",
		11, PalimKit.MUTED, 450))


func _brand() -> Control:
	var row := PalimKit.row(10)
	var col := PalimKit.stack(2)
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_child(PalimKit.display("PALIM", 38, PalimKit.PAPER, 700))
	var tag := PalimKit.row(6)
	var line_a := PalimKit.txt("THE NIGHTLINE", 10, Progress.accent(), 800)
	line_a.autowrap_mode = TextServer.AUTOWRAP_OFF
	line_a.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	tag.add_child(line_a)
	var line_b := PalimKit.txt("\u00b7  nothing learned disappears", 10, PalimKit.MUTED, 500)
	line_b.autowrap_mode = TextServer.AUTOWRAP_OFF
	line_b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	tag.add_child(line_b)
	tag.add_child(PalimKit.grow())
	col.add_child(tag)
	row.add_child(col)
	var status := PalimKit.tag("online" if Net.is_online() else "offline", PalimKit.MINT if Net.is_online() else PalimKit.MUTED)
	status.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(status)
	return row


func _hero() -> Control:
	var district_id: String = Progress.recommended_district()
	var district: Dictionary = Content.district(district_id)
	if district.is_empty():
		return PalimKit.spacer(1)
	var topic: Dictionary = Progress.next_up_topic(district_id)
	if topic.is_empty():
		var done := PalimKit.card(PalimKit.INK_2, 22, 24)
		var col := PalimKit.stack(8)
		col.add_child(PalimKit.eyebrow("ALL RUNS KEPT", PalimKit.LIME))
		col.add_child(PalimKit.display("You finished the board.", 28))
		col.add_child(PalimKit.txt(
			"Every district is cleared. The night belongs to recall now \u2014 keep what you carried.",
			14, PalimKit.MUTED, 450))
		var recall := PalimKit.button("Open the recall board", "primary")
		recall.pressed.connect(func() -> void: go(RecallScreen.new()))
		col.add_child(recall)
		done.add_child(col)
		return done
	var mission: Dictionary = topic.get("mission", {})
	var tint: Color = PalimKit.subject_color(district_id)

	var card := PalimKit.card(PalimKit.INK_2, 12, 26)
	var col := PalimKit.stack(14)

	var art := PalimDistrictArt.new()
	art.setup(str(district.get("art", "market")), tint)
	art.custom_minimum_size = Vector2(0, 132)
	col.add_child(art)

	var inner := PalimKit.stack(12)
	var top := PalimKit.row(8)
	top.add_child(PalimKit.tag(str(mission.get("codename", "TONIGHT'S RUN")), tint))
	top.add_child(PalimKit.grow())
	var place := PalimKit.txt(str(district.get("name", "")), 11, PalimKit.MUTED, 600)
	place.autowrap_mode = TextServer.AUTOWRAP_OFF
	place.size_flags_horizontal = Control.SIZE_SHRINK_END
	place.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	top.add_child(place)
	inner.add_child(top)
	inner.add_child(PalimKit.display(str(topic.get("title", "")), 27))
	inner.add_child(PalimKit.txt(str(mission.get("stakes", "")), 13, PalimKit.MUTED, 450))

	var giver: Dictionary = Content.character(str(mission.get("giver", "")))
	var giver_row := PalimKit.row(10)
	var avatar := PalimAvatar.new()
	avatar.setup(str(mission.get("giver", "")), tint)
	avatar.custom_minimum_size = Vector2(40, 40)
	giver_row.add_child(avatar)
	var giver_info := PalimKit.stack(2)
	giver_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	giver_info.add_child(PalimKit.txt(str(giver.get("name", "")), 12, PalimKit.PAPER, 650))
	giver_info.add_child(PalimKit.txt(str(giver.get("role", "")), 10, PalimKit.MUTED, 450))
	giver_row.add_child(giver_info)
	var reward: Dictionary = mission.get("reward", {})
	giver_row.add_child(PalimKit.chip("+%d XP" % int(reward.get("xp", 0)), PalimKit.INK_3, tint))
	inner.add_child(giver_row)

	var take := PalimKit.button("Take the run", "primary")
	take.disabled = false
	take.pressed.connect(func() -> void: _open_mission(str(topic.get("id", ""))))
	inner.add_child(take)
	col.add_child(inner)
	card.add_child(col)
	return card


func _map_card() -> Control:
	var card := PalimKit.card(PalimKit.INK_2, 12, 26)
	var col := PalimKit.stack(10)
	var head := PalimKit.row(8)
	head.add_child(PalimKit.eyebrow("THE ROUTE", PalimKit.MUTED))
	head.add_child(PalimKit.grow())
	var open := PalimKit.small_button("Full map", "quiet")
	open.pressed.connect(func() -> void: go(MapScreen.new()))
	head.add_child(open)
	col.add_child(head)
	var progress: Dictionary = {}
	for district in Content.districts():
		progress[str(district.get("id", ""))] = Progress.district_progress(str(district.get("id", "")))
	var map := PalimWorldMap.new()
	map.setup(progress, true, Progress.recommended_district())
	map.district_selected.connect(_open_district)
	col.add_child(map)
	col.add_child(PalimKit.txt("Tap a district to read its board. Nothing is locked; the route is yours.",
		10, PalimKit.MUTED, 450))
	card.add_child(col)
	return card


func _side_jobs() -> Control:
	var wrap := PalimKit.stack(10)
	wrap.add_child(section("SIDE JOBS", "small work, same night"))
	var row := PalimKit.row(10)

	var recall := PalimKit.card(PalimKit.INK_3, 16, 20)
	recall.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var rcol := PalimKit.stack(8)
	rcol.add_child(PalimKit.eyebrow("RECALL", PalimKit.MANGO))
	var due: int = Progress.due_count()
	rcol.add_child(PalimKit.display("%d" % due, 34, PalimKit.PAPER, 680))
	rcol.add_child(PalimKit.txt("cards due before they fade", 11, PalimKit.MUTED, 450))
	var rbtn := PalimKit.small_button("Run recall", "mango")
	rbtn.pressed.connect(func() -> void: go(RecallScreen.new()))
	rcol.add_child(rbtn)
	recall.add_child(rcol)
	row.add_child(recall)

	var crew_card := PalimKit.card(PalimKit.INK_3, 16, 20)
	crew_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var ccol := PalimKit.stack(8)
	ccol.add_child(PalimKit.eyebrow("THE CREW", PalimKit.VIOLET.lightened(0.3)))
	var bond_total: int = 0
	for district in Content.districts():
		bond_total += Progress.bond(str(district.get("crew", "")))
	ccol.add_child(PalimKit.display("%d" % bond_total, 34, PalimKit.PAPER, 680))
	ccol.add_child(PalimKit.txt("bond earned on the road", 11, PalimKit.MUTED, 450))
	var cbtn := PalimKit.small_button("Crew board", "violet")
	cbtn.pressed.connect(func() -> void: go(RoomScreen.new()))
	ccol.add_child(cbtn)
	crew_card.add_child(ccol)
	row.add_child(crew_card)

	wrap.add_child(row)
	return wrap


func _crew_strip() -> Control:
	var wrap := PalimKit.stack(10)
	wrap.add_child(section("WHO IS RIDING", "the Nightline crew"))
	var card := PalimKit.card(PalimKit.INK_2, 14, 22)
	var row := PalimKit.row(6)
	for district in Content.districts():
		var crew_id: String = str(district.get("crew", ""))
		var tint: Color = PalimKit.subject_color(str(district.get("id", "")))
		var cell := PalimKit.stack(4)
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var avatar := PalimAvatar.new()
		avatar.setup(crew_id, tint)
		avatar.custom_minimum_size = Vector2(0, 62)
		cell.add_child(avatar)
		var name_label := PalimKit.txt(Content.character(crew_id).get("short", crew_id), 10, PalimKit.PAPER, 700)
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cell.add_child(name_label)
		var bond := PalimKit.txt("%d bond" % Progress.bond(crew_id), 9, PalimKit.MUTED, 500)
		bond.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cell.add_child(bond)
		row.add_child(cell)
	card.add_child(row)
	wrap.add_child(card)
	return wrap


func _open_district(district_id: String) -> void:
	var screen: PalimScreen = SubjectScreen.new()
	screen.subject_id = district_id
	go(screen)


func _open_mission(topic_id: String) -> void:
	if topic_id.is_empty():
		return
	var screen: PalimScreen = EpisodeScreen.new()
	screen.topic_id = topic_id
	go(screen)
