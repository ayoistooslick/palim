class_name PalimSkyline
extends Node2D
## One parallax layer of a district. Buildings, masts, palms and vats are drawn
## from primitives with a seeded RNG, so the city is dense but still one file.

var kind: String = "market"
var depth: int = 1            ## 0 far, 1 mid, 2 near
var tint: Color = PalimKit.LIME
var span: Vector2 = Vector2(3200, 1600)
var horizon: float = 900.0
var dim: float = 0.5


func setup(style: String, layer_depth: int, color: Color, world_span: Vector2, horizon_y: float) -> void:
	kind = style
	depth = layer_depth
	tint = color
	span = world_span
	horizon = horizon_y
	dim = [0.16, 0.30, 0.46][clampi(depth, 0, 2)]
	queue_redraw()


func _ready() -> void:
	queue_redraw()


func _draw() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(kind) * 31 + depth * 977
	var base: float = horizon + float(depth) * 30.0

	# sky wash band, lighter for far layers
	draw_rect(Rect2(0, base - 620, span.x, 620),
		Color(tint.r, tint.g, tint.b, 0.03 + 0.02 * float(2 - depth)))

	match kind:
		"hall":
			_rooftops(rng, base)
		"ridge":
			_hills(rng, base)
		"grove":
			_trees(rng, base)
		"works":
			_works(rng, base)
		_:
			_market(rng, base)


func _block_color(alpha: float) -> Color:
	return Color(0.035, 0.045, 0.075, alpha)


func _market(rng: RandomNumberGenerator, base: float) -> void:
	var x: float = -60.0
	while x < span.x + 80.0:
		var w: float = rng.randf_range(90.0, 190.0)
		var h: float = rng.randf_range(90.0, 300.0) * (0.55 + 0.45 * dim)
		draw_rect(Rect2(x, base - h, w, h + 900.0), _block_color(dim * 0.8))
		# awning stripes
		if depth >= 1:
			for i in int(w / 26.0):
				var ax: float = x + 6.0 + float(i) * 26.0
				draw_line(Vector2(ax, base - h + 12.0), Vector2(ax, base - h + 34.0),
					Color(tint.r, tint.g, tint.b, 0.10), 10.0)
		# windows
		for row in int(h / 46.0):
			for col in int(w / 34.0):
				if rng.randf() > 0.55:
					continue
				draw_rect(Rect2(x + 12.0 + float(col) * 34.0, base - h + 26.0 + float(row) * 46.0, 14.0, 18.0),
					Color(tint.r, tint.g, tint.b, 0.10 + 0.16 * rng.randf()))
		# hanging bulbs on the near layer
		if depth == 2:
			for i in 3:
				var bx: float = x + 20.0 + float(i) * (w / 3.0)
				draw_line(Vector2(bx, base - h), Vector2(bx, base - h + 26.0), Color(0, 0, 0, 0.5), 1.0)
				draw_circle(Vector2(bx, base - h + 28.0), 3.0, Color(PalimKit.MANGO.r, PalimKit.MANGO.g, PalimKit.MANGO.b, 0.55))
				draw_circle(Vector2(bx, base - h + 28.0), 10.0, Color(PalimKit.MANGO.r, PalimKit.MANGO.g, PalimKit.MANGO.b, 0.06))
		x += w + rng.randf_range(6.0, 26.0)


func _rooftops(rng: RandomNumberGenerator, base: float) -> void:
	var x: float = -40.0
	while x < span.x + 80.0:
		var w: float = rng.randf_range(120.0, 240.0)
		var h: float = rng.randf_range(120.0, 260.0) * (0.5 + 0.5 * dim)
		draw_rect(Rect2(x, base - h, w, h + 900.0), _block_color(dim * 0.82))
		# sloped roof
		draw_colored_polygon(PackedVector2Array([
			Vector2(x - 8, base - h), Vector2(x + w * 0.5, base - h - 26.0),
			Vector2(x + w + 8, base - h), Vector2(x + w, base - h + 10)
		]), _block_color(dim))
		# radio aerial + water tank
		if rng.randf() > 0.45:
			var ax: float = x + rng.randf_range(20.0, w - 20.0)
			draw_line(Vector2(ax, base - h), Vector2(ax, base - h - rng.randf_range(40.0, 80.0)),
				Color(0.02, 0.03, 0.05, 0.85), 2.0)
		for row in int(h / 40.0):
			for col in int(w / 30.0):
				if rng.randf() > 0.3:
					continue
				draw_rect(Rect2(x + 10.0 + float(col) * 30.0, base - h + 18.0 + float(row) * 40.0, 12.0, 16.0),
					Color(PalimKit.MANGO.r, PalimKit.MANGO.g, PalimKit.MANGO.b, 0.10 + 0.14 * rng.randf()))
		x += w + rng.randf_range(2.0, 16.0)


