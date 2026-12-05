class_name PalimAvatar
extends Control
## Original vector portraits. No bitmap art: every face is built from shapes so
## the whole cast stays consistent, recolours with the runner's accent and
## remains sharp on any screen.

var who: String = "player"
var accent: Color = PalimKit.LIME
var fit_override: String = ""
var show_ring: bool = true

const SKIN := {
	"deep": Color("6E4227"),
	"brown": Color("93613D"),
	"light": Color("B9855B"),
}


func setup(character_id: String, tint: Color = PalimKit.LIME, fit: String = "") -> void:
	who = character_id
	accent = tint
	fit_override = fit
	queue_redraw()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


func _draw() -> void:
	if size.x < 8.0 or size.y < 8.0:
		return
	var s: float = minf(size.x, size.y)
	var origin := Vector2((size.x - s) * 0.5, (size.y - s) * 0.5)
	draw_set_transform(origin, 0.0, Vector2(s / 100.0, s / 100.0))
	_background()
	var doc: Dictionary = Content.character(who) if who != "player" else {}
	var portrait: Dictionary = doc.get("portrait", {}) if not doc.is_empty() else {}
	var skin_name: String = str(portrait.get("skin", "brown"))
	var skin: Color = SKIN.get(skin_name, SKIN["brown"])
	var hair: String = str(portrait.get("hair", "fade"))
	var outfit: String = fit_override if not fit_override.is_empty() else str(portrait.get("outfit", "jacket"))
	var expression: String = str(portrait.get("expression", "steady"))
	if who == "player":
		outfit = Progress.fit_id() if fit_override.is_empty() else fit_override
		hair = "fade"
		expression = "steady"
	_draw_body(skin, outfit)
	_draw_head(skin, hair)
	_draw_face(expression, skin)
	_draw_hair(hair, skin)
	if who != "player":
		_draw_accessory(hair, outfit)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _background() -> void:
	var tint := Color(accent.r, accent.g, accent.b, 0.16)
	if show_ring:
		draw_circle(Vector2(50, 52), 49.0, tint)
		draw_arc(Vector2(50, 52), 47.5, 0.0, TAU, 64, Color(accent.r, accent.g, accent.b, 0.55), 1.6, true)
	# subtle scene pattern: horizon lines and a sun
	draw_circle(Vector2(76, 24), 10.0, Color(accent.r, accent.g, accent.b, 0.28))
	for i in 3:
		var y: float = 62.0 + float(i) * 9.0
		draw_line(Vector2(12, y), Vector2(88, y), Color(1, 1, 1, 0.05), 1.0)


func _draw_body(skin: Color, outfit: String) -> void:
	var cloth := accent.darkened(0.45)
	match outfit:
		"wrapper":
			cloth = PalimKit.MANGO.darkened(0.35)
		"blazer":
			cloth = PalimKit.INK_4
		"overalls":
			cloth = PalimKit.SKY.darkened(0.52)
		"labcoat":
			cloth = Color("D9DEE6")
		"agbada":
			cloth = PalimKit.VIOLET.darkened(0.2)
		"vest":
			cloth = PalimKit.LIME.darkened(0.5)
		"hoodie":
			cloth = PalimKit.MANGO.darkened(0.38)
		"farm":
			cloth = PalimKit.MINT.darkened(0.55)
		"apron":
			cloth = PalimKit.VIOLET.darkened(0.42)
		_:
			cloth = accent.darkened(0.42)
	# shoulders
	var shoulders := PackedVector2Array([
		Vector2(14, 100), Vector2(16, 86), Vector2(30, 78), Vector2(50, 75),
		Vector2(70, 78), Vector2(84, 86), Vector2(86, 100)
	])
	draw_colored_polygon(shoulders, cloth)
	# neck
	draw_rect(Rect2(43, 62, 14, 16), skin.darkened(0.12))
	# collar
	if outfit == "labcoat" or outfit == "blazer":
		draw_colored_polygon(PackedVector2Array([
			Vector2(39, 75), Vector2(50, 88), Vector2(61, 75), Vector2(56, 74), Vector2(50, 82), Vector2(44, 74)
		]), PalimKit.PAPER)
		draw_line(Vector2(50, 88), Vector2(50, 100), PalimKit.PAPER.darkened(0.25), 1.4)
	elif outfit == "overalls":
		draw_rect(Rect2(40, 82, 20, 18), PalimKit.SKY.darkened(0.25))
		draw_rect(Rect2(44, 85, 4, 4), PalimKit.MANGO)
		draw_rect(Rect2(52, 85, 4, 4), PalimKit.MANGO)
	elif outfit == "agbada":
		draw_colored_polygon(PackedVector2Array([
			Vector2(30, 80), Vector2(50, 96), Vector2(70, 80), Vector2(64, 76), Vector2(50, 88), Vector2(36, 76)
		]), Color(1, 1, 1, 0.22))
	else:
		draw_line(Vector2(50, 86), Vector2(50, 100), Color(0, 0, 0, 0.22), 2.0)
		draw_circle(Vector2(50, 90), 1.6, accent.lightened(0.2))


