class_name PalimRunner
extends CharacterBody2D
## The rider. Real CharacterBody2D movement: acceleration, coyote time, jump
## buffering, variable jump height, vine climbing and landing squash.
##
## The body is drawn procedurally and animated by an AnimationPlayer on a child
## "Art" node, so animation state is authored data (tracks) rather than a sprite
## sheet, and the character still reads as a person at phone size.

const SPEED: float = 288.0
const CLIMB_SPEED: float = 158.0
const ACCEL: float = 2400.0
const AIR_ACCEL: float = 1500.0
const FRICTION: float = 2900.0
const GRAVITY: float = 1780.0
const MAX_FALL: float = 1180.0
const JUMP_VELOCITY: float = -660.0

signal landed(impact: float)
signal interaction_requested
signal respawned

var touch_axis: float = 0.0
var touch_climb: float = 0.0
var jump_held: bool = false
var facing: float = 1.0
var climbing: bool = false
var animation_state: String = "idle"
var can_move: bool = true

var _coyote: float = 0.0
var _jump_buffer: float = 0.0
var _was_on_floor: bool = true
var _jump_was_held: bool = false
var _climb_sensor: Area2D
var _art: PalimRunnerArt
var _anim: AnimationPlayer
var _spawn_flash: float = 0.0

var accent: Color = PalimKit.LIME
var skin: Color = Color("8A5A3C")
var fit: String = "jacket"


func _ready() -> void:
	z_index = 5
	collision_layer = 2
	collision_mask = 1
	floor_max_angle = deg_to_rad(52.0)
	floor_snap_length = 12.0
	floor_stop_on_slope = false
	floor_constant_speed = true
	var shape := CollisionShape2D.new()
	var capsule := CapsuleShape2D.new()
	capsule.radius = 13.0
	capsule.height = 78.0
	shape.shape = capsule
	shape.position = Vector2(0, -39)
	add_child(shape)

	_climb_sensor = Area2D.new()
	_climb_sensor.collision_layer = 0
	_climb_sensor.collision_mask = 4
	var sensor_shape := CollisionShape2D.new()
	var sensor_rect := RectangleShape2D.new()
	sensor_rect.size = Vector2(44, 84)
	sensor_shape.shape = sensor_rect
	sensor_shape.position = Vector2(0, -40)
	_climb_sensor.add_child(sensor_shape)
	add_child(_climb_sensor)

	_art = PalimRunnerArt.new()
	_art.name = "Art"
	_art.accent = accent
	_art.skin = skin
	_art.fit = fit
	add_child(_art)

	_anim = AnimationPlayer.new()
	add_child(_anim)
	_build_animations()


func configure(palette: Color, skin_tone: Color, outfit: String) -> void:
	accent = palette
	skin = skin_tone
	fit = outfit
	if _art != null:
		_art.accent = accent
		_art.skin = skin
		_art.fit = fit
		_art.queue_redraw()


func _build_animations() -> void:
	var library := AnimationLibrary.new()

	var land := Animation.new()
	land.length = 0.24
	var land_track: int = land.add_track(Animation.TYPE_VALUE)
	land.track_set_path(land_track, "Art:scale")
	land.track_insert_key(land_track, 0.0, Vector2(1.30, 0.72))
	land.track_insert_key(land_track, 0.10, Vector2(0.92, 1.08))
	land.track_insert_key(land_track, 0.24, Vector2.ONE)
	library.add_animation("land", land)

	var jump := Animation.new()
	jump.length = 0.20
	var jump_track: int = jump.add_track(Animation.TYPE_VALUE)
	jump.track_set_path(jump_track, "Art:scale")
	jump.track_insert_key(jump_track, 0.0, Vector2(0.78, 1.22))
	jump.track_insert_key(jump_track, 0.20, Vector2.ONE)
	library.add_animation("jump", jump)

	var hurt := Animation.new()
	hurt.length = 0.42
	var hurt_track: int = hurt.add_track(Animation.TYPE_VALUE)
	hurt.track_set_path(hurt_track, "Art:modulate")
	hurt.track_insert_key(hurt_track, 0.0, Color(2.4, 1.1, 1.1, 0.5))
	hurt.track_insert_key(hurt_track, 0.18, Color(1, 1, 1, 0.7))
	hurt.track_insert_key(hurt_track, 0.42, Color(1, 1, 1, 1))
	library.add_animation("hurt", hurt)

	var bounce := Animation.new()
	bounce.length = 0.32
	var bounce_track: int = bounce.add_track(Animation.TYPE_VALUE)
	bounce.track_set_path(bounce_track, "Art:rotation")
	bounce.track_insert_key(bounce_track, 0.0, 0.0)
	bounce.track_insert_key(bounce_track, 0.14, -0.22)
	bounce.track_insert_key(bounce_track, 0.32, 0.0)
	library.add_animation("bounce", bounce)

	_anim.add_animation_library("", library)


