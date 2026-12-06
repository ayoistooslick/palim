class_name PalimActors
extends RefCounted
## Every object that lives in a level. Each one builds its own art and talks to
## the hero through signals, so level.gd stays a level and not a switchboard.


static func _scaled(sprite: Node2D, frame_width: float, target: float) -> void:
	if frame_width > 0.0:
		var factor: float = target / frame_width
		sprite.scale = Vector2(factor, factor)


static func sprite(group: String, name: String, target: float = 64.0) -> Sprite2D:
	var node := Sprite2D.new()
	node.texture = PalimAtlas.tex(group, name)
	_scaled(node, float(PalimAtlas.rect(group, name).size.x), target)
	return node


static func animated(animations: Array, target: float = 64.0, group: String = "enemies") -> AnimatedSprite2D:
	var node := AnimatedSprite2D.new()
	node.sprite_frames = PalimAtlas.sprite_frames(animations)
	var first: Dictionary = animations[0]
	var frames: Array = first.get("frames", [])
	var width: float = 0.0
	if not frames.is_empty():
		width = float(PalimAtlas.rect(group, str(frames[0])).size.x)
	_scaled(node, width, target)
	node.play(str(first.get("name", "idle")))
	return node


# --------------------------------------------------------------------------
# Collectibles
# --------------------------------------------------------------------------

class Ring extends Area2D:
	signal taken(value: int)

	var value: int = 1
	var _sprite: Sprite2D
	var _done: bool = false

	func _ready() -> void:
		collision_layer = 0
		collision_mask = 2
		monitoring = true
		var shape := CollisionShape2D.new()
		var circle := CircleShape2D.new()
		circle.radius = 30.0
		shape.shape = circle
		add_child(shape)
		_sprite = PalimActors.sprite("tiles", "coin_gold", 42.0)
		add_child(_sprite)
		body_entered.connect(_on_body)
		var bob := create_tween().set_loops()
		bob.tween_property(_sprite, "position:y", -6.0, 0.5).set_trans(Tween.TRANS_SINE)
		bob.parallel().tween_property(_sprite, "scale:x", _sprite.scale.x * 0.35, 0.5)
		bob.tween_property(_sprite, "position:y", 0.0, 0.5).set_trans(Tween.TRANS_SINE)
		bob.parallel().tween_property(_sprite, "scale:x", _sprite.scale.x, 0.5)

	func _on_body(body: Node) -> void:
		if _done or not body is PalimHero:
			return
		_done = true
		PalimSfx.play(self, "coin", -11.0)
		taken.emit(value)
		var pop := create_tween()
		pop.tween_property(_sprite, "scale", _sprite.scale * 1.8, 0.10)
		pop.parallel().tween_property(self, "modulate:a", 0.0, 0.18)
		pop.tween_callback(queue_free)


## A ring knocked out of the player. It can be caught again before it fades,
## which is what makes losing rings a scramble rather than a punishment.
class DroppedRing extends Area2D:
	signal taken
	var life: float = 2.6
	var _sprite: Sprite2D
	var _velocity: Vector2
	var _done: bool = false
	var _arm: float = 0.34

	func _ready() -> void:
		collision_layer = 0
		collision_mask = 2
		var shape := CollisionShape2D.new()
		var circle := CircleShape2D.new()
		circle.radius = 34.0
		shape.shape = circle
		add_child(shape)
		_sprite = PalimActors.sprite("tiles", "coin_gold", 38.0)
		add_child(_sprite)
		body_entered.connect(_on_body)

	func launch(direction: Vector2) -> void:
		_velocity = direction

	func _process(delta: float) -> void:
		life -= delta
		_arm = maxf(_arm - delta, 0.0)
		_velocity.y += 1500.0 * delta
		position += _velocity * delta
		_velocity.x = move_toward(_velocity.x, 0.0, 520.0 * delta)
		_sprite.rotation += 12.0 * delta
		if life < 0.7:
			modulate.a = maxf(life / 0.7, 0.0)
		if life <= 0.0:
			queue_free()
			return
		if _arm <= 0.0:
			# Catch them on the way back, never in the frame they were knocked out.
			for body in get_overlapping_bodies():
				_on_body(body)

	func _on_body(body: Node) -> void:
		if _done or _arm > 0.0 or not body is PalimHero:
			return
		_done = true
		PalimSfx.play(self, "coin", -8.0)
		taken.emit()
		queue_free()


