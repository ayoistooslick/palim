extends PalimScreen
## One episode = twelve beats: story, conflict, mission, concept, diagram,
## example, worked example, guided practice, recall rush, exam quiz, resolution,
## recall record. Progress is saved the moment the quiz is finished.

const ShareScreen := preload("res://scripts/ui/screens/share_screen.gd")

var _topic: Dictionary = {}
var _beats: Array = []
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


func build() -> void:
	_topic = Content.topic(topic_id)
	if _topic.is_empty():
		page("Episode missing", "PALIM", true)
		return
	_beats = _topic.get("episode", {}).get("beats", [])
	var subject_id: String = str(_topic.get("subject", ""))
	var subject: Dictionary = Content.subject(subject_id)
	var kicker: String = "%s \u00b7 %s" % [str(subject.get("name", "")).to_upper(), str(_topic.get("section", "")).to_upper()]
	var box := page(str(_topic.get("title", "")), kicker, true)

	var tracker := PalimKit.stack(8)
	_dots = PalimKit.row(5)
	_dots.add_theme_constant_override("separation", 5)
	_step_label = PalimKit.txt("", 11, PalimKit.MUTED, 600)
	tracker.add_child(_step_label)
	tracker.add_child(_dots)
	box.add_child(tracker)

	_body = PalimKit.stack(18)
	_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_child(_body)

	_render_beat()


# --------------------------------------------------------------------------
# Beat frame
# --------------------------------------------------------------------------

func _render_beat() -> void:
	if _index >= _beats.size():
		_finish_episode()
		return
	for child in _body.get_children():
		child.queue_free()
	_update_tracker()
	var beat: Dictionary = _beats[_index]
	var kind: String = str(beat.get("type", "story"))
	scroll_to_top()
	match kind:
		"story":
			_beat_story(beat, false)
		"briefing":
			_beat_briefing(beat)
		"concept":
			_beat_concept(beat)
		"diagram":
			_beat_diagram(beat)
		"example":
			_beat_example(beat)
		"worked":
			_beat_worked(beat)
		"guided":
			_beat_guided(beat)
		"challenge":
			_beat_challenge(beat)
		"quiz":
			_beat_quiz(beat)
		"recall":
			_beat_recall(beat)
		_:
			_beat_story(beat, true)


func _update_tracker() -> void:
	if _dots == null:
		return
	for child in _dots.get_children():
		child.queue_free()
	for i in _beats.size():
		var pip := ColorRect.new()
		pip.custom_minimum_size = Vector2(0, 4)
		pip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if i < _index:
			pip.color = PalimKit.LIME
		elif i == _index:
			pip.color = PalimKit.PAPER
		else:
			pip.color = PalimKit.INK_4
		_dots.add_child(pip)
	_step_label.text = "BEAT %d OF %d \u00b7 %s" % [
		mini(_index + 1, _beats.size()), _beats.size(),
		str(_beats[_index].get("title", "")).to_upper()]


func _advance() -> void:
	_index += 1
	_render_beat()


func _beat_header(title: String, tint: Color = PalimKit.LIME) -> Control:
	var col := PalimKit.stack(4)
	col.add_child(PalimKit.eyebrow(title, tint))
	return col


func _mentor_chip() -> Control:
	var row := PalimKit.row(10)
	var pip := ColorRect.new()
	pip.color = PalimKit.VIOLET.lightened(0.3)
	pip.custom_minimum_size = Vector2(4, 28)
	pip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(pip)
	var col := PalimKit.stack(2)
	col.add_child(PalimKit.txt(str(_topic.get("episode", {}).get("mentor", "")), 13, PalimKit.PAPER, 600))
	var world: String = str(_topic.get("episode", {}).get("world", ""))
	if world != "":
		col.add_child(PalimKit.txt(world, 12, PalimKit.MUTED, 450))
	row.add_child(col)
	return row


# --------------------------------------------------------------------------
# Beats
# --------------------------------------------------------------------------

