class_name PalimWorldMap
extends Control
## The route: five district nodes joined by night roads, with the motor park
## at the centre. Tap a district to open it.

signal district_selected(district_id: String)

var compact: bool = false
var focus_id: String = ""
var _progress: Dictionary = {}
var _t: float = 0.0
var _hover: String = ""


func setup(progress_map: Dictionary, is_compact: bool = false, focus: String = "") -> void:
	_progress = progress_map
	compact = is_compact
	focus_id = focus
	custom_minimum_size = Vector2(0, 270 if compact else 430)
	queue_redraw()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	resized.connect(queue_redraw)
	set_process(true)


func _process(delta: float) -> void:
	_t += delta
	if bool(Progress.profile.get("settings", {}).get("reduce_motion", false)):
		return
	queue_redraw()


func _node_position(d: Dictionary) -> Vector2:
	var pad: float = 46.0 if compact else 58.0
	return Vector2(pad + float(d.get("x", 0.5)) * (size.x - pad * 2.0),
		pad + float(d.get("y", 0.5)) * (size.y - pad * 2.0))


func _hq_position() -> Vector2:
	return Vector2(size.x * 0.52, size.y * 0.93)


func _draw() -> void:
	if size.x < 40.0 or size.y < 40.0:
		return
	# river
	var river := PackedVector2Array()
	for i in 22:
		var t: float = float(i) / 21.0
		river.append(Vector2(size.x * (0.02 + t * 0.96), size.y * (0.50 + sin(t * 5.0) * 0.055 + t * 0.06)))
	for i in river.size() - 1:
		draw_line(river[i], river[i + 1], Color(0.30, 0.55, 0.72, 0.16), 10.0, true)
		draw_line(river[i], river[i + 1], Color(0.36, 0.64, 0.82, 0.28), 1.4, true)
	# grid texture
	for i in 7:
		var x: float = size.x * float(i) / 6.0
		draw_line(Vector2(x, 0), Vector2(x, size.y), Color(1, 1, 1, 0.025), 1.0)
	for j in 6:
		var y: float = size.y * float(j) / 5.0
		draw_line(Vector2(0, y), Vector2(size.x, y), Color(1, 1, 1, 0.025), 1.0)

	var hq := _hq_position()
	# roads
	for d in Content.districts():
		var p := _node_position(d)
		var mid := Vector2((p.x + hq.x) * 0.5 + 14.0, (p.y + hq.y) * 0.5 - 26.0)
		_road(hq, mid, p)
	# motor park
	draw_circle(hq, 16.0 if not compact else 13.0, Color("1A2030"))
	draw_circle(hq, 16.0 if not compact else 13.0, Color(1, 1, 1, 0.12))
	draw_arc(hq, 22.0 if not compact else 18.0, 0, TAU, 32, Color(PalimKit.PAPER.r, PalimKit.PAPER.g, PalimKit.PAPER.b, 0.25), 1.2, true)
	_text_center(hq, "HQ", 11, PalimKit.PAPER)
	if not compact:
		_text_center(hq + Vector2(0, 30), "PALIM MOTOR PARK", 8, PalimKit.MUTED)

	var index: int = 1
	for d in Content.districts():
		var id: String = str(d.get("id", ""))
		var p := _node_position(d)
		var tint: Color = PalimKit.accent_color(str(d.get("accent", "lime")))
		var info: Dictionary = _progress.get(id, {})
		var mastery: float = float(info.get("mastery", 0))
		var done: int = int(info.get("done", 0))
		var total: int = int(info.get("total", 0))
		var focused: bool = id == focus_id
		var pulse: float = 1.0
		if focused:
			pulse = 1.0 + 0.06 * sin(_t * 2.4)
		# halo
		draw_circle(p, (30.0 if compact else 40.0) * pulse, Color(tint.r, tint.g, tint.b, 0.10))
		if focused:
			draw_arc(p, (34.0 if compact else 44.0) * pulse, 0, TAU, 40, Color(tint.r, tint.g, tint.b, 0.45), 1.4, true)
		# mastery ring
		draw_arc(p, 24.0 if not compact else 20.0, -PI * 0.5, -PI * 0.5 + TAU * clampf(mastery / 100.0, 0.0, 1.0),
			40, tint, 3.0, true)
		draw_circle(p, 19.0 if not compact else 15.0, Color("10141F"))
		draw_arc(p, 19.0 if not compact else 15.0, 0, TAU, 32, Color(tint.r, tint.g, tint.b, 0.55), 1.0, true)
		_text_center(p, PalimKit.subject_glyph(id), 16 if not compact else 12, tint)
		# index pip
		if not compact:
			draw_circle(p + Vector2(18, -18), 9.0, PalimKit.INK_3)
			_text_center(p + Vector2(18, -18), str(index), 8, PalimKit.PAPER)
		_label(d, p, tint, done, total)
		index += 1


func _road(from: Vector2, control: Vector2, to: Vector2) -> void:
	var pts := PackedVector2Array()
	for i in 21:
		var t: float = float(i) / 20.0
		var a := from.lerp(control, t)
		var b := control.lerp(to, t)
		pts.append(a.lerp(b, t))
	for i in pts.size() - 1:
		draw_line(pts[i], pts[i + 1], Color(0, 0, 0, 0.5), 6.0, true)
		draw_line(pts[i], pts[i + 1], Color(0.72, 0.76, 0.86, 0.18), 2.0, true)
	for i in range(2, pts.size() - 2, 5):
		draw_circle(pts[i], 1.4, Color(1, 1, 1, 0.22))


func _label(d: Dictionary, p: Vector2, tint: Color, done: int, total: int) -> void:
	var id: String = str(d.get("id", ""))
	var name: String = str(d.get("name", ""))
	var offset := Vector2(0, 40)
	if id == "english":
		offset = Vector2(6, 38)
	elif id == "physics":
		offset = Vector2(2, 40)
	elif id == "biology":
		offset = Vector2(0, 40)
	elif id == "chemistry":
		offset = Vector2(-20, 40)
	elif id == "mathematics":
		offset = Vector2(-6, -50 if compact else -64)
	var center := p + offset
	_text_center(center, name, 11 if compact else 12, PalimKit.PAPER)
	if not compact:
		_text_center(center + Vector2(0, 14), "%d/%d kept" % [done, total], 9, tint)


func _text_center(center: Vector2, text: String, size_px: int, color: Color) -> void:
	var font: Font = PalimKit.ui_font(700)
	var w: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size_px).x
	draw_string(font, Vector2(center.x - w * 0.5, center.y + size_px * 0.35), text,
		HORIZONTAL_ALIGNMENT_LEFT, -1, size_px, color)


func _gui_input(event: InputEvent) -> void:
	var point := Vector2.INF
	if event is InputEventScreenTouch and event.pressed:
		point = (event as InputEventScreenTouch).position
	elif event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		point = (event as InputEventMouseButton).position
	if point == Vector2.INF:
		return
	var best: String = ""
	var best_distance: float = 46.0
	for d in Content.districts():
		var p := _node_position(d)
		var distance: float = point.distance_to(p)
		if distance < best_distance:
			best_distance = distance
			best = str(d.get("id", ""))
	if not best.is_empty():
		accept_event()
		district_selected.emit(best)
