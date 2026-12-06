class_name PalimMechanics
extends RefCounted
## The five subject mechanics. Each one is a piece of the level you have to
## understand to get through, using the verbs you already have: jump, land,
## push, carry and roll. No quiz popup, no text card: the teaching is in the
## geometry, the labels and the feedback.
##
##   Tally      mathematics — land on the platform whose value is correct
##   Crate      physics     — push a mass onto a plate to lower a barrier
##   Indicator  chemistry   — pick the reagent that matches the vat's pH
##   Vine       biology     — carry light to a vine until it grows you a way up
##   WordDoor   english     — collect letters in order to complete the word

const CELL: int = 64


# --------------------------------------------------------------------------
# Base: a trial is a piece of level that can be solved
# --------------------------------------------------------------------------

class Trial extends Node2D:
	signal solved(kind: String, marks: int)

	var topic_id: String = ""
	var accent: Color = Color(0.85, 1.0, 0.4)
	var marks: int = 2
	var solved_flag: bool = false
	var title: String = "TRIAL"

	func _finish() -> void:
		if solved_flag:
			return
		solved_flag = true
		solved.emit(title, marks)

	## Tests drive this instead of steering a character through the geometry.
	func force_solve() -> void:
		_finish()

	func _label(text: String, at: Vector2, size: int = 16,
			colour: Color = Color.WHITE, width: float = 240.0) -> Label:
		var label := PalimKit.txt(text, size, colour, width)
		label.position = at
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		add_child(label)
		return label

	func _board(text: String, at: Vector2, colour: Color, width: float = 260.0) -> void:
		var panel := PanelContainer.new()
		panel.position = at
		panel.custom_minimum_size = Vector2(width, 0)
		panel.add_theme_stylebox_override("panel", PalimKit.glass_box(colour, 10))
		add_child(panel)
		var label := PalimKit.txt(text, 13, PalimKit.PAPER, width - 20)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		panel.add_child(label)

	func _pad(at: Vector2, width: float, colour: Color, thickness: float = 20.0) -> StaticBody2D:
		var body := StaticBody2D.new()
		body.position = at
		body.collision_layer = 1
		body.collision_mask = 0
		var shape := CollisionShape2D.new()
		var box := RectangleShape2D.new()
		box.size = Vector2(width, thickness)
		shape.shape = box
		body.add_child(shape)
		var art := ColorRect.new()
		art.color = colour
		art.size = Vector2(width, thickness)
		art.position = Vector2(-width * 0.5, -thickness * 0.5)
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		body.add_child(art)
		var lip := ColorRect.new()
		lip.color = colour.lightened(0.35)
		lip.size = Vector2(width, 5)
		lip.position = Vector2(-width * 0.5, -thickness * 0.5)
		lip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		body.add_child(lip)
		add_child(body)
		return body

	func _barrier(at_x: float, height: int = 3) -> StaticBody2D:
		var body := StaticBody2D.new()
		body.position = Vector2(at_x, 0.0)
		body.collision_layer = 1
		body.collision_mask = 0
		var shape := CollisionShape2D.new()
		var box := RectangleShape2D.new()
		box.size = Vector2(CELL * 0.92, CELL * height)
		shape.shape = box
		shape.position = Vector2(0.0, -CELL * height * 0.5)
		body.add_child(shape)
		for i in height:
			var bar := ColorRect.new()
			bar.color = Color(0.2, 0.19, 0.26)
			bar.size = Vector2(CELL * 0.92, CELL)
			bar.position = Vector2(-CELL * 0.46, -CELL * (i + 1))
			bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
			body.add_child(bar)
			var strip := ColorRect.new()
			strip.color = Color(accent.r, accent.g, accent.b, 0.75)
			strip.size = Vector2(CELL * 0.92, 6)
			strip.position = Vector2(-CELL * 0.46, -CELL * (i + 1) + 12)
			strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
			body.add_child(strip)
		add_child(body)
		return body

	func _sink(node: StaticBody2D, height: int = 3) -> void:
		if node == null:
			return
		var tween := create_tween()
		tween.tween_property(node, "position:y", CELL * float(height) + 8.0, 0.5) \
			.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)

	func _bridge_floor(center_x: float, width: float) -> StaticBody2D:
		var body := StaticBody2D.new()
		body.position = Vector2(center_x, 4.0)
		body.collision_layer = 1
		body.collision_mask = 0
		var shape := CollisionShape2D.new()
		var box := RectangleShape2D.new()
		box.size = Vector2(width, 22.0)
		shape.shape = box
		body.add_child(shape)
		var art := ColorRect.new()
		art.color = Color(0.38, 0.27, 0.18)
		art.size = Vector2(width, 22.0)
		art.position = Vector2(-width * 0.5, -11.0)
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		body.add_child(art)
		body.visible = false
		body.get_child(0).set_deferred("disabled", true)
		add_child(body)
		return body

	func _show_bridge(body: StaticBody2D) -> void:
		body.visible = true
		var shape := body.get_child(0) as CollisionShape2D
		shape.set_deferred("disabled", false)
		var tween := create_tween()
		tween.tween_property(body, "modulate", Color(1, 1, 1), 0.3).from(Color(1.6, 1.6, 1.2))

	func _glow(at: Vector2, colour: Color) -> Sprite2D:
		var sprite := PalimActors.sprite("tiles", "star", 92.0)
		sprite.position = at
		sprite.modulate = Color(colour.r, colour.g, colour.b, 0.25)
		add_child(sprite)
		return sprite


