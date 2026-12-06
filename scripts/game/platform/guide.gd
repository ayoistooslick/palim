class_name PalimGuide
extends Node2D
## A crew member standing in the level ahead of a gate. They are drawn in the
## same paper-cut language as the world, they demonstrate the upcoming concept
## with a physical prop, and they speak in two or three short beats before the
## WAEC gate asks about it.

var lesson: Dictionary = {}
var accent: Color = Color("C6F24E")
var tint: Color = Color("2E2A6B")
var trigger: float = 165.0
var spoken: bool = false

var _t: float = 0.0
var _near: bool = false
var _demo: String = "tally"


func setup(lesson_data: Dictionary, guide_tint: Color, guide_accent: Color) -> void:
	lesson = lesson_data
	tint = guide_tint
	accent = guide_accent
	_demo = str(lesson.get("demo", "tally"))
	z_index = 4


func _ready() -> void:
	add_to_group("guide")


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func set_near(value: bool) -> void:
	if value != _near:
		_near = value
		queue_redraw()


func _body_origin() -> Vector2:
	return Vector2(0, -2.0 + sin(_t * 2.2) * 1.6)


func _draw() -> void:
	var bob := _body_origin()
	# ground shadow
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.32))
	draw_circle(Vector2(0, 4), 20.0, Color(0, 0, 0, 0.22))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# legs
	draw_rect(Rect2(bob + Vector2(-9, -18), Vector2(7, 18)), tint.darkened(0.35))
	draw_rect(Rect2(bob + Vector2(2, -18), Vector2(7, 18)), tint.darkened(0.35))
	# torso
	var torso := PackedVector2Array([
		bob + Vector2(-12, -44), bob + Vector2(12, -44),
		bob + Vector2(14, -18), bob + Vector2(-14, -18),
	])
	draw_colored_polygon(torso, tint.lightened(0.08))
	# scarf / accent sash
	draw_line(bob + Vector2(-12, -38), bob + Vector2(12, -34), accent, 4.0, true)
	# arms, one raised while speaking
	var arm_lift: float = -8.0 + (sin(_t * 3.0) * 4.0 if _near else 0.0)
	draw_line(bob + Vector2(-12, -40), bob + Vector2(-20, -22 + arm_lift * 0.2), tint.darkened(0.2), 5.0, true)
	draw_line(bob + Vector2(12, -40), bob + Vector2(22, -30 + arm_lift), tint.darkened(0.2), 5.0, true)
	# head
	draw_circle(bob + Vector2(0, -54), 11.0, Color("8C5A3C"))
	draw_circle(bob + Vector2(0, -58), 11.0, Color("3A2A22"))
	draw_rect(Rect2(bob + Vector2(-11, -52), Vector2(22, 6)), Color("8C5A3C"))
	draw_circle(bob + Vector2(-4, -53), 1.6, Color("12100F"))
	draw_circle(bob + Vector2(4, -53), 1.6, Color("12100F"))
	# cap in the district accent
	var cap := PackedVector2Array([
		bob + Vector2(-12, -64), bob + Vector2(12, -64),
		bob + Vector2(10, -70), bob + Vector2(-10, -70),
	])
	draw_colored_polygon(cap, accent)
	draw_rect(Rect2(bob + Vector2(-14, -65), Vector2(28, 3)), accent.darkened(0.2))

	_draw_demo(bob + Vector2(34, -6))

	# speech mark: the thing that makes a guide readable from a distance
	var bubble := bob + Vector2(0, -92)
	var pulse := 1.0 + sin(_t * 4.0) * 0.06
	draw_circle(bubble, 14.0 * pulse, accent)
	draw_circle(bubble, 11.0 * pulse, Color("0C111B"))
	var font := PalimKit.ui_font(800)
	draw_string(font, bubble + Vector2(-3.5, 6.0), "!", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, accent)


func _draw_demo(origin: Vector2) -> void:
	match _demo:
		"slope":
			var tri := PackedVector2Array([origin + Vector2(-26, 0), origin + Vector2(30, 0), origin + Vector2(30, -34)])
			draw_colored_polygon(tri, Color(1, 1, 1, 0.14))
			draw_polyline(PackedVector2Array([tri[0], tri[2], tri[1]]), Color(1, 1, 1, 0.22), 2.0, true)
			var f: float = fmod(_t * 0.55, 1.0)
			var along := Vector2(-26, 0).lerp(Vector2(30, -34), f)
			draw_circle(along + Vector2(0, -8), 8.0, accent)
			draw_line(along + Vector2(0, -8), along + Vector2(0, 14), Color(accent.r, accent.g, accent.b, 0.25), 2.0)
		"flask":
			var body := PackedVector2Array([origin + Vector2(-14, 0), origin + Vector2(14, 0),
				origin + Vector2(6, -22), origin + Vector2(-6, -22)])
			draw_colored_polygon(body, Color(1, 1, 1, 0.20))
			var ph: float = 0.5 + 0.5 * sin(_t * 1.6)
			var liquid := Color(0.35, 0.95, 0.55).lerp(Color(0.95, 0.35, 0.55), ph)
			draw_rect(Rect2(origin + Vector2(-11, -9), Vector2(22, 9)), Color(liquid.r, liquid.g, liquid.b, 0.85))
			draw_rect(Rect2(origin + Vector2(-5, -30), Vector2(10, 9)), Color(1, 1, 1, 0.28))
			draw_line(origin + Vector2(-18, -34), origin + Vector2(-18, -12), Color(1, 1, 1, 0.18), 2.0)
		"leaf":
			var leaf := PackedVector2Array([origin + Vector2(-18, -6), origin + Vector2(0, -30),
				origin + Vector2(20, -8), origin + Vector2(0, 6)])
			draw_colored_polygon(leaf, Color(accent.r, accent.g, accent.b, 0.75))
			draw_line(origin + Vector2(-18, -6), origin + Vector2(20, -8), Color(0, 0, 0, 0.35), 2.0, true)
			for i in 3:
				var f: float = fmod(_t * 0.7 + i * 0.33, 1.0)
				draw_circle(origin + Vector2(-10 + i * 10, -34 + f * 40), 2.6,
					Color(1, 0.95, 0.6, 0.9 - f * 0.7))
		"banner":
			draw_rect(Rect2(origin + Vector2(-22, -30), Vector2(44, 28)), Color(1, 1, 1, 0.14))
			draw_rect(Rect2(origin + Vector2(-22, -30), Vector2(44, 28)), Color(1, 1, 1, 0.25), false, 1.5)
			for i in 3:
				var w := 30.0 - i * 6.0
				draw_rect(Rect2(origin + Vector2(-16, -24 + i * 7), Vector2(w, 2.4)), Color(1, 1, 1, 0.55))
			draw_circle(origin + Vector2(20, -34), 6.0, accent)
		_:
			# tally beads: three columns in three bases
			for c in 3:
				var x: float = origin.x - 16 + c * 14
				draw_line(Vector2(x, origin.y), Vector2(x, origin.y - 32), Color(1, 1, 1, 0.22), 2.0)
				for i in (c + 2):
					draw_circle(Vector2(x, origin.y - 8 - i * 8), 4.2,
						accent.lerp(Color(1, 1, 1, 0.9), float(c) * 0.25))
