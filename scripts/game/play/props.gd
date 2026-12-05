class_name PalimProps
extends RefCounted
## Interactive level furniture. Everything here draws itself from primitives so a
## district can be re-skinned without shipping texture sets.
##
## Nested classes keep the prop family in one file: the level builder creates
## them, the play screen owns the puzzle UI, and each prop only reports contact.

const FONT_WEIGHT := 700


static func _font(size: int, weight: int = FONT_WEIGHT) -> Font:
	return PalimKit.ui_font(weight)


static func _contact(area: Area2D, size_px: Vector2, y_offset: float = 0.0) -> void:
	## Areas only see the runner's layer (2); vines are found on layer 4.
	area.collision_layer = 0
	area.collision_mask = 2
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size_px
	shape.shape = rect
	shape.position = Vector2(0, y_offset)
	area.add_child(shape)


# --------------------------------------------------------------------------
# Collectible artifact
# --------------------------------------------------------------------------

class Pickup extends Area2D:
	signal collected(pickup)
	var glyph: String = "\u03a3"
	var tint: Color = PalimKit.LIME
	var taken: bool = false
	var bob: float = 0.0

	func setup(text: String, color: Color) -> void:
		glyph = text
		tint = color
		bob = randf() * TAU
		z_index = 4
		collision_layer = 0
		collision_mask = 2
		var shape := CollisionShape2D.new()
		var circle := CircleShape2D.new()
		circle.radius = 24.0
		shape.shape = circle
		add_child(shape)
		body_entered.connect(_on_body_entered)
		queue_redraw()

	func _process(delta: float) -> void:
		bob += delta * 2.2
		queue_redraw()

	func _on_body_entered(body: Node) -> void:
		if taken or not body is CharacterBody2D:
			return
		taken = true
		monitoring = false
		collected.emit(self)
		var tween := create_tween()
		tween.set_parallel(true)
		tween.tween_property(self, "position:y", position.y - 26.0, 0.35)
		tween.tween_property(self, "modulate:a", 0.0, 0.35)
		tween.chain().tween_callback(queue_free)

	func _draw() -> void:
		if taken:
			return
		var lift: float = sin(bob) * 4.0
		draw_set_transform(Vector2(0, lift), sin(bob * 0.7) * 0.12, Vector2.ONE)
		draw_circle(Vector2(0, 6), 20.0, Color(tint.r, tint.g, tint.b, 0.10))
		draw_circle(Vector2.ZERO, 15.0, Color(0.04, 0.05, 0.09, 0.92))
		draw_arc(Vector2.ZERO, 15.0, 0, TAU, 24, tint, 1.6, true)
		draw_string(PalimProps._font(15), Vector2(-9, 5), glyph, HORIZONTAL_ALIGNMENT_CENTER, 18, 15, tint)
		# little sparkle so it reads as pickable on a small screen
		draw_circle(Vector2(11, -11), 1.8, PalimKit.PAPER)


# --------------------------------------------------------------------------
# Puzzle lock: a barrier with a console. Solving it opens the way.
# --------------------------------------------------------------------------