func _draw_head(skin: Color, _hair: String) -> void:
	_ellipse(Vector2(50, 48), 19.0, 22.0, skin)
	draw_circle(Vector2(31, 50), 3.2, skin.darkened(0.08))
	draw_circle(Vector2(69, 50), 3.2, skin.darkened(0.08))
	# cheek warmth
	draw_circle(Vector2(41, 55), 3.4, Color(skin.r + 0.08, skin.g * 0.9, skin.b * 0.85, 0.45))
	draw_circle(Vector2(59, 55), 3.4, Color(skin.r + 0.08, skin.g * 0.9, skin.b * 0.85, 0.45))


func _draw_face(expression: String, skin: Color) -> void:
	var ink := Color("241A14")
	# brows
	var brow_y: float = 41.0
	var lift: float = 0.0
	if expression == "amused" or expression == "bright":
		lift = -1.2
	if expression == "focused":
		lift = 1.2
	draw_line(Vector2(38, brow_y + lift), Vector2(46, brow_y - 0.6 + lift), ink, 1.8, true)
	draw_line(Vector2(54, brow_y - 0.6 + lift), Vector2(62, brow_y + lift), ink, 1.8, true)
	# eyes
	_ellipse(Vector2(42, 46), 4.1, 2.7, PalimKit.PAPER)
	_ellipse(Vector2(58, 46), 4.1, 2.7, PalimKit.PAPER)
	draw_circle(Vector2(42.4, 46), 1.8, ink)
	draw_circle(Vector2(58.4, 46), 1.8, ink)
	draw_circle(Vector2(43.0, 45.3), 0.6, Color(1, 1, 1, 0.8))
	draw_circle(Vector2(59.0, 45.3), 0.6, Color(1, 1, 1, 0.8))
	# nose
	draw_line(Vector2(50, 48), Vector2(48.6, 53.5), skin.darkened(0.22), 1.3, true)
	draw_circle(Vector2(51.2, 53.8), 1.1, skin.darkened(0.18))
	# mouth
	match expression:
		"grin":
			draw_arc(Vector2(50, 57), 4.6, 0.15, PI - 0.15, 16, ink, 1.7, true)
			draw_line(Vector2(46, 57.4), Vector2(54, 57.4), PalimKit.PAPER, 0.8)
		"amused", "bright", "warm":
			draw_arc(Vector2(50, 56.5), 3.6, 0.25, PI - 0.25, 14, ink, 1.5, true)
		"dry":
			draw_line(Vector2(46.5, 58), Vector2(53.5, 57.2), ink, 1.6, true)
		"focused":
			draw_line(Vector2(46.5, 58), Vector2(53.5, 58), ink, 1.5, true)
		"knowing":
			draw_arc(Vector2(50, 56.0), 3.2, 0.35, PI - 0.55, 12, ink, 1.5, true)
		_:
			draw_line(Vector2(46.5, 57.5), Vector2(53.5, 57.5), ink, 1.5, true)