class Shard extends Area2D:
	signal taken(value: int)

	var value: int = 3
	var tint: Color = Color(0.55, 0.85, 1.0)
	var _sprite: Sprite2D
	var _done: bool = false

	func _ready() -> void:
		collision_layer = 0
		collision_mask = 2
		var shape := CollisionShape2D.new()
		var circle := CircleShape2D.new()
		circle.radius = 34.0
		shape.shape = circle
		add_child(shape)
		_sprite = PalimActors.sprite("tiles", "gem_blue", 44.0)
		_sprite.modulate = tint
		add_child(_sprite)
		# a small halo so a shard is findable in a busy district
		var halo := PalimActors.sprite("tiles", "star", 92.0)
		halo.modulate = Color(tint.r, tint.g, tint.b, 0.22)
		add_child(halo)
		move_child(halo, 0)
		body_entered.connect(_on_body)
		var bob := create_tween().set_loops()
		bob.tween_property(_sprite, "position:y", -8.0, 0.8).set_trans(Tween.TRANS_SINE)
		bob.parallel().tween_property(_sprite, "rotation", 0.4, 0.8)
		bob.tween_property(_sprite, "position:y", 0.0, 0.8).set_trans(Tween.TRANS_SINE)
		bob.parallel().tween_property(_sprite, "rotation", -0.4, 0.8)

	func _on_body(body: Node) -> void:
		if _done or not body is PalimHero:
			return
		_done = true
		PalimSfx.play(self, "gem", -8.0)
		taken.emit(value)
		var pop := create_tween()
		pop.tween_property(_sprite, "scale", _sprite.scale * 2.2, 0.16)
		pop.parallel().tween_property(self, "modulate:a", 0.0, 0.24)
		pop.tween_callback(queue_free)


# --------------------------------------------------------------------------
# Hazards and machines
# --------------------------------------------------------------------------

class Spikes extends Area2D:
	func _ready() -> void:
		collision_layer = 0
		collision_mask = 2
		var shape := CollisionShape2D.new()
		var box := RectangleShape2D.new()
		box.size = Vector2(58.0, 38.0)
		shape.shape = box
		shape.position = Vector2(0.0, 10.0)
		add_child(shape)
		var art := PalimActors.sprite("tiles", "spikes", 64.0)
		add_child(art)
		body_entered.connect(_on_body)

	func _on_body(body: Node) -> void:
		if body is PalimHero:
			(body as PalimHero).hurt_from(global_position)


class Spring extends Area2D:
	var power: float = -1520.0

	func _ready() -> void:
		collision_layer = 0
		collision_mask = 2
		var shape := CollisionShape2D.new()
		var box := RectangleShape2D.new()
		box.size = Vector2(58.0, 46.0)
		shape.shape = box
		shape.position = Vector2(0.0, -14.0)
		add_child(shape)
		var art := PalimActors.sprite("tiles", "spring", 64.0)
		add_child(art)
		body_entered.connect(_on_body)

	func _on_body(body: Node) -> void:
		if not body is PalimHero:
			return
		var hero := body as PalimHero
		if hero.velocity.y < -120.0:
			return
		hero.bounce(power)
		var art: Sprite2D = get_child(1) as Sprite2D
		if art != null:
			art.texture = PalimAtlas.tex("tiles", "spring_out")
			var back := create_tween()
			back.tween_interval(0.12)
			back.tween_callback(func() -> void: art.texture = PalimAtlas.tex("tiles", "spring"))


