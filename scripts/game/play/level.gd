class_name PalimLevel
extends Node2D
## A playable district slice. The route is composed from reusable parts:
## ground islands, gap crossings, puzzle locks, a checkpoint, collectibles and a
## Nightline stop. Only the district palette, skyline and gate questions change
## per mission, so all 157 topics get a real level without hand-authoring 157
## scenes.

signal hint_changed(text: String)
signal objective_changed(text: String)
signal gate_prompt(index: int)
signal npc_prompt(character_id: String)
signal gate_opened(index: int, opened: int, total: int)
signal pickup_taken(taken: int, total: int)
signal completed(summary: Dictionary)
signal checkpoint_reached(index: int, total: int)
signal camera_shake(amount: float)

const TILE: float = 48.0
const ISLANDS: int = 5
const ISLAND_W: int = 8
const PIT_W: int = 7
const GROUND_ROW: int = 26
const GATES: int = 3

var topic_id: String = ""
var subject_id: String = ""
var district: Dictionary = {}
var mission: Dictionary = {}
var tint: Color = PalimKit.LIME
var world_size: Vector2 = Vector2.ZERO
var runner: PalimRunner = null
var camera: Camera2D = null

var _gates: Array[PalimProps.Gate] = []
var _open_gates: int = 0
var _pickups_total: int = 0
var _pickups_taken: int = 0
var _artifacts: int = 0
var _checkpoint_index: int = 0
var _checkpoints: Array[PalimProps.Checkpoint] = []
var _spawn: Vector2 = Vector2.ZERO
var _exit: PalimProps.Exit = null
var _near_gate: PalimProps.Gate = null
var _near_npc: PalimProps.Npc = null
var _elapsed: float = 0.0
var _finished: bool = false
var _parallax: ParallaxBackground = null
var _hint: String = ""
var _theme: Dictionary = {}


func setup(mission_topic_id: String) -> void:
	topic_id = mission_topic_id
	var topic: Dictionary = Content.topic(topic_id)
	subject_id = str(topic.get("subject", ""))
	district = Content.district(subject_id)
	mission = topic.get("mission", {})
	tint = PalimKit.subject_color(subject_id)


func _ready() -> void:
	_theme = _palette(subject_id)
	_build_world()
	_build_runner()
	_build_parallax()
	_refresh_objective()
	set_process(true)


# --------------------------------------------------------------------------
# Palette
# --------------------------------------------------------------------------

func _palette(id: String) -> Dictionary:
	match id:
		"english":
			return {"sky_top": Color("1A1220"), "sky_low": Color("3A2436"), "ground": Color("2A1E26"),
				"ground_top": Color("C68A4A"), "ledge": Color("33262F"), "haze": PalimKit.MANGO}
		"physics":
			return {"sky_top": Color("0B1220"), "sky_low": Color("17293F"), "ground": Color("1B2433"),
				"ground_top": Color("6FA8D6"), "ledge": Color("222D40"), "haze": PalimKit.SKY}
		"biology":
			return {"sky_top": Color("07140F"), "sky_low": Color("12301F"), "ground": Color("1A2A20"),
				"ground_top": Color("5FA97C"), "ledge": Color("22362A"), "haze": PalimKit.MINT}
		"chemistry":
			return {"sky_top": Color("120B18"), "sky_low": Color("2A1738"), "ground": Color("241A2E"),
				"ground_top": Color("9A76C8"), "ledge": Color("2E2138"), "haze": PalimKit.VIOLET}
		_:
			return {"sky_top": Color("0A1018"), "sky_low": Color("1B2432"), "ground": Color("2A231B"),
				"ground_top": Color("C9A15C"), "ledge": Color("302823"), "haze": PalimKit.LIME}


func _rng() -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(topic_id + subject_id)
	return rng


# --------------------------------------------------------------------------
# World build
# --------------------------------------------------------------------------

func _build_world() -> void:
	var rng := _rng()
	var width_tiles: int = ISLANDS * ISLAND_W + (ISLANDS - 1) * PIT_W + 4
	world_size = Vector2(float(width_tiles) * TILE, float(GROUND_ROW + 5) * TILE)
	var ground_y: float = float(GROUND_ROW) * TILE

	_build_sky()
	_build_ground(rng, width_tiles, ground_y)
	_build_crossings(rng, ground_y)
	_build_gates_and_props(rng, ground_y)
	_build_bounds(width_tiles, ground_y)


