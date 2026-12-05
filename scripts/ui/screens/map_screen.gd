extends PalimScreen
## The full route: every district on one map, then the same five as cards.

const SubjectScreen := preload("res://scripts/ui/screens/subject_screen.gd")

var _body: VBoxContainer


func build() -> void:
	var box := page("The Route", "PALIM MOTOR PARK", true)
	_body = PalimKit.stack(16)
	box.add_child(_body)
	Progress.changed.connect(_render)
	_render()


func _render() -> void:
	for child in _body.get_children():
		child.queue_free()
	var city: Dictionary = Content.city()
	var intro := PalimKit.card(PalimKit.INK_2, 18, 22)
	var col := PalimKit.stack(6)
	col.add_child(PalimKit.eyebrow(str(city.get("subtitle", "THE NIGHTLINE")), Progress.accent()))
	col.add_child(PalimKit.txt(str(city.get("premise", "")), 14, PalimKit.PAPER, 450))
	col.add_child(PalimKit.txt(str(city.get("hub_blurb", "")), 12, PalimKit.MUTED, 450))
	intro.add_child(col)
	_body.add_child(intro)

	var progress: Dictionary = {}
	for district in Content.districts():
		progress[str(district.get("id", ""))] = Progress.district_progress(str(district.get("id", "")))
	var map_card := PalimKit.card(PalimKit.INK_2, 8, 24)
	var map := PalimWorldMap.new()
	map.setup(progress, false, Progress.recommended_district())
	map.district_selected.connect(_open)
	map_card.add_child(map)
	_body.add_child(map_card)

	for district in Content.districts():
		_body.add_child(_district_card(district))


func _district_card(district: Dictionary) -> Control:
	var id: String = str(district.get("id", ""))
	var tint: Color = PalimKit.subject_color(id)
	var info: Dictionary = Progress.district_progress(id)
	var card := PalimKit.card(PalimKit.INK_2, 12, 24)
	var col := PalimKit.stack(10)
	var art := PalimDistrictArt.new()
	art.setup(str(district.get("art", "market")), tint)
	art.custom_minimum_size = Vector2(0, 104)
	col.add_child(art)

	var head := PalimKit.row(10)
	var title := PalimKit.stack(2)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_child(PalimKit.eyebrow(str(district.get("codename", "")), tint))
	title.add_child(PalimKit.display(str(district.get("name", "")), 24))
	head.add_child(title)
	head.add_child(PalimKit.chip("%d%%" % int(info.get("mastery", 0)), tint, PalimKit.INK))
	col.add_child(head)

	var giver: Dictionary = Content.character(str(district.get("mentor", "")))
	var crew: Dictionary = Content.character(str(district.get("crew", "")))
	var people := PalimKit.row(8)
	var face := PalimAvatar.new()
	face.setup(str(district.get("mentor", "")), tint)
	face.custom_minimum_size = Vector2(38, 38)
	people.add_child(face)
	var names := PalimKit.stack(2)
	names.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	names.add_child(PalimKit.txt("%s \u00b7 %s" % [giver.get("name", ""), crew.get("name", "")], 11, PalimKit.PAPER, 600))
	names.add_child(PalimKit.txt(str(district.get("blurb", "")), 10, PalimKit.MUTED, 450))
	people.add_child(names)
	col.add_child(people)

	var bar := PalimKit.row(8)
	bar.add_child(PalimKit.meter(float(info.get("mastery", 0)), tint, 6))
	bar.add_child(PalimKit.txt("%d/%d kept" % [int(info.get("done", 0)), int(info.get("total", 0))], 10, PalimKit.MUTED, 600))
	col.add_child(bar)

	var enter := PalimKit.button("Enter %s" % district.get("name", ""), "primary")
	enter.pressed.connect(func() -> void: _open(id))
	col.add_child(enter)
	card.add_child(col)
	return card


func _open(district_id: String) -> void:
	var screen: PalimScreen = SubjectScreen.new()
	screen.subject_id = district_id
	go(screen)
