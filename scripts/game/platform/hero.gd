class_name PalimHero
extends CharacterBody2D
## The player. Momentum first: acceleration and friction, a jump you can shorten,
## coyote time, input buffering, a momentum roll, and slopes you can run down.
## The node assembles itself — art, body and particles — so the level only has to
## spawn it.

signal landed(impact: float)
signal rolled
signal was_hurt

const RUN_SPEED: float = 505.0
const ACCEL: float = 2300.0
const AIR_ACCEL: float = 1700.0
const FRICTION: float = 3000.0
const AIR_FRICTION: float = 620.0
const GRAVITY: float = 2200.0
const MAX_FALL: float = 1380.0
const JUMP_SPEED: float = -845.0
const JUMP_CUT: float = 0.42
const COYOTE_TIME: float = 0.11
const BUFFER_TIME: float = 0.14
const ROLL_SPEED: float = 790.0
const ROLL_TIME: float = 0.36
const SPRING_SPEED: float = -1480.0
const HURT_TIME: float = 0.9

const ANIMATIONS: Array = [
	{"name": "idle", "frames": ["character_green_idle"], "fps": 6.0, "loop": false},
	{"name": "run", "frames": ["character_green_walk_a", "character_green_walk_b"], "fps": 12.0, "loop": true},
	{"name": "jump", "frames": ["character_green_jump"], "fps": 1.0, "loop": false},
	{"name": "fall", "frames": ["character_green_jump"], "fps": 1.0, "loop": false},
	{"name": "roll", "frames": ["character_green_duck"], "fps": 1.0, "loop": false},
	{"name": "hurt", "frames": ["character_green_hit"], "fps": 6.0, "loop": false},
]

## Touch and keyboard are merged here so the level and the touch pad agree.
var touch_axis: float = 0.0
var jump_held: bool = false
var want_jump: bool = false
var want_roll: bool = false
var frozen: bool = false
var spawn_point: Vector2 = Vector2.ZERO

var sprite: AnimatedSprite2D
var dust: GPUParticles2D
var body_shape: CollisionShape2D

var _coyote: float = 0.0
var _buffer: float = 0.0
var _roll: float = 0.0
var _hurt: float = 0.0
var _was_floor: bool = true
var _fall_speed: float = 0.0
var _bob: float = 0.0
var _capsule: RectangleShape2D


func _ready() -> void:
	collision_layer = 2
	collision_mask = 1
	floor_max_angle = deg_to_rad(52.0)
	floor_snap_length = 16.0
	floor_constant_speed = true
	floor_stop_on_slope = false
	motion_mode = CharacterBody2D.MOTION_MODE_GROUNDED

	_capsule = RectangleShape2D.new()
	_capsule.size = Vector2(54.0, 96.0)
	body_shape = CollisionShape2D.new()
	body_shape.shape = _capsule
	body_shape.position = Vector2(0.0, -48.0)
	add_child(body_shape)

	sprite = AnimatedSprite2D.new()
	sprite.sprite_frames = PalimAtlas.sprite_frames(ANIMATIONS)
	sprite.position = Vector2(0.0, -64.0)
	sprite.animation = "idle"
	sprite.play()
	add_child(sprite)

	dust = _make_dust()
	add_child(dust)


func _make_dust() -> GPUParticles2D:
	var particles := GPUParticles2D.new()
	particles.position = Vector2(0.0, -4.0)
	particles.amount = 14
	particles.lifetime = 0.45
	particles.local_coords = false
	particles.emitting = false
	var material := ParticleProcessMaterial.new()
	material.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	material.emission_sphere_radius = 12.0
	material.direction = Vector3(-1.0, -0.4, 0.0)
	material.spread = 38.0
	material.initial_velocity_min = 40.0
	material.initial_velocity_max = 150.0
	material.gravity = Vector3(0.0, -220.0, 0.0)
	material.scale_min = 0.10
	material.scale_max = 0.22
	material.color = Color(1.0, 0.93, 0.78, 0.85)
	material.damping_min = 60.0
	material.damping_max = 120.0
	particles.process_material = material
	particles.texture = PalimAtlas.tex("tiles", "star")
	return particles


func _physics_process(delta: float) -> void:
	if frozen:
		velocity = Vector2.ZERO
		sprite.pause()
		return

	_tick_timers(delta)

	var axis: float = _axis()
	var on_floor: bool = is_on_floor()

	if _roll > 0.0:
		velocity.x = signf(velocity.x) * ROLL_SPEED
	else:
		var target: float = axis * RUN_SPEED
		if absf(axis) > 0.05:
			velocity.x = move_toward(velocity.x, target, (ACCEL if on_floor else AIR_ACCEL) * delta)
		else:
			velocity.x = move_toward(velocity.x, 0.0, (FRICTION if on_floor else AIR_FRICTION) * delta)

	if on_floor:
		_coyote = COYOTE_TIME
		if velocity.y > 0.0:
			velocity.y = 0.0
	else:
		velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL)

	if _buffer > 0.0 and _coyote > 0.0 and _roll <= 0.0:
		_jump()

	if not _jump_down() and velocity.y < JUMP_SPEED * JUMP_CUT:
		velocity.y = JUMP_SPEED * JUMP_CUT

	if want_roll:
		want_roll = false
		_start_roll()

	if not on_floor:
		_fall_speed = maxf(_fall_speed, velocity.y)
	var was_air: bool = not _was_floor
	move_and_slide()
	if is_on_floor() and was_air:
		landed.emit(_fall_speed)
		_fall_speed = 0.0
	_was_floor = is_on_floor()
	_animate(delta)