class DashPad extends Area2D:
	var speed: float = 980.0

	func _ready() -> void:
		collision_layer = 0
		collision_mask = 2
		var shape := CollisionShape2D.new()
		var box := RectangleShape2D.new()
		box.size = Vector2(60.0, 40.0)
		shape.shape = box
		shape.position = Vector2(0.0, 4.0)
		add_child(shape)
		var base := PalimActors.sprite("tiles", "conveyor", 62.0)
		base.modulate = Color(1.0, 0.85, 0.45)
		add_child(base)
		for i in 3:
			var chevron := PalimActors.sprite("tiles", "star", 20.0)
			chevron.position = Vector2(-16.0 + i * 16.0, -8.0)
			chevron.modulate = Color(1.0, 0.95, 0.6, 0.9)
			add_child(chevron)
			var slide := create_tween().set_loops()
			slide.tween_property(chevron, "position:x", chevron.position.x + 18.0, 0.35)
			slide.parallel().tween_property(chevron, "modulate:a", 0.0, 0.35)
			slide.tween_callback(func() -> void:
				chevron.position.x -= 18.0
				chevron.modulate.a = 0.9)
		body_entered.connect(_on_body)

	func _on_body(body: Node) -> void:
		if not body is PalimHero:
			return
		var hero := body as PalimHero
		hero.push_boost(speed)
		PalimSfx.play(self, "spring", -9.0)


class Breakable extends StaticBody2D:
	## A brick wall that only yields to a roll, a spin dash or real speed.
	signal smashed(at: Vector2)

	var palette: String = "mathematics"
	var _art: Sprite2D
	var _done: bool = false
	var _sensor: Area2D

	func _ready() -> void:
		collision_layer = 1
		collision_mask = 0
		var shape := CollisionShape2D.new()
		var box := RectangleShape2D.new()
		box.size = Vector2(58.0, 58.0)
		shape.shape = box
		shape.position = Vector2(0.0, -2.0)
		add_child(shape)
		_art = PalimActors.sprite("tiles", "bricks_brown", 62.0)
		_art.modulate = Color(1.0, 0.96, 0.9)
		_art.position = Vector2(0.0, -2.0)
		add_child(_art)
		_sensor = Area2D.new()
		_sensor.collision_layer = 0
		_sensor.collision_mask = 2
		var sensor_shape := CollisionShape2D.new()
		var sensor_box := RectangleShape2D.new()
		sensor_box.size = Vector2(84.0, 84.0)
		sensor_shape.shape = sensor_box
		sensor_shape.position = Vector2(0.0, -2.0)
		_sensor.add_child(sensor_shape)
		add_child(_sensor)
		_sensor.body_entered.connect(_check)

	func _process(_delta: float) -> void:
		if _done:
			return
		for body in _sensor.get_overlapping_bodies():
			_check(body)

	func _check(body: Node) -> void:
		if _done or not body is PalimHero:
			return
		var hero := body as PalimHero
		if not hero.is_attacking():
			return
		_done = true
		PalimSfx.play(self, "bump", -4.0)
		smashed.emit(global_position)
		var bits := CPUParticles2D.new()
		bits.amount = 16
		bits.lifetime = 0.55
		bits.one_shot = true
		bits.explosiveness = 0.9
		bits.direction = Vector2(0, -1)
		bits.spread = 70.0
		bits.initial_velocity_min = 120.0
		bits.initial_velocity_max = 320.0
		bits.gravity = Vector2(0, 1200)
		bits.scale_amount_min = 0.1
		bits.scale_amount_max = 0.22
		bits.color = Color(0.72, 0.45, 0.28)
		bits.position = global_position + Vector2(0, -2)
		get_parent().add_child(bits)
		bits.emitting = true
		get_tree().create_timer(1.0).timeout.connect(bits.queue_free)
		queue_free()


