class_name PalimDistrictArt
extends Control
## A small illustrated scene for each district, drawn from primitives.

var kind: String = "market"
var accent: Color = PalimKit.LIME


func setup(art_kind: String, tint: Color = PalimKit.LIME) -> void:
	kind = art_kind
	accent = tint
	queue_redraw()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(0, 150)
	resized.connect(queue_redraw)


func _draw() -> void:
	var w: float = size.x
	var h: float = size.y
	if w < 40.0 or h < 40.0:
		return
	# ground and sky wash
	draw_rect(Rect2(0, 0, w, h), Color(accent.r, accent.g, accent.b, 0.07))
	draw_circle(Vector2(w * 0.82, h * 0.28), h * 0.20, Color(accent.r, accent.g, accent.b, 0.16))
	draw_rect(Rect2(0, h * 0.72, w, h * 0.28), Color(0.03, 0.04, 0.07, 0.65))
	match kind:
		"market":
			_market(w, h)
		"hall":
			_hall(w, h)
		"ridge":
			_ridge(w, h)
		"farm":
			_farm(w, h)
		"dye":
			_dye(w, h)
		_:
			_market(w, h)


func _market(w: float, h: float) -> void:
	var stalls := [[0.06, 0.30, 0.30], [0.40, 0.26, 0.24], [0.70, 0.28, 0.26]]
	for s in stalls:
		var x: float = float(s[0]) * w
		var sw: float = float(s[1]) * w
		var top: float = h * 0.34
		draw_rect(Rect2(x, top, sw, h * 0.40), Color("221B18"))
		# awning
		draw_colored_polygon(PackedVector2Array([
			Vector2(x - 8, top), Vector2(x + sw + 8, top),
			Vector2(x + sw - 4, top + 18), Vector2(x + 4, top + 18)
		]), accent.darkened(0.15))
		for i in 3:
			draw_line(Vector2(x + sw * (0.2 + 0.3 * i), top), Vector2(x + sw * (0.2 + 0.3 * i), top + 18), Color(0, 0, 0, 0.18), 2.0)
		# goods
		draw_rect(Rect2(x + 8, h * 0.60, sw - 16, 10), Color("3A2A1E"))
		draw_circle(Vector2(x + sw * 0.32, h * 0.59), 5.0, PalimKit.CLAY)
		draw_circle(Vector2(x + sw * 0.52, h * 0.59), 5.0, PalimKit.MANGO)
		draw_circle(Vector2(x + sw * 0.70, h * 0.59), 5.0, PalimKit.MINT)
	# hanging bulbs
	for i in 5:
		var bx: float = w * (0.12 + 0.18 * i)
		draw_line(Vector2(bx, 0), Vector2(bx, h * 0.16), Color(0, 0, 0, 0.45), 1.0)
		draw_circle(Vector2(bx, h * 0.17), 3.0, PalimKit.MANGO)
		draw_circle(Vector2(bx, h * 0.17), 8.0, Color(PalimKit.MANGO.r, PalimKit.MANGO.g, PalimKit.MANGO.b, 0.12))
	# chalk board with a half-finished sum
	var board := Rect2(w * 0.44, h * 0.17, w * 0.16, h * 0.15)
	draw_rect(board, Color("20302A"))
	draw_rect(board, Color(1, 1, 1, 0.16), false, 1.0)
	var font: Font = PalimKit.ui_font(700)
	draw_string(font, board.position + Vector2(8, board.size.y * 0.64), "2/3",
		HORIZONTAL_ALIGNMENT_LEFT, -1, int(h * 0.075), Color(1, 1, 1, 0.62))
	draw_line(board.position + Vector2(8, board.size.y * 0.80),
		board.position + Vector2(board.size.x - 8, board.size.y * 0.80), Color(1, 1, 1, 0.22), 1.0)


func _hall(w: float, h: float) -> void:
	draw_rect(Rect2(0, h * 0.22, w, h * 0.50), Color("1D1720"))
	for i in 4:
		var x: float = w * (0.08 + 0.24 * i)
		draw_rect(Rect2(x, h * 0.18, w * 0.055, h * 0.54), Color("2C2530"))
		draw_rect(Rect2(x - 4, h * 0.17, w * 0.055 + 8, 6), accent.darkened(0.2))
	# stage light
	draw_colored_polygon(PackedVector2Array([
		Vector2(w * 0.5, 0), Vector2(w * 0.26, h * 0.6), Vector2(w * 0.74, h * 0.6)
	]), Color(accent.r, accent.g, accent.b, 0.10))
	# notice board
	draw_rect(Rect2(w * 0.73, h * 0.33, w * 0.20, h * 0.26), Color("2B221B"))
	for i in 4:
		draw_rect(Rect2(w * (0.75 + 0.03 * (i % 2)), h * (0.36 + 0.05 * (i / 2)), w * 0.06, h * 0.04), PalimKit.PAPER.darkened(0.10))
	# mic stand
	draw_line(Vector2(w * 0.48, h * 0.45), Vector2(w * 0.48, h * 0.74), Color("0A0A0F"), 2.0)
	draw_circle(Vector2(w * 0.48, h * 0.43), 5.0, PalimKit.INK_3)
	draw_circle(Vector2(w * 0.48, h * 0.43), 2.0, accent)
	draw_line(Vector2(w * 0.44, h * 0.74), Vector2(w * 0.52, h * 0.74), Color("0A0A0F"), 2.0)