# --------------------------------------------------------------------------
# Mathematics: the tally bridge
# --------------------------------------------------------------------------

class Tally extends Trial:
	## Three pads over a gap. Each carries a numeral. Only the pad whose value
	## equals the prompt stays under your feet; the others throw you back.
	var prompt: String = "1101 in base two"
	var options: Array = [13, 11, 9]
	var answer: int = 13
	var span: int = 7

	var _pads: Array = []
	var _labels: Array = []
	var _bridge: StaticBody2D
	var _gate: StaticBody2D
	var _used: int = 0

	func _ready() -> void:
		title = "TALLY BRIDGE"
		z_index = 1
		var board_y := -226.0
		_board("TALLY BRIDGE\n%s\nLand on the pad that carries this value." % prompt,
			Vector2(-150.0, board_y), accent, 300.0)
		for i in options.size():
			var offset := 2.0 + float(i) * 2.2
			var pad := _pad(Vector2(offset * CELL, -20.0), 1.7 * CELL,
				Color(0.22, 0.25, 0.34), 22.0)
			var label := _label(str(options[i]), Vector2(offset * CELL - 44.0, -74.0), 22,
				Color(1, 1, 1), 88.0)
			var glow := _glow(Vector2(offset * CELL, -18.0), accent)
			_pads.append(pad)
			_labels.append(label)
			glow.visible = false
			pad.set_meta("glow", glow)
			var sensor := Area2D.new()
			sensor.collision_layer = 0
			sensor.collision_mask = 2
			var shape := CollisionShape2D.new()
			var box := RectangleShape2D.new()
			box.size = Vector2(1.7 * CELL, 34.0)
			shape.shape = box
			shape.position = Vector2(0.0, -12.0)
			sensor.add_child(shape)
			pad.add_child(sensor)
			sensor.body_entered.connect(_on_pad.bind(i, sensor))
		_add_span()

	func _add_span() -> void:
		# The far edge stays out of reach until the bridge is earned.
		_bridge = _bridge_floor(CELL * (span * 0.5 + 1.0), CELL * span)
		_gate = _barrier(CELL * (span + 1.6), 3)

	func _on_pad(body: Node, index: int, sensor: Area2D) -> void:
		if solved_flag or not body is PalimHero:
			return
		var hero := body as PalimHero
		_used += 1
		var pad: StaticBody2D = _pads[index]
		var glow: Sprite2D = pad.get_meta("glow")
		if int(options[index]) == answer:
			glow.visible = true
			_solved_pad(pad)
			PalimSfx.play(self, "gem", -4.0)
			_show_bridge(_bridge)
			_sink(_gate, 3)
			for other in _pads:
				var other_pad: StaticBody2D = other
				if other_pad != pad:
					other_pad.get_child(0).set_deferred("disabled", true)
					var fade := create_tween()
					fade.tween_property(other_pad, "modulate:a", 0.0, 0.3)
			var tween := create_tween()
			tween.tween_property(self, "modulate", Color(1.25, 1.25, 1.15), 0.12)
			tween.tween_property(self, "modulate", Color(1, 1, 1), 0.3)
			_finish()
		else:
			# Wrong value: the pad rejects you, the way a wrong tally would.
			var tween := create_tween()
			tween.tween_property(pad, "position:x", pad.position.x + 10.0, 0.06)
			tween.tween_property(pad, "position:x", pad.position.x - 10.0, 0.08)
			tween.tween_property(pad, "position:x", pad.position.x, 0.06)
			PalimSfx.play(self, "select", -5.0)
			hero.hurt_from(pad.global_position)
			var mark: Label = _labels[index]
			mark.modulate = Color(1.0, 0.45, 0.4)
			var fade := create_tween()
			fade.tween_interval(0.5)
			fade.tween_property(mark, "modulate", Color(1, 1, 1), 0.4)

	func _solved_pad(pad: StaticBody2D) -> void:
		var art := pad.get_child(1) as ColorRect
		if art != null:
			var tween := create_tween()
			tween.tween_property(art, "color", Color(0.55, 0.85, 0.35), 0.2)

	func force_solve() -> void:
		_show_bridge(_bridge)
		_sink(_gate, 3)
		_finish()