class Checkpoint extends Area2D:
	signal activated

	var active: bool = false
	var accent: Color = Color(0.85, 1.0, 0.4)
	var _art: AnimatedSprite2D
	var _ring: Sprite2D

	func _ready() -> void:
		collision_layer = 0
		collision_mask = 2
		var shape := CollisionShape2D.new()
		var box := RectangleShape2D.new()
		box.size = Vector2(80.0, 132.0)
		shape.shape = box
		shape.position = Vector2(0.0, -62.0)
		add_child(shape)
		_art = PalimActors.animated([
			{"name": "off", "group": "tiles", "frames": ["torch_on_a", "torch_on_b"], "fps": 4.0},
		], 92.0, "tiles")
		_art.modulate = Color(0.5, 0.55, 0.66, 1.0)
		add_child(_art)
		_ring = PalimActors.sprite("tiles", "star", 120.0)
		_ring.modulate = Color(accent.r, accent.g, accent.b, 0.0)
		_ring.position = Vector2(0.0, -30.0)
		add_child(_ring)
		body_entered.connect(_on_body)

	func _on_body(body: Node) -> void:
		if active or not body is PalimHero:
			return
		activate()

	func activate() -> void:
		if active:
			return
		active = true
		_art.modulate = Color(1, 1, 1, 1)
		_ring.modulate.a = 0.35
		PalimSfx.play(self, "gate", -9.0)
		var glow := create_tween().set_loops()
		glow.tween_property(_art, "scale", _art.scale * 1.12, 0.5).set_trans(Tween.TRANS_SINE)
		glow.tween_property(_art, "scale", _art.scale, 0.5).set_trans(Tween.TRANS_SINE)
		activated.emit()


class Walker extends Node2D:
	## Patrols a stretch of ground. Dies to a roll or a stomp, hurts on contact.
	var patrol: float = 160.0
	var speed: float = 78.0
	var art_name: String = "ladybug"
	var tint: Color = Color(1, 1, 1)
	var _dir: float = -1.0
	var _origin: Vector2
	var _art: AnimatedSprite2D
	var _hero: PalimHero
	var _cooldown: float = 0.0
	var _dead: bool = false

	func _ready() -> void:
		_origin = position
		var frames: Array = ["ladybug_walk_a", "ladybug_walk_b"]
		var target: float = 54.0
		if art_name == "snail":
			frames = ["snail_walk_a", "snail_walk_b"]
		elif art_name == "frog":
			frames = ["frog_jump", "frog_idle"]
			target = 50.0
		elif art_name == "slime":
			frames = ["slime_normal_walk_a", "slime_normal_walk_b"]
		_art = PalimActors.animated([
			{"name": "walk", "group": "enemies", "frames": frames, "fps": 7.0},
		], target)
		_art.modulate = tint
		add_child(_art)

	func _process(delta: float) -> void:
		if _dead:
			return
		position.x += _dir * speed * delta
		if position.x < _origin.x - patrol * 0.5:
			_dir = 1.0
		elif position.x > _origin.x + patrol * 0.5:
			_dir = -1.0
		if _art != null:
			_art.flip_h = _dir > 0.0
		_cooldown = maxf(_cooldown - delta, 0.0)
		if _hero == null or not is_instance_valid(_hero):
			_hero = get_tree().get_first_node_in_group("hero") as PalimHero
			return
		var dx: float = absf(_hero.global_position.x - global_position.x)
		if dx > 44.0:
			return
		var dy: float = _hero.global_position.y - global_position.y
		if _hero.velocity.y > 90.0 and dy < -34.0 and dy > -100.0:
			# Stomped.
			_die(true)
			return
		if _hero.is_attacking() and absf(dy) < 56.0:
			_die(false)
			return
		if _cooldown <= 0.0 and absf(dy) < 52.0:
			_cooldown = 0.7
			_hero.hurt_from(global_position)

	func _die(stomped: bool) -> void:
		if _dead:
			return
		_dead = true
		PalimSfx.play(self, "bump", -6.0)
		if stomped and _hero != null:
			_hero.bounce(-620.0)
		var puff := PalimActors.sprite("tiles", "star", 40.0)
		puff.modulate = Color(1.0, 0.9, 0.6, 0.9)
		add_child(puff)
		var tween := create_tween()
		tween.tween_property(self, "scale", Vector2(1.5, 0.2), 0.16)
		tween.parallel().tween_property(self, "modulate:a", 0.0, 0.22)
		tween.tween_callback(queue_free)


