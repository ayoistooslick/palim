class_name PalimShare
extends RefCounted
## Shareable recall cards.
## Renders a real 1080x1350 PNG from the topic, then hands a caption to the
## Android share sheet (falling back to the clipboard on desktop, which is what
## the headless test harness can verify).

const CARD_SIZE := Vector2i(1080, 1350)


static func caption(topic: Dictionary, mastery: int, subject_name: String) -> String:
	var lines: Array[String] = []
	lines.append("PALIM \u00b7 NOTHING LEARNED DISAPPEARS.")
	lines.append("%s: %s" % [subject_name, str(topic.get("title", "Topic"))])
	lines.append(str(topic.get("explanation", "")))
	var formula: String = str(topic.get("formula", "none"))
	if formula != "none" and not formula.is_empty():
		lines.append("Formula: " + formula)
	lines.append("Mastery %d%% on this topic." % mastery)
	return "\n".join(lines)


static func file_name_for(topic_id: String) -> String:
	var safe: String = topic_id.replace(".", "-")
	return "user://palim-%s.png" % safe


static func render_card(topic: Dictionary, mastery: int, subject_name: String, subject_color: Color, file_path: String) -> bool:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	if tree == null:
		return false
	var viewport := SubViewport.new()
	viewport.size = CARD_SIZE
	viewport.disable_3d = true
	viewport.transparent_bg = false
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	tree.root.add_child(viewport)

	var background := ColorRect.new()
	background.color = PalimKit.INK
	background.size = Vector2(CARD_SIZE)
	viewport.add_child(background)

	var frame := MarginContainer.new()
	frame.set_anchors_preset(Control.PRESET_FULL_RECT)
	frame.add_theme_constant_override("margin_left", 84)
	frame.add_theme_constant_override("margin_right", 84)
	frame.add_theme_constant_override("margin_top", 96)
	frame.add_theme_constant_override("margin_bottom", 90)
	viewport.add_child(frame)

	var column := PalimKit.stack(26)
	frame.add_child(column)

	column.add_child(PalimKit.eyebrow("PALIM \u00b7 WAEC 2026/2027", subject_color))
	column.add_child(PalimKit.txt(subject_name.to_upper(), 20, PalimKit.MUTED, 600))
	column.add_child(PalimKit.display(str(topic.get("title", "")), 68))
	column.add_child(PalimKit.divider(subject_color))
	column.add_child(PalimKit.txt(str(topic.get("explanation", "")), 30, PalimKit.PAPER, 430))

	var formula: String = str(topic.get("formula", "none"))
	if formula != "none" and not formula.is_empty():
		var formula_card := PalimKit.card(PalimKit.INK_2, 28, 24)
		formula_card.add_child(PalimKit.mono(formula, 30, subject_color))
		column.add_child(formula_card)

	column.add_child(PalimKit.grow())

	var stats := PalimKit.row(20)
	var mastery_card := PalimKit.card(PalimKit.INK_3, 24, 20)
	var mastery_col := PalimKit.stack(6)
	mastery_col.add_child(PalimKit.txt("MASTERY", 16, PalimKit.MUTED, 700))
	mastery_col.add_child(PalimKit.display("%d%%" % mastery, 54, subject_color))
	mastery_card.add_child(mastery_col)
	mastery_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stats.add_child(mastery_card)

	var recall_card := PalimKit.card(PalimKit.INK_3, 24, 20)
	var recall_col := PalimKit.stack(6)
	recall_col.add_child(PalimKit.txt("RECALL CUE", 16, PalimKit.MUTED, 700))
	var cue: String = str(topic.get("episode", {}).get("recall_prompt", topic.get("explanation", "")))
	recall_col.add_child(PalimKit.txt(cue.substr(0, 90), 20, PalimKit.PAPER, 500))
	recall_card.add_child(recall_col)
	recall_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stats.add_child(recall_card)
	column.add_child(stats)

	column.add_child(PalimKit.txt("Nothing learned disappears.", 22, PalimKit.MUTED, 500))

	await tree.process_frame
	await tree.process_frame
	await RenderingServer.frame_post_draw
	var image: Image = viewport.get_texture().get_image()
	viewport.queue_free()
	if image == null:
		return false
	return image.save_png(file_path) == OK


static func share_text(text: String) -> bool:
	if OS.get_name() == "Android":
		var shared: bool = _android_share(text)
		if shared:
			return true
	DisplayServer.clipboard_set(text)
	return false


static func _android_share(text: String) -> bool:
	var godot_class: Variant = JavaClassWrapper.wrap("org.godotengine.godot.Godot")
	if godot_class == null:
		return false
	var activity: Variant = godot_class.getActivity()
	if activity == null:
		return false
	var intent_class: Variant = JavaClassWrapper.wrap("android.content.Intent")
	if intent_class == null:
		return false
	var intent: Variant = intent_class.new()
	if intent == null:
		return false
	intent.setAction("android.intent.action.SEND")
	intent.setType("text/plain")
	intent.putExtra("android.intent.extra.TEXT", text)
	intent.putExtra("android.intent.extra.SUBJECT", "PALIM recall card")
	var chooser: Variant = intent_class.createChooser(intent, "Share your recall")
	activity.startActivity(chooser)
	return true