# --------------------------------------------------------------------------
# Physics: mass on a pressure plate
# --------------------------------------------------------------------------

class Crate extends CharacterBody2D:
	var accent: Color = Color(0.45, 0.8, 1.0)
	var _shape: CollisionShape2D
	var _art: Node2D
	var _hero: PalimHero
	var _push: float = 0.0

	func _ready() -> void:
		collision_layer = 1
		collision_mask = 1
		motion_mode = CharacterBody2D.MOTION_MODE_GROUNDED
		floor_snap_length = 8.0
		_shape = CollisionShape2D.new()
		var box := RectangleShape2D.new()
		box.size = Vector2(52.0, 52.0)
		_shape.shape = box
		_shape.position = Vector2(0.0, -26.0)
		add_child(_shape)

		_art = Node2D.new()
		add_child(_art)
		var body := ColorRect.new()
		body.color = Color(0.42, 0.3, 0.22)
		body.size = Vector2(52, 52)
		body.position = Vector2(-26, -52)
		_art.add_child(body)
		var band := ColorRect.new()
		band.color = accent
		band.size = Vector2(52, 10)
		band.position = Vector2(-26, -36)
		_art.add_child(band)
		var rim := ColorRect.new()
		rim.color = Color(0.16, 0.13, 0.12)
		rim.size = Vector2(52, 5)
		rim.position = Vector2(-26, -52)
		_art.add_child(rim)
		_add_scuff(_art, -12, -18)
		_add_scuff(_art, 8, -26)

	func _add_scuff(parent: Node, x: float, y: float) -> void:
		var mark := ColorRect.new()
		mark.color = Color(0.3, 0.21, 0.15)
		mark.size = Vector2(12, 4)
		mark.position = Vector2(x, y)
		parent.add_child(mark)

	func _physics_process(delta: float) -> void:
		if _hero == null or not is_instance_valid(_hero):
			_hero = get_tree().get_first_node_in_group("hero") as PalimHero
		velocity.y = minf(velocity.y + 2100.0 * delta, 1400.0)
		var target: float = 0.0
		if _hero != null:
			var dx: float = _hero.global_position.x - global_position.x
			var dy: float = _hero.global_position.y - global_position.y
			if absf(dx) < 62.0 and dy > -84.0 and dy < 6.0:
				var pushing: bool = (dx > 0.0 and _hero.velocity.x > 40.0) or (dx < 0.0 and _hero.velocity.x < -40.0)
				if pushing:
					target = _hero.velocity.x * 0.62
		velocity.x = move_toward(velocity.x, target, (2100.0 if target == 0.0 else 2600.0) * delta)
		move_and_slide()
		var speed: float = absf(velocity.x)
		if speed > 40.0:
			_art.position.y = sin(Time.get_ticks_msec() * 0.05) * 1.5
			var dust := get_meta("dust", null) as GPUParticles2D
			if dust != null:
				dust.emitting = true
		else:
			_art.position.y = 0.0
			var dust := get_meta("dust", null) as GPUParticles2D
			if dust != null:
				dust.emitting = false