func _beat_story(beat: Dictionary, plain: bool) -> void:
	if plain:
		_body.add_child(_beat_header("Story", PalimKit.CLAY))
		_body.add_child(PalimKit.display(str(beat.get("title", "")), 26))
		_body.add_child(PalimKit.txt(str(beat.get("text", "")), 17, PalimKit.PAPER, 450))
		_continue_button("Continue")
		return
	_body.add_child(_beat_header(str(beat.get("title", "Story")), PalimKit.CLAY))
	_body.add_child(_mentor_chip())
	_body.add_child(PalimKit.txt(str(beat.get("text", "")), 18, PalimKit.PAPER, 450))
	if _index == 0:
		var objective := PalimKit.card(PalimKit.INK_2, 16, 16)
		var col := PalimKit.stack(6)
		col.add_child(PalimKit.eyebrow("TONIGHT YOU WILL", PalimKit.LIME))
		for item in _topic.get("objectives", []):
			col.add_child(PalimKit.txt("\u2022 " + str(item), 14, PalimKit.PAPER, 450))
		objective.add_child(col)
		_body.add_child(objective)
	_continue_button("Continue")


func _beat_briefing(beat: Dictionary) -> void:
	_body.add_child(_beat_header("Mission", PalimKit.LIME))
	_body.add_child(PalimKit.display(str(beat.get("title", "Tonight's mission")), 28))
	_body.add_child(PalimKit.txt(str(beat.get("text", "")), 18, PalimKit.PAPER, 450))
	var card := PalimKit.card(PalimKit.INK_2, 16, 16)
	var col := PalimKit.stack(6)
	col.add_child(PalimKit.eyebrow("THE CONCEPT YOU NEED", PalimKit.MUTED))
	col.add_child(PalimKit.txt(str(_topic.get("section", "")), 15, PalimKit.PAPER, 550))
	card.add_child(col)
	_body.add_child(card)
	_continue_button("Accept the mission")


func _beat_concept(beat: Dictionary) -> void:
	_body.add_child(_beat_header("The idea", PalimKit.LIME))
	_body.add_child(PalimKit.txt(str(_topic.get("explanation", "")), 18, PalimKit.PAPER, 450))
	var index := 1
	for idea in _topic.get("key_ideas", []):
		var card := PalimKit.card(PalimKit.INK_2, 16, 16)
		var row := PalimKit.row(14)
		var number := PalimKit.display(str(index), 26, PalimKit.LIME, 640)
		number.custom_minimum_size = Vector2(28, 0)
		row.add_child(number)
		var text := PalimKit.txt(str(idea), 15, PalimKit.PAPER, 450)
		text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(text)
		card.add_child(row)
		_body.add_child(card)
		index += 1
	_formula_card()
	_continue_button("I have the idea")


func _formula_card() -> void:
	var formula: String = str(_topic.get("formula", "none"))
	if formula == "none" or formula.is_empty():
		return
	var card := PalimKit.card(PalimKit.INK_2, 16, 16)
	var col := PalimKit.stack(6)
	col.add_child(PalimKit.eyebrow("CARRY THIS", PalimKit.MUTED))
	col.add_child(PalimKit.mono(formula, 18, PalimKit.LIME))
	card.add_child(col)
	_body.add_child(card)


func _beat_diagram(beat: Dictionary) -> void:
	_body.add_child(_beat_header("See it", PalimKit.LIME))
	var diagram_card := PalimKit.card(PalimKit.INK_2, 12, 18)
	var view := PalimDiagram.new()
	var data: Dictionary = _topic.get("diagram", {})
	view.setup(str(data.get("kind", "flow")), data.get("labels", []), PalimKit.subject_color(str(_topic.get("subject", ""))))
	diagram_card.add_child(view)
	_body.add_child(diagram_card)
	_body.add_child(PalimKit.txt(str(_topic.get("explanation", "")), 15, PalimKit.MUTED, 450))
	_continue_button("Continue")