func _ridge(w: float, h: float) -> void:
	# hills
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, h * 0.7), Vector2(w * 0.18, h * 0.48), Vector2(w * 0.40, h * 0.66),
		Vector2(w * 0.62, h * 0.44), Vector2(w * 0.86, h * 0.64), Vector2(w, h * 0.55),
		Vector2(w, h), Vector2(0, h)
	]), Color("0C1220"))
	# mast
	var base := Vector2(w * 0.70, h * 0.78)
	draw_line(base, Vector2(w * 0.70, h * 0.10), Color("161C2B"), 5.0)
	for i in 4:
		var y: float = h * (0.18 + 0.14 * i)
		var spread: float = 8.0 + float(i) * 5.0
		draw_line(Vector2(w * 0.70 - spread, y), Vector2(w * 0.70 + spread, y), Color("161C2B"), 2.5)
	draw_circle(Vector2(w * 0.70, h * 0.10), 4.0, PalimKit.CLAY)
	for i in 3:
		draw_arc(Vector2(w * 0.70, h * 0.10), 18.0 + float(i) * 12.0, -0.9, 0.9, 16, Color(accent.r, accent.g, accent.b, 0.35 - 0.08 * i), 1.5, true)
	# generator shed
	draw_rect(Rect2(w * 0.80, h * 0.58, w * 0.15, h * 0.20), Color("171B25"))
	draw_rect(Rect2(w * 0.82, h * 0.62, w * 0.06, h * 0.08), PalimKit.MANGO.darkened(0.35))
	draw_circle(Vector2(w * 0.88, h * 0.72), 2.2, PalimKit.CLAY)


func _farm(w: float, h: float) -> void:
	# lab building
	draw_rect(Rect2(w * 0.62, h * 0.26, w * 0.30, h * 0.44), Color("17201B"))
	draw_rect(Rect2(w * 0.64, h * 0.30, w * 0.10, h * 0.10), Color(accent.r, accent.g, accent.b, 0.35))
	draw_rect(Rect2(w * 0.77, h * 0.30, w * 0.10, h * 0.10), Color(accent.r, accent.g, accent.b, 0.20))
	draw_rect(Rect2(w * 0.68, h * 0.52, w * 0.05, h * 0.16), PalimKit.PAPER.darkened(0.2))
	# soil rows
	for r in 3:
		var y: float = h * (0.68 + float(r) * 0.10)
		draw_rect(Rect2(w * 0.04, y, w * 0.56, 4.0), Color("2A2118"))
		for i in 6:
			var x: float = w * (0.07 + float(i) * 0.09)
			draw_line(Vector2(x, y), Vector2(x, y - 12), PalimKit.MINT.darkened(0.1), 1.6)
			draw_circle(Vector2(x - 3, y - 13), 3.0, PalimKit.MINT)
			draw_circle(Vector2(x + 3, y - 15), 3.0, PalimKit.MINT.lightened(0.1))
	# watering can
	draw_rect(Rect2(w * 0.48, h * 0.60, 16, 12), PalimKit.SKY.darkened(0.2))
	draw_line(Vector2(w * 0.48 + 16, h * 0.60 + 4), Vector2(w * 0.48 + 24, h * 0.58 + 2), PalimKit.SKY.darkened(0.2), 2.0)


func _dye(w: float, h: float) -> void:
	# river
	draw_rect(Rect2(0, h * 0.74, w, h * 0.26), Color(0.05, 0.09, 0.14))
	for i in 4:
		draw_line(Vector2(w * (0.05 + 0.3 * i), h * 0.82), Vector2(w * (0.2 + 0.3 * i), h * 0.82), Color(1, 1, 1, 0.06), 1.0)
	# vats
	for i in 3:
		var cx: float = w * (0.20 + 0.24 * i)
		var cy: float = h * 0.58
		draw_circle(Vector2(cx, cy), h * 0.18, Color("241B2B"))
		draw_circle(Vector2(cx, cy), h * 0.14, Color(accent.r, accent.g, accent.b, 0.5))
		draw_arc(Vector2(cx, cy), h * 0.18, 0, TAU, 24, Color(accent.r, accent.g, accent.b, 0.6), 1.4, true)
		# steam
		for s in 3:
			draw_arc(Vector2(cx - 6 + s * 6, cy - h * 0.24 - s * 4), 7.0 + s * 3.0, PI + 0.2, TAU - 0.4, 12, Color(1, 1, 1, 0.10), 1.2, true)
	# hanging cloth
	draw_line(Vector2(w * 0.03, h * 0.16), Vector2(w * 0.97, h * 0.16), Color(0, 0, 0, 0.4), 1.4)
	for i in 5:
		var x: float = w * (0.08 + 0.20 * i)
		var cloth: Color = accent.darkened(0.15 + 0.08 * float(i % 3))
		draw_colored_polygon(PackedVector2Array([
			Vector2(x, h * 0.16), Vector2(x + w * 0.10, h * 0.16),
			Vector2(x + w * 0.09, h * 0.46), Vector2(x + w * 0.01, h * 0.46)
		]), cloth)