class CrateGate extends Trial:
	## Push the mass onto the plate: the barrier sinks and the way opens.
	## This is F = ma with friction and a lever arm, felt through the hands.
	var barrier: StaticBody2D
	var plate: Area2D
	var crate: Crate
	var _plate_x: float = 4.5
	var _barrier_x: float = 7.5
	var _barrier_height: int = 4
	var _lamp: Sprite2D
	var _plate_art: ColorRect

	func _ready() -> void:
		title = "MASS ON THE PLATE"
		z_index = 1
		_board("PUSH THE CRATE\nMass on the plate lowers the barrier.", Vector2(-150.0, -240.0),
			accent, 300.0)

		crate = Crate.new()
		crate.position = Vector2(CELL * 1.2, -4.0)
		crate.accent = accent
		add_child(crate)
		crate.set_meta("dust", _dust(crate.position))

		# pressure plate
		plate = Area2D.new()
		plate.position = Vector2(_plate_x * CELL, -22.0)
		plate.collision_layer = 0
		plate.collision_mask = 2
		var shape := CollisionShape2D.new()
		var box := RectangleShape2D.new()
		box.size = Vector2(CELL * 1.4, 64.0)
		shape.shape = box
		shape.position = Vector2(0.0, -26.0)
		plate.add_child(shape)
		add_child(plate)
		_plate_art = ColorRect.new()
		_plate_art.color = Color(0.3, 0.32, 0.38)
		_plate_art.size = Vector2(CELL * 1.4, 12)
		_plate_art.position = Vector2(-CELL * 0.7, -6)
		_plate_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		plate.add_child(_plate_art)
		var lip := ColorRect.new()
		lip.color = accent
		lip.size = Vector2(CELL * 1.4, 4)
		lip.position = Vector2(-CELL * 0.7, -10)
		lip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		plate.add_child(lip)
		_lamp = PalimActors.sprite("tiles", "torch_on_a", 42.0)
		_lamp.position = Vector2(_plate_x * CELL, -96.0)
		_lamp.modulate = Color(0.5, 0.5, 0.55)
		add_child(_lamp)

		# the barrier
		barrier = StaticBody2D.new()
		barrier.position = Vector2(_barrier_x * CELL, 0.0)
		barrier.collision_layer = 1
		barrier.collision_mask = 0
		var bshape := CollisionShape2D.new()
		var bbox := RectangleShape2D.new()
		bbox.size = Vector2(CELL * 0.9, CELL * _barrier_height)
		bshape.shape = bbox
		bshape.position = Vector2(0.0, -CELL * _barrier_height * 0.5)
		barrier.add_child(bshape)
		add_child(barrier)
		for i in _barrier_height:
			var bar := ColorRect.new()
			bar.color = Color(0.24, 0.27, 0.36)
			bar.size = Vector2(CELL * 0.9, CELL)
			bar.position = Vector2(-CELL * 0.45, -CELL * (i + 1))
			bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
			barrier.add_child(bar)
			var strip := ColorRect.new()
			strip.color = accent
			strip.size = Vector2(CELL * 0.9, 7)
			strip.position = Vector2(-CELL * 0.45, -CELL * (i + 1) + 10)
			strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
			barrier.add_child(strip)

	func _dust(at: Vector2) -> GPUParticles2D:
		var dust := GPUParticles2D.new()
		dust.amount = 12
		dust.lifetime = 0.5
		dust.local_coords = false
		dust.emitting = false
		dust.texture = PalimAtlas.tex("tiles", "star")
		var material := ParticleProcessMaterial.new()
		material.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
		material.emission_sphere_radius = 22.0
		material.direction = Vector3(0, -1, 0)
		material.spread = 60.0
		material.initial_velocity_min = 20.0
		material.initial_velocity_max = 90.0
		material.gravity = Vector3(0, -140, 0)
		material.scale_min = 0.08
		material.scale_max = 0.2
		material.color = Color(0.8, 0.72, 0.55, 0.7)
		dust.process_material = material
		dust.position = at + Vector2(0, -8)
		add_child(dust)
		return dust

	func _physics_process(_delta: float) -> void:
		if solved_flag or crate == null:
			return
		var on_plate: bool = absf(crate.global_position.x - plate.global_position.x) < 58.0 \
			and absf(crate.global_position.y - plate.global_position.y) < 60.0
		_plate_art.color = Color(0.4, 0.75, 0.4) if on_plate else Color(0.3, 0.32, 0.38)
		if on_plate:
			_open()

	func _open() -> void:
		_lamp.modulate = Color(0.5, 1.0, 0.6)
		var tween := create_tween()
		tween.tween_property(barrier, "position:y", CELL * float(_barrier_height), 0.55) \
			.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		PalimSfx.play(self, "gate", -5.0)
		_finish()

	func force_solve() -> void:
		if crate != null:
			crate.position = Vector2(_plate_x * CELL, crate.position.y)
		_open()