func _physics_process(delta: float) -> void:
	if not can_move:
		velocity = Vector2.ZERO
		return

	var axis: float = touch_axis
	if absf(axis) < 0.05:
		axis = Input.get_axis("ui_left", "ui_right")
	var climb_axis: float = touch_climb
	if absf(climb_axis) < 0.05:
		climb_axis = Input.get_axis("ui_up", "ui_down")

	var jump_pressed: bool = (jump_held and not _jump_was_held) or Input.is_action_just_pressed("ui_accept")
	var jump_released: bool = (not jump_held and _jump_was_held) or Input.is_action_just_released("ui_accept")
	_jump_was_held = jump_held

	if jump_pressed:
		_jump_buffer = 0.13
	else:
		_jump_buffer = maxf(0.0, _jump_buffer - delta)

	var on_vine: bool = _on_vine()
	if on_vine and (absf(climb_axis) > 0.1 or climbing):
		climbing = true
	elif not on_vine:
		climbing = false

	if climbing:
		velocity.y = climb_axis * CLIMB_SPEED
		velocity.x = move_toward(velocity.x, axis * SPEED * 0.45, ACCEL * delta)
		if _jump_buffer > 0.0:
			climbing = false
			velocity = Vector2(axis * SPEED * 0.8, JUMP_VELOCITY * 0.82)
			_jump_buffer = 0.0
			_anim.play("jump")
	else:
		if _jump_buffer > 0.0 and _coyote > 0.0:
			velocity.y = JUMP_VELOCITY
			_jump_buffer = 0.0
			_coyote = 0.0
			_anim.play("jump")
			_spawn_puff(4, Color(1, 1, 1, 0.35))
		if jump_released and velocity.y < -210.0:
			velocity.y *= 0.52
		if not is_on_floor():
			velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL)
		var target: float = axis * SPEED
		var accel: float = ACCEL if is_on_floor() else AIR_ACCEL
		if absf(axis) > 0.05:
			velocity.x = move_toward(velocity.x, target, accel * delta)
			facing = signf(axis)
		else:
			velocity.x = move_toward(velocity.x, 0.0, (FRICTION if is_on_floor() else AIR_ACCEL * 0.3) * delta)

	if absf(facing) > 0.01:
		_art.flip = facing

	_coyote = 0.10 if is_on_floor() else maxf(0.0, _coyote - delta)

	var fall_speed: float = velocity.y
	move_and_slide()

	var on_floor_now: bool = is_on_floor()
	if on_floor_now and not _was_on_floor:
		var impact: float = clampf(fall_speed / MAX_FALL, 0.0, 1.0)
		_anim.play("land")
		_spawn_puff(int(3.0 + impact * 5.0), Color(1, 1, 1, 0.30))
		landed.emit(impact)
	_was_on_floor = on_floor_now
	_update_state(axis, on_floor_now)
	_art.queue_redraw()


func _update_state(axis: float, on_floor: bool) -> void:
	var next: String = "idle"
	if climbing:
		next = "climb"
	elif not on_floor:
		next = "fall" if velocity.y > 80.0 else "jump"
	elif absf(axis) > 0.08:
		next = "run"
	animation_state = next
	_art.state = next
	_art.speed = clampf(absf(velocity.x) / SPEED, 0.0, 1.0)
	_art.vertical = velocity.y


func _on_vine() -> bool:
	if _climb_sensor == null:
		return false
	for area in _climb_sensor.get_overlapping_areas():
		if area.is_in_group("vine"):
			return true
	return false


func interact() -> void:
	interaction_requested.emit()


func bounce(power: float) -> void:
	velocity.y = -power
	climbing = false
	_anim.play("bounce")
	_spawn_puff(6, accent)


func respawn(at: Vector2) -> void:
	global_position = at
	velocity = Vector2.ZERO
	climbing = false
	_anim.play("hurt")
	_spawn_puff(8, Color(1, 0.5, 0.4, 0.5))
	respawned.emit()


func _spawn_puff(count: int, color: Color) -> void:
	var parent: Node = get_parent()
	if parent == null:
		return
	for i in count:
		var puff := PalimPuff.new()
		puff.tint = color
		puff.radius = randf_range(4.0, 9.0)
		parent.add_child(puff)
		puff.global_position = global_position + Vector2(randf_range(-16.0, 16.0), randf_range(-6.0, 2.0))
		var dir: Vector2 = Vector2(randf_range(-1.0, 1.0), randf_range(-0.9, -0.2)).normalized()
		var life: float = randf_range(0.3, 0.55)
		var tween := puff.create_tween()
		tween.set_parallel(true)
		tween.tween_property(puff, "position", puff.position + dir * randf_range(18.0, 40.0), life)
		tween.tween_property(puff, "modulate:a", 0.0, life)
		tween.tween_property(puff, "scale", Vector2(1.8, 1.8), life)
		tween.chain().tween_callback(puff.queue_free)


# --------------------------------------------------------------------------
# Drawn body
# --------------------------------------------------------------------------

class PalimPuff extends Node2D:
	var tint: Color = Color(1, 1, 1, 0.3)
	var radius: float = 6.0

	func _draw() -> void:
		draw_circle(Vector2.ZERO, radius, tint)