func _beat_example(beat: Dictionary) -> void:
	_body.add_child(_beat_header("In the field", PalimKit.LIME))
	for example in _topic.get("examples", []):
		var card := PalimKit.card(PalimKit.INK_2, 18, 18)
		var col := PalimKit.stack(8)
		col.add_child(PalimKit.txt(str(example.get("prompt", "")), 16, PalimKit.PAPER, 600))
		col.add_child(PalimKit.divider())
		col.add_child(PalimKit.txt(str(example.get("detail", "")), 15, PalimKit.LIME, 450))
		card.add_child(col)
		_body.add_child(card)
	_continue_button("Continue")


func _beat_worked(beat: Dictionary) -> void:
	_body.add_child(_beat_header("Worked example", PalimKit.LIME))
	var worked: Dictionary = _topic.get("worked_example", {})
	_body.add_child(PalimKit.txt(str(worked.get("prompt", "")), 18, PalimKit.PAPER, 550))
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
	var card := PalimKit.card(PalimKit.INK_2, 14, 14)
	var row := PalimKit.row(12)
	var number := PalimKit.display(str(_worked_shown + 1), 18, PalimKit.LIME, 640)
	number.custom_minimum_size = Vector2(20, 0)
	row.add_child(number)
	var text := PalimKit.txt(str(steps[_worked_shown]), 14, PalimKit.PAPER, 450)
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
		var answer := PalimKit.card(PalimKit.LIME, 16, 16)
		answer.add_child(PalimKit.txt(str(worked.get("answer", "")), 18, PalimKit.INK, 700))
		_worked_box.add_child(answer)
		_continue_button("Continue")


func _beat_guided(beat: Dictionary) -> void:
	_body.add_child(_beat_header("Your turn", PalimKit.LIME))
	var guided: Dictionary = _topic.get("guided", {})
	_body.add_child(PalimKit.txt(str(guided.get("prompt", "")), 17, PalimKit.PAPER, 550))
	var input := LineEdit.new()
	input.placeholder_text = "Type your answer"
	input.custom_minimum_size = Vector2(0, 54)
	_body.add_child(input)
	var feedback := PalimKit.stack(6)
	_body.add_child(feedback)
	var hint_row := PalimKit.row(10)
	var check := PalimKit.button("Check answer", "primary")
	hint_row.add_child(check)
	var hint := PalimKit.small_button("Hint", "quiet")
	hint.pressed.connect(func() -> void:
		feedback.add_child(PalimKit.txt("\u2192 " + str(guided.get("hint", "")), 13, PalimKit.MUTED, 450)))
	hint_row.add_child(hint)
	_body.add_child(hint_row)

	check.pressed.connect(func() -> void:
		var given: String = input.text
		if given.strip_edges().is_empty():
			return
		if _answer_matches(given, str(guided.get("answer", ""))):
			_guided_ok = true
			input.editable = false
			check.disabled = true
			var card := PalimKit.card(PalimKit.LIME, 14, 14)
			card.add_child(PalimKit.txt("Correct. " + str(guided.get("answer", "")), 15, PalimKit.INK, 650))
			feedback.add_child(card)
			_continue_button("Continue")
		else:
			var card := PalimKit.card(PalimKit.CLAY, 14, 14)
			card.add_child(PalimKit.txt("Not yet. Use the hint, then try again.", 14, PalimKit.INK, 600))
			feedback.add_child(card)
			input.text = "")