# --------------------------------------------------------------------------
# Chemistry: match the vat's pH with the right reagent
# --------------------------------------------------------------------------

class IndicatorGate extends Trial:
	## A vat of one pH blocks the road. Three reagents float on platforms; only
	## the one of matching pH (same indicator colour) neutralises it safely.
	var ph: int = 10
	var vat_name: String = "dye vat"
	var reagents: Array = [
		{"name": "Lime juice", "ph": 2},
		{"name": "Soap solution", "ph": 11},
		{"name": "Pure water", "ph": 7},
	]
	var span: int = 6

	var _pool: Node2D
	var _pool_rect: ColorRect
	var _orbs: Array = []
	var _bridge: StaticBody2D
	var _gate: StaticBody2D

	func _ready() -> void:
		title = "pH MATCH"
		z_index = 1
		_pool = Node2D.new()
		add_child(_pool)
		_pool_rect = ColorRect.new()
		_pool_rect.color = Color(0.42, 0.85, 0.35, 0.8)
		_pool_rect.size = Vector2(CELL * span, 54)
		_pool_rect.position = Vector2(CELL * 0.6, -40)
		_pool_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_pool.add_child(_pool_rect)
		for i in 9:
			var bubble := PalimActors.sprite("tiles", "star", 16.0)
			bubble.position = Vector2(CELL * 0.9 + i * 42.0, -30.0)
			bubble.modulate = Color(0.9, 1.0, 0.6, 0.6)
			_pool.add_child(bubble)
			var rise := create_tween().set_loops()
			rise.tween_property(bubble, "position:y", -60.0, 0.9 + i * 0.08)
			rise.parallel().tween_property(bubble, "modulate:a", 0.0, 0.9)
			rise.tween_property(bubble, "position:y", -24.0, 0.01)
			rise.parallel().tween_property(bubble, "modulate:a", 0.6, 0.01)
		var hazard := Area2D.new()
		hazard.collision_layer = 0
		hazard.collision_mask = 2
		var hshape := CollisionShape2D.new()
		var hbox := RectangleShape2D.new()
		hbox.size = Vector2(CELL * span, 54)
		hshape.shape = hbox
		hshape.position = Vector2(CELL * 0.6 + CELL * span * 0.5, -30.0)
		hazard.add_child(hshape)
		add_child(hazard)
		hazard.body_entered.connect(func(body: Node) -> void:
			if body is PalimHero:
				(body as PalimHero).hurt_from(_pool.global_position))

		_board("VAT AT pH %d\nUse the indicator chart. Pick the reagent that\nmatches this pH and the vat will neutralise." % ph,
			Vector2(-170.0, -300.0), accent, 340.0)

		var letters: Array[String] = ["A", "B", "C"]
		for i in reagents.size():
			var spec: Dictionary = reagents[i]
			var at := Vector2(CELL * (1.6 + i * 1.8), -CELL * (2.2 + (i % 2) * 0.7))
			var cleanup := _pad(at, 1.4 * CELL, Color(0.28, 0.3, 0.4), 20.0)
			var orb := PalimActors.sprite("tiles", "gem_blue", 46.0)
			orb.position = at + Vector2(0, -44)
			orb.modulate = _indicator_colour(int(spec.get("ph", 7)))
			add_child(orb)
			var label := _label("%s  %s\npH %d" % [letters[i], str(spec.get("name", "")), int(spec.get("ph", 7))],
				at + Vector2(-55.0, -120.0), 13, PalimKit.PAPER, 110.0)
			var sensor := Area2D.new()
			sensor.collision_layer = 0
			sensor.collision_mask = 2
			var sshape := CollisionShape2D.new()
			var circle := CircleShape2D.new()
			circle.radius = 40.0
			sshape.shape = circle
			sensor.add_child(sshape)
			orb.add_child(sensor)
			sensor.body_entered.connect(_on_orb.bind(i))
			_orbs.append({"node": orb, "label": label, "pad": cleanup})
			var bob := create_tween().set_loops()
			bob.tween_property(orb, "position:y", orb.position.y - 8.0, 0.9 + i * 0.1).set_trans(Tween.TRANS_SINE)
			bob.tween_property(orb, "position:y", orb.position.y, 0.9 + i * 0.1).set_trans(Tween.TRANS_SINE)

		_bridge = _bridge_floor(CELL * (0.6 + span * 0.5), CELL * span)
		_gate = _barrier(CELL * (span + 1.4), 3)

	func _indicator_colour(value: int) -> Color:
		if value <= 3:
			return Color(0.92, 0.24, 0.24)
		if value <= 5:
			return Color(0.98, 0.55, 0.2)
		if value == 6:
			return Color(0.98, 0.85, 0.28)
		if value == 7:
			return Color(0.4, 0.85, 0.35)
		if value <= 10:
			return Color(0.32, 0.62, 0.95)
		if value <= 12:
			return Color(0.36, 0.36, 0.85)
		return Color(0.6, 0.32, 0.82)

	func _on_orb(body: Node, index: int) -> void:
		if solved_flag or not body is PalimHero:
			return
		var hero := body as PalimHero
		var spec: Dictionary = reagents[index]
		var entry: Dictionary = _orbs[index]
		var dist: int = absi(int(spec.get("ph", 7)) - ph)
		if dist <= 1:
			var tween := create_tween()
			tween.tween_property(_pool_rect, "color", Color(0.45, 0.7, 0.95, 0.55), 0.3)
			tween.tween_property(_pool_rect, "color", Color(0.45, 0.7, 0.95, 0.0), 0.6)
			tween.parallel().tween_property(_pool, "modulate:a", 0.0, 0.6)
			_show_bridge(_bridge)
			_sink(_gate, 3)
			var orb: Sprite2D = entry["node"]
			var pop := create_tween()
			pop.tween_property(orb, "scale", orb.scale * 2.0, 0.25)
			pop.parallel().tween_property(orb, "modulate:a", 0.0, 0.3)
			PalimSfx.play(self, "gem", -4.0)
			_finish()
		else:
			var orb: Sprite2D = entry["node"]
			orb.modulate = Color(0.5, 0.5, 0.5)
			var label: Label = entry["label"]
			label.modulate = Color(1.0, 0.5, 0.45)
			hero.hurt_from(orb.global_position)
			PalimSfx.play(self, "select", -6.0)

	func board_text() -> String:
		return "VAT AT pH %d" % ph

	func force_solve() -> void:
		_pool.visible = false
		_show_bridge(_bridge)
		_sink(_gate, 3)
		_finish()