class PalimRunnerArt extends Node2D:
	var state: String = "idle"
	var speed: float = 0.0
	var vertical: float = 0.0
	var flip: float = 1.0
	var accent: Color = PalimKit.LIME
	var skin: Color = Color("8A5A3C")
	var fit: String = "jacket"
	var _t: float = 0.0
	var _step: float = 0.0

	func _process(delta: float) -> void:
		_t += delta
		_step += delta * (3.0 + speed * 11.0)
		queue_redraw()

	func _draw() -> void:
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(flip, 1.0))
		var run: float = (state == "run") or speed > 0.15
		var cycle: float = sin(_step) if run else sin(_t * 2.0) * 0.25
		var bob: float = 0.0
		if state == "idle":
			bob = sin(_t * 2.4) * 1.6
		elif run:
			bob = absf(sin(_step)) * -3.2
		elif state == "fall":
			bob = -1.0
		elif state == "climb":
			bob = sin(_t * 6.0) * 2.0

		var lean: float = 0.10 if run else 0.0
		if state == "jump":
			lean = 0.16
		elif state == "fall":
			lean = 0.05
		elif state == "climb":
			lean = -0.12

		# shadow
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(flip, 1.0))
		draw_circle(Vector2(0, 0), 17.0, Color(0.02, 0.03, 0.05, 0.32))

		draw_set_transform(Vector2(0, bob), lean, Vector2(flip, 1.0))

		var trouser: Color = Color("1D2333")
		var shoe: Color = Color("E9E4D6")
		var coat: Color = accent.darkened(0.42)
		var coat_light: Color = accent.darkened(0.18)

		# legs: alternate on a run cycle, tucked in the air
		var leg_swing: float = cycle * 17.0 if run else 0.0
		if state == "jump":
			leg_swing = -10.0
		elif state == "fall":
			leg_swing = 8.0
		elif state == "climb":
			leg_swing = cycle * 9.0
		draw_line(Vector2(-2, -34), Vector2(-9 + leg_swing, -6), trouser, 10.0)
		draw_line(Vector2(2, -34), Vector2(9 - leg_swing, -6), trouser, 10.0)
		draw_line(Vector2(-9 + leg_swing, -6), Vector2(-13 + leg_swing, -1), shoe, 7.0)
		draw_line(Vector2(9 - leg_swing, -6), Vector2(13 - leg_swing, -1), shoe, 7.0)

		# torso / jacket
		draw_colored_polygon(PackedVector2Array([
			Vector2(-14, -36), Vector2(14, -36), Vector2(16, -66),
			Vector2(10, -72), Vector2(-10, -72), Vector2(-16, -66)
		]), coat)
		# accent placket and collar
		draw_line(Vector2(0, -36), Vector2(-1, -66), coat_light, 4.0)
		draw_colored_polygon(PackedVector2Array([
			Vector2(-10, -72), Vector2(0, -62), Vector2(10, -72), Vector2(6, -74), Vector2(-6, -74)
		]), accent)
		# crossbody strap for the parcel bag
		draw_line(Vector2(-12, -68), Vector2(13, -40), accent.lightened(0.25), 3.0)
		# bag
		draw_rect(Rect2(-22, -48, 14, 16), Color("2A2F42"))
		draw_rect(Rect2(-22, -48, 14, 4), accent)
		# arms
		var arm_swing: float = -cycle * 15.0 if run else 0.0
		if state == "climb":
			arm_swing = -12.0
		draw_line(Vector2(-13, -62), Vector2(-19 + arm_swing * 0.4, -38 + arm_swing * 0.2), coat_light, 7.0)
		draw_line(Vector2(13, -62), Vector2(19 - arm_swing * 0.4, -40 - arm_swing * 0.2), coat_light, 7.0)
		draw_circle(Vector2(-19 + arm_swing * 0.4, -37 + arm_swing * 0.2), 3.6, skin)
		draw_circle(Vector2(19 - arm_swing * 0.4, -39 - arm_swing * 0.2), 3.6, skin)

		# head
		draw_circle(Vector2(0, -84), 13.5, skin)
		# hair / cap by fit
		if fit == "cap":
			draw_rect(Rect2(-14, -94, 28, 12), accent.darkened(0.1))
			draw_rect(Rect2(-16, -84, 24, 5), accent.darkened(0.25))
		elif fit == "hood":
			draw_circle(Vector2(0, -86), 16.0, accent.darkened(0.5))
			draw_circle(Vector2(2, -83), 12.0, skin)
		else:
			draw_circle(Vector2(0, -90), 12.5, Color("171320"))
			draw_circle(Vector2(1, -83), 11.0, skin)
		# face
		draw_circle(Vector2(5, -84), 1.8, Color("100D16"))
		draw_circle(Vector2(-3, -84), 1.8, Color("100D16"))
		draw_line(Vector2(1, -78), Vector2(6, -78), Color("100D16"), 1.4)
		# scarf tail follows motion
		var tail: float = -10.0 - speed * 12.0
		draw_line(Vector2(-9, -68), Vector2(-9 + tail, -60 + sin(_t * 8.0) * 3.0), accent, 5.0)

		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