func _build_sky() -> void:
	var sky := Polygon2D.new()
	var top: Color = _theme["sky_top"]
	var low: Color = _theme["sky_low"]
	sky.polygon = PackedVector2Array([
		Vector2(0, 0), Vector2(world_size.x, 0),
		Vector2(world_size.x, world_size.y), Vector2(0, world_size.y)
	])
	sky.color = top
	sky.z_index = -60
	add_child(sky)
	var glow := Polygon2D.new()
	glow.polygon = PackedVector2Array([
		Vector2(0, world_size.y * 0.42), Vector2(world_size.x, world_size.y * 0.30),
		Vector2(world_size.x, world_size.y), Vector2(0, world_size.y)
	])
	glow.color = low
	glow.z_index = -59
	add_child(glow)
	var moon := PalimMoon.new()
	moon.z_index = -58
	moon.position = Vector2(world_size.x * 0.18, 250.0)
	moon.haze = _theme["haze"]
	moon.sky = _theme["sky_top"]
	add_child(moon)


func _build_ground(rng: RandomNumberGenerator, width_tiles: int, ground_y: float) -> void:
	for island in ISLANDS:
		var start_x: int = island * (ISLAND_W + PIT_W)
		var width: int = ISLAND_W
		if island == ISLANDS - 1:
			width = maxi(ISLAND_W, width_tiles - start_x - 2)
		var rect := Rect2(float(start_x) * TILE, ground_y, float(width) * TILE, TILE * 5.0)
		_add_platform(rect, "ground")
		# a couple of stacked crates so the island is not a flat bar
		if island != 0 and rng.randf() > 0.4:
			var cx: float = rect.position.x + rect.size.x * 0.22
			_add_platform(Rect2(cx, ground_y - TILE * 1.4, TILE * 1.6, TILE * 1.4), "crate")
		# island props drawn in the background band
		_add_street_detail(rect, island)

	# spike floors across every gap
	for pit in ISLANDS - 1:
		var pit_start: float = float(pit * (ISLAND_W + PIT_W) + ISLAND_W) * TILE
		var pit_width: float = float(PIT_W) * TILE
		var spikes := PalimProps.Hazard.new()
		spikes.setup("spike", pit_width, PalimKit.CLAY)
		spikes.position = Vector2(pit_start + pit_width * 0.5, ground_y + 34.0)
		spikes.hit.connect(_on_hazard)
		add_child(spikes)


func _build_crossings(rng: RandomNumberGenerator, ground_y: float) -> void:
	for pit in ISLANDS - 1:
		var pit_start: float = float(pit * (ISLAND_W + PIT_W) + ISLAND_W) * TILE
		var pit_width: float = float(PIT_W) * TILE
		if pit == 2:
			# one crossing is a riding platform instead of static ledges
			var lift := PalimProps.MovingPlatform.new()
			lift.setup(Vector2(TILE * 3.0, 22.0), Vector2(0, -TILE * 2.6), 3.0, tint)
			lift.position = Vector2(pit_start + pit_width * 0.5, ground_y - TILE * 2.0)
			add_child(lift)
			var partner := PalimProps.MovingPlatform.new()
			partner.setup(Vector2(TILE * 2.4, 20.0), Vector2(TILE * 2.4, 0), 2.6, tint)
			partner.position = Vector2(pit_start + pit_width * 0.28, ground_y - TILE * 4.2)
			add_child(partner)
			continue
		var steps: int = 3
		for i in steps:
			var px: float = pit_start + pit_width * (0.10 + 0.28 * float(i))
			var py: float = ground_y - TILE * (2.6 + 0.9 * float(i % 2)) - rng.randf_range(0.0, 0.3) * TILE
			_add_platform(Rect2(px, py, TILE * 2.4, TILE * 0.9), "ledge")
			if i == 1:
				var pickup := PalimProps.Pickup.new()
				pickup.setup(_pickup_glyph(i), tint)
				pickup.position = Vector2(px + TILE * 1.2, py - 44.0)
				pickup.collected.connect(_on_pickup)
				_pickups_total += 1
				add_child(pickup)