class Gate extends Node2D:
	signal engaged(gate)
	signal disengaged(gate)
	var index: int = 0
	var label: String = "LOCK"
	var tint: Color = PalimKit.LIME
	var kind: String = "lock"
	var solved: bool = false
	var has_player: bool = false
	var _wall: StaticBody2D = null
	var _flash: float = 0.0
	var _t: float = 0.0

	func setup(i: int, text: String, color: Color, style: String) -> void:
		index = i
		label = text
		tint = color
		kind = style
		z_index = 3
		_build()

	func _build() -> void:
		var console := Area2D.new()
		console.z_index = 4
		PalimProps._contact(console, Vector2(104, 130), -58)
		console.position = Vector2.ZERO
		console.body_entered.connect(func(body: Node) -> void:
			if body is CharacterBody2D:
				has_player = true
				engaged.emit(self))
		console.body_exited.connect(func(body: Node) -> void:
			if body is CharacterBody2D:
				has_player = false
				disengaged.emit(self))
		add_child(console)

		_wall = StaticBody2D.new()
		_wall.z_index = 2
		var wall_shape := CollisionShape2D.new()
		var wall_rect := RectangleShape2D.new()
		wall_rect.size = Vector2(46, 384)
		wall_shape.shape = wall_rect
		_wall.add_child(wall_shape)
		_wall.position = Vector2(46, -192)
		add_child(_wall)

	func open() -> void:
		if solved:
			return
		solved = true
		_flash = 1.0
		if _wall != null:
			_wall.queue_free()
			_wall = null
		var tween := create_tween()
		tween.tween_property(self, "modulate", Color(1, 1, 1, 0.35), 0.5)
		tween.tween_callback(func() -> void: visible = false)

	func _process(delta: float) -> void:
		_t += delta
		_flash = maxf(0.0, _flash - delta * 1.4)
		queue_redraw()

	func _draw() -> void:
		# barrier posts
		draw_rect(Rect2(-6, -380, 10, 380), Color("161B28"))
		draw_rect(Rect2(40, -380, 10, 380), Color("161B28"))
		for i in 6:
			var y: float = -360.0 + float(i) * 60.0
			draw_line(Vector2(4, y), Vector2(46, y + 22), Color(tint.r, tint.g, tint.b, 0.22), 2.0)
		# console
		draw_rect(Rect2(-30, -112, 60, 100), Color("11151F"))
		draw_rect(Rect2(-30, -112, 60, 100), Color(tint.r, tint.g, tint.b, 0.55), false, 1.6)
		draw_rect(Rect2(-24, -104, 48, 34), Color(tint.r, tint.g, tint.b, 0.18 if not solved else 0.5))
		var glyph: String = ["\u25b2", "\u25c6", "\u25cf"][index % 3]
		draw_string(PalimProps._font(18), Vector2(-24, -79), glyph, HORIZONTAL_ALIGNMENT_CENTER, 48, 18, tint)
		draw_string(PalimProps._font(9, 750), Vector2(-24, -52), "LOCK %d" % (index + 1),
			HORIZONTAL_ALIGNMENT_CENTER, 48, 9, Color(1, 1, 1, 0.55))
		# status lamp
		var lamp: Color = PalimKit.MINT if solved else tint
		draw_circle(Vector2(0, -30), 4.0, lamp)
		draw_circle(Vector2(0, -30), 9.0, Color(lamp.r, lamp.g, lamp.b, 0.22))
		if not solved and has_player:
			var pulse: float = 0.5 + 0.5 * sin(_t * 5.0)
			draw_arc(Vector2(0, -58), 56.0 + pulse * 3.0, 0, TAU, 32,
				Color(tint.r, tint.g, tint.b, 0.45), 1.6, true)
		if _flash > 0.0:
			draw_circle(Vector2(0, -60), 90.0 * (1.0 - _flash), Color(tint.r, tint.g, tint.b, _flash * 0.25))


# --------------------------------------------------------------------------
# Talkable character
# --------------------------------------------------------------------------

class Npc extends Node2D:
	signal engaged(npc)
	signal disengaged(npc)
	var who: String = ""
	var tint: Color = PalimKit.MANGO
	var has_player: bool = false
	var name_text: String = ""
	var _t: float = 0.0

	func setup(character: Dictionary, color: Color) -> void:
		who = str(character.get("id", ""))
		name_text = str(character.get("short", character.get("name", "")))
		tint = color
		_t = randf() * TAU
		z_index = 3
		var area := Area2D.new()
		PalimProps._contact(area, Vector2(104, 150), -60)
		area.position = Vector2.ZERO
		area.body_entered.connect(func(body: Node) -> void:
			if body is CharacterBody2D:
				has_player = true
				engaged.emit(self))
		area.body_exited.connect(func(body: Node) -> void:
			if body is CharacterBody2D:
				has_player = false
				disengaged.emit(self))
		add_child(area)
		queue_redraw()

	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()

	func _draw() -> void:
		var bob: float = sin(_t * 1.6) * 2.0
		var skin: Color = Color("8A5A3C")
		draw_set_transform(Vector2(0, bob), 0.0, Vector2.ONE)
		draw_circle(Vector2(0, -2), 20.0, Color(0, 0, 0, 0.25))
		# legs
		draw_line(Vector2(-7, -4), Vector2(-7, -26), Color("232A3B"), 8.0)
		draw_line(Vector2(7, -4), Vector2(7, -26), Color("232A3B"), 8.0)
		# torso
		draw_colored_polygon(PackedVector2Array([
			Vector2(-15, -26), Vector2(15, -26), Vector2(12, -72), Vector2(-12, -72)
		]), tint.darkened(0.35))
		draw_line(Vector2(-12, -58), Vector2(12, -58), Color(tint.r, tint.g, tint.b, 0.7), 3.0)
		# arms
		draw_line(Vector2(-14, -66), Vector2(-22, -40), tint.darkened(0.2), 6.0)
		draw_line(Vector2(14, -66), Vector2(21, -44), tint.darkened(0.2), 6.0)
		# head
		draw_circle(Vector2(0, -86), 15.0, skin)
		draw_circle(Vector2(0, -92), 14.0, Color("1A1420"))
		draw_circle(Vector2(0, -84), 13.0, skin)
		draw_circle(Vector2(4, -86), 1.7, Color("0B0D14"))
		draw_circle(Vector2(-4, -86), 1.7, Color("0B0D14"))
		draw_line(Vector2(-3, -79), Vector2(4, -79), Color("0B0D14"), 1.4)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		# name plate
		if has_player:
			var width: float = maxf(58.0, float(name_text.length()) * 6.6)
			draw_rect(Rect2(-width * 0.5, -132, width, 20), Color(0.04, 0.05, 0.09, 0.9))
			draw_rect(Rect2(-width * 0.5, -132, width, 20), Color(tint.r, tint.g, tint.b, 0.5), false, 1.0)
			draw_string(PalimProps._font(10, 750), Vector2(-width * 0.5, -118), name_text.to_upper(),
				HORIZONTAL_ALIGNMENT_CENTER, width, 10, tint)