class Flyer extends Node2D:
	var amplitude: float = 58.0
	var speed: float = 1.7
	var tint: Color = Color(1, 1, 1)
	var _t: float = 0.0
	var _origin: Vector2
	var _art: AnimatedSprite2D
	var _hero: PalimHero
	var _dead: bool = false

	func _ready() -> void:
		_origin = position
		_art = PalimActors.animated([
			{"name": "fly", "group": "enemies", "frames": ["bee_a", "bee_b"], "fps": 16.0},
		], 48.0)
		_art.modulate = tint
		add_child(_art)

	func _process(delta: float) -> void:
		if _dead:
			return
		_t += delta * speed
		position.y = _origin.y + sin(_t) * amplitude
		position.x = _origin.x + cos(_t * 0.5) * 24.0
		if _hero == null or not is_instance_valid(_hero):
			_hero = get_tree().get_first_node_in_group("hero") as PalimHero
			return
		var dx: float = absf(_hero.global_position.x - global_position.x)
		var dy: float = absf(_hero.global_position.y - global_position.y)
		if dx > 40.0 or dy > 50.0:
			return
		if _hero.velocity.y > 80.0 and _hero.global_position.y < global_position.y - 26.0:
			_die(true)
		elif _hero.is_attacking():
			_die(false)
		else:
			_hero.hurt_from(global_position)

	func _die(stomped: bool) -> void:
		if _dead:
			return
		_dead = true
		PalimSfx.play(self, "bump", -7.0)
		if stomped and _hero != null:
			_hero.bounce(-600.0)
		var tween := create_tween()
		tween.tween_property(self, "scale", Vector2(1.6, 0.2), 0.16)
		tween.parallel().tween_property(self, "modulate:a", 0.0, 0.22)
		tween.tween_callback(queue_free)


class MovingPlatform extends AnimatableBody2D:
	## A plank that ferries you across. Set `vertical` for a lift.
	var travel: float = 220.0
	var duration: float = 2.6
	var vertical: bool = false
	var _origin: Vector2

	func _ready() -> void:
		sync_to_physics = true
		collision_layer = 1
		collision_mask = 0
		_origin = position
		var shape := CollisionShape2D.new()
		var box := RectangleShape2D.new()
		box.size = Vector2(190.0, 26.0)
		shape.shape = box
		shape.position = Vector2(0.0, -10.0)
		add_child(shape)
		for offset in [-64.0, 0.0, 64.0]:
			var plank := PalimActors.sprite("tiles", "block_planks", 64.0)
			plank.position = Vector2(offset, 0.0)
			add_child(plank)
		var move := create_tween().set_loops()
		if vertical:
			move.tween_property(self, "position:y", _origin.y - travel, duration) \
				.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			move.tween_property(self, "position:y", _origin.y, duration) \
				.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		else:
			move.tween_property(self, "position:x", _origin.x + travel, duration) \
				.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			move.tween_property(self, "position:x", _origin.x, duration) \
				.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


# --------------------------------------------------------------------------
# The knowledge gate and the finish
# --------------------------------------------------------------------------