func _build_gates_and_props(rng: RandomNumberGenerator, ground_y: float) -> void:
	# three locked barriers, one per island after the first
	var gate_islands: Array[int] = [1, 2, 3]
	for i in gate_islands.size():
		var island: int = gate_islands[i]
		var island_x: float = float(island * (ISLAND_W + PIT_W)) * TILE
		var gx: float = island_x + TILE * 4.4
		var gate := PalimProps.Gate.new()
		gate.setup(i, _gate_label(i), tint, _gate_style())
		gate.position = Vector2(gx, ground_y)
		gate.engaged.connect(_on_gate_engaged)
		gate.disengaged.connect(_on_gate_disengaged)
		_gates.append(gate)
		add_child(gate)

	# checkpoints at the start and at the third island
	for i in 2:
		var island: int = [0, 3][i]
		var cp := PalimProps.Checkpoint.new()
		cp.setup()
		cp.position = Vector2(float(island * (ISLAND_W + PIT_W)) * TILE + TILE * 1.6, ground_y)
		cp.lit.connect(_on_checkpoint)
		_checkpoints.append(cp)
		add_child(cp)

	# a crew member to talk to on the middle island
	var crew_id: String = str(district.get("crew", ""))
	if not crew_id.is_empty():
		var npc := PalimProps.Npc.new()
		var doc: Dictionary = Content.character(crew_id).duplicate(true)
		doc["id"] = crew_id
		npc.setup(doc, tint)
		npc.position = Vector2(float(2 * (ISLAND_W + PIT_W)) * TILE + TILE * 6.2, ground_y)
		npc.engaged.connect(_on_npc_engaged)
		npc.disengaged.connect(_on_npc_disengaged)
		add_child(npc)

	# a bounce pad and the high shelf it reaches
	var pad_island_x: float = float(2 * (ISLAND_W + PIT_W)) * TILE
	var pad := PalimProps.Bounce.new()
	pad.setup(PalimKit.SKY)
	pad.position = Vector2(pad_island_x + TILE * 2.2, ground_y - 10.0)
	add_child(pad)
	_add_platform(Rect2(pad_island_x + TILE * 1.2, ground_y - TILE * 6.2, TILE * 4.0, TILE * 0.8), "ledge")
	for i in 2:
		var high := PalimProps.Pickup.new()
		high.setup("\u25c6", tint)
		high.position = Vector2(pad_island_x + TILE * (1.8 + 1.3 * float(i)), ground_y - TILE * 6.2 - 46.0)
		high.collected.connect(_on_pickup)
		_pickups_total += 1
		add_child(high)

	# vines on the first island, leading to a shelf
	var vine_x: float = TILE * 6.4
	var vine_height: float = TILE * 5.4
	var vine := PalimProps.Vine.new()
	vine.setup(vine_height, tint)
	vine.position = Vector2(vine_x, ground_y - vine_height * 0.5)
	add_child(vine)
	_add_platform(Rect2(vine_x - TILE * 1.6, ground_y - vine_height, TILE * 4.0, TILE * 0.8), "ledge")
	var vine_pickup := PalimProps.Pickup.new()
	vine_pickup.setup("\u2731", tint)
	vine_pickup.position = Vector2(vine_x + TILE * 0.4, ground_y - vine_height - 46.0)
	vine_pickup.collected.connect(_on_pickup)
	_pickups_total += 1
	add_child(vine_pickup)

	# exit on the final island
	var exit_island: int = ISLANDS - 1
	var exit_x: float = float(exit_island * (ISLAND_W + PIT_W)) * TILE + TILE * 9.0
	_exit = PalimProps.Exit.new()
	_exit.setup(tint)
	_exit.position = Vector2(exit_x, ground_y)
	_exit.reached.connect(_on_exit_reached)
	add_child(_exit)

	_spawn = Vector2(TILE * 2.2, ground_y - 4.0)


func _add_street_detail(island_rect: Rect2, island: int) -> void:
	var detail := Node2D.new()
	detail.z_index = -3
	detail.position = Vector2(island_rect.position.x, island_rect.position.y)
	var label: String = "MARKET ROW"
	match subject_id:
		"english":
			label = "PRESS LANE"
		"physics":
			label = "GRID YARD"
		"biology":
			label = "CREEK WALK"
		"chemistry":
			label = "WORKS GATE"
	detail.draw.connect(func() -> void:
		var w: float = island_rect.size.x
		# stall canopies / signs behind the walkable surface
		for i in 3:
			var x: float = 20.0 + float(i) * (w / 3.0)
			detail.draw_rect(Rect2(x, -96, w / 3.0 - 18.0, 96), Color(0.04, 0.05, 0.08, 0.35))
			detail.draw_rect(Rect2(x - 4, -104, w / 3.0 - 10.0, 12), Color(tint.r, tint.g, tint.b, 0.20))
			detail.draw_line(Vector2(x, -92), Vector2(x, -6), Color(1, 1, 1, 0.05), 1.0)
		detail.draw_string(PalimKit.ui_font(800), Vector2(18, -116), label,
			HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(tint.r, tint.g, tint.b, 0.35)))
	add_child(detail)