# --------------------------------------------------------------------------
# Checkpoint lantern
# --------------------------------------------------------------------------

class Checkpoint extends Area2D:
	signal lit(checkpoint)
	var active: bool = false
	var _t: float = 0.0

	func setup() -> void:
		z_index = 2
		collision_layer = 0
		collision_mask = 2
		var shape := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = Vector2(96, 170)
		shape.shape = rect
		shape.position = Vector2(0, -85)
		add_child(shape)
		body_entered.connect(func(body: Node) -> void:
			if body is CharacterBody2D and not active:
				active = true
				lit.emit(self))

	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()

	func _draw() -> void:
		var base := Color("1A2030")
		draw_rect(Rect2(-4, -60, 8, 62), base)
		draw_rect(Rect2(-18, -76, 36, 18), base)
		var glow: Color = PalimKit.MANGO if active else Color("333A4D")
		draw_circle(Vector2(0, -66), 7.0, glow)
		if active:
			var pulse: float = 0.55 + 0.45 * sin(_t * 3.0)
			draw_circle(Vector2(0, -66), 26.0 + pulse * 5.0, Color(glow.r, glow.g, glow.b, 0.14))
			draw_circle(Vector2(0, -66), 40.0 + pulse * 8.0, Color(glow.r, glow.g, glow.b, 0.07))
		draw_circle(Vector2(0, 4), 16.0, Color(0, 0, 0, 0.22))


# --------------------------------------------------------------------------
# Hazard
# --------------------------------------------------------------------------

class Hazard extends Area2D:
	signal hit(hazard)
	var kind: String = "spike"
	var tint: Color = PalimKit.CLAY
	var span: float = 96.0
	var _t: float = 0.0

	func setup(style: String, width: float, color: Color) -> void:
		kind = style
		span = width
		tint = color
		z_index = 2
		var shape := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = Vector2(width, 40)
		shape.shape = rect
		add_child(shape)
		collision_layer = 0
		collision_mask = 2
		body_entered.connect(func(body: Node) -> void:
			if body is CharacterBody2D:
				hit.emit(self))

	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()

	func _draw() -> void:
		if kind == "spark":
			for i in int(span / 26.0):
				var x: float = -span * 0.5 + 13.0 + float(i) * 26.0
				var flick: float = 0.6 + 0.4 * sin(_t * 9.0 + float(i))
				draw_circle(Vector2(x, -6), 7.0, Color(tint.r, tint.g, tint.b, 0.20 * flick))
				draw_line(Vector2(x - 4, 8), Vector2(x, -14 - flick * 4.0), tint, 2.0)
				draw_line(Vector2(x + 5, 8), Vector2(x, -12), tint.lightened(0.2), 1.6)
		else:
			var count: int = maxi(2, int(span / 18.0))
			for i in count:
				var x: float = -span * 0.5 + 9.0 + float(i) * (span / float(count))
				draw_colored_polygon(PackedVector2Array([
					Vector2(x - 9, 10), Vector2(x, -20), Vector2(x + 9, 10)
				]), Color("2A2233"))
				draw_colored_polygon(PackedVector2Array([
					Vector2(x - 4, 6), Vector2(x, -14), Vector2(x + 2, 6)
				]), tint)


# --------------------------------------------------------------------------
# Bounce pad and climbable vine
# --------------------------------------------------------------------------

class Bounce extends Area2D:
	var tint: Color = PalimKit.SKY
	var power: float = 1120.0

	func setup(color: Color) -> void:
		tint = color
		PalimProps._contact(self, Vector2(96, 30))
		body_entered.connect(func(body: Node) -> void:
			if body.has_method("bounce"):
				body.call("bounce", power))

	func _draw() -> void:
		draw_rect(Rect2(-44, -12, 88, 12), Color("141A26"))
		draw_rect(Rect2(-44, -12, 88, 4), tint)
		for i in 3:
			draw_line(Vector2(-30 + i * 30, -19), Vector2(-18 + i * 30, -19),
				Color(tint.r, tint.g, tint.b, 0.55), 2.0)
		draw_circle(Vector2(0, -2), 22.0, Color(tint.r, tint.g, tint.b, 0.10))