class KnowledgeGate extends StaticBody2D:
	signal opened
	signal prompt_changed(visible_prompt: bool)

	var gate_index: int = 0
	var topic_id: String = ""
	var label: String = "Gate"
	var accent: Color = Color(0.85, 1.0, 0.4)
	var solved: bool = false
	var near: bool = false

	var _shape: CollisionShape2D
	var _bottom: Sprite2D
	var _top: Sprite2D
	var _cap: Sprite2D
	var _light: Sprite2D

	func _ready() -> void:
		collision_layer = 1
		collision_mask = 0
		add_to_group("gate")

		_shape = CollisionShape2D.new()
		var box := RectangleShape2D.new()
		box.size = Vector2(60.0, 190.0)
		_shape.shape = box
		_shape.position = Vector2(0.0, -95.0)
		add_child(_shape)

		_bottom = PalimActors.sprite("tiles", "door_closed", 64.0)
		_bottom.position = Vector2(0.0, -32.0)
		add_child(_bottom)
		_top = PalimActors.sprite("tiles", "door_closed_top", 64.0)
		_top.position = Vector2(0.0, -96.0)
		add_child(_top)
		_cap = PalimActors.sprite("tiles", "door_closed_top", 64.0)
		_cap.position = Vector2(0.0, -160.0)
		_cap.flip_v = true
		add_child(_cap)

		_light = PalimActors.sprite("tiles", "torch_on_a", 36.0)
		_light.position = Vector2(0.0, -204.0)
		_light.modulate = accent
		add_child(_light)
		var flicker := create_tween().set_loops()
		flicker.tween_property(_light, "modulate:a", 0.55, 0.4)
		flicker.tween_property(_light, "modulate:a", 1.0, 0.5)

		var sensor := Area2D.new()
		sensor.collision_layer = 0
		sensor.collision_mask = 2
		var sensor_shape := CollisionShape2D.new()
		var circle := CircleShape2D.new()
		circle.radius = 120.0
		sensor_shape.shape = circle
		sensor_shape.position = Vector2(0.0, -70.0)
		sensor.add_child(sensor_shape)
		add_child(sensor)
		sensor.body_entered.connect(func(body: Node) -> void:
			if body is PalimHero:
				near = true
				prompt_changed.emit(true))
		sensor.body_exited.connect(func(body: Node) -> void:
			if body is PalimHero:
				near = false
				prompt_changed.emit(false))

	func open() -> void:
		if solved:
			return
		solved = true
		_shape.set_deferred("disabled", true)
		_bottom.texture = PalimAtlas.tex("tiles", "door_open")
		_top.texture = PalimAtlas.tex("tiles", "door_open_top")
		_cap.texture = PalimAtlas.tex("tiles", "door_open_top")
		PalimSfx.play(self, "gate", -4.0)
		var lift := create_tween()
		lift.tween_property(_light, "modulate", Color(0.4, 1.0, 0.6, 1.0), 0.2)
		var flash := PalimActors.sprite("tiles", "star", 120.0)
		flash.position = Vector2(0.0, -90.0)
		flash.modulate = accent
		add_child(flash)
		var burst := create_tween()
		burst.tween_property(flash, "scale", Vector2(3.4, 3.4), 0.4)
		burst.parallel().tween_property(flash, "modulate:a", 0.0, 0.4)
		burst.tween_callback(flash.queue_free)
		opened.emit()