func _build_bounds(width_tiles: int, ground_y: float) -> void:
	var left := _add_platform(Rect2(-TILE * 2.0, -TILE * 6.0, TILE * 2.0, ground_y + TILE * 14.0), "wall")
	left.name = "LeftWall"
	var right := _add_platform(Rect2(float(width_tiles) * TILE, -TILE * 6.0, TILE * 2.0, ground_y + TILE * 14.0), "wall")
	right.name = "RightWall"


class PalimMoon extends Node2D:
	var haze: Color = PalimKit.LIME
	var sky: Color = Color("0A1018")

	func _draw() -> void:
		draw_circle(Vector2.ZERO, 74.0, Color(haze.r, haze.g, haze.b, 0.05))
		draw_circle(Vector2.ZERO, 44.0, Color(0.96, 0.94, 0.86, 0.88))
		draw_circle(Vector2(16, -10), 40.0, sky)
		draw_circle(Vector2(-12, 12), 6.0, Color(0.86, 0.84, 0.78, 0.5))


func _add_platform(rect: Rect2, kind: String) -> PalimPlatformBody:
	var body := PalimPlatformBody.new()
	body.setup(rect.size, kind, tint, _theme)
	body.position = rect.position + rect.size * 0.5
	body.z_index = 0 if kind == "ground" else 1
	add_child(body)
	return body


# --------------------------------------------------------------------------
# Player, camera, parallax
# --------------------------------------------------------------------------

func _build_runner() -> void:
	runner = PalimRunner.new()
	runner.position = _spawn
	var look: Dictionary = Progress.look()
	runner.configure(Progress.accent(), Color("8A5A3C"), str(look.get("fit", "jacket")))
	runner.landed.connect(_on_landed)
	runner.respawned.connect(func() -> void: camera_shake.emit(0.5))
	add_child(runner)

	camera = Camera2D.new()
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 8.0
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = int(world_size.x)
	camera.limit_bottom = int(world_size.y)
	camera.position = runner.position + Vector2(0, -120)
	add_child(camera)
	camera.make_current()


func _build_parallax() -> void:
	_parallax = ParallaxBackground.new()
	_parallax.layer = -2
	add_child(_parallax)
	for depth in 3:
		var layer := ParallaxLayer.new()
		layer.motion_scale = Vector2(0.10 + 0.22 * float(depth), 0.10 + 0.14 * float(depth))
		layer.motion_mirroring = Vector2(world_size.x, 0)
		var art := PalimSkyline.new()
		art.setup(_skyline_kind(), depth, tint, Vector2(world_size.x, world_size.y), world_size.y - TILE * 5.0)
		layer.add_child(art)
		_parallax.add_child(layer)


func _skyline_kind() -> String:
	match subject_id:
		"english":
			return "hall"
		"physics":
			return "ridge"
		"biology":
			return "grove"
		"chemistry":
			return "works"
		_:
			return "market"


func _process(delta: float) -> void:
	if _finished:
		return
	_elapsed += delta
	if runner == null or camera == null:
		return
	var look_ahead: float = runner.facing * clampf(absf(runner.velocity.x) * 0.18, 20.0, 140.0)
	var target: Vector2 = runner.global_position + Vector2(look_ahead, -130.0)
	target.x = clampf(target.x, 120.0, world_size.x - 120.0)
	target.y = clampf(target.y, 120.0, world_size.y - 120.0)
	camera.global_position = camera.global_position.lerp(target, clampf(delta * 6.4, 0.0, 1.0))
	if runner.global_position.y > world_size.y + 120.0:
		_respawn()


func _on_landed(impact: float) -> void:
	if impact > 0.55:
		camera_shake.emit(impact * 0.7)


# --------------------------------------------------------------------------
# Interaction
# --------------------------------------------------------------------------

func _on_gate_engaged(gate: PalimProps.Gate) -> void:
	if gate.solved:
		return
	_near_gate = gate
	_set_hint("LOCK %d \u00b7 tap to work it" % (gate.index + 1))


func _on_gate_disengaged(gate: PalimProps.Gate) -> void:
	if _near_gate == gate:
		_near_gate = null
		_set_hint("")


func _on_npc_engaged(npc: PalimProps.Npc) -> void:
	_near_npc = npc
	_set_hint("Talk to %s" % npc.name_text)


