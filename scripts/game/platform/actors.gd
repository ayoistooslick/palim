class_name PalimActors
extends RefCounted
## Every object that lives in the level. Each one builds its own art from the
## Kenney atlas and talks to the hero through signals, so level.gd stays a level
## and not a switchboard.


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

class Coin extends Area2D:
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
		circle.radius = 26.0
		shape.shape = circle
		add_child(shape)
		_sprite = PalimActors.sprite("tiles", "coin_gold", 46.0)
		add_child(_sprite)
		body_entered.connect(_on_body)
		var bob := create_tween().set_loops()
		bob.tween_property(_sprite, "position:y", -7.0, 0.55).set_trans(Tween.TRANS_SINE)
		bob.tween_property(_sprite, "position:y", 0.0, 0.55).set_trans(Tween.TRANS_SINE)

	func _on_body(body: Node) -> void:
		if _done or not body is PalimHero:
			return
		_done = true
		PalimSfx.play(self, "coin", -9.0)
		taken.emit(value)
		var pop := create_tween()
		pop.tween_property(_sprite, "scale", _sprite.scale * 1.7, 0.12)
		pop.parallel().tween_property(self, "modulate:a", 0.0, 0.2)
		pop.tween_callback(queue_free)


class Shard extends Area2D:
	signal taken(value: int)

	var value: int = 3
	var _sprite: Sprite2D
	var _done: bool = false

	func _ready() -> void:
		collision_layer = 0
		collision_mask = 2
		var shape := CollisionShape2D.new()
		var circle := CircleShape2D.new()
		circle.radius = 30.0
		shape.shape = circle
		add_child(shape)
		_sprite = PalimActors.sprite("tiles", "gem_blue", 48.0)
		add_child(_sprite)
		body_entered.connect(_on_body)
		var bob := create_tween().set_loops()
		bob.tween_property(_sprite, "position:y", -9.0, 0.8).set_trans(Tween.TRANS_SINE)
		bob.parallel().tween_property(_sprite, "rotation", 0.42, 0.8)
		bob.tween_property(_sprite, "position:y", 0.0, 0.8).set_trans(Tween.TRANS_SINE)
		bob.parallel().tween_property(_sprite, "rotation", -0.42, 0.8)

	func _on_body(body: Node) -> void:
		if _done or not body is PalimHero:
			return
		_done = true
		PalimSfx.play(self, "gem", -7.0)
		taken.emit(value)
		var pop := create_tween()
		pop.tween_property(_sprite, "scale", _sprite.scale * 2.0, 0.16)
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
		box.size = Vector2(56.0, 40.0)
		shape.shape = box
		shape.position = Vector2(0.0, 8.0)
		add_child(shape)
		var art := PalimActors.sprite("tiles", "spikes", 64.0)
		add_child(art)
		body_entered.connect(_on_body)

	func _on_body(body: Node) -> void:
		if body is PalimHero:
			(body as PalimHero).hurt_from(global_position)


class Spring extends Area2D:
	func _ready() -> void:
		collision_layer = 0
		collision_mask = 2
		var shape := CollisionShape2D.new()
		var box := RectangleShape2D.new()
		box.size = Vector2(56.0, 44.0)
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
		hero.bounce()
		PalimSfx.play(self, "spring", -5.0)
		var art: Sprite2D = get_child(1) as Sprite2D
		if art != null:
			art.texture = PalimAtlas.tex("tiles", "spring_out")
			var back := create_tween()
			back.tween_interval(0.12)
			back.tween_callback(func() -> void: art.texture = PalimAtlas.tex("tiles", "spring"))


class Checkpoint extends Area2D:
	signal activated

	var active: bool = false
	var _art: AnimatedSprite2D

	func _ready() -> void:
		collision_layer = 0
		collision_mask = 2
		var shape := CollisionShape2D.new()
		var box := RectangleShape2D.new()
		box.size = Vector2(70.0, 120.0)
		shape.shape = box
		shape.position = Vector2(0.0, -56.0)
		add_child(shape)
		_art = PalimActors.animated([
			{"name": "off", "group": "tiles", "frames": ["torch_on_a", "torch_on_b"], "fps": 4.0},
		], 84.0, "tiles")
		add_child(_art)
		_art.modulate = Color(0.55, 0.6, 0.7, 1.0)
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
		PalimSfx.play(self, "gate", -8.0)
		var glow := create_tween().set_loops()
		glow.tween_property(_art, "scale", _art.scale * 1.12, 0.5).set_trans(Tween.TRANS_SINE)
		glow.tween_property(_art, "scale", _art.scale, 0.5).set_trans(Tween.TRANS_SINE)
		activated.emit()


class Walker extends Node2D:
	signal touched_hero

	var patrol: float = 150.0
	var speed: float = 74.0
	var _dir: float = -1.0
	var _origin: Vector2
	var _art: AnimatedSprite2D
	var _hero: PalimHero
	var _cooldown: float = 0.0

	func _ready() -> void:
		_origin = position
		_art = PalimActors.animated([
			{"name": "walk", "group": "enemies", "frames": ["ladybug_walk_a", "ladybug_walk_b"], "fps": 6.0},
		], 56.0)
		add_child(_art)

	func _process(delta: float) -> void:
		position.x += _dir * speed * delta
		if position.x < _origin.x - patrol * 0.5:
			_dir = 1.0
		elif position.x > _origin.x + patrol * 0.5:
			_dir = -1.0
		_art.flip_h = _dir > 0.0
		_cooldown = maxf(_cooldown - delta, 0.0)
		if _hero == null or not is_instance_valid(_hero):
			_hero = _find_hero()
			return
		if _cooldown <= 0.0 and absf(_hero.global_position.x - global_position.x) < 34.0 \
				and absf(_hero.global_position.y - global_position.y) < 46.0:
			_cooldown = 0.6
			_hero.hurt_from(global_position)
			touched_hero.emit()

	func _find_hero() -> PalimHero:
		var found: Node = get_tree().get_first_node_in_group("hero")
		return found as PalimHero


