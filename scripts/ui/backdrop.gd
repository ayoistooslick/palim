class_name PalimBackdrop
extends Control
## Night over the route: gradient sky, stars, a low moon, rooftops and a
## flickering power line. Drawn from primitives, animated only with a slow
## twinkle so it stays cheap on Android.

var mode: String = "city"
var _t: float = 0.0
var _stars: Array[Vector3] = []


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var seed_rng := RandomNumberGenerator.new()
	seed_rng.seed = 4471
	for i in 46:
		_stars.append(Vector3(seed_rng.randf(), seed_rng.randf() * 0.62, seed_rng.randf_range(0.5, 1.7)))
	set_process(true)


func setup(value: String = "city") -> void:
	mode = value
	queue_redraw()


func _process(delta: float) -> void:
	_t += delta
	if bool(Progress.profile.get("settings", {}).get("reduce_motion", false)):
		return
	if int(_t * 8.0) % 2 == 0:
		queue_redraw()


func _draw() -> void:
	var w: float = size.x
	var h: float = size.y
	if w < 20.0 or h < 20.0:
		return
	var top := Color("080A14")
	var mid := Color("11162A")
	var low := Color("1B1B2E")
	if mode == "dawn":
		top = Color("11132A")
		mid = Color("3A2840")
		low = Color("6B3E44")
	var bands: int = 26
	for i in bands:
		var t: float = float(i) / float(bands - 1)
		var color: Color
		if t < 0.6:
			color = top.lerp(mid, t / 0.6)
		else:
			color = mid.lerp(low, (t - 0.6) / 0.4)
		draw_rect(Rect2(0, h * t, w, h / float(bands) + 2.0), color)

	for star in _stars:
		var twinkle: float = 0.45 + 0.55 * absf(sin(_t * star.z * 0.8 + star.x * 20.0))
		draw_circle(Vector2(star.x * w, star.y * h), star.z, Color(1, 1, 1, 0.10 + 0.28 * twinkle))

	# moon
	draw_circle(Vector2(w * 0.76, h * 0.15), w * 0.085, Color(0.96, 0.93, 0.83, 0.10))
	draw_circle(Vector2(w * 0.76, h * 0.15), w * 0.062, Color(0.98, 0.95, 0.85, 0.86))
	draw_circle(Vector2(w * 0.735, h * 0.145), w * 0.056, Color("11162A"))

	_skyline(w, h)
	_haze(w, h)


func _skyline(w: float, h: float) -> void:
	var base: float = h * 0.82
	var buildings := [
		[0.00, 0.20, 0.62], [0.10, 0.10, 0.70], [0.20, 0.15, 0.55],
		[0.31, 0.12, 0.66], [0.42, 0.20, 0.48], [0.56, 0.10, 0.62],
		[0.65, 0.13, 0.52], [0.76, 0.15, 0.70], [0.88, 0.12, 0.58],
	]
	for b in buildings:
		var x: float = float(b[0]) * w
		var bw: float = float(b[1]) * w
		var bh: float = float(b[2]) * h
		var color := Color("0D1120")
		draw_rect(Rect2(x, base - bh * 0.55, bw, bh * 0.55 + h * 0.2), color)
		# windows
		var cols: int = maxi(2, int(bw / 20.0))
		var rows: int = maxi(3, int(bh / 42.0))
		for cx in cols:
			for ry in rows:
				var lit: bool = fmod(float(cx * 7 + ry * 3) + _t * 0.05, 5.0) < 1.2
				var wc: Color = Color(PalimKit.MANGO.r, PalimKit.MANGO.g, PalimKit.MANGO.b, 0.32) if lit else Color(1, 1, 1, 0.035)
				var wx: float = x + 8.0 + float(cx) * (bw - 12.0) / float(cols)
				var wy: float = base - bh * 0.5 + float(ry) * 20.0
				draw_rect(Rect2(wx, wy, 4.0, 6.0), wc)
	# rooftop water tanks
	draw_rect(Rect2(w * 0.15, base - h * 0.40, 7, 12), Color("1A2032"))
	draw_rect(Rect2(w * 0.44, base - h * 0.33, 6, 10), Color("1A2032"))
	# power line
	var pole_a := Vector2(w * 0.04, base - h * 0.06)
	var pole_b := Vector2(w * 0.52, base - h * 0.09)
	var pole_c := Vector2(w * 0.97, base - h * 0.05)
	for pole in [pole_a, pole_b, pole_c]:
		draw_line(pole, Vector2(pole.x, base), Color("080B14"), 4.0)
		draw_line(pole + Vector2(-7, 4), pole + Vector2(7, 4), Color("080B14"), 2.0)
	draw_line(pole_a + Vector2(0, 4), pole_b + Vector2(0, 4), Color("0B0F1C"), 1.4)
	draw_line(pole_b + Vector2(0, 4), pole_c + Vector2(0, 4), Color("0B0F1C"), 1.4)
	# foreground road / ground
	draw_rect(Rect2(0, base, w, h - base), Color("070911"))
	draw_line(Vector2(0, base), Vector2(w, base), Color(1, 1, 1, 0.05), 1.0)


func _haze(w: float, h: float) -> void:
	for i in 3:
		var y: float = h * (0.55 + float(i) * 0.06)
		draw_rect(Rect2(0, y, w, 2.0), Color(1, 1, 1, 0.022))
	draw_circle(Vector2(w * 0.2, h * 0.72), w * 0.3, Color(PalimKit.VIOLET.r, PalimKit.VIOLET.g, PalimKit.VIOLET.b, 0.035))