func _beat_challenge(beat: Dictionary) -> void:
	_body.add_child(_beat_header("Recall rush", PalimKit.LIME))
	_body.add_child(PalimKit.txt("Match each term to its meaning. Wrong pairs cost three seconds.", 14, PalimKit.MUTED, 450))
	var game := PalimRecallRush.new()
	var pairs: Array = _topic.get("challenge", {}).get("pairs", [])
	_body.add_child(game)
	game.setup(pairs, PalimKit.subject_color(str(_topic.get("subject", ""))))
	var after := PalimKit.stack(10)
	_body.add_child(after)
	game.finished.connect(func(score: int, total: int, passed: bool) -> void:
		_challenge_ok = passed
		var card := PalimKit.card(PalimKit.INK_2, 16, 16)
		var col := PalimKit.stack(4)
		col.add_child(PalimKit.eyebrow("RECALL RUSH", PalimKit.LIME if passed else PalimKit.CLAY))
		col.add_child(PalimKit.txt(
			"%d of %d pairs matched.%s" % [score, total, "" if passed else " Run it again if you want the clean sweep."],
			15, PalimKit.PAPER, 500))
		card.add_child(col)
		after.add_child(card)
		var next := PalimKit.button("Continue", "primary")
		next.pressed.connect(_advance)
		after.add_child(next))


func _beat_quiz(beat: Dictionary) -> void:
	_body.add_child(_beat_header("Exam room", PalimKit.LIME))
	_body.add_child(PalimKit.txt("Answer every question, then read why.", 14, PalimKit.MUTED, 450))
	var quiz := PalimQuiz.new()
	quiz.setup(_topic.get("quiz", []), PalimKit.subject_color(str(_topic.get("subject", ""))))
	_body.add_child(quiz)
	var after := PalimKit.stack(10)
	_body.add_child(after)
	quiz.finished.connect(func(correct: int, total: int, marks: int) -> void:
		_accuracy = float(correct) / float(maxi(total, 1))
		if not _recorded:
			_result = Progress.record_episode(topic_id, _accuracy, _guided_ok, _challenge_ok)
			_recorded = true
		var card := PalimKit.card(PalimKit.INK_2, 18, 18)
		var col := PalimKit.stack(8)
		col.add_child(PalimKit.eyebrow("EXAM RESULT", PalimKit.LIME))
		col.add_child(PalimKit.display("%d / %d correct" % [correct, total], 26))
		col.add_child(PalimKit.txt(
			"+%d mastery \u00b7 +%d XP \u00b7 %d marks earned" % [
				int(_result.get("mastery", 0)) - int(_result.get("before", 0)),
				int(_result.get("xp", 0)), marks], 14, PalimKit.MUTED, 450))
		card.add_child(col)
		after.add_child(card)
		var next := PalimKit.button("Continue", "primary")
		next.pressed.connect(_advance)
		after.add_child(next))


func _beat_recall(beat: Dictionary) -> void:
	_body.add_child(_beat_header("Recall kept", PalimKit.LIME))
	var cue: String = str(_topic.get("episode", {}).get("recall_prompt", ""))
	_body.add_child(PalimKit.display(cue, 24))
	var due: int = Progress.next_due_day(topic_id)
	if due > 0:
		var card := PalimKit.card(PalimKit.INK_2, 16, 16)
		var col := PalimKit.stack(6)
		col.add_child(PalimKit.eyebrow("SCHEDULED", PalimKit.MUTED))
		col.add_child(PalimKit.txt(
			"This topic returns to your recall card %s." % Progress.due_label(due),
			15, PalimKit.PAPER, 500))
		card.add_child(col)
		_body.add_child(card)

	var share_row := PalimKit.row(10)
	var share := PalimKit.button("Make a share card", "violet")
	share.pressed.connect(func() -> void:
		var screen: PalimScreen = ShareScreen.new()
		screen.topic_id = topic_id
		go(screen))
	share_row.add_child(share)
	var recall_now := PalimKit.button("Back to subject", "quiet")
	recall_now.pressed.connect(back)
	share_row.add_child(recall_now)
	_body.add_child(share_row)
	_body.add_child(PalimKit.txt(str(_topic.get("episode", {}).get("resolution", "")), 15, PalimKit.MUTED, 450))


func _finish_episode() -> void:
	back()


func _continue_button(text: String) -> void:
	var b := PalimKit.button(text, "primary")
	b.pressed.connect(_advance)
	_body.add_child(b)
	_body.add_child(PalimKit.spacer(10))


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