# --------------------------------------------------------------------------
# Biology: grow a vine with light
# --------------------------------------------------------------------------

class SunVine extends Trial:
	## Carry light to the wilting vine. Every mote grows one leaf-step, and the
	## leaves are the only way up the cliff: photosynthesis as a ladder.
	var motes: int = 3
	var height: int = 5

	var _stem: Node2D
	var _leaves: Array = []
	var _bloom: Sprite2D
	var _collected: int = 0
	var _mote_nodes: Array = []
	var _counter: Label

	func _ready() -> void:
		title = "GROW THE VINE"
		z_index = 1
		_board("LIGHT GROWS THE VINE\n%s\nCarry every mote of light here." % "CO₂ + H₂O + light → glucose + O₂",
			Vector2(-160.0, -CELL * (height + 2.4)), accent, 320.0)

		_stem = Node2D.new()
		_stem.position = Vector2(CELL * 2.2, 0.0)
		add_child(_stem)
		var stalk := ColorRect.new()
		stalk.color = Color(0.24, 0.4, 0.24)
		stalk.size = Vector2(10, CELL * height)
		stalk.position = Vector2(-5, -CELL * height)
		_stem.add_child(stalk)
		for i in height:
			var leaf := _pad(Vector2(CELL * 2.2, -CELL * (i + 1)), CELL * 1.5,
				Color(0.35, 0.62, 0.33), 18.0)
			leaf.visible = false
			_leaves.append(leaf)
		_bloom = PalimActors.sprite("tiles", "bush", 74.0)
		_bloom.position = Vector2(0.0, -CELL * height - 18.0)
		_bloom.modulate = Color(1.0, 0.9, 0.45)
		_bloom.visible = false
		_stem.add_child(_bloom)
		_counter = _label("0 of %d motes of light" % motes, Vector2(CELL * 2.2 - 90.0, -CELL * (height + 1.1)),
			14, PalimKit.PAPER, 180.0)

		for i in motes:
			var mote := Area2D.new()
			mote.position = Vector2(CELL * (0.2 + i * 1.6), -CELL * (1.6 + (i % 3) * 0.9))
			mote.collision_layer = 0
			mote.collision_mask = 2
			var shape := CollisionShape2D.new()
			var circle := CircleShape2D.new()
			circle.radius = 34.0
			shape.shape = circle
			mote.add_child(shape)
			var art := PalimActors.sprite("tiles", "star", 40.0)
			art.modulate = Color(1.0, 0.92, 0.45)
			mote.add_child(art)
			var halo := PalimActors.sprite("tiles", "star", 92.0)
			halo.modulate = Color(1.0, 0.95, 0.6, 0.25)
			mote.add_child(halo)
			mote.move_child(halo, 0)
			add_child(mote)
			mote.body_entered.connect(_on_mote.bind(mote))
			_mote_nodes.append(mote)
			var bob := create_tween().set_loops()
			bob.tween_property(mote, "position:y", mote.position.y - 12.0, 1.0).set_trans(Tween.TRANS_SINE)
			bob.tween_property(mote, "position:y", mote.position.y, 1.0).set_trans(Tween.TRANS_SINE)

	func _on_mote(body: Node, mote: Node) -> void:
		if solved_flag or not body is PalimHero:
			return
		var hero := body as PalimHero
		hero.bounce(-420.0)
		_collected += 1
		var tween := create_tween()
		tween.tween_property(mote, "scale", Vector2(1.8, 1.8), 0.2)
		tween.parallel().tween_property(mote, "modulate:a", 0.0, 0.24)
		tween.tween_callback(mote.queue_free)
		PalimSfx.play(self, "gem", -8.0)
		for i in _leaves.size():
			var leaf: StaticBody2D = _leaves[i]
			leaf.visible = i < _collected
		if _counter != null:
			_counter.text = "%d of %d motes of light" % [_collected, motes]
		if _collected >= motes:
			_bloom.visible = true
			var bloom_tween := create_tween()
			bloom_tween.tween_property(_bloom, "scale", _bloom.scale * 1.25, 0.3)
			bloom_tween.tween_property(_bloom, "scale", _bloom.scale, 0.4)
			_finish()

	func force_solve() -> void:
		for leaf in _leaves:
			(leaf as StaticBody2D).visible = true
		if _bloom != null:
			_bloom.visible = true
		_finish()


