extends PalimScreen
## One mission. Brief, scene, a choice that changes the run, the concept,
## the five-step metaphor, the diagram, worked example, guided answer,
## recall rush, exam, debrief and the recall record.

const ShareScreen := preload("res://scripts/ui/screens/share_screen.gd")

const BEATS: Array[String] = [
	"brief", "scene", "decision", "intel", "metaphor", "apply", "test",
	"diagram", "field", "worked", "guided", "rush", "exam", "debrief", "recall",
]

var _topic: Dictionary = {}
var _mission: Dictionary = {}
var _district: Dictionary = {}
var _tint: Color = PalimKit.LIME
var _index: int = 0
var _body: VBoxContainer
var _dots: HBoxContainer
var _step_label: Label
var _guided_ok: bool = false
var _challenge_ok: bool = false
var _accuracy: float = 0.0
var _result: Dictionary = {}
var _recorded: bool = false
var _worked_shown: int = 0
var _worked_box: VBoxContainer = null
var _worked_button: Button = null
var _choice: Dictionary = {}
var _choice_id: String = ""
var _bonus_xp: int = 0
var _focus: int = 0
var _metaphor_score: int = 0
var _dialogue_lines: Array = []
var _dialogue_index: int = 0
var _dialogue_box: VBoxContainer = null
var _dialogue_button: Button = null
var _dialogue_done: bool = false
## Set by the play screen when a mission comes back from the district slice.
var start_beat: String = ""
var level_summary: Dictionary = {}


func build() -> void:
	_topic = Content.topic(topic_id)
	if _topic.is_empty():
		page("Mission missing", "PALIM", true)
		return
	var subject_id: String = str(_topic.get("subject", ""))
	_mission = _topic.get("mission", {})
	_district = Content.district(subject_id)
	_tint = PalimKit.subject_color(subject_id)
	page("", "", false, true)

	var head := PalimKit.card(PalimKit.INK_2, 12, 18)
	var hrow := PalimKit.row(10)
	var back_btn := PalimKit.icon_button("\u2190", "quiet")
	back_btn.custom_minimum_size = Vector2(44, 44)
	back_btn.pressed.connect(back)
	hrow.add_child(back_btn)
	var info := PalimKit.stack(2)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_child(PalimKit.eyebrow(str(_district.get("name", "")), _tint))
	info.add_child(PalimKit.txt(str(_topic.get("title", "")), 13, PalimKit.PAPER, 700))
	hrow.add_child(info)
	hrow.add_child(PalimKit.tag(str(_mission.get("rank", "R1")), _tint))
	var head_col := PalimKit.stack(8)
	head_col.add_child(hrow)
	_step_label = PalimKit.txt("", 9, PalimKit.MUTED, 700)
	_step_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	_step_label.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	var step_row := PalimKit.row(10)
	step_row.add_child(_step_label)
	_dots = PalimKit.row(3)
	_dots.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_dots.add_theme_constant_override("separation", 3)
	step_row.add_child(_dots)
	head_col.add_child(step_row)
	head.add_child(head_col)
	box.add_child(head)

	_body = PalimKit.stack(16)
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_child(_body)
	var start: int = BEATS.find(start_beat)
	if start > 0:
		_index = start
	_render_beat()


# --------------------------------------------------------------------------
# Beat frame
# --------------------------------------------------------------------------

func _render_beat() -> void:
	if _index >= BEATS.size():
		_index = BEATS.size() - 1
	for child in _body.get_children():
		child.queue_free()
	_update_tracker()
	scroll_to_top()
	match BEATS[_index]:
		"brief":
			_beat_brief()
		"scene":
			_beat_scene()
		"decision":
			_beat_decision()
		"intel":
			_beat_intel()
		"metaphor":
			_beat_metaphor()
		"apply":
			_beat_challenge("apply")
		"test":
			_beat_challenge("test")
		"diagram":
			_beat_diagram()
		"field":
			_beat_field()
		"worked":
			_beat_worked()
		"guided":
			_beat_guided()
		"rush":
			_beat_rush()
		"exam":
			_beat_exam()
		"debrief":
			_beat_debrief()
		"recall":
			_beat_recall()