func _hills(rng: RandomNumberGenerator, base: float) -> void:
	for layer in 2:
		var offset: float = base - float(layer) * 90.0
		var points := PackedVector2Array()
		points.append(Vector2(-40, offset + 200))
		var x: float = -40.0
		while x < span.x + 60.0:
			x += rng.randf_range(100.0, 220.0)
			points.append(Vector2(x, offset - rng.randf_range(20.0, 120.0)))
		points.append(Vector2(span.x + 60, offset + 200))
		points.append(Vector2(span.x + 60, span.y))
		points.append(Vector2(-40, span.y))
		draw_colored_polygon(points, _block_color(dim * (0.55 + 0.25 * float(layer))))
	# transmission masts
	for i in 3:
		var mx: float = span.x * (0.18 + 0.32 * float(i))
		var top: float = base - 420.0 - float(i % 2) * 60.0
		draw_line(Vector2(mx, base), Vector2(mx, top), Color(0.02, 0.025, 0.04, 0.9), 6.0)
		for arm in 5:
			var y: float = top + 40.0 + float(arm) * 58.0
			var spread: float = 10.0 + float(arm) * 9.0
			draw_line(Vector2(mx - spread, y), Vector2(mx + spread, y), Color(0.02, 0.025, 0.04, 0.9), 2.2)
		draw_circle(Vector2(mx, top), 5.0, Color(PalimKit.CLAY.r, PalimKit.CLAY.g, PalimKit.CLAY.b, 0.85))
		draw_circle(Vector2(mx, top), 26.0, Color(PalimKit.CLAY.r, PalimKit.CLAY.g, PalimKit.CLAY.b, 0.08))


func _trees(rng: RandomNumberGenerator, base: float) -> void:
	# distant tree line then palms
	var x: float = -30.0
	while x < span.x + 60.0:
		var h: float = rng.randf_range(120.0, 260.0) * (0.6 + 0.4 * dim)
		draw_rect(Rect2(x, base - 10.0, 6.0, 14.0), Color(0, 0, 0, 0.4))
		for i in 4:
			var angle: float = -PI * 0.5 + rng.randf_range(-0.9, 0.9)
			var tip: Vector2 = Vector2(x + cos(angle) * h * 0.55, base - 20.0 + sin(angle) * h * 0.75)
			draw_line(Vector2(x, base - 8.0), tip, Color(0.03, 0.09, 0.06, 0.8 * dim), 5.0)
			draw_circle(tip, 16.0 + float(i) * 2.0, Color(tint.r, tint.g, tint.b, 0.10 * dim + 0.03))
		x += rng.randf_range(60.0, 160.0)
	# water band
	draw_rect(Rect2(0, base + 20.0, span.x, 260.0), Color(0.03, 0.07, 0.09, 0.55 * dim))
	for i in 12:
		var wy: float = base + 40.0 + float(i) * 16.0
		draw_line(Vector2(0, wy), Vector2(span.x, wy), Color(1, 1, 1, 0.02 + 0.01 * float(i % 3)), 1.0)


func _works(rng: RandomNumberGenerator, base: float) -> void:
	var x: float = -40.0
	while x < span.x + 60.0:
		var w: float = rng.randf_range(150.0, 280.0)
		var h: float = rng.randf_range(140.0, 340.0) * (0.6 + 0.4 * dim)
		draw_rect(Rect2(x, base - h, w, h + 900.0), _block_color(dim * 0.85))
		# chimneys and pipe runs
		var stacks: int = 1 + int(rng.randf() * 2.0)
		for s in stacks:
			var sx: float = x + 30.0 + float(s) * (w * 0.4)
			var sh: float = rng.randf_range(60.0, 150.0)
			draw_rect(Rect2(sx, base - h - sh, 26.0, sh), _block_color(dim))
			draw_rect(Rect2(sx - 3, base - h - sh, 32.0, 8.0), Color(tint.r, tint.g, tint.b, 0.16))
		for i in 3:
			var py: float = base - h + 40.0 + float(i) * 46.0
			draw_line(Vector2(x, py), Vector2(x + w, py), Color(tint.r, tint.g, tint.b, 0.10), 3.0)
		# lit windows
		for row in int(h / 44.0):
			for col in int(w / 36.0):
				if rng.randf() > 0.4:
					continue
				draw_rect(Rect2(x + 16.0 + float(col) * 36.0, base - h + 22.0 + float(row) * 44.0, 16.0, 20.0),
					Color(tint.r, tint.g, tint.b, 0.12 + 0.18 * rng.randf()))
		# steam plume
		for i in 5:
			var sx2: float = x + w * 0.5 + float(i) * 14.0
			draw_circle(Vector2(sx2, base - h - 120.0 - float(i) * 26.0), 22.0 - float(i) * 2.5,
				Color(1, 1, 1, 0.018))
		x += w + rng.randf_range(10.0, 40.0)
