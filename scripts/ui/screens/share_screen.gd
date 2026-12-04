extends PalimScreen
## A recall card you can keep or send. The PNG is a real 1080x1350 render.

var _caption: String = ""
var _path: String = ""


func build() -> void:
	var topic: Dictionary = Content.topic(topic_id)
	if topic.is_empty():
		page("Topic missing", "PALIM", true)
		return
	var subject_id: String = str(topic.get("subject", ""))
	var subject: Dictionary = Content.subject(subject_id)
	var subject_name: String = str(subject.get("name", "PALIM"))
	var tint: Color = PalimKit.subject_color(subject_id)
	var box := page("Share card", subject_name.to_upper(), true)

	_caption = PalimShare.caption(topic, Progress.mastery(topic_id), subject_name)

	var holder := PalimKit.card(PalimKit.INK_2, 10, 20)
	var preview := TextureRect.new()
	preview.custom_minimum_size = Vector2(0, 420)
	preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	holder.add_child(preview)
	box.add_child(holder)

	var status := PalimKit.txt("Rendering the card\u2026", 13, PalimKit.MUTED, 450)
	box.add_child(status)

	_path = PalimShare.file_name_for(topic_id)
	var ok: bool = await PalimShare.render_card(topic, Progress.mastery(topic_id), subject_name, tint, _path)
	if ok:
		var image := Image.load_from_file(ProjectSettings.globalize_path(_path))
		if image != null:
			preview.texture = ImageTexture.create_from_image(image)
		status.text = "Saved on this device as palim-%s.png" % topic_id.replace(".", "-")
	else:
		status.text = "Could not render the image on this device. The caption still works."

	var caption_card := PalimKit.card(PalimKit.INK_3, 16, 16)
	var caption_col := PalimKit.stack(8)
	caption_col.add_child(PalimKit.eyebrow("CAPTION", PalimKit.MUTED))
	caption_col.add_child(PalimKit.txt(_caption, 13, PalimKit.PAPER, 450))
	caption_card.add_child(caption_col)
	box.add_child(caption_card)

	var actions := PalimKit.row(10)
	var share := PalimKit.button("Share", "primary")
	share.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	share.pressed.connect(func() -> void:
		var shared: bool = PalimShare.share_text(_caption)
		toast("Shared" if shared else "Caption copied to the clipboard"))
	actions.add_child(share)
	var copy := PalimKit.button("Copy caption", "quiet")
	copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	copy.pressed.connect(func() -> void:
		DisplayServer.clipboard_set(_caption)
		toast("Caption copied"))
	actions.add_child(copy)
	box.add_child(actions)

	box.add_child(PalimKit.txt(
		"Privacy: the card contains your topic and mastery only. No name, no account, no location.",
		12, PalimKit.MUTED, 450))