func _update_tracker() -> void:
	if _dots == null:
		return
	for child in _dots.get_children():
		child.queue_free()
	for i in BEATS.size():
		var pip := ColorRect.new()
		pip.custom_minimum_size = Vector2(0, 4)
		pip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		pip.color = _tint if i < _index else (PalimKit.PAPER if i == _index else PalimKit.INK_4)
		_dots.add_child(pip)
	_step_label.text = "RUN %02d / %02d \u00b7 %s" % [_index + 1, BEATS.size(), BEATS[_index].to_upper()]


func _advance() -> void:
	_index = mini(_index + 1, BEATS.size() - 1)
	_render_beat()


func _beat_head(kicker: String, title: String = "") -> Control:
	var col := PalimKit.stack(4)
	col.add_child(PalimKit.eyebrow(kicker, _tint))
	if title != "":
		col.add_child(PalimKit.display(title, 27))
	return col


func _continue(text: String = "Continue") -> Button:
	var b := PalimKit.button(text, "primary")
	b.pressed.connect(_advance)
	_body.add_child(b)
	_body.add_child(PalimKit.spacer(8))
	return b


# --------------------------------------------------------------------------
# Brief
# --------------------------------------------------------------------------

func _beat_brief() -> void:
	var art := PalimDistrictArt.new()
	art.setup(str(_district.get("art", "market")), _tint)
	art.custom_minimum_size = Vector2(0, 170)
	var art_card := PalimKit.card(PalimKit.INK_2, 0, 24)
	art_card.add_child(art)
	_body.add_child(art_card)

	_body.add_child(PalimKit.tag(str(_mission.get("codename", "TONIGHT'S RUN")), _tint))
	_body.add_child(PalimKit.display(str(_topic.get("title", "")), 32))
	_body.add_child(PalimKit.txt(str(_mission.get("stakes", "")), 15, PalimKit.MUTED, 480))

	var objective := PalimKit.glass(_tint, 16)
	var ocol := PalimKit.stack(5)
	ocol.add_child(PalimKit.eyebrow("OBJECTIVE", _tint))
	ocol.add_child(PalimKit.txt(str(_mission.get("objective", "")), 16, PalimKit.PAPER, 550))
	objective.add_child(ocol)
	_body.add_child(objective)

	var giver: Dictionary = Content.character(str(_mission.get("giver", "")))
	var crew: Dictionary = Content.character(str(_mission.get("crew", "")))
	var faces := PalimKit.row(10)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var a1 := PalimAvatar.new()
	a1.setup(str(_mission.get("giver", "")), _tint)
	a1.custom_minimum_size = Vector2(46, 46)
	row.add_child(a1)
	var a2 := PalimAvatar.new()
	a2.setup(str(_mission.get("crew", "")), _tint)
	a2.custom_minimum_size = Vector2(46, 46)
	row.add_child(a2)
	faces.add_child(row)
	var names := PalimKit.stack(2)
	names.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	names.add_child(PalimKit.txt("%s + %s" % [giver.get("name", ""), crew.get("name", "")], 12, PalimKit.PAPER, 650))
	names.add_child(PalimKit.txt("giver \u00b7 crew on this run", 9, PalimKit.MUTED, 450))
	faces.add_child(names)
	var reward: Dictionary = _mission.get("reward", {})
	faces.add_child(PalimKit.chip("+%d XP" % int(reward.get("xp", 0)), PalimKit.INK_3, _tint))
	_body.add_child(faces)

	_body.add_child(PalimKit.txt(
		"Reward: %s. This is a full syllabus episode \u2014 the run ends with an exam and a recall record." % str(reward.get("item", "a token")),
		10, PalimKit.MUTED, 450))

	var enter := PalimKit.button("Step into %s" % str(_district.get("name", "the district")), "primary")
	enter.pressed.connect(_enter_district)
	_body.add_child(enter)
	var skip := PalimKit.small_button("Read the briefing instead", "ghost")
	skip.pressed.connect(_advance)
	_body.add_child(skip)


func _enter_district() -> void:
	# The episode briefing drops the learner straight into the playable level.
	PalimGameLevel.requested_level = str(PalimLevels.for_topic(topic_id).get("id", PalimLevels.LEVELS[0]["id"]))
	PalimGameLevel.requested_topic = topic_id
	get_tree().change_scene_to_file("res://scenes/game/level.tscn")


# --------------------------------------------------------------------------
# Scene
# --------------------------------------------------------------------------