func _tick_timers(delta: float) -> void:
	if is_on_floor():
		_coyote = COYOTE_TIME
	else:
		_coyote = maxf(_coyote - delta, 0.0)

	if Input.is_action_just_pressed("jump") or want_jump:
		want_jump = false
		_buffer = BUFFER_TIME
	else:
		_buffer = maxf(_buffer - delta, 0.0)

	if Input.is_action_just_pressed("roll"):
		want_roll = true

	_roll = maxf(_roll - delta, 0.0)
	_hurt = maxf(_hurt - delta, 0.0)
	if _roll <= 0.0 and _capsule.size.y < 96.0:
		_capsule.size = Vector2(54.0, 96.0)
		body_shape.position = Vector2(0.0, -48.0)
	_bob += delta


func _jump() -> void:
	velocity.y = JUMP_SPEED
	_buffer = 0.0
	_coyote = 0.0
	if is_instance_valid(dust):
		dust.restart()
		dust.emitting = true


func _start_roll() -> void:
	if not is_on_floor() or _roll > 0.0:
		return
	_roll = ROLL_TIME
	if absf(velocity.x) < 60.0:
		velocity.x = (1.0 if sprite.flip_h == false else -1.0) * ROLL_SPEED * 0.8
	velocity.x = signf(velocity.x) * maxf(absf(velocity.x), ROLL_SPEED * 0.8)
	_capsule.size = Vector2(54.0, 60.0)
	body_shape.position = Vector2(0.0, -30.0)
	rolled.emit()


func bounce(power: float = SPRING_SPEED) -> void:
	velocity.y = power
	_coyote = 0.0


func hurt_from(source: Vector2) -> void:
	if _hurt > 0.0:
		return
	_hurt = HURT_TIME
	var away: float = -1.0 if source.x > global_position.x else 1.0
	velocity = Vector2(away * 340.0, -430.0)
	was_hurt.emit()


func is_hurting() -> bool:
	return _hurt > 0.0


func has_rolled() -> bool:
	return _roll > 0.0


func respawn(point: Vector2) -> void:
	global_position = point
	velocity = Vector2.ZERO
	_hurt = 0.0
	_roll = 0.0
	_fall_speed = 0.0
	_capsule.size = Vector2(54.0, 96.0)
	body_shape.position = Vector2(0.0, -48.0)


func _axis() -> float:
	var value: float = touch_axis
	if Input.is_action_pressed("move_left"):
		value -= 1.0
	if Input.is_action_pressed("move_right"):
		value += 1.0
	return clampf(value, -1.0, 1.0)


func _jump_down() -> bool:
	return jump_held or Input.is_action_pressed("jump")


func _animate(delta: float) -> void:
	var speed: float = absf(velocity.x)
	var anim: String = "idle"
	if _roll > 0.0:
		anim = "roll"
	elif _hurt > 0.0:
		anim = "hurt"
	elif not is_on_floor():
		anim = "jump" if velocity.y < -40.0 else "fall"
	elif speed > 24.0:
		anim = "run"

	if sprite.animation != anim:
		sprite.play(anim)

	if speed > 10.0:
		sprite.flip_h = velocity.x < 0.0
	sprite.speed_scale = 0.75 + clampf(speed / RUN_SPEED, 0.0, 1.4) * 0.75

	if _roll > 0.0:
		var progress: float = 1.0 - (_roll / ROLL_TIME)
		sprite.rotation = TAU * progress
		sprite.scale = Vector2(1.12, 0.82)
	else:
		sprite.rotation = lerp_angle(sprite.rotation, clampf(velocity.x / RUN_SPEED, -1.0, 1.0) * 0.05, 12.0 * delta)
		var squash: float = 1.0
		if not is_on_floor():
			squash = clampf(1.0 + velocity.y / 4200.0, 0.86, 1.1)
		sprite.scale = sprite.scale.lerp(Vector2(2.0 - squash, squash), 14.0 * delta)

	var on_floor_run: bool = is_on_floor() and speed > 260.0 and _roll <= 0.0
	if dust.emitting != on_floor_run:
		dust.emitting = on_floor_run
	sprite.position.y = -64.0 - (sin(_bob * 9.0) * 2.0 if anim == "run" else 0.0)