func _draw_hair(style: String, skin: Color) -> void:
	var hair_color := Color("17110F")
	if style == "grey":
		hair_color = Color("A9A49C")
	match style:
		"gele":
			draw_colored_polygon(PackedVector2Array([
				Vector2(26, 44), Vector2(29, 26), Vector2(44, 18), Vector2(58, 19),
				Vector2(72, 28), Vector2(75, 44), Vector2(69, 36), Vector2(62, 30),
				Vector2(50, 28), Vector2(38, 30), Vector2(31, 36)
			]), PalimKit.MANGO.darkened(0.12))
			draw_arc(Vector2(50, 32), 20.0, PI + 0.3, TAU - 0.3, 24, PalimKit.MANGO.lightened(0.22), 3.0, true)
			draw_arc(Vector2(50, 30), 13.0, PI + 0.5, TAU - 0.5, 20, PalimKit.MANGO.lightened(0.12), 1.6, true)
		"braids":
			_ellipse(Vector2(50, 36), 20.0, 13.0, hair_color)
			for side in [-1, 1]:
				var x: float = 50.0 + float(side) * 19.0
				draw_line(Vector2(x, 40), Vector2(x + float(side) * 3.0, 72), hair_color, 5.0, true)
				draw_line(Vector2(x + float(side) * 2.0, 52), Vector2(x + float(side) * 4.0, 70), Color(1, 1, 1, 0.08), 1.4, true)
			draw_arc(Vector2(50, 33), 14.0, PI + 0.15, TAU - 0.15, 18, Color(1, 1, 1, 0.10), 1.4, true)
		"braids_up":
			_ellipse(Vector2(50, 35), 20.0, 13.0, hair_color)
			draw_circle(Vector2(50, 20), 9.0, hair_color)
			draw_arc(Vector2(50, 20), 6.0, 0.0, TAU, 18, Color(1, 1, 1, 0.10), 1.4, true)
			draw_line(Vector2(70, 40), Vector2(73, 62), hair_color, 4.0, true)
		"locs":
			_ellipse(Vector2(50, 34), 21.0, 13.0, hair_color)
			for i in 7:
				var x: float = 31.0 + float(i) * 6.0
				draw_line(Vector2(x, 32), Vector2(x - 2.0, 54 + float(i % 3) * 5.0), hair_color, 3.4, true)
		"afro":
			draw_circle(Vector2(50, 33), 22.0, hair_color)
			draw_circle(Vector2(38, 29), 9.0, hair_color)
			draw_circle(Vector2(62, 29), 9.0, hair_color)
			draw_circle(Vector2(50, 24), 10.0, hair_color)
		"cap":
			_ellipse(Vector2(50, 34), 20.0, 12.0, PalimKit.INK_3)
			draw_rect(Rect2(28, 32, 44, 5), PalimKit.INK_3)
			draw_circle(Vector2(66, 34), 2.2, accent)
		"cap_back":
			_ellipse(Vector2(50, 34), 20.0, 12.0, PalimKit.INK_3)
			draw_rect(Rect2(27, 33, 12, 4), PalimKit.INK_3)
			draw_circle(Vector2(50, 22), 2.0, accent)
		"fade":
			draw_colored_polygon(PackedVector2Array([
				Vector2(30, 44), Vector2(30, 31), Vector2(40, 25), Vector2(60, 25),
				Vector2(70, 31), Vector2(70, 44), Vector2(66, 33), Vector2(58, 28),
				Vector2(42, 28), Vector2(34, 33)
			]), hair_color)
			draw_line(Vector2(34, 38), Vector2(38, 35), Color(1, 1, 1, 0.12), 1.0)
		"short":
			draw_colored_polygon(PackedVector2Array([
				Vector2(30, 44), Vector2(30, 32), Vector2(42, 25), Vector2(58, 25),
				Vector2(70, 32), Vector2(70, 44), Vector2(64, 32), Vector2(50, 29),
				Vector2(36, 32)
			]), hair_color)
		"grey":
			draw_colored_polygon(PackedVector2Array([
				Vector2(29, 44), Vector2(29, 32), Vector2(40, 25), Vector2(60, 25),
				Vector2(71, 32), Vector2(71, 44), Vector2(66, 34), Vector2(50, 30), Vector2(34, 34)
			]), hair_color)
			draw_line(Vector2(44, 60), Vector2(56, 60), hair_color, 5.0, true)
		_:
			_ellipse(Vector2(50, 34), 20.0, 12.0, hair_color)


func _draw_accessory(style: String, outfit: String) -> void:
	if who == "mr_adeyemi":
		draw_arc(Vector2(42, 46), 6.2, 0.0, TAU, 20, Color("C7A15C"), 1.2, true)
		draw_arc(Vector2(58, 46), 6.2, 0.0, TAU, 20, Color("C7A15C"), 1.2, true)
		draw_line(Vector2(48, 46), Vector2(52, 46), Color("C7A15C"), 1.2)
	if who == "dr_ify":
		draw_arc(Vector2(50, 30), 8.0, PI + 0.5, TAU - 0.5, 14, PalimKit.MINT, 1.4, true)
	if who == "amaka":
		draw_arc(Vector2(50, 36), 24.0, PI + 0.15, TAU - 0.15, 24, PalimKit.MANGO, 2.6, true)
		draw_circle(Vector2(26, 46), 5.0, PalimKit.MANGO)
		draw_circle(Vector2(74, 46), 5.0, PalimKit.MANGO)
	if who == "tunde":
		draw_circle(Vector2(38, 58), 1.1, PalimKit.LIME)
	if who == "sadiq":
		draw_arc(Vector2(42, 46), 5.0, 0.0, TAU, 16, PalimKit.PAPER, 0.8, true)
		draw_arc(Vector2(58, 46), 5.0, 0.0, TAU, 16, PalimKit.PAPER, 0.8, true)
		draw_line(Vector2(47, 46), Vector2(53, 46), PalimKit.PAPER, 0.8)
	if outfit == "labcoat":
		draw_rect(Rect2(64, 86, 8, 12), PalimKit.PAPER)
		draw_line(Vector2(68, 86), Vector2(68, 80), PalimKit.VIOLET, 1.6)


func _ellipse(center: Vector2, rx: float, ry: float, color: Color, segments: int = 28) -> void:
	var points := PackedVector2Array()
	for i in segments:
		var angle := TAU * float(i) / float(segments)
		points.append(center + Vector2(cos(angle) * rx, sin(angle) * ry))
	draw_colored_polygon(points, color)