func _beat_scene() -> void:
	_body.add_child(_beat_head("COLD OPEN \u00b7 %s" % str(_district.get("name", "")).to_upper()))
	_body.add_child(PalimKit.txt(str(_topic.get("episode", {}).get("hook", "")), 18, PalimKit.PAPER, 470))
	var world := PalimKit.card(Color(_tint.r, _tint.g, _tint.b, 0.08), 12, 14)
	world.add_child(PalimKit.txt(str(_topic.get("episode", {}).get("world", "")), 11, _tint, 600))
	_body.add_child(world)

	_dialogue_lines = _mission.get("dialogue", [])
	_dialogue_index = 0
	_dialogue_done = false
	_dialogue_button = PalimKit.button("Listen", "quiet")
	_dialogue_button.pressed.connect(_next_dialogue)
	_body.add_child(_dialogue_button)
	_dialogue_box = PalimKit.stack(10)
	_body.add_child(_dialogue_box)
	_next_dialogue(false)


func _next_dialogue(_unused: bool = true) -> void:
	if _dialogue_index < _dialogue_lines.size():
		var line: Dictionary = _dialogue_lines[_dialogue_index]
		_dialogue_box.add_child(_bubble(str(line.get("who", "")), str(line.get("line", ""))))
		_dialogue_index += 1
	if _dialogue_index < _dialogue_lines.size():
		_dialogue_button.text = "Next"
	elif _dialogue_done:
		_advance()
	else:
		_dialogue_done = true
		_dialogue_button.text = "Take the job"


func _bubble(who: String, line: String) -> Control:
	var character: Dictionary = Content.character(who)
	var row := PalimKit.row(9)
	var avatar := PalimAvatar.new()
	avatar.setup(who, _tint)
	avatar.custom_minimum_size = Vector2(38, 38)
	row.add_child(avatar)
	var panel := PalimKit.card(PalimKit.INK_3, 12, 16)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var col := PalimKit.stack(3)
	col.add_child(PalimKit.eyebrow(str(character.get("name", who)), _tint))
	col.add_child(PalimKit.txt(line, 14, PalimKit.PAPER, 460))
	panel.add_child(col)
	row.add_child(panel)
	return row


# --------------------------------------------------------------------------
# Decision
# --------------------------------------------------------------------------

func _beat_decision() -> void:
	var decision: Dictionary = _mission.get("decision", {})
	_body.add_child(_beat_head("MAKE A CALL", "How do you move?"))
	_body.add_child(PalimKit.txt(str(decision.get("prompt", "")), 18, PalimKit.PAPER, 520))
	var options: Array = decision.get("options", [])
	var after := PalimKit.stack(10)
	_body.add_child(after)
	var buttons: Array[Button] = []
	for raw in options:
		var option: Dictionary = raw
		var b := Button.new()
		b.custom_minimum_size = Vector2(0, 74)
		b.focus_mode = Control.FOCUS_NONE
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.text = "  " + str(option.get("label", "")) + "\n  \u201c" + str(option.get("line", "")) + "\u201d"
		b.add_theme_font_override("font", PalimKit.ui_font(500))
		b.add_theme_font_size_override("font_size", 13)
		b.add_theme_color_override("font_color", PalimKit.PAPER)
		b.add_theme_color_override("font_hover_color", PalimKit.INK)
		b.add_theme_stylebox_override("normal", _choice_style(PalimKit.INK_3, PalimKit.INK_4))
		b.add_theme_stylebox_override("hover", _choice_style(_tint, _tint))
		b.add_theme_stylebox_override("pressed", _choice_style(_tint.darkened(0.2), _tint))
		b.add_theme_stylebox_override("disabled", _choice_style(PalimKit.INK_3, PalimKit.INK_4))
		b.add_theme_color_override("font_disabled_color", PalimKit.MUTED)
		b.pressed.connect(_choose.bind(option, b, buttons, after))
		buttons.append(b)
		_body.add_child(b)


