class_name PalimHero
extends CharacterBody2D
## Adaeze. Momentum first: a long acceleration curve, a friction that respects
## the slope you are on, a jump you can shorten, coyote time, input buffering,
## a roll that keeps speed and breaks blocks, and a spin dash you charge in
## place and release. The node builds its own art so a level only spawns it.

signal landed(impact: float)
signal hurt
signal scattered(at: Vector2, count: int)
signal dashed
signal jumped

const RUN_SPEED: float = 500.0
const TOP_SPEED: float = 840.0
const ACCEL: float = 1580.0
const AIR_ACCEL: float = 1020.0
const BRAKE: float = 2450.0
const DECEL: float = 1500.0
const ROLL_DRAG: float = 95.0
const GRAVITY: float = 2100.0
const MAX_FALL: float = 1500.0
const JUMP_SPEED: float = -865.0
const JUMP_CUT: float = 0.42
const ROLL_JUMP: float = -700.0
const COYOTE_TIME: float = 0.10
const BUFFER_TIME: float = 0.13
const SPINDASH_BASE: float = 630.0
const SPINDASH_TOP: float = 1120.0
const SPINDASH_CHARGE: float = 1.05
const HURT_TIME: float = 1.6
const SPRING_SPEED: float = -1520.0

## Touch and keyboard merge into these fields; the HUD writes the touch half.
var touch_axis: float = 0.0
var jump_held: bool = false
var want_jump: bool = false
var roll_held: bool = false
var want_roll: bool = false
var frozen: bool = false
var skin: Color = Color(1, 1, 1)
var rings: int = 0
var spawn_point: Vector2 = Vector2.ZERO

var sprite: AnimatedSprite2D
var dust: GPUParticles2D
var wake: GPUParticles2D
var body_shape: CollisionShape2D

var _coyote: float = 0.0
var _buffer: float = 0.0
var _hurt: float = 0.0
var _roll_time: float = 0.0
var _charge: float = 0.0
var _charging: bool = false
var _rolling: bool = false
var _was_floor: bool = true
var _fall_speed: float = 0.0
var _skid: bool = false
var _bob: float = 0.0
var _capsule: RectangleShape2D
var _blink: float = 0.0


func _ready() -> void:
	collision_layer = 2
	collision_mask = 1
	floor_max_angle = deg_to_rad(55.0)
	floor_snap_length = 14.0
	floor_constant_speed = false
	floor_stop_on_slope = false
	safe_margin = 0.04
	motion_mode = CharacterBody2D.MOTION_MODE_GROUNDED

	if sprite != null and skin != Color(1, 1, 1):
		sprite.modulate = Color(
			lerpf(1.0, clampf(skin.r * 3.0, 0.0, 1.0), 0.42),
			lerpf(1.0, clampf(skin.g * 3.0, 0.0, 1.0), 0.42),
			lerpf(1.0, clampf(skin.b * 3.0, 0.0, 1.0), 0.42))

	_capsule = RectangleShape2D.new()
	_capsule.size = Vector2(42.0, 88.0)
	body_shape = CollisionShape2D.new()
	body_shape.shape = _capsule
	body_shape.position = Vector2(0.0, -44.0)
	add_child(body_shape)

	sprite = AnimatedSprite2D.new()
	sprite.sprite_frames = PalimAtlas.hero_frames()
	if sprite.sprite_frames.get_animation_names().is_empty():
		sprite.sprite_frames = PalimAtlas.sprite_frames([
			{"name": "idle", "frames": ["character_green_idle"], "fps": 6.0, "loop": false},
			{"name": "run", "frames": ["character_green_walk_a", "character_green_walk_b"], "fps": 12.0},
		])
	sprite.scale = Vector2(1.18, 1.18)
	sprite.position = Vector2(0.0, -50.0)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	sprite.animation = "idle"
	sprite.play()
	add_child(sprite)

	dust = _make_particles(16, Color(1.0, 0.95, 0.85, 0.9), 26.0, 150.0, "star")
	dust.position = Vector2(0.0, -6.0)
	add_child(dust)

	wake = _make_particles(22, Color(0.96, 1.0, 0.86, 0.55), 10.0, 90.0, "star")
	wake.position = Vector2(-18.0, -40.0)
	add_child(wake)


func _make_particles(amount: int, colour: Color, radius: float, speed: float, sprite: String) -> GPUParticles2D:
	var particles := GPUParticles2D.new()
	particles.amount = amount
	particles.lifetime = 0.5
	particles.local_coords = false
	particles.emitting = false
	particles.texture = PalimAtlas.tex("tiles", sprite)
	var material := ParticleProcessMaterial.new()
	material.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	material.emission_sphere_radius = radius
	material.direction = Vector3(-1.0, -0.5, 0.0)
	material.spread = 42.0
	material.initial_velocity_min = speed * 0.3
	material.initial_velocity_max = speed
	material.gravity = Vector3(0.0, -180.0, 0.0)
	material.scale_min = 0.10
	material.scale_max = 0.26
	material.color = colour
	material.damping_min = 40.0
	material.damping_max = 110.0
	particles.process_material = material
	return particles