# --------------------------------------------------------------------------
# English: complete the word
# --------------------------------------------------------------------------

class WordDoor extends Trial:
	## A press-room door with a half-set word. Collect the letters in order off
	## the platforms; a wrong letter resets the typesetting.
	var word: String = "PRESS"
	var hint: String = "the machine that inks a newspaper"
	var decoys: Array = ["P", "T"]
	var _slot: Label
	var _door: StaticBody2D
	var _letters: Array = []
	var _found: int = 0
	var _plates: Array = []

	func _ready() -> void:
		title = "SET THE WORD"
		z_index = 1
		_door = StaticBody2D.new()
		_door.position = Vector2(CELL * 6.0, 0.0)
		_door.collision_layer = 1
		_door.collision_mask = 0
		var shape := CollisionShape2D.new()
		var box := RectangleShape2D.new()
		box.size = Vector2(CELL * 0.9, CELL * 3.4)
		shape.shape = box
		shape.position = Vector2(0.0, -CELL * 1.7)
		_door.add_child(shape)
		for i in 3:
			var slab := ColorRect.new()
			slab.color = Color(0.3, 0.26, 0.34)
			slab.size = Vector2(CELL * 0.9, CELL * 1.1)
			slab.position = Vector2(-CELL * 0.45, -CELL * (i + 1))
			slab.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_door.add_child(slab)
		add_child(_door)

		_board("SET THE HEADLINE\nThe door opens when the word is set.\nClue: %s" % hint,
			Vector2(-160.0, -CELL * 4.6), accent, 320.0)
		_slot = _label(_blanks(), Vector2(CELL * 6.0 - 120.0, -CELL * 3.6), 26,
			PalimKit.PAPER, 240.0)

		# one tile per letter, spread over small shelves, plus decoys
		var pool: Array = []
		for ch in word:
			pool.append(str(ch))
		for ch in decoys:
			pool.append(str(ch))
		pool.shuffle()
		for i in pool.size():
			var at := Vector2(CELL * (1.0 + i * 1.15), -CELL * (1.4 + (i % 3) * 1.15))
			var shelf := _pad(at, CELL * 0.9, Color(0.32, 0.28, 0.36), 14.0)
			_plates.append(shelf)
			var letter := Area2D.new()
			letter.position = at + Vector2(0, -34)
			letter.collision_layer = 0
			letter.collision_mask = 2
			var letter_shape := CollisionShape2D.new()
			var circle := CircleShape2D.new()
			circle.radius = 30.0
			letter_shape.shape = circle
			letter.add_child(letter_shape)
			var chip := PanelContainer.new()
			chip.position = Vector2(-19, -24)
			chip.add_theme_stylebox_override("panel", PalimKit.glass_box(accent, 6, 5))
			var text := PalimKit.txt(str(pool[i]), 20, PalimKit.INK, 20)
			text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			chip.add_child(text)
			chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
			letter.add_child(chip)
			add_child(letter)
			letter.body_entered.connect(_on_letter.bind(letter, str(pool[i])))
			_letters.append(letter)

	func _blanks() -> String:
		var out: String = ""
		for i in word.length():
			if i < _found:
				out += word[i] + " "
			else:
				out += "_ "
		return out.strip_edges()

	func _on_letter(body: Node, node: Node, ch: String) -> void:
		if solved_flag or not body is PalimHero:
			return
		var wanted: String = str(word[_found]) if _found < word.length() else ""
		if ch.to_upper() == wanted:
			_found += 1
			_slot.text = _blanks()
			PalimSfx.play(self, "coin", -7.0)
			var pop := create_tween()
			pop.tween_property(node, "scale", Vector2(1.6, 1.6), 0.16)
			pop.parallel().tween_property(node, "modulate:a", 0.0, 0.2)
			pop.tween_callback(node.queue_free)
			if _found >= word.length():
				_door_open()
		else:
			_found = 0
			_slot.text = _blanks()
			PalimSfx.play(self, "select", -6.0)
			var shake := create_tween()
			shake.tween_property(_slot, "position:x", _slot.position.x + 10.0, 0.05)
			shake.tween_property(_slot, "position:x", _slot.position.x - 10.0, 0.08)
			shake.tween_property(_slot, "position:x", _slot.position.x, 0.05)
			_slot.modulate = Color(1.0, 0.55, 0.5)
			var fade := create_tween()
			fade.tween_interval(0.4)
			fade.tween_property(_slot, "modulate", Color(1, 1, 1), 0.3)

	func _door_open() -> void:
		var tween := create_tween()
		tween.tween_property(_door, "position:y", CELL * 3.6, 0.7).set_trans(Tween.TRANS_CUBIC) \
			.set_ease(Tween.EASE_IN)
		PalimSfx.play(self, "gate", -4.0)
		_finish()

	func force_solve() -> void:
		_found = word.length()
		_slot.text = _blanks()
		_door_open()