func _on_npc_disengaged(npc: PalimProps.Npc) -> void:
	if _near_npc == npc:
		_near_npc = null
		_set_hint("")


func interact() -> void:
	if _near_gate != null and not _near_gate.solved:
		gate_prompt.emit(_near_gate.index)
		return
	if _near_npc != null:
		npc_prompt.emit(_near_npc.who)
		return
	if _at_exit():
		if _open_gates >= GATES:
			_finish()
		else:
			_set_hint("%d lock%s still shut" % [GATES - _open_gates, "" if GATES - _open_gates == 1 else "s"])


func can_interact() -> bool:
	if _near_gate != null and not _near_gate.solved:
		return true
	if _near_npc != null:
		return true
	return _at_exit() and _open_gates >= GATES


func _at_exit() -> bool:
	if _exit == null or runner == null:
		return false
	return absf(runner.global_position.x - _exit.global_position.x) < 80.0 \
		and absf(runner.global_position.y - _exit.global_position.y) < 140.0


func solve_gate(index: int) -> void:
	if index < 0 or index >= _gates.size():
		return
	var gate: PalimProps.Gate = _gates[index]
	if gate.solved:
		return
	gate.open()
	_open_gates += 1
	_near_gate = null
	_set_hint("")
	gate_opened.emit(index, _open_gates, GATES)
	camera_shake.emit(0.35)
	_refresh_objective()
	if _exit != null:
		_exit.set_open(_open_gates >= GATES)
		if _open_gates >= GATES:
			_set_hint("The stop is open")


func gate_question(index: int) -> Dictionary:
	var topic: Dictionary = Content.topic(topic_id)
	var metaphor: Dictionary = topic.get("mission", {}).get("metaphor", {})
	var quiz: Array = topic.get("quiz", [])
	var q: Dictionary = {}
	if index == 0:
		q = metaphor.get("apply", {})
	elif index == 1:
		q = metaphor.get("test", {})
	elif not quiz.is_empty():
		q = quiz[0]
	if q.is_empty() and not quiz.is_empty():
		q = quiz[mini(index, quiz.size() - 1)]
	return q


# --------------------------------------------------------------------------
# Events
# --------------------------------------------------------------------------

func _on_pickup(pickup: PalimProps.Pickup) -> void:
	_pickups_taken += 1
	_artifacts += 1
	Progress.add_xp(2)
	pickup_taken.emit(_pickups_taken, _pickups_total)
	_set_hint("+2 XP \u00b7 %d/%d carried" % [_pickups_taken, _pickups_total])


func _on_hazard(_hazard: PalimProps.Hazard) -> void:
	_respawn()


func _respawn() -> void:
	if runner == null:
		return
	var point: Vector2 = _spawn
	if _checkpoint_index > 0 and _checkpoint_index < _checkpoints.size():
		point = _checkpoints[_checkpoint_index].global_position + Vector2(0, -10)
	runner.respawn(point)
	if camera != null:
		camera.global_position = point + Vector2(0, -90)
	_set_hint("Back on the route")


func _on_checkpoint(checkpoint: PalimProps.Checkpoint) -> void:
	var index: int = _checkpoints.find(checkpoint)
	if index <= _checkpoint_index:
		return
	_checkpoint_index = index
	checkpoint_reached.emit(index, _checkpoints.size())
	_set_hint("Checkpoint lit")


func _on_exit_reached(_exit_node: PalimProps.Exit) -> void:
	if _open_gates >= GATES:
		_finish()
	else:
		_set_hint("%d lock%s still shut" % [GATES - _open_gates, "" if GATES - _open_gates == 1 else "s"])


func _finish() -> void:
	if _finished:
		return
	_finished = true
	runner.can_move = false
	completed.emit(summary())


func summary() -> Dictionary:
	return {
		"gates": _open_gates,
		"gates_total": GATES,
		"artifacts": _artifacts,
		"artifacts_total": _pickups_total,
		"seconds": int(_elapsed),
		"topic": topic_id,
	}


func _set_hint(text: String) -> void:
	if text == _hint:
		return
	_hint = text
	hint_changed.emit(text)


func _refresh_objective() -> void:
	var left: int = GATES - _open_gates
	var text: String = "Open %d more lock%s, then reach the Nightline stop" % [left, "" if left == 1 else "s"]
	if left <= 0:
		text = "Reach the Nightline stop"
	objective_changed.emit(text)


# --------------------------------------------------------------------------
# Gate styling
# --------------------------------------------------------------------------