func _physics_process(delta: float) -> void:
	if frozen:
		velocity = Vector2.ZERO
		sprite.pause()
		return

	_tick_timers(delta)
	var axis: float = _axis()
	var on_floor: bool = is_on_floor()

	if _charging:
		velocity.x = move_toward(velocity.x, 0.0, 2800.0 * delta)
		_charge = minf(_charge + delta, SPINDASH_CHARGE)
		dust.emitting = true
		if not _roll_down():
			_launch_dash()
	elif _rolling:
		_roll_speed(delta, on_floor)
	else:
		_run_speed(delta, axis, on_floor)

	_apply_slope(delta)
	_apply_gravity(delta, on_floor)
	_try_jump()

	if _rolling and _roll_time <= 0.0 and absf(velocity.x) < 105.0:
		_rolling = false
	if _rolling and not on_floor and absf(velocity.x) < 70.0:
		_rolling = false
	if _charging and not on_floor:
		_launch_dash()

	velocity.x = clampf(velocity.x, -TOP_SPEED, TOP_SPEED)
	if not on_floor:
		_fall_speed = maxf(_fall_speed, velocity.y)
	var was_air: bool = not _was_floor
	move_and_slide()
	if is_on_floor() and was_air:
		landed.emit(_fall_speed)
		if _fall_speed > 620.0:
			dust.restart()
			dust.emitting = true
		_fall_speed = 0.0
	_was_floor = is_on_floor()
	_animate(delta)


func _tick_timers(delta: float) -> void:
	_coyote = COYOTE_TIME if is_on_floor() else maxf(_coyote - delta, 0.0)
	if Input.is_action_just_pressed("jump") or want_jump:
		want_jump = false
		_buffer = BUFFER_TIME
	else:
		_buffer = maxf(_buffer - delta, 0.0)
	if Input.is_action_just_pressed("roll"):
		want_roll = true
	_roll_time = maxf(_roll_time - delta, 0.0)
	_hurt = maxf(_hurt - delta, 0.0)
	_bob += delta
	if _hurt > 0.0:
		_blink += delta
		sprite.modulate.a = 0.45 if int(_blink * 18.0) % 2 == 0 else 1.0
	else:
		sprite.modulate.a = 1.0
		_blink = 0.0


func _run_speed(delta: float, axis: float, on_floor: bool) -> void:
	var rate: float = ACCEL if on_floor else AIR_ACCEL
	_skid = false
	if absf(axis) > 0.01:
		if on_floor and signf(axis) != signf(velocity.x) and absf(velocity.x) > 160.0:
			rate = BRAKE
			_skid = true
		velocity.x = move_toward(velocity.x, axis * RUN_SPEED, rate * delta)
		if absf(velocity.x) > RUN_SPEED:
			# Keep the momentum a hill or a boost pad gave you, but bleed it on flat.
			velocity.x = move_toward(velocity.x, signf(velocity.x) * RUN_SPEED, (260.0 if on_floor else 60.0) * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, (DECEL if on_floor else 320.0) * delta)


func _roll_speed(delta: float, on_floor: bool) -> void:
	velocity.x = move_toward(velocity.x, 0.0, (ROLL_DRAG if on_floor else 40.0) * delta)
	# Rolling down a slope is the fastest way through a district.
	if on_floor and absf(get_floor_normal().x) > 0.08:
		wake.emitting = true


func _apply_slope(delta: float) -> void:
	if not is_on_floor():
		wake.emitting = false
		return
	var normal: Vector2 = get_floor_normal()
	var steep: float = absf(normal.x)
	if steep < 0.03:
		return
	var downhill: float = signf(normal.x)
	velocity.x += downhill * GRAVITY * steep * (1.45 if _rolling else 0.72) * delta


func _apply_gravity(delta: float, on_floor: bool) -> void:
	if on_floor and velocity.y >= 0.0:
		velocity.y = 0.0
	else:
		var fall: float = GRAVITY
		if velocity.y > 0.0:
			fall = GRAVITY * 1.18  # a heavier fall reads better than a floaty one
		velocity.y = minf(velocity.y + fall * delta, MAX_FALL)


func _try_jump() -> void:
	if _buffer <= 0.0 or _coyote <= 0.0 or _charging:
		return
	velocity.y = ROLL_JUMP if _rolling else JUMP_SPEED
	_rolling = false
	_buffer = 0.0
	_coyote = 0.0
	dust.restart()
	dust.emitting = true
	jumped.emit()
	PalimSfx.play(self, "jump", -13.0)
	if not _jump_down() and velocity.y < JUMP_SPEED * JUMP_CUT:
		velocity.y = JUMP_SPEED * JUMP_CUT


