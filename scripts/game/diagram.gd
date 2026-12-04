class_name PalimDiagram
extends Control
## Procedural teaching diagrams. No bitmap assets: every figure is drawn from
## primitives so it stays crisp at any resolution and can be recoloured.

var kind: String = "flow"
var labels: Array = []
var accent: Color = PalimKit.LIME
var caption: String = ""


func setup(diagram_kind: String, diagram_labels: Array, tint: Color = PalimKit.LIME) -> void:
	kind = diagram_kind
	labels = diagram_labels
	accent = tint
	custom_minimum_size = Vector2(0, 220)
	queue_redraw()


func _ready() -> void:
	custom_minimum_size = Vector2(0, 220)
	resized.connect(queue_redraw)


func _label_text(i: int) -> String:
	if i < labels.size():
		return str(labels[i])
	return ""


func _text(pos: Vector2, text: String, size: int, color: Color, max_width: float = -1.0) -> void:
	if text.is_empty():
		return
	var font: Font = PalimKit.ui_font(500)
	draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, max_width, size, color)


func _text_center(center: Vector2, text: String, size: int, color: Color) -> void:
	var font: Font = PalimKit.ui_font(500)
	var w: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	draw_string(font, Vector2(center.x - w * 0.5, center.y + size * 0.35), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


func _box(rect: Rect2, fill: Color, border: Color = Color(0, 0, 0, 0), radius: int = 14) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = fill
	sb.set_corner_radius_all(radius)
	if border.a > 0.0:
		sb.border_color = border
		sb.set_border_width_all(1)
	draw_style_box(sb, rect)


func _arrow(from: Vector2, to: Vector2, color: Color) -> void:
	draw_line(from, to, color, 2.0, true)
	var dir: Vector2 = (to - from).normalized()
	var normal := Vector2(-dir.y, dir.x)
	draw_colored_polygon(PackedVector2Array([
		to,
		to - dir * 9.0 + normal * 5.0,
		to - dir * 9.0 - normal * 5.0,
	]), color)


func _draw() -> void:
	var w: float = size.x
	var h: float = size.y
	if w < 40.0 or h < 40.0:
		return
	match kind:
		"flow":
			_draw_flow(w, h)
		"place_value":
			_draw_place_value(w, h)
		"number_line":
			_draw_number_line(w, h)
		"bar":
			_draw_bar(w, h)
		"grid":
			_draw_grid(w, h)
		"triangle":
			_draw_triangle(w, h)
		"circle":
			_draw_circle(w, h)
		"venn":
			_draw_venn(w, h)
		"graph":
			_draw_graph(w, h)
		"wave":
			_draw_wave(w, h)
		"vector":
			_draw_vector(w, h)
		"circuit":
			_draw_circuit(w, h)
		"cell":
			_draw_cell(w, h)
		"molecule":
			_draw_molecule(w, h)
		"apparatus":
			_draw_apparatus(w, h)
		"dna":
			_draw_dna(w, h)
		_:
			_draw_flow(w, h)


func _draw_flow(w: float, h: float) -> void:
	var count: int = maxi(labels.size(), 1)
	var gap: float = 18.0
	var box_w: float = minf((w - gap * float(count - 1)) / float(count), 190.0)
	var total: float = box_w * count + gap * float(count - 1)
	var start_x: float = (w - total) * 0.5
	var box_h: float = minf(72.0, h * 0.45)
	var y: float = h * 0.5 - box_h * 0.5
	for i in count:
		var x: float = start_x + float(i) * (box_w + gap)
		_box(Rect2(x, y, box_w, box_h), PalimKit.INK_3, PalimKit.INK_4)
		var text: String = _label_text(i)
		var font_size: int = 13 if text.length() < 18 else 11
		var lines := _wrap(text, box_w - 20.0, font_size)
		var line_y: float = y + box_h * 0.5 - float(lines.size() - 1) * 8.0 + 4.0
		for line in lines:
			_text(Vector2(x + 10.0, line_y), line, font_size, PalimKit.PAPER, box_w - 20.0)
			line_y += 16.0
		if i < count - 1:
			_arrow(Vector2(x + box_w + 3.0, y + box_h * 0.5), Vector2(x + box_w + gap - 3.0, y + box_h * 0.5), accent)


func _wrap(text: String, max_width: float, font_size: int) -> Array:
	var font: Font = PalimKit.ui_font(500)
	var words: PackedStringArray = text.split(" ")
	var lines: Array = []
	var current: String = ""
	for word in words:
		var trial: String = word if current == "" else current + " " + word
		if font.get_string_size(trial, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > max_width and current != "":
			lines.append(current)
			current = word
		else:
			current = trial
	if current != "":
		lines.append(current)
	return lines


func _draw_place_value(w: float, h: float) -> void:
	var count: int = maxi(labels.size(), 2)
	var gap: float = 12.0
	var box_w: float = minf((w - gap * float(count - 1)) / float(count), 120.0)
	var total: float = box_w * count + gap * float(count - 1)
	var start_x: float = (w - total) * 0.5
	var box_h: float = minf(h * 0.42, 78.0)
	var y: float = h * 0.5 - box_h * 0.5
	for i in count:
		var x: float = start_x + float(i) * (box_w + gap)
		_box(Rect2(x, y, box_w, box_h), PalimKit.INK_3, accent if i == 0 else PalimKit.INK_4)
		_text_center(Vector2(x + box_w * 0.5, y + box_h * 0.5), _label_text(i), 16, accent if i == 0 else PalimKit.PAPER)
		if i < count - 1:
			_text_center(Vector2(x + box_w + gap * 0.5, y + box_h + 22.0), "+", 16, PalimKit.MUTED)


func _draw_number_line(w: float, h: float) -> void:
	var y: float = h * 0.55
	var left: float = 30.0
	var right: float = w - 30.0
	draw_line(Vector2(left, y), Vector2(right, y), PalimKit.MUTED, 2.0, true)
	var count: int = maxi(labels.size(), 2)
	for i in count:
		var x: float = left + (right - left) * float(i) / float(maxi(count - 1, 1))
		draw_line(Vector2(x, y - 7.0), Vector2(x, y + 7.0), PalimKit.PAPER, 2.0, true)
		_text_center(Vector2(x, y + 30.0), _label_text(i), 14, PalimKit.PAPER)
		if i == 1:
			draw_circle(Vector2(x, y), 5.0, accent)


func _draw_bar(w: float, h: float) -> void:
	var count: int = maxi(labels.size(), 1)
	var bar_h: float = minf(26.0, (h - 20.0) / float(count) - 10.0)
	var max_w: float = w - 60.0
	for i in count:
		var y: float = 20.0 + float(i) * (bar_h + 14.0)
		var ratio: float = 1.0 - float(i) / float(count + 1)
		if i == 0:
			ratio = 1.0
		_box(Rect2(20.0, y, max_w, bar_h), PalimKit.INK_3, Color(0, 0, 0, 0), 8)
		_box(Rect2(20.0, y, max_w * ratio, bar_h), accent if i == 0 else PalimKit.INK_4, Color(0, 0, 0, 0), 8)
		_text(Vector2(30.0, y + bar_h * 0.68), _label_text(i), 13, PalimKit.PAPER, max_w - 20.0)


func _draw_grid(w: float, h: float) -> void:
	# Labels are read row by row into a square grid sized to fit.
	var count: int = maxi(labels.size(), 1)
	var cols: int = 2 if count <= 4 else (3 if count <= 9 else 4)
	var rows: int = int(ceil(float(count) / float(cols)))
	var cell: float = minf((w - 20.0) / float(cols), (h - 20.0) / float(rows))
	var start_x: float = (w - cell * cols) * 0.5
	var start_y: float = (h - cell * rows) * 0.5
	for i in count:
		var r: int = i / cols
		var c: int = i % cols
		var rect := Rect2(start_x + float(c) * cell, start_y + float(r) * cell, cell - 6.0, cell - 6.0)
		_box(rect, PalimKit.INK_3, PalimKit.INK_4, 10)
		var text: String = _label_text(i)
		var lines := _wrap(text, rect.size.x - 12.0, 12)
		var ty: float = rect.position.y + rect.size.y * 0.5 - float(lines.size() - 1) * 8.0 + 4.0
		for line in lines:
			_text(Vector2(rect.position.x + 8.0, ty), line, 12, PalimKit.PAPER, rect.size.x - 12.0)
			ty += 15.0


func _draw_triangle(w: float, h: float) -> void:
	var a := Vector2(w * 0.18, h * 0.82)
	var b := Vector2(w * 0.82, h * 0.82)
	var c := Vector2(w * 0.18, h * 0.18)
	draw_colored_polygon(PackedVector2Array([a, b, c]), PalimKit.INK_3)
	draw_line(a, b, accent, 2.0, true)
	draw_line(b, c, PalimKit.PAPER, 2.0, true)
	draw_line(c, a, PalimKit.PAPER, 2.0, true)
	draw_rect(Rect2(a, Vector2(18, -18)), PalimKit.MUTED, false, 1.5)
	_text(Vector2((a.x + b.x) * 0.5 - 20.0, a.y + 22.0), _label_text(0), 13, PalimKit.MUTED)
	_text(Vector2((b.x + c.x) * 0.5 + 8.0, (b.y + c.y) * 0.5), _label_text(1), 13, PalimKit.MUTED)
	_text(Vector2(c.x - 34.0, (c.y + a.y) * 0.5), _label_text(2), 13, PalimKit.MUTED)
	_text(Vector2(b.x - 95.0, b.y - 10.0), _label_text(3), 13, accent)


func _draw_circle(w: float, h: float) -> void:
	var centre := Vector2(w * 0.5, h * 0.5)
	var radius: float = minf(w, h) * 0.34
	draw_circle(centre, radius, PalimKit.INK_3)
	draw_arc(centre, radius, 0.0, TAU, 64, accent, 2.0, true)
	draw_line(centre, centre + Vector2(radius, 0.0), PalimKit.PAPER, 2.0, true)
	draw_circle(centre, 3.0, PalimKit.PAPER)
	_text(centre + Vector2(radius * 0.4, -8.0), _label_text(0), 12, PalimKit.PAPER)
	_text(Vector2(centre.x - radius * 0.4, centre.y - radius - 12.0), _label_text(1), 13, PalimKit.MUTED)
	_text(Vector2(centre.x + radius * 0.25, centre.y + radius * 0.55), _label_text(2), 12, accent)
	if labels.size() > 3:
		_text(Vector2(centre.x - radius * 0.9, centre.y + radius + 24.0), _label_text(3), 12, PalimKit.MUTED)


func _draw_venn(w: float, h: float) -> void:
	var r: float = minf(w * 0.26, h * 0.34)
	var left := Vector2(w * 0.5 - r * 0.6, h * 0.5)
	var right := Vector2(w * 0.5 + r * 0.6, h * 0.5)
	draw_circle(left, r, Color(accent.r, accent.g, accent.b, 0.16))
	draw_circle(right, r, Color(PalimKit.CLAY.r, PalimKit.CLAY.g, PalimKit.CLAY.b, 0.16))
	draw_arc(left, r, 0.0, TAU, 48, accent, 2.0, true)
	draw_arc(right, r, 0.0, TAU, 48, PalimKit.CLAY, 2.0, true)
	_text_center(Vector2(left.x - r * 0.45, left.y), _label_text(0), 12, PalimKit.PAPER)
	_text_center(Vector2(w * 0.5, h * 0.5), _label_text(1), 12, PalimKit.PAPER)
	_text_center(Vector2(right.x + r * 0.45, right.y), _label_text(2), 12, PalimKit.PAPER)
	_text_center(Vector2(w * 0.5, h * 0.5 + r + 26.0), _label_text(3), 12, PalimKit.MUTED)


func _draw_graph(w: float, h: float) -> void:
	var origin := Vector2(48.0, h - 40.0)
	var top_right := Vector2(w - 24.0, 24.0)
	draw_line(origin, Vector2(top_right.x, origin.y), PalimKit.MUTED, 1.5, true)
	draw_line(origin, Vector2(origin.x, top_right.y), PalimKit.MUTED, 1.5, true)
	for i in 4:
		var t: float = float(i + 1) / 4.0
		draw_line(Vector2(origin.x, origin.y - (origin.y - top_right.y) * t), Vector2(top_right.x, origin.y - (origin.y - top_right.y) * t), Color(1, 1, 1, 0.05), 1.0)
	# A quadratic curve standing in for the topic's shape.
	var points := PackedVector2Array()
	var steps: int = 48
	for i in steps:
		var t: float = float(i) / float(steps - 1)
		var x: float = origin.x + (top_right.x - origin.x) * t
		var y: float = origin.y - (origin.y - top_right.y) * (0.15 + 0.85 * t * t)
		points.append(Vector2(x, y))
	draw_polyline(points, accent, 2.5, true)
	_text(Vector2(origin.x + 6.0, top_right.y + 4.0), _label_text(0), 12, PalimKit.PAPER)
	_text(Vector2(top_right.x - 90.0, origin.y - (origin.y - top_right.y) * 0.55), _label_text(1), 12, PalimKit.MUTED)
	_text(Vector2(origin.x + 6.0, origin.y - 10.0), _label_text(2), 12, PalimKit.MUTED)


func _draw_wave(w: float, h: float) -> void:
	var mid: float = h * 0.5
	var amp: float = h * 0.24
	var points := PackedVector2Array()
	var steps: int = 96
	for i in steps:
		var t: float = float(i) / float(steps - 1)
		points.append(Vector2(20.0 + (w - 40.0) * t, mid - amp * sin(t * TAU * 1.6)))
	draw_polyline(points, accent, 2.5, true)
	draw_line(Vector2(20.0, mid), Vector2(w - 20.0, mid), Color(1, 1, 1, 0.08), 1.0)
	_text(Vector2(28.0, mid + amp + 22.0), _label_text(0), 12, PalimKit.MUTED)
	_text(Vector2(w - 110.0, mid - amp - 12.0), _label_text(1), 12, PalimKit.PAPER)


func _draw_vector(w: float, h: float) -> void:
	var origin := Vector2(w * 0.24, h * 0.76)
	var end_one := origin + Vector2(w * 0.34, -h * 0.12)
	var end_two := end_one + Vector2(w * 0.12, -h * 0.38)
	_arrow(origin, end_one, PalimKit.CLAY)
	_arrow(end_one, end_two, accent)
	_arrow(origin, end_two, PalimKit.PAPER)
	_text(origin + Vector2(20.0, -18.0), _label_text(0), 12, PalimKit.CLAY)
	_text(end_one + Vector2(10.0, -10.0), _label_text(1), 12, accent)
	_text(origin + Vector2(w * 0.16, -h * 0.5), _label_text(2), 12, PalimKit.PAPER)
	_text(origin + Vector2(4.0, 22.0), _label_text(3), 11, PalimKit.MUTED)


func _draw_circuit(w: float, h: float) -> void:
	var rect := Rect2(w * 0.16, h * 0.24, w * 0.68, h * 0.5)
	draw_rect(rect, PalimKit.MUTED, false, 2.0)
	draw_line(Vector2(rect.position.x, rect.get_center().y), Vector2(rect.position.x, rect.get_center().y), PalimKit.MUTED, 2.0)
	# Battery symbol on the left side.
	draw_line(Vector2(rect.position.x - 10.0, h * 0.44), Vector2(rect.position.x + 10.0, h * 0.44), PalimKit.PAPER, 2.0)
	draw_line(Vector2(rect.position.x - 5.0, h * 0.56), Vector2(rect.position.x + 5.0, h * 0.56), PalimKit.PAPER, 4.0)
	# Resistor on the right side.
	_box(Rect2(rect.position.x + rect.size.x - 12.0, h * 0.42, 24.0, h * 0.16), accent, Color(0, 0, 0, 0), 4)
	_text(Vector2(rect.position.x + 18.0, rect.position.y - 10.0), _label_text(0), 12, PalimKit.PAPER)
	_text(Vector2(rect.position.x + rect.size.x - 46.0, rect.position.y - 10.0), _label_text(1), 12, PalimKit.PAPER)
	_text(Vector2(w * 0.42, rect.position.y + rect.size.y + 24.0), _label_text(2), 12, PalimKit.MUTED)


func _draw_cell(w: float, h: float) -> void:
	var rect := Rect2(w * 0.14, h * 0.2, w * 0.72, h * 0.58)
	_box(rect, Color(PalimKit.INK_3.r, PalimKit.INK_3.g, PalimKit.INK_3.b, 0.85), accent, 44)
	draw_circle(rect.get_center() - Vector2(40.0, 0.0), minf(w, h) * 0.12, PalimKit.VIOLET)
	draw_circle(rect.get_center() + Vector2(30.0, 10.0), minf(w, h) * 0.06, accent)
	for i in 3:
		var angle: float = TAU * float(i) / 3.0
		draw_circle(rect.get_center() + Vector2(cos(angle), sin(angle)) * minf(w, h) * 0.22, 4.0, PalimKit.PAPER)
	_text(Vector2(rect.position.x + 14.0, rect.position.y + 22.0), _label_text(0), 12, PalimKit.PAPER)
	_text(Vector2(rect.position.x + 14.0, rect.position.y + 40.0), _label_text(1), 11, PalimKit.MUTED)
	_text(Vector2(rect.position.x + rect.size.x - 100.0, rect.position.y + 22.0), _label_text(2), 11, PalimKit.MUTED)


func _draw_molecule(w: float, h: float) -> void:
	var centre := Vector2(w * 0.5, h * 0.5)
	var r: float = minf(w, h) * 0.3
	var atoms: Array[Vector2] = [centre - Vector2(r, 0.0), centre, centre + Vector2(r, 0.0)]
	for i in atoms.size() - 1:
		draw_line(atoms[i], atoms[i + 1], PalimKit.MUTED, 3.0, true)
	for i in atoms.size():
		draw_circle(atoms[i], minf(w, h) * 0.09, accent if i == atoms.size() - 1 else PalimKit.INK_4)
		draw_arc(atoms[i], minf(w, h) * 0.09, 0.0, TAU, 32, PalimKit.PAPER, 1.5, true)
	_text(Vector2(atoms[0].x - 30.0, atoms[0].y + 42.0), _label_text(0), 12, PalimKit.PAPER)
	_text(Vector2(centre.x - 26.0, centre.y + 46.0), _label_text(1), 12, PalimKit.PAPER)
	_text(Vector2(atoms[2].x - 24.0, atoms[2].y + 44.0), _label_text(2), 12, PalimKit.PAPER)


func _draw_apparatus(w: float, h: float) -> void:
	var base_y: float = h * 0.82
	var cx: float = w * 0.34
	# Flask
	draw_line(Vector2(cx - 12.0, h * 0.26), Vector2(cx - 12.0, h * 0.52), accent, 2.0, true)
	draw_line(Vector2(cx + 12.0, h * 0.26), Vector2(cx + 12.0, h * 0.52), accent, 2.0, true)
	draw_colored_polygon(PackedVector2Array([
		Vector2(cx - 12.0, h * 0.52), Vector2(cx + 12.0, h * 0.52),
		Vector2(cx + 62.0, base_y), Vector2(cx - 62.0, base_y),
	]), Color(accent.r, accent.g, accent.b, 0.22))
	draw_polyline(PackedVector2Array([
		Vector2(cx - 12.0, h * 0.52), Vector2(cx - 62.0, base_y),
		Vector2(cx + 62.0, base_y), Vector2(cx + 12.0, h * 0.52),
	]), accent, 2.0, true)
	# Stand
	draw_line(Vector2(w * 0.72, h * 0.24), Vector2(w * 0.72, base_y), PalimKit.MUTED, 3.0, true)
	draw_line(Vector2(w * 0.72, base_y), Vector2(w * 0.86, base_y), PalimKit.MUTED, 3.0, true)
	draw_line(Vector2(w * 0.72, h * 0.34), Vector2(cx + 24.0, h * 0.34), PalimKit.MUTED, 2.0, true)
	_text(Vector2(cx - 44.0, base_y + 24.0), _label_text(0), 12, PalimKit.MUTED)
	_text(Vector2(w * 0.62, h * 0.2), _label_text(1), 12, PalimKit.PAPER)


func _draw_dna(w: float, h: float) -> void:
	var pts_a := PackedVector2Array()
	var pts_b := PackedVector2Array()
	var steps: int = 60
	for i in steps:
		var t: float = float(i) / float(steps - 1)
		var x: float = 40.0 + (w - 80.0) * t
		var offset: float = sin(t * TAU * 2.0) * h * 0.16
		pts_a.append(Vector2(x, h * 0.5 - offset))
		pts_b.append(Vector2(x, h * 0.5 + offset))
	draw_polyline(pts_a, accent, 2.5, true)
	draw_polyline(pts_b, PalimKit.PAPER, 2.5, true)
	for i in range(0, steps, 6):
		draw_line(pts_a[i], pts_b[i], Color(1, 1, 1, 0.18), 1.5, true)
	_text(Vector2(40.0, h - 18.0), _label_text(0), 12, PalimKit.MUTED)