func _gate_style() -> String:
	match subject_id:
		"physics":
			return "gauge"
		"chemistry":
			return "reagent"
		"biology":
			return "specimen"
		"english":
			return "conversation"
		_:
			return "ledger"


func _gate_label(index: int) -> String:
	match subject_id:
		"mathematics":
			return ["TALLY", "RATIO", "PROOF"][index % 3]
		"english":
			return ["HEARING", "MEANING", "TONE"][index % 3]
		"physics":
			return ["CURRENT", "FORCE", "WAVE"][index % 3]
		"biology":
			return ["SPECIMEN", "CELL", "SYSTEM"][index % 3]
		"chemistry":
			return ["MEASURE", "BOND", "SEPARATE"][index % 3]
		_:
			return "LOCK"


func _pickup_glyph(index: int) -> String:
	match subject_id:
		"mathematics":
			return ["\u00f7", "\u03c0", "\u221a"][index % 3]
		"english":
			return ["\u201c", "a", "\u00b6"][index % 3]
		"physics":
			return ["\u26a1", "v", "f"][index % 3]
		"biology":
			return ["\u2698", "O\u2082", "\u2740"][index % 3]
		"chemistry":
			return ["\u2697", "pH", "\u25c8"][index % 3]
		_:
			return "\u25c6"


# --------------------------------------------------------------------------
# Platform body
# --------------------------------------------------------------------------

class PalimPlatformBody extends StaticBody2D:
	var span: Vector2 = Vector2(48, 48)
	var kind: String = "ground"
	var tint: Color = PalimKit.LIME
	var theme: Dictionary = {}
	var _seed: int = 0

	func setup(size_px: Vector2, style: String, color: Color, palette: Dictionary) -> void:
		span = size_px
		kind = style
		tint = color
		theme = palette
		_seed = hash(str(size_px) + style)
		collision_layer = 1
		collision_mask = 0
		var shape := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = size_px
		shape.shape = rect
		add_child(shape)
		queue_redraw()

	func _draw() -> void:
		var half: Vector2 = span * 0.5
		var base: Color = theme.get("ground", Color("1A1F2B"))
		var top: Color = theme.get("ground_top", tint)
		if kind == "wall":
			draw_rect(Rect2(-half, span), Color(0.02, 0.03, 0.05, 0.55))
			return
		if kind == "crate":
			draw_rect(Rect2(-half, span), Color("2A2118"))
			draw_rect(Rect2(-half.x + 3, -half.y + 3, span.x - 6, span.y - 6), Color("3A2D1F"), false, 2.0)
			draw_line(Vector2(-half.x + 8, -half.y + 8), Vector2(half.x - 8, half.y - 8), Color(0, 0, 0, 0.35), 2.0)
			draw_line(Vector2(half.x - 8, -half.y + 8), Vector2(-half.x + 8, half.y - 8), Color(0, 0, 0, 0.35), 2.0)
			draw_rect(Rect2(-half.x, -half.y, span.x, 5), tint.darkened(0.15))
			return

		draw_rect(Rect2(-half, span), base)
		# top edge catches the district light
		draw_rect(Rect2(-half.x, -half.y, span.x, 6), top)
		draw_rect(Rect2(-half.x, -half.y + 6, span.x, 3), Color(0, 0, 0, 0.28))
		# brick courses
		var rng := RandomNumberGenerator.new()
		rng.seed = _seed
		var rows: int = maxi(1, int(span.y / 22.0))
		for row in rows:
			var y: float = -half.y + 14.0 + float(row) * 22.0
			if y > half.y:
				break
			var offset: float = 0.0 if row % 2 == 0 else 14.0
			var x: float = -half.x + offset
			while x < half.x:
				draw_line(Vector2(x, y), Vector2(minf(x + 16.0, half.x), y), Color(0, 0, 0, 0.16), 1.0)
				x += 28.0
			if rng.randf() > 0.86:
				draw_circle(Vector2(rng.randf_range(-half.x + 8.0, half.x - 8.0), y - 6.0), 1.6,
					Color(tint.r, tint.g, tint.b, 0.35))
		if kind == "ledge":
			draw_line(Vector2(-half.x + 4, half.y - 3), Vector2(half.x - 4, half.y - 3), Color(0, 0, 0, 0.5), 2.0)
			for i in 4:
				draw_circle(Vector2(-half.x + 10.0 + float(i) * (span.x - 20.0) / 3.0, half.y + 6.0), 1.6,
					Color(0, 0, 0, 0.25))