func _choice_style(bg: Color, border: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(16)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	return sb


func _choose(option: Dictionary, chosen: Button, buttons: Array[Button], after: VBoxContainer) -> void:
	for b in buttons:
		b.disabled = true
	chosen.add_theme_color_override("font_disabled_color", PalimKit.INK)
	chosen.add_theme_stylebox_override("disabled", _choice_style(_tint, _tint))
	_choice = option
	_choice_id = str(option.get("id", ""))
	var effect: Dictionary = option.get("effect", {})
	_bonus_xp += int(effect.get("xp", 0))
	_focus += int(effect.get("focus", 0))
	var bond: int = int(effect.get("bond", 0))
	if bond > 0:
		Progress.add_bond(str(_mission.get("crew", "")), bond)
	after.add_child(player_line(str(option.get("line", ""))))
	var reply: Dictionary = option.get("reply", {})
	if not reply.is_empty():
		after.add_child(_bubble(str(reply.get("who", "")), str(reply.get("line", ""))))
	var chips := PalimKit.row(6)
	if int(effect.get("xp", 0)) > 0:
		chips.add_child(PalimKit.tag("+%d XP" % int(effect.get("xp", 0)), _tint))
	if int(effect.get("focus", 0)) > 0:
		chips.add_child(PalimKit.tag("focus +1", PalimKit.SKY))
	if bond > 0:
		chips.add_child(PalimKit.tag("bond +%d" % bond, PalimKit.VIOLET.lightened(0.3)))
	after.add_child(chips)
	var go_on := PalimKit.button("Take that route", "primary")
	go_on.pressed.connect(_advance)
	after.add_child(go_on)


# --------------------------------------------------------------------------
# Intel
# --------------------------------------------------------------------------

func _beat_intel() -> void:
	_body.add_child(_beat_head("INTEL \u00b7 THE ACCURATE VERSION", "What you actually need"))
	_body.add_child(PalimKit.txt(str(_topic.get("explanation", "")), 17, PalimKit.PAPER, 460))
	var index := 1
	for idea in _topic.get("key_ideas", []):
		var card := PalimKit.card(PalimKit.INK_3, 12, 14)
		var row := PalimKit.row(10)
		row.add_child(PalimKit.display(str(index), 20, _tint, 700))
		var label := PalimKit.txt(str(idea), 13, PalimKit.PAPER, 460)
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(label)
		card.add_child(row)
		_body.add_child(card)
		index += 1
	_formula_card()
	_body.add_child(PalimKit.txt(
		"The exam room later will use these exact definitions. The street frame is a way in, not a replacement.",
		10, PalimKit.MUTED, 450))
	_continue("I have the intel")


func _formula_card() -> void:
	var formula: String = str(_topic.get("formula", "none"))
	if formula == "none" or formula.is_empty():
		return
	var card := PalimKit.card(Color(_tint.r, _tint.g, _tint.b, 0.10), 12, 14)
	var col := PalimKit.stack(4)
	col.add_child(PalimKit.eyebrow("CARRY THIS", _tint))
	col.add_child(PalimKit.mono(formula, 15, PalimKit.PAPER))
	card.add_child(col)
	_body.add_child(card)


# --------------------------------------------------------------------------
# Metaphor (five steps)
# --------------------------------------------------------------------------

func _beat_metaphor() -> void:
	var metaphor: Dictionary = _mission.get("metaphor", {})
	_body.add_child(_beat_head("STREET \u2192 SCIENCE", "Two things that rhyme"))
	var street := PalimKit.card(PalimKit.INK_3, 16, 20)
	var scol := PalimKit.stack(6)
	scol.add_child(PalimKit.eyebrow("1 \u00b7 ON THE STREET", PalimKit.MANGO))
	scol.add_child(PalimKit.txt(str(metaphor.get("street", "")), 15, PalimKit.PAPER, 460))
	street.add_child(scol)
	_body.add_child(street)

	var reveal := PalimKit.card(Color(_tint.r, _tint.g, _tint.b, 0.10), 16, 20)
	var rcol := PalimKit.stack(6)
	rcol.add_child(PalimKit.eyebrow("2 \u00b7 WHAT IT IS CALLED", _tint))
	rcol.add_child(PalimKit.display(str(metaphor.get("name", "")), 30, _tint))
	rcol.add_child(PalimKit.txt("the same pattern, with a proper name in the syllabus", 11, PalimKit.MUTED, 500))
	reveal.add_child(rcol)
	_body.add_child(reveal)

	var science := PalimKit.card(PalimKit.INK_3, 16, 20)
	var scicol := PalimKit.stack(6)
	scicol.add_child(PalimKit.eyebrow("3 \u00b7 THE ACCURATE EXPLANATION", PalimKit.SKY))
	scicol.add_child(PalimKit.txt(str(metaphor.get("science", "")), 14, PalimKit.PAPER, 460))
	var check := PalimKit.tag("this is the definition to use", PalimKit.MUTED)
	scicol.add_child(check)
	science.add_child(scicol)
	_body.add_child(science)
	_body.add_child(PalimKit.txt(
		"Next: use it once as a rider, then once as a student. Neither question asks you to repeat the definition.",
		11, PalimKit.MUTED, 450))
	_continue("Use it on the street")


func _beat_challenge(stage: String) -> void:
	var metaphor: Dictionary = _mission.get("metaphor", {})
	var item: Dictionary = metaphor.get(stage, {})
	var title: String = "Apply it" if stage == "apply" else "Test it"
	var kicker: String = "4 \u00b7 IN THE RUN" if stage == "apply" else "5 \u00b7 NO DEFINITIONS"
	_body.add_child(_beat_head(kicker, title))
	_body.add_child(PalimKit.txt(str(item.get("prompt", "")), 17, PalimKit.PAPER, 500))
	var after := PalimKit.stack(10)
	_body.add_child(after)
	var options: Array = item.get("options", [])
	var answer: int = int(item.get("answer", -1))
	var buttons: Array[Button] = []
	for i in options.size():
		var b := Button.new()
		var prefix: String = str(["A", "B", "C", "D"][i]) if i < 4 else str(i + 1)
		b.text = "  %s.  %s" % [prefix, str(options[i])]
		b.custom_minimum_size = Vector2(0, 58)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_font_override("font", PalimKit.ui_font(500))
		b.add_theme_font_size_override("font_size", 14)
		b.add_theme_color_override("font_color", PalimKit.PAPER)
		b.add_theme_color_override("font_hover_color", PalimKit.INK)
		b.add_theme_stylebox_override("normal", _choice_style(PalimKit.INK_3, PalimKit.INK_4))
		b.add_theme_stylebox_override("hover", _choice_style(_tint, _tint))
		b.add_theme_stylebox_override("disabled", _choice_style(PalimKit.INK_3, PalimKit.INK_4))
		b.pressed.connect(_answer_metaphor.bind(i, answer, buttons, after, item))
		buttons.append(b)
		_body.add_child(b)


func _answer_metaphor(picked: int, answer: int, buttons: Array[Button], after: VBoxContainer, item: Dictionary) -> void:
	var right: bool = picked == answer
	if right:
		_metaphor_score += 1
	for i in buttons.size():
		var b: Button = buttons[i]
		b.disabled = true
		if i == answer:
			b.add_theme_stylebox_override("disabled", _choice_style(_tint, _tint))
			b.add_theme_color_override("font_disabled_color", PalimKit.INK)
		elif i == picked:
			b.add_theme_stylebox_override("disabled", _choice_style(PalimKit.CLAY, PalimKit.CLAY))
			b.add_theme_color_override("font_disabled_color", PalimKit.INK)
	var card := PalimKit.card(Color(_tint.r, _tint.g, _tint.b, 0.10) if right else Color(1, 0.48, 0.36, 0.12), 14, 16)
	var col := PalimKit.stack(4)
	col.add_child(PalimKit.eyebrow("Correct" if right else "Not quite", _tint if right else PalimKit.CLAY))
	col.add_child(PalimKit.txt(str(item.get("why", "")), 13, PalimKit.PAPER, 460))
	card.add_child(col)
	after.add_child(card)
	var next := PalimKit.button("Continue", "primary")
	next.pressed.connect(_advance)
	after.add_child(next)


# --------------------------------------------------------------------------
# Diagram, field, worked
# --------------------------------------------------------------------------

func _beat_diagram() -> void:
	_body.add_child(_beat_head("SEE IT", "The shape of the idea"))
	var diagram_card := PalimKit.card(PalimKit.INK_2, 10, 20)
	var view := PalimDiagram.new()
	var data: Dictionary = _topic.get("diagram", {})
	view.setup(str(data.get("kind", "flow")), data.get("labels", []), _tint)
	diagram_card.add_child(view)
	_body.add_child(diagram_card)
	_body.add_child(PalimKit.txt(str(_topic.get("explanation", "")), 12, PalimKit.MUTED, 450))
	_continue()


func _beat_field() -> void:
	_body.add_child(_beat_head("FIELD NOTE", "One real use"))
	for example in _topic.get("examples", []):
		var card := PalimKit.card(PalimKit.INK_3, 16, 18)
		var col := PalimKit.stack(8)
		col.add_child(PalimKit.txt(str(example.get("prompt", "")), 15, PalimKit.PAPER, 650))
		col.add_child(PalimKit.divider())
		col.add_child(PalimKit.txt(str(example.get("detail", "")), 14, _tint, 470))
		card.add_child(col)
		_body.add_child(card)
	_continue()


func _beat_worked() -> void:
	_body.add_child(_beat_head("WORKED EXAMPLE", "Show the working, not the magic"))
	var worked: Dictionary = _topic.get("worked_example", {})
	_body.add_child(PalimKit.txt(str(worked.get("prompt", "")), 17, PalimKit.PAPER, 550))
	_worked_shown = 0
	_worked_box = PalimKit.stack(8)
	_body.add_child(_worked_box)
	_worked_button = PalimKit.button("Show step 1", "quiet")
	_worked_button.pressed.connect(_show_worked_step)
	_body.add_child(_worked_button)


func _show_worked_step() -> void:
	var worked: Dictionary = _topic.get("worked_example", {})
	var steps: Array = worked.get("steps", [])
	if _worked_shown >= steps.size():
		return
	var card := PalimKit.card(PalimKit.INK_3, 12, 14)
	var row := PalimKit.row(10)
	row.add_child(PalimKit.display(str(_worked_shown + 1), 16, _tint, 700))
	var text := PalimKit.txt(str(steps[_worked_shown]), 13, PalimKit.PAPER, 460)
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(text)
	card.add_child(row)
	_worked_box.add_child(card)
	_worked_shown += 1
	if _worked_shown < steps.size():
		_worked_button.text = "Show step %d" % (_worked_shown + 1)
	else:
		_worked_button.text = "Answer revealed"
		_worked_button.disabled = true
		var answer := PalimKit.card(_tint, 14, 14)
		answer.add_child(PalimKit.txt(str(worked.get("answer", "")), 18, PalimKit.INK, 750))
		_worked_box.add_child(answer)
		_continue()


# --------------------------------------------------------------------------
# Guided practice
# --------------------------------------------------------------------------

func _beat_guided() -> void:
	_body.add_child(_beat_head("YOUR TURN", "Type the answer"))
	var guided: Dictionary = _topic.get("guided", {})
	_body.add_child(PalimKit.txt(str(guided.get("prompt", "")), 16, PalimKit.PAPER, 520))
	var input := LineEdit.new()
	input.placeholder_text = "say it plainly"
	input.custom_minimum_size = Vector2(0, 56)
	_body.add_child(input)
	var feedback := PalimKit.stack(6)
	_body.add_child(feedback)
	var hint_count: int = 0
	var row := PalimKit.row(8)
	var check := PalimKit.button("Check answer", "primary")
	check.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(check)
	var hint := PalimKit.small_button("Hint", "quiet")
	hint.pressed.connect(func() -> void:
		if hint_count == 0:
			feedback.add_child(PalimKit.txt("\u2192 " + str(guided.get("hint", "")), 12, PalimKit.MUTED, 450))
		else:
			feedback.add_child(PalimKit.txt("\u2192 Second look: check the form of the answer and the working above.", 12, PalimKit.SKY, 450))
		hint_count += 1)
	row.add_child(hint)
	_body.add_child(row)

	check.pressed.connect(func() -> void:
		var given: String = input.text
		if given.strip_edges().is_empty():
			return
		if _answer_matches(given, str(guided.get("answer", ""))):
			_guided_ok = true
			input.editable = false
			check.disabled = true
			var card := PalimKit.card(_tint, 12, 14)
			card.add_child(PalimKit.txt("Correct. " + str(guided.get("answer", "")), 14, PalimKit.INK, 700))
			feedback.add_child(card)
			var go_on := PalimKit.button("Continue", "primary")
			go_on.pressed.connect(_advance)
			feedback.add_child(go_on)
		else:
			var card := PalimKit.card(PalimKit.CLAY, 12, 14)
			card.add_child(PalimKit.txt("Not yet. Use the hint, then try again.", 13, PalimKit.INK, 650))
			feedback.add_child(card)
			input.text = "")


# --------------------------------------------------------------------------
# Recall rush and exam
# --------------------------------------------------------------------------

func _beat_rush() -> void:
	_body.add_child(_beat_head("RECALL RUSH", "Match before the meter empties"))
	_body.add_child(PalimKit.txt("A wrong pair costs three seconds. The clock is the point.", 12, PalimKit.MUTED, 450))
	var game := PalimRecallRush.new()
	var pairs: Array = _topic.get("challenge", {}).get("pairs", [])
	var bonus: int = 10 if Progress.skill_unlocked("sharp_eye") else 0
	game.setup(pairs, _tint, bonus)
	_body.add_child(game)
	var after := PalimKit.stack(10)
	_body.add_child(after)
	game.finished.connect(func(score: int, total: int, passed: bool) -> void:
		_challenge_ok = passed
		var card := PalimKit.card(PalimKit.INK_3, 14, 14)
		var col := PalimKit.stack(4)
		col.add_child(PalimKit.eyebrow("CLEAN SWEEP" if passed else "PAIRS MATCHED", _tint if passed else PalimKit.CLAY))
		col.add_child(PalimKit.txt("%d of %d. %s" % [score, total,
			"The terms are yours." if passed else "The rest will come back in recall."], 13, PalimKit.PAPER, 480))
		card.add_child(col)
		after.add_child(card)
		var next := PalimKit.button("Continue", "primary")
		next.pressed.connect(_advance)
		after.add_child(next))


func _beat_exam() -> void:
	_body.add_child(_beat_head("EXAM ROOM", "No hints in here"))
	_body.add_child(PalimKit.txt("Every answer is explained. The result is recorded against this topic.", 12, PalimKit.MUTED, 450))
	var quiz := PalimQuiz.new()
	quiz.setup(_topic.get("quiz", []), _tint)
	_body.add_child(quiz)
	var after := PalimKit.stack(10)
	_body.add_child(after)
	quiz.finished.connect(func(correct: int, total: int, marks: int) -> void:
		_accuracy = float(correct) / float(maxi(total, 1))
		if not _recorded:
			_result = Progress.record_episode(topic_id, _accuracy, _guided_ok, _challenge_ok, _bonus_xp, _choice_id)
			_recorded = true
		var card := PalimKit.card(PalimKit.INK_3, 16, 18)
		var col := PalimKit.stack(6)
		col.add_child(PalimKit.eyebrow("EXAM RESULT", _tint))
		col.add_child(PalimKit.display("%d / %d correct" % [correct, total], 26))
		col.add_child(PalimKit.txt("+%d mastery \u00b7 +%d XP \u00b7 %d marks" % [
			int(_result.get("mastery", 0)) - int(_result.get("before", 0)),
			int(_result.get("xp", 0)), marks], 12, PalimKit.MUTED, 450))
		card.add_child(col)
		after.add_child(card)
		var next := PalimKit.button("Debrief", "primary")
		next.pressed.connect(_advance)
		after.add_child(next))


# --------------------------------------------------------------------------
# Debrief and recall
# --------------------------------------------------------------------------

func _beat_debrief() -> void:
	var debrief: Dictionary = _mission.get("debrief", {})
	_body.add_child(_beat_head("DEBRIEF", "What the run changed"))
	var card := PalimKit.card(PalimKit.INK_3, 16, 20)
	var col := PalimKit.stack(8)
	col.add_child(PalimKit.eyebrow("YOUR CALL", _tint))
	col.add_child(PalimKit.txt(str(_choice.get("label", "You took the run.")), 14, PalimKit.PAPER, 600))
	col.add_child(player_line(str(_choice.get("line", ""))))
	var reply: Dictionary = _choice.get("reply", {})
	if not reply.is_empty():
		col.add_child(_bubble(str(reply.get("who", "")), str(reply.get("line", ""))))
	card.add_child(col)
	if not _choice.is_empty():
		_body.add_child(card)

	if not level_summary.is_empty():
		var walked := PalimKit.card(Color(_tint.r, _tint.g, _tint.b, 0.10), 14, 16)
		var wcol := PalimKit.stack(4)
		wcol.add_child(PalimKit.eyebrow("WHAT YOU WALKED", _tint))
		wcol.add_child(PalimKit.txt(
			"%d/%d locks opened \u00b7 %d/%d artifacts carried \u00b7 %d:%02d in the district" % [
				int(level_summary.get("gates", 0)), int(level_summary.get("gates_total", 0)),
				int(level_summary.get("artifacts", 0)), int(level_summary.get("artifacts_total", 0)),
				int(level_summary.get("seconds", 0)) / 60, int(level_summary.get("seconds", 0)) % 60],
			12, PalimKit.PAPER, 500))
		walked.add_child(wcol)
		_body.add_child(walked)

	_body.add_child(_bubble(str(_mission.get("giver", "")), str(debrief.get("giver", ""))))
	_body.add_child(_bubble(str(_mission.get("crew", "")), str(debrief.get("crew", ""))))

	var summary := PalimKit.card(Color(_tint.r, _tint.g, _tint.b, 0.10), 16, 18)
	var scol := PalimKit.stack(6)
	scol.add_child(PalimKit.eyebrow("RUN RECORD", _tint))
	scol.add_child(PalimKit.txt("Mastery %d%% \u00b7 exam %d%% \u00b7 metaphor %d/2 \u00b7 %s" % [
		Progress.mastery(topic_id), int(round(_accuracy * 100.0)), _metaphor_score,
		"clean sweep" if _challenge_ok else "rush unfinished"], 13, PalimKit.PAPER, 500))
	var reward: Dictionary = _mission.get("reward", {})
	scol.add_child(PalimKit.txt("Item added to the kit: %s. Focus left: %d." % [
		str(reward.get("item", "token")), _focus], 11, PalimKit.MUTED, 450))
	summary.add_child(scol)
	_body.add_child(summary)

	_body.add_child(PalimKit.txt(str(_topic.get("episode", {}).get("resolution", "")), 15, PalimKit.PAPER, 470))
	_body.add_child(PalimKit.txt(str(debrief.get("next", "")), 11, PalimKit.MUTED, 450))

	var row := PalimKit.row(8)
	var back_btn := PalimKit.button("Back to the board", "primary")
	back_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	back_btn.pressed.connect(back)
	row.add_child(back_btn)
	var next_btn := PalimKit.button("Recall", "quiet")
	next_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	next_btn.pressed.connect(_advance)
	row.add_child(next_btn)
	_body.add_child(row)


func _beat_recall() -> void:
	_body.add_child(_beat_head("RECALL KEPT", "Nothing learned disappears"))
	_body.add_child(PalimKit.display(str(_topic.get("episode", {}).get("recall_prompt", "")), 24))
	var due: int = Progress.next_due_day(topic_id)
	if due > 0:
		var card := PalimKit.card(PalimKit.INK_3, 14, 16)
		var col := PalimKit.stack(4)
		col.add_child(PalimKit.eyebrow("SCHEDULED", PalimKit.MUTED))
		col.add_child(PalimKit.txt("This mission returns to your recall board %s." % Progress.due_label(due), 13, PalimKit.PAPER, 500))
		card.add_child(col)
		_body.add_child(card)
	var row := PalimKit.row(8)
	var share := PalimKit.button("Make a run card", "violet")
	share.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	share.pressed.connect(func() -> void:
		var screen: PalimScreen = ShareScreen.new()
		screen.topic_id = topic_id
		go(screen))
	row.add_child(share)
	var home := PalimKit.button("Motor park", "quiet")
	home.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	home.pressed.connect(func() -> void:
		if app != null and app.has_method("go_home"):
			app.call("go_home"))
	row.add_child(home)
	_body.add_child(row)


# --------------------------------------------------------------------------
# Answer matching
# --------------------------------------------------------------------------

func _normalize(value: String) -> String:
	var text: String = value.to_lower().strip_edges()
	for token in [" ", ",", ".", "\u00b0", "\u2013", "%"]:
		text = text.replace(token, "")
	return text


func _answer_matches(given: String, expected: String) -> bool:
	var g: String = _normalize(given)
	var e: String = _normalize(expected)
	if g == e:
		return true
	if e.contains(",") and g.contains(","):
		var expected_parts: PackedStringArray = e.split(",", false)
		var given_parts: PackedStringArray = g.split(",", false)
		if expected_parts.size() == given_parts.size():
			var all_found: bool = true
			for part in expected_parts:
				if not given_parts.has(part):
					all_found = false
			if all_found:
				return true
	if e.is_valid_float() and g.is_valid_float():
		return absf(g.to_float() - e.to_float()) <= maxf(0.01, absf(e.to_float()) * 0.01)
	return false