class Vine extends Area2D:
	var tall: float = 240.0
	var tint: Color = PalimKit.MINT
	var _t: float = 0.0

	func setup(height: float, color: Color) -> void:
		tall = height
		tint = color
		add_to_group("vine")
		z_index = 1
		collision_layer = 4
		collision_mask = 0
		var shape := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = Vector2(56, height)
		shape.shape = rect
		add_child(shape)
		position.y -= height * 0.5

	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()

	func _draw() -> void:
		var top: float = -tall * 0.5
		var bottom: float = tall * 0.5
		draw_line(Vector2(0, top), Vector2(-3, bottom), Color("1E3527"), 7.0)
		var steps: int = int(tall / 26.0)
		for i in steps:
			var y: float = top + float(i) * 26.0
			var sway: float = sin(_t * 1.4 + float(i) * 0.6) * 2.5
			draw_line(Vector2(-2, y), Vector2(14 + sway, y - 10), Color("2C4A36"), 3.0)
			draw_circle(Vector2(15 + sway, y - 12), 5.5, tint.darkened(0.15))
			draw_circle(Vector2(15 + sway, y - 14), 3.5, tint)
		draw_circle(Vector2(-3, bottom), 4.0, Color("2C4A36"))


# --------------------------------------------------------------------------
# Moving platform
# --------------------------------------------------------------------------

class MovingPlatform extends AnimatableBody2D:
	var travel: Vector2 = Vector2(0, -160)
	var duration: float = 3.2
	var tint: Color = PalimKit.SKY
	var span: Vector2 = Vector2(150, 24)

	func setup(size: Vector2, move: Vector2, seconds: float, color: Color) -> void:
		span = size
		travel = move
		duration = seconds
		tint = color
		var shape := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = size
		shape.shape = rect
		add_child(shape)
		z_index = 2

	func _ready() -> void:
		var tween := create_tween()
		tween.set_loops()
		tween.set_trans(Tween.TRANS_SINE)
		tween.set_ease(Tween.EASE_IN_OUT)
		tween.tween_property(self, "position", position + travel, duration)
		tween.tween_interval(0.5)
		tween.tween_property(self, "position", position, duration)
		tween.tween_interval(0.5)

	func _draw() -> void:
		draw_rect(Rect2(-span.x * 0.5, -span.y * 0.5, span.x, span.y), Color("141A26"))
		draw_rect(Rect2(-span.x * 0.5, -span.y * 0.5, span.x, 5), tint)
		for i in 3:
			draw_line(Vector2(-span.x * 0.5 + 12 + i * 40, span.y * 0.5 - 6),
				Vector2(-span.x * 0.5 + 24 + i * 40, -span.y * 0.5 + 6),
				Color(tint.r, tint.g, tint.b, 0.18), 2.0)


# --------------------------------------------------------------------------
# District exit
# --------------------------------------------------------------------------

class Exit extends Area2D:
	signal reached(exit_node)
	var open: bool = false
	var has_player: bool = false
	var tint: Color = PalimKit.LIME
	var _t: float = 0.0

	func setup(color: Color) -> void:
		tint = color
		z_index = 3
		var shape := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = Vector2(120, 220)
		shape.shape = rect
		shape.position = Vector2(0, -90)
		add_child(shape)
		collision_layer = 0
		collision_mask = 2
		body_entered.connect(func(body: Node) -> void:
			if body is CharacterBody2D:
				has_player = true
				if open:
					reached.emit(self))
		body_exited.connect(func(body: Node) -> void:
			if body is CharacterBody2D:
				has_player = false)

	func set_open(value: bool) -> void:
		open = value
		queue_redraw()

	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()

	func _draw() -> void:
		var col: Color = tint if open else Color("2A3145")
		# bus stop frame
		draw_rect(Rect2(-52, -120, 104, 122), Color("101521"))
		draw_rect(Rect2(-52, -120, 104, 122), Color(col.r, col.g, col.b, 0.7), false, 2.0)
		draw_rect(Rect2(-44, -112, 88, 60), Color(col.r, col.g, col.b, 0.18 if open else 0.05))
		draw_string(PalimProps._font(11, 800), Vector2(-44, -96), "NIGHTLINE",
			HORIZONTAL_ALIGNMENT_CENTER, 88, 11, col)
		draw_string(PalimProps._font(8, 600), Vector2(-44, -82), "STOP 07",
			HORIZONTAL_ALIGNMENT_CENTER, 88, 8, Color(1, 1, 1, 0.45))
		if open:
			var pulse: float = 0.5 + 0.5 * sin(_t * 3.4)
			draw_rect(Rect2(-36, -44, 72, 44), Color(col.r, col.g, col.b, 0.10 + pulse * 0.12))
			draw_circle(Vector2(0, -22), 5.0, col)
		draw_circle(Vector2(0, 6), 26.0, Color(0, 0, 0, 0.25))