class Goal extends Area2D:
	signal reached

	var accent: Color = Color(0.85, 1.0, 0.4)
	var place: String = ""
	var _art: AnimatedSprite2D
	var _fired: bool = false
	var _board: Node2D

	func _ready() -> void:
		collision_layer = 0
		collision_mask = 2
		var shape := CollisionShape2D.new()
		var box := RectangleShape2D.new()
		box.size = Vector2(96.0, 170.0)
		shape.shape = box
		shape.position = Vector2(0.0, -80.0)
		add_child(shape)
		# flag pole
		var pole := ColorRect.new()
		pole.color = Color(0.12, 0.14, 0.2)
		pole.size = Vector2(6, 150)
		pole.position = Vector2(-3, -150)
		add_child(pole)
		_art = PalimActors.animated([
			{"name": "wave", "group": "tiles", "frames": ["flag_yellow_a", "flag_yellow_b"], "fps": 5.0},
		], 100.0, "tiles")
		_art.position = Vector2(46.0, -128.0)
		_art.modulate = accent
		add_child(_art)
		_board = _make_board()
		add_child(_board)
		body_entered.connect(_on_body)

	func _make_board() -> Node2D:
		var node := Node2D.new()
		node.position = Vector2(0.0, -170.0)
		var panel := PanelContainer.new()
		panel.add_theme_stylebox_override("panel", PalimKit.glass_box(accent, 8))
		panel.position = Vector2(-92.0, -34.0)
		var label := PalimKit.eyebrow("FINISH", accent)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		panel.add_child(label)
		node.add_child(panel)
		var bob := create_tween().set_loops()
		bob.tween_property(node, "position:y", -178.0, 1.1).set_trans(Tween.TRANS_SINE)
		bob.tween_property(node, "position:y", -170.0, 1.1).set_trans(Tween.TRANS_SINE)
		return node

	func _on_body(body: Node) -> void:
		if _fired or not body is PalimHero:
			return
		_fired = true
		PalimSfx.play(self, "gem", -3.0)
		var burst := PalimActors.sprite("tiles", "star", 150.0)
		burst.position = Vector2(0.0, -100.0)
		burst.modulate = accent
		add_child(burst)
		var tween := create_tween()
		tween.tween_property(burst, "scale", Vector2(4.0, 4.0), 0.5)
		tween.parallel().tween_property(burst, "modulate:a", 0.0, 0.5)
		tween.tween_callback(burst.queue_free)
		reached.emit()


# --------------------------------------------------------------------------
# Story props
# --------------------------------------------------------------------------

class Sign extends Node2D:
	var text: String = ""

	func _ready() -> void:
		var art := PalimActors.sprite("tiles", "sign", 58.0)
		art.position = Vector2(0.0, -6.0)
		add_child(art)
		if text.is_empty():
			return
		var paper := StyleBoxFlat.new()
		paper.bg_color = Color(0.98, 0.95, 0.86)
		paper.border_color = Color(0.13, 0.13, 0.17)
		paper.set_border_width_all(3)
		paper.content_margin_left = 10
		paper.content_margin_right = 10
		paper.content_margin_top = 8
		paper.content_margin_bottom = 8
		var panel := PanelContainer.new()
		panel.add_theme_stylebox_override("panel", paper)
		panel.position = Vector2(-130.0, -108.0)
		panel.custom_minimum_size = Vector2(260, 0)
		add_child(panel)
		var label := PalimKit.txt(text, 12, Color(0.13, 0.12, 0.15), 236)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		panel.add_child(label)


## A pinned notice: a small paper card in the world that teaches before a
## mechanic asks anything of the player. This is the environmental teaching.
class Notice extends Node2D:
	var title: String = ""
	var lines: Array = []
	var accent: Color = Color(0.85, 1.0, 0.4)
	var width: float = 300.0

	func _ready() -> void:
		var post := ColorRect.new()
		post.color = Color(0.16, 0.13, 0.12)
		post.size = Vector2(9, 168)
		post.position = Vector2(-4.5, -168)
		add_child(post)
		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(width, 0)
		var style := StyleBoxFlat.new()
		style.bg_color = Color(0.98, 0.95, 0.86)
		style.border_color = Color(0.12, 0.12, 0.16)
		style.set_border_width_all(4)
		style.set_corner_radius_all(6)
		style.content_margin_left = 14
		style.content_margin_right = 14
		style.content_margin_top = 10
		style.content_margin_bottom = 12
		card.add_theme_stylebox_override("panel", style)
		card.position = Vector2(-width * 0.5, -206)
		card.rotation = -0.015
		add_child(card)
		var box := PalimKit.stack(4)
		card.add_child(box)
		box.add_child(PalimKit.eyebrow(title.to_upper(), accent.darkened(0.4)))
		for line in lines:
			box.add_child(PalimKit.txt(str(line), 10, Color(0.14, 0.13, 0.16), width - 24))