func _launch_dash() -> void:
	var power: float = lerpf(SPINDASH_BASE, SPINDASH_TOP, _charge / SPINDASH_CHARGE)
	var dir: float = -1.0 if sprite.flip_h else 1.0
	velocity.x = dir * power
	_charging = false
	_charge = 0.0
	_rolling = true
	_roll_time = 0.42
	dust.restart()
	dust.emitting = true
	dashed.emit()
	PalimSfx.play(self, "spring", -12.0)


func bounce(power: float = SPRING_SPEED) -> void:
	velocity.y = power
	_coyote = 0.0
	_rolling = false
	_charging = false
	dust.restart()
	dust.emitting = true
	PalimSfx.play(self, "spring", -9.0)


func push_boost(speed: float) -> void:
	var dir: float = 1.0 if velocity.x >= 0.0 or absf(velocity.x) < 10.0 else -1.0
	velocity.x = dir * speed
	_rolling = false


func hurt_from(source: Vector2) -> void:
	if _hurt > 0.0 or _charging:
		return
	var away: float = -1.0 if source.x > global_position.x else 1.0
	velocity = Vector2(away * 330.0, -420.0)
	_hurt = HURT_TIME
	_rolling = false
	if rings > 0:
		scattered.emit(global_position + Vector2(0, -40), rings)
		rings = 0
		PalimSfx.play(self, "hurt", -5.0)
		hurt.emit()
	else:
		hurt.emit()


func is_hurting() -> bool:
	return _hurt > 0.0


func is_rolling() -> bool:
	return _rolling or _charging


## Whether touching an enemy should destroy it rather than hurt the player.
func is_attacking() -> bool:
	return _rolling or _charging or absf(velocity.x) > 700.0


func charge_ratio() -> float:
	return clampf(_charge / SPINDASH_CHARGE, 0.0, 1.0)


func respawn(point: Vector2) -> void:
	global_position = point
	velocity = Vector2.ZERO
	_hurt = 0.6
	_rolling = false
	_charging = false
	_charge = 0.0
	_fall_speed = 0.0
	_capsule.size = Vector2(42.0, 88.0)
	body_shape.position = Vector2(0.0, -44.0)
	_was_floor = true
	sprite.modulate.a = 1.0


func _axis() -> float:
	var value: float = touch_axis
	if Input.is_action_pressed("move_left"):
		value -= 1.0
	if Input.is_action_pressed("move_right"):
		value += 1.0
	return clampf(value, -1.0, 1.0)


func _roll_down() -> bool:
	return roll_held or Input.is_action_pressed("roll")


func _jump_down() -> bool:
	return jump_held or Input.is_action_pressed("jump")


func _animate(delta: float) -> void:
	var speed: float = absf(velocity.x)
	var anim: String = "idle"

	if _charging:
		anim = "charge"
	elif _hurt > 0.0:
		anim = "hurt"
	elif _rolling:
		anim = "roll"
	elif not is_on_floor():
		anim = "jump" if velocity.y < -40.0 else "fall"
	elif _skid and speed > 200.0:
		anim = "skid"
	elif speed > 26.0:
		anim = "run"

	if want_roll and not _charging and not _rolling and is_on_floor() and speed < 105.0:
		want_roll = false
		_charging = true
		_charge = 0.0
		anim = "charge"
	elif want_roll and not _charging and not _rolling and is_on_floor():
		want_roll = false
		_rolling = true
		_roll_time = 0.34
		velocity.x = maxf(absf(velocity.x), 420.0) * (1.0 if sprite.flip_h == false else -1.0)
		PalimSfx.play(self, "select", -14.0)
	elif want_roll:
		want_roll = false

	if sprite.sprite_frames.has_animation(anim) and sprite.animation != anim:
		sprite.play(anim)

	if speed > 12.0:
		sprite.flip_h = velocity.x < 0.0
	sprite.speed_scale = 0.7 + clampf(speed / RUN_SPEED, 0.0, 1.5) * 0.8

	if _rolling and not _charging:
		sprite.rotation = lerp_angle(sprite.rotation, 0.0, 20.0 * delta)
		sprite.scale = Vector2(1.18, 1.18)
	else:
		var lean: float = clampf(velocity.x / TOP_SPEED, -1.0, 1.0) * 0.10
		sprite.rotation = lerp_angle(sprite.rotation, lean, 14.0 * delta)
		var squash: float = 1.0
		if not is_on_floor():
			squash = clampf(1.0 + velocity.y / 4400.0, 0.88, 1.12)
		elif _charging:
			squash = 0.82
		sprite.scale = sprite.scale.lerp(Vector2(1.18 * (2.0 - squash), 1.18 * squash), 16.0 * delta)

	var running: bool = is_on_floor() and speed > 320.0 and not _charging
	if dust.emitting != running and not _charging:
		dust.emitting = running
	var fast: bool = speed > 620.0
	if wake.emitting != (fast or (is_on_floor() and absf(get_floor_normal().x) > 0.1 and speed > 260.0)) and not _charging:
		wake.emitting = fast
	sprite.position.y = -50.0 - (sin(_bob * 10.0) * 1.6 if sprite.animation == "run" else 0.0)