class Flyer extends Node2D:
	var amplitude: float = 54.0
	var speed: float = 1.6
	var _t: float = 0.0
	var _origin: Vector2
	var _art: AnimatedSprite2D
	var _hero: PalimHero
	var _cooldown: float = 0.0

	func _ready() -> void:
		_origin = position
		_art = PalimActors.animated([
			{"name": "fly", "group": "enemies", "frames": ["bee_a", "bee_b"], "fps": 14.0},
		], 52.0)
		add_child(_art)

	func _process(delta: float) -> void:
		_t += delta * speed
		position.y = _origin.y + sin(_t) * amplitude
		position.x = _origin.x + cos(_t * 0.5) * 26.0
		_cooldown = maxf(_cooldown - delta, 0.0)
		if _hero == null or not is_instance_valid(_hero):
			_hero = get_tree().get_first_node_in_group("hero") as PalimHero
			return
		if _cooldown <= 0.0 and absf(_hero.global_position.x - global_position.x) < 40.0 \
				and absf(_hero.global_position.y - global_position.y) < 48.0:
			_cooldown = 0.6
			_hero.hurt_from(global_position)


class MovingPlatform extends AnimatableBody2D:
	var travel: float = 220.0
	var duration: float = 2.6
	var _origin: Vector2

	func _ready() -> void:
		sync_to_physics = true
		collision_layer = 1
		collision_mask = 0
		_origin = position
		var shape := CollisionShape2D.new()
		var box := RectangleShape2D.new()
		box.size = Vector2(186.0, 30.0)
		shape.shape = box
		shape.position = Vector2(0.0, -12.0)
		add_child(shape)
		for offset in [-64.0, 0.0, 64.0]:
			var plank := PalimActors.sprite("tiles", "block_planks", 64.0)
			plank.position = Vector2(offset, 0.0)
			add_child(plank)
		var move := create_tween().set_loops()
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
	var solved: bool = false
	var near: bool = false

	var _shape: CollisionShape2D
	var _bottom: Sprite2D
	var _top: Sprite2D
	var _light: Sprite2D

	func _ready() -> void:
		collision_layer = 1
		collision_mask = 0
		add_to_group("gate")

		_shape = CollisionShape2D.new()
		var box := RectangleShape2D.new()
		box.size = Vector2(60.0, 120.0)
		_shape.shape = box
		_shape.position = Vector2(0.0, -60.0)
		add_child(_shape)

		_bottom = PalimActors.sprite("tiles", "door_closed", 64.0)
		_bottom.position = Vector2(0.0, -32.0)
		add_child(_bottom)
		_top = PalimActors.sprite("tiles", "door_closed_top", 64.0)
		_top.position = Vector2(0.0, -96.0)
		add_child(_top)

		_light = PalimActors.sprite("tiles", "torch_on_a", 34.0)
		_light.position = Vector2(0.0, -136.0)
		add_child(_light)
		var flicker := create_tween().set_loops()
		flicker.tween_property(_light, "modulate:a", 0.55, 0.4)
		flicker.tween_property(_light, "modulate:a", 1.0, 0.5)

		var sensor := Area2D.new()
		sensor.collision_layer = 0
		sensor.collision_mask = 2
		var sensor_shape := CollisionShape2D.new()
		var circle := CircleShape2D.new()
		circle.radius = 110.0
		sensor_shape.shape = circle
		sensor_shape.position = Vector2(0.0, -50.0)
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
		_palim_open_art()
		opened.emit()

	func _palim_open_art() -> void:
		_bottom.texture = PalimAtlas.tex("tiles", "door_open")
		_top.texture = PalimAtlas.tex("tiles", "door_open_top")
		PalimSfx.play(self, "gate", -4.0)
		var lift := create_tween()
		lift.tween_property(_light, "modulate", Color(0.4, 1.0, 0.6, 1.0), 0.2)
		var flash := PalimActors.sprite("tiles", "star", 120.0)
		flash.position = Vector2(0.0, -60.0)
		add_child(flash)
		var burst := create_tween()
		burst.tween_property(flash, "scale", Vector2(3.2, 3.2), 0.4)
		burst.parallel().tween_property(flash, "modulate:a", 0.0, 0.4)
		burst.tween_callback(flash.queue_free)


class Goal extends Area2D:
	signal reached

	var _art: AnimatedSprite2D
	var _fired: bool = false

	func _ready() -> void:
		collision_layer = 0
		collision_mask = 2
		var shape := CollisionShape2D.new()
		var box := RectangleShape2D.new()
		box.size = Vector2(80.0, 150.0)
		shape.shape = box
		shape.position = Vector2(0.0, -70.0)
		add_child(shape)
		_art = PalimActors.animated([
			{"name": "wave", "group": "tiles", "frames": ["flag_green_a", "flag_green_b"], "fps": 5.0},
		], 96.0, "tiles")
		_art.position = Vector2(0.0, -76.0)
		add_child(_art)
		body_entered.connect(_on_body)

	func _on_body(body: Node) -> void:
		if _fired or not body is PalimHero:
			return
		_fired = true
		PalimSfx.play(self, "gem", -4.0)
		reached.emit()


class Sign extends Node2D:
	var text: String = ""

	func _ready() -> void:
		var art := PalimActors.sprite("tiles", "sign", 58.0)
		art.position = Vector2(0.0, -6.0)
		add_child(art)
