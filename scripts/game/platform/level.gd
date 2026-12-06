class_name PalimGameLevel
extends Node2D
## One district route. Paints the authored tile map, hangs the district's sky
## and parallax behind it, places the actors, the five subject trials and the
## knowledge gates, then owns the run: rings, checkpoint, finish and results.
##
## A district is a place, not a reskin: PalimStyle gives each one its own sky,
## weather, light and UI accent.

signal run_finished(summary)

const CELL: int = 64
const HERO_GROUP: String = "hero"

## Set before the scene loads. `requested_topic` carries the exact syllabus
## topic the learner picked, so one district serves every topic in its subject.
static var requested_level: String = "level_01_market"
static var requested_topic: String = ""
static var requested_stage: String = ""

var data: Dictionary = {}
var style: Dictionary = {}
var hero: PalimHero
var camera: Camera2D
var terrain: TileMapLayer
var gates: Array = []
var trials: Array = []
var rows: Array[String] = []

var rings: int = 0
var shards: int = 0
var gates_answered: int = 0
var gates_correct: int = 0
var trials_solved: int = 0
var marks: int = 0
var retries: int = 0
var elapsed: float = 0.0
var running: bool = false
var checkpoint_point: Vector2 = Vector2(200, 700)
var spawn_point: Vector2 = Vector2(200, 700)

var _solid: Dictionary = {}
var _slopes: Dictionary = {}
var _walls: Dictionary = {}
var _planks: Dictionary = {}
var _spawns: Array = []
var _backdrop: Array[Dictionary] = []
var _hud: PalimGameHud
var _ui: CanvasLayer
var _panel: PalimChallengePanel
var _overlay: Control
var _active_gate: PalimActors.KnowledgeGate = null
var _shake: float = 0.0
var _cam: Vector2 = Vector2.ZERO
var _finished: bool = false
var _guides: Array[PalimGuide] = []
var _lesson_card: Control = null
var _lesson_guide: PalimGuide = null
var _lesson_beat: int = 0
var _width: int = 0
var _height: int = 0
var _ground_y: float = 960.0
var _lost_rings: bool = false
var _trial_specs: Dictionary = {}
var _trial_log: Dictionary = {}
var _ambient: GPUParticles2D
var _intro: Control


func _ready() -> void:
	_ensure_actions()
	data = PalimLevels.get_level(requested_level)
	if data.is_empty():
		data = PalimLevels.level_number(1)
	var subject: String = str(data.get("subject", "mathematics"))
	if requested_topic.is_empty() or PalimLevels.subject_of(requested_topic) != subject:
		requested_topic = str(data.get("topic", ""))
	style = PalimStyle.district(subject)
	rows = PalimLevels.rows(str(data.get("shape", subject)))
	_width = rows[0].length() * CELL if not rows.is_empty() else 0
	_height = rows.size() * CELL
	_trial_specs = data.get("trials", {})

	_build_sky()
	_build_backdrop()
	_build_terrain()
	_build_actors()
	_build_camera()
	_build_atmosphere()
	_build_ui()
	_show_intro()
	running = true
	if _hud != null:
		_hud.toast("%s \u00b7 %s" % [str(data.get("place", "")), str(data.get("title", ""))])


## Keyboard and gamepad defaults. The touch pad merges into the same fields.
func _ensure_actions() -> void:
	_action("move_left", [KEY_A, KEY_LEFT], [JOY_BUTTON_DPAD_LEFT])
	_action("move_right", [KEY_D, KEY_RIGHT], [JOY_BUTTON_DPAD_RIGHT])
	_action("jump", [KEY_SPACE, KEY_Z], [JOY_BUTTON_A])
	_action("roll", [KEY_SHIFT, KEY_X, KEY_DOWN], [JOY_BUTTON_B])
	_action("pause", [KEY_ESCAPE], [JOY_BUTTON_START])
	_action("interact", [KEY_E, KEY_UP], [JOY_BUTTON_Y])


func _action(name: String, keys: Array, buttons: Array) -> void:
	if InputMap.has_action(name):
		return
	InputMap.add_action(name)
	for key in keys:
		var event := InputEventKey.new()
		event.physical_keycode = key
		InputMap.action_add_event(name, event)
	for button in buttons:
		var pad := InputEventJoypadButton.new()
		pad.button_index = button
		InputMap.action_add_event(name, pad)


# --------------------------------------------------------------------------
# World
# --------------------------------------------------------------------------

func _build_sky() -> void:
	var sky_layer := CanvasLayer.new()
	sky_layer.layer = -100
	add_child(sky_layer)

	var gradient: Gradient = PalimStyle.sky_gradient(str(data.get("subject", "mathematics")))
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill_from = Vector2(0.0, 0.0)
	texture.fill_to = Vector2(0.0, 1.0)
	texture.width = 8
	texture.height = 256
	var sky := TextureRect.new()
	sky.texture = texture
	sky.stretch_mode = TextureRect.STRETCH_SCALE
	sky.set_anchors_preset(Control.PRESET_FULL_RECT)
	sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sky_layer.add_child(sky)

	var grade := CanvasModulate.new()
	grade.color = style.get("light", Color(1, 1, 1))
	add_child(grade)


func _build_backdrop() -> void:
	var subject: String = str(data.get("subject", "mathematics"))
	for i in style.get("layers", []).size():
		var spec: Dictionary = style["layers"][i]
		var path: String = "res://assets/palim/bg/%s_%s.png" % [subject, str(spec.get("file", ""))]
		if not ResourceLoader.exists(path):
			continue
		var texture: Texture2D = load(path)
		var holder := Node2D.new()
		holder.z_index = -95 + i
		add_child(holder)
		var strip := TextureRect.new()
		strip.texture = texture
		strip.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		strip.stretch_mode = TextureRect.STRETCH_TILE
		var scale: float = float(spec.get("scale", 1.0))
		strip.size = Vector2(float(_width) * float(spec.get("factor", 0.5)) + 3600.0, float(texture.get_height()))
		strip.position = Vector2(-1400.0, 0.0)
		strip.scale = Vector2(scale, scale)
		strip.modulate = Color(1, 1, 1, float(spec.get("alpha", 1.0)))
		strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.add_child(strip)
		_backdrop.append({
			"holder": holder,
			"factor": float(spec.get("factor", 0.5)),
			"lift": float(spec.get("lift", 0.0)),
			"height": float(texture.get_height()) * scale,
		})


func _build_terrain() -> void:
	var palette: String = str(data.get("palette", "mathematics"))
	for y in rows.size():
		var line: String = rows[y]
		for x in line.length():
			var ch: String = line[x]
			match ch:
				"g":
					for yy in range(y, rows.size()):
						_solid[Vector2i(x, yy)] = true
				"#", "W":
					_solid[Vector2i(x, y)] = true
					if ch == "W":
						_walls[Vector2i(x, y)] = true
				"a", "b", "/":
					_slopes[Vector2i(x, y)] = ch
					for yy in range(y, rows.size()):
						_solid[Vector2i(x, yy)] = true
				"=":
					_planks[Vector2i(x, y)] = true
				"1", "2":
					_arch(x, y)
					_spawns.append({"kind": ch, "cell": Vector2i(x, y)})
				_:
					if ch != " ":
						_spawns.append({"kind": ch, "cell": Vector2i(x, y)})

	# The ground line: the backdrops and the camera are composed against it.
	var ground_rows: Array[int] = []
	for cell in _solid.keys():
		var point: Vector2i = cell
		if not _solid.has(point + Vector2i.UP):
			ground_rows.append(point.y)
	if not ground_rows.is_empty():
		ground_rows.sort()
		_ground_y = float(ground_rows[int(ground_rows.size() * 0.5)]) * CELL

	terrain = TileMapLayer.new()
	terrain.name = "Terrain"
	terrain.tile_set = PalimTiles.build(palette)
	terrain.z_index = 0
	add_child(terrain)

	for cell in _solid.keys():
		_paint_solid(cell as Vector2i, palette)
	for cell in _walls.keys():
		terrain.set_cell(cell as Vector2i, PalimTiles.SOURCE_ID, PalimTiles.coords("bricks_brown"))
	var ledge: Array = PalimTiles.ledge(palette)
	for cell in _planks.keys():
		terrain.set_cell(cell as Vector2i, PalimTiles.SOURCE_ID, ledge[0], ledge[1])


## A gatehouse is built from its marker: two brick jambs, a lintel, and a
## doorway exactly the height of the gate. No hand-placed wall to trap anyone.
func _arch(x: int, y: int) -> void:
	# A three-tile doorway at ground level, with the brick frame above it. The
	# jambs start above the opening, so an opened gate is always walkable.
	for dx in range(-1, 2):
		_solid[Vector2i(x + dx, y - 4)] = true
		_walls[Vector2i(x + dx, y - 4)] = true
	for dx in [-1, 1]:
		for dy in range(4, 8):
			_solid[Vector2i(x + dx, y - dy)] = true
			_walls[Vector2i(x + dx, y - dy)] = true


func _paint_solid(cell: Vector2i, palette: String) -> void:
	if _slopes.has(cell):
		var piece: String = str(_slopes[cell])
		var sprite: String = "terrain_%s_ramp_short_b" % palette
		if piece == "a":
			sprite = "terrain_%s_ramp_long_a" % palette
		elif piece == "b":
			sprite = "terrain_%s_ramp_long_b" % palette
		terrain.set_cell(cell, PalimTiles.SOURCE_ID, PalimTiles.coords(sprite))
		return
	var name: String = PalimTiles.terrain(
		palette,
		_solid.has(cell + Vector2i.UP),
		_solid.has(cell + Vector2i.DOWN),
		_solid.has(cell + Vector2i.LEFT),
		_solid.has(cell + Vector2i.RIGHT))
	terrain.set_cell(cell, PalimTiles.SOURCE_ID, PalimTiles.coords(name))


func _build_actors() -> void:
	var props := Node2D.new()
	props.name = "Props"
	props.z_index = 2
	add_child(props)

	var gates_data: Array = data.get("gates", [])
	var gate_made: Dictionary = {}
	var trial_index: Dictionary = {}

	for entry in _spawns:
		var cell: Vector2i = entry.cell
		var kind: String = str(entry.kind)
		var center := Vector2(cell.x * CELL + CELL * 0.5, cell.y * CELL + CELL * 0.5)
		var feet := Vector2(center.x, cell.y * CELL + CELL)

		match kind:
			"P":
				spawn_point = feet
				checkpoint_point = feet
			"c":
				var ring := PalimActors.Ring.new()
				ring.position = center
				ring.taken.connect(_on_ring.bind(1))
				props.add_child(ring)
			"*":
				var shard := PalimActors.Shard.new()
				shard.position = center
				shard.tint = style.get("accent", Color(0.55, 0.85, 1.0))
				shard.taken.connect(_on_shard)
				props.add_child(shard)
			"^":
				var spikes := PalimActors.Spikes.new()
				spikes.position = center
				props.add_child(spikes)
			"S":
				var spring := PalimActors.Spring.new()
				spring.position = feet
				props.add_child(spring)
			">":
				var pad := PalimActors.DashPad.new()
				pad.position = feet
				props.add_child(pad)
			"K":
				var checkpoint := PalimActors.Checkpoint.new()
				checkpoint.position = feet
				checkpoint.accent = style.get("accent", Color(0.85, 1.0, 0.4))
				checkpoint.activated.connect(_on_checkpoint.bind(checkpoint))
				props.add_child(checkpoint)
			"E":
				var walker := PalimActors.Walker.new()
				walker.position = feet
				walker.art_name = ["ladybug", "snail", "frog", "slime"][absi(cell.x + cell.y) % 4]
				walker.tint = _enemy_tint()
				props.add_child(walker)
			"B":
				var flyer := PalimActors.Flyer.new()
				flyer.position = center
				flyer.tint = _enemy_tint()
				props.add_child(flyer)
			"M":
				var mover := PalimActors.MovingPlatform.new()
				mover.position = feet
				props.add_child(mover)
			"m":
				var lift := PalimActors.MovingPlatform.new()
				lift.position = feet
				lift.vertical = true
				lift.travel = 260.0
				lift.duration = 3.0
				props.add_child(lift)
			"~":
				var brick := PalimActors.Breakable.new()
				brick.position = center
				props.add_child(brick)
			"n":
				var sign := PalimActors.Sign.new()
				sign.position = feet
				sign.text = str(data.get("tagline", ""))
				props.add_child(sign)
			"F":
				var goal := PalimActors.Goal.new()
				goal.position = feet
				goal.accent = style.get("accent", Color(0.85, 1.0, 0.4))
				goal.reached.connect(_on_goal)
				props.add_child(goal)
			"1", "2":
				var index: int = int(kind) - 1
				if gate_made.has(index):
					continue
				gate_made[index] = true
				var gate := PalimActors.KnowledgeGate.new()
				gate.gate_index = index
				gate.position = feet
				gate.accent = style.get("accent", Color(0.85, 1.0, 0.4))
				gate.label = "Gate"
				if index < gates_data.size():
					var spec: Dictionary = gates_data[index]
					gate.topic_id = _gate_topic(spec, index)
					gate.label = str(spec.get("label", "Gate"))
					gate.set_meta("quiz_index", index)
				gate.prompt_changed.connect(_on_gate_prompt.bind(gate))
				props.add_child(gate)
				gates.append(gate)
			"Q", "R", "V", "L", "D":
				var trial := _make_trial(kind, trial_index)
				if trial == null:
					continue
				trial.position = feet
				trial.topic_id = _active_topic()
				trial.accent = style.get("accent", Color(0.85, 1.0, 0.4))
				trial.solved.connect(_on_trial_solved)
				props.add_child(trial)
				trials.append(trial)

	_decorate()
	_place_notices(props)
	_place_guides(props)

	hero = PalimHero.new()
	hero.name = "Hero"
	hero.position = spawn_point
	hero.add_to_group(HERO_GROUP)
	hero.z_index = 3
	hero.skin = PalimCharacters.tint(Progress.character_id())
	hero.landed.connect(_on_landed)
	hero.hurt.connect(_on_hurt)
	hero.scattered.connect(_on_scattered)
	add_child(hero)


## A crew member stands a few tiles before each gate, on the same floor, and
## teaches that gate's concept before the player reaches it.
func _place_guides(props: Node) -> void:
	for gate in gates:
		var topic: String = gate.topic_id
		if topic.is_empty():
			continue
		var lesson := PalimTeaching.lesson(topic)
		if lesson.is_empty():
			continue
		var guide := PalimGuide.new()
		var x: float = gate.position.x - CELL * 5.0
		var col: int = int(floor(x / CELL))
		var floor_y: float = _ground_y
		for row in PalimLevels.HEIGHT:
			if _solid.has(Vector2i(col, row)):
				floor_y = float(row) * CELL
				break
		guide.position = Vector2(x, floor_y)
		guide.setup(lesson, PalimCharacters.tint(str(lesson.get("guide", "adaeze"))),
			style.get("accent", PalimKit.LIME))
		props.add_child(guide)
		_guides.append(guide)


func _check_guides() -> void:
	if hero == null or _finished:
		return
	for guide in _guides:
		var distance: float = hero.global_position.distance_to(guide.global_position)
		guide.set_near(distance < guide.trigger)
		if distance > guide.trigger * 1.45 and guide.spoken:
			guide.spoken = false
		elif distance < guide.trigger * 0.60 and not guide.spoken:
			if _lesson_card == null and _panel == null and _overlay == null:
				_open_lesson(guide)


func _open_lesson(guide: PalimGuide) -> void:
	if _lesson_card != null:
		return
	guide.spoken = true
	_lesson_guide = guide
	_lesson_beat = 0
	_lesson_card = Control.new()
	_lesson_card.set_anchors_preset(Control.PRESET_FULL_RECT)
	_lesson_card.mouse_filter = Control.MOUSE_FILTER_STOP
	_lesson_card.theme = PalimKit.theme()
	_ui.add_child(_lesson_card)
	if hero != null:
		hero.frozen = true
	var lesson: Dictionary = guide.lesson
	Progress.mark_guide_seen(str(lesson.get("topic", "")))
	_render_lesson()


func _render_lesson() -> void:
	if _lesson_card == null or _lesson_guide == null:
		return
	for child in _lesson_card.get_children():
		child.queue_free()
	var lesson: Dictionary = _lesson_guide.lesson
	var lines: Array = lesson.get("lines", [])
	var accent: Color = _lesson_guide.accent
	var guide_color: Color = _lesson_guide.tint

	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.05, 0.35)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_lesson_card.add_child(dim)

	var wrapper := MarginContainer.new()
	wrapper.set_anchors_preset(Control.PRESET_FULL_RECT)
	wrapper.add_theme_constant_override("margin_left", 120)
	wrapper.add_theme_constant_override("margin_right", 120)
	wrapper.add_theme_constant_override("margin_bottom", 28)
	wrapper.add_theme_constant_override("margin_top", 28)
	var spacer := VBoxContainer.new()
	spacer.alignment = BoxContainer.ALIGNMENT_END
	wrapper.add_child(spacer)
	_lesson_card.add_child(wrapper)

	var card := PalimKit.glass(accent, 20)
	card.custom_minimum_size = Vector2(0, 0)
	spacer.add_child(card)
	var col := PalimKit.stack(8)
	card.add_child(col)

	var head := PalimKit.row(12)
	var avatar := PalimAvatar.new()
	avatar.setup(str(lesson.get("guide", "adaeze")), guide_color)
	avatar.custom_minimum_size = Vector2(56, 56)
	head.add_child(avatar)
	var titles := PalimKit.stack(1)
	titles.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	titles.add_child(PalimKit.txt(str(PalimCharacters.get_character(str(lesson.get("guide", ""))).get("name", "Guide")),
		12, accent, 750))
	titles.add_child(PalimKit.txt(str(lesson.get("title", "")) + "  ·  " + PalimTeaching.subtitle(str(lesson.get("demo", ""))),
		10, PalimKit.MUTED, 550))
	head.add_child(titles)
	head.add_child(PalimGameUI.pill("%d/%d" % [mini(_lesson_beat + 1, lines.size()), lines.size()], accent, false))
	col.add_child(head)

	var index: int = mini(_lesson_beat, maxi(lines.size() - 1, 0))
	col.add_child(PalimKit.txt(str(lines[index]) if not lines.is_empty() else "", 16, PalimKit.PAPER, 500))

	var actions := PalimKit.row(8)
	var last: bool = _lesson_beat >= lines.size() - 1
	actions.add_child(PalimKit.button("Got it" if last else "Next", "primary"))
	(actions.get_child(0) as Button).pressed.connect(_advance_lesson)
	var replay := PalimKit.small_button("Say it again", "quiet")
	replay.pressed.connect(func() -> void:
		_lesson_beat = 0
		_render_lesson())
	actions.add_child(replay)
	var hint := PalimKit.txt("SPACE / E", 10, PalimKit.MUTED, 600)
	hint.autowrap_mode = TextServer.AUTOWRAP_OFF
	actions.add_child(hint)
	col.add_child(actions)


func _advance_lesson() -> void:
	if _lesson_guide == null:
		return
	var lines: Array = _lesson_guide.lesson.get("lines", [])
	if _lesson_beat >= lines.size() - 1:
		_close_lesson()
		return
	_lesson_beat += 1
	_render_lesson()


func _close_lesson() -> void:
	if _lesson_card != null:
		_lesson_card.queue_free()
		_lesson_card = null
	_lesson_guide = null
	_lesson_beat = 0
	if hero != null and not _finished:
		hero.frozen = false


func _enemy_tint() -> Color:
	var subject: String = str(data.get("subject", "mathematics"))
	match subject:
		"chemistry":
			return Color(0.85, 1.0, 0.92)
		"english":
			return Color(1.0, 0.92, 0.88)
		"physics":
			return Color(0.92, 0.95, 1.0)
		"biology":
			return Color(0.9, 1.0, 0.9)
	return Color(1.0, 0.98, 0.9)


func _make_trial(kind: String, counters: Dictionary) -> PalimMechanics.Trial:
	var key: String = {
		"Q": "tally", "R": "crate", "V": "indicator", "L": "vine", "D": "word",
	}.get(kind, "")
	if key.is_empty():
		return null
	var index: int = int(counters.get(key, 0))
	counters[key] = index + 1
	var specs: Array = _trial_specs.get(key, [])
	var spec: Dictionary = specs[index] if index < specs.size() else {}

	match key:
		"tally":
			var trial := PalimMechanics.Tally.new()
			trial.prompt = str(spec.get("prompt", "1101 in base two"))
			trial.options = spec.get("options", [13, 11, 9])
			trial.answer = int(spec.get("answer", 13))
			trial.span = int(spec.get("span", 14))
			trial.marks = 3
			return trial
		"crate":
			var trial := PalimMechanics.CrateGate.new()
			trial.marks = 2
			return trial
		"indicator":
			var trial := PalimMechanics.IndicatorGate.new()
			trial.ph = int(spec.get("ph", 10))
			if spec.has("reagents"):
				trial.reagents = spec["reagents"]
			trial.marks = 3
			return trial
		"vine":
			var trial := PalimMechanics.SunVine.new()
			trial.motes = int(spec.get("motes", 3))
			trial.height = int(spec.get("height", 5))
			trial.marks = 3
			return trial
		"word":
			var trial := PalimMechanics.WordDoor.new()
			trial.word = str(spec.get("word", "PRESS")).to_upper()
			trial.hint = str(spec.get("hint", ""))
			if spec.has("decoys"):
				trial.decoys = spec["decoys"]
			trial.marks = 3
			return trial
	return null


func _place_notices(parent: Node) -> void:
	for raw in data.get("notices", []):
		var spec: Dictionary = raw
		var notice := PalimActors.Notice.new()
		var col: int = int(spec.get("col", 4))
		# Stand the notice on the surface at its own column, not on the level's
		# average floor, or it hangs in the air over raised ground.
		var base_y: float = _ground_y
		for y in PalimLevels.HEIGHT:
			if _solid.has(Vector2i(col, y)):
				base_y = float(y) * CELL
				break
		notice.position = Vector2(float(col) * CELL + CELL * 0.5, base_y)
		notice.title = str(spec.get("title", "NOTE"))
		notice.lines = spec.get("lines", [])
		notice.accent = style.get("accent", Color(0.85, 1.0, 0.4))
		notice.width = 230.0
		parent.add_child(notice)


## Bushes, tufts, mushrooms and rocks on the surface, so the ground reads as a
## place rather than a strip of tiles. Deterministic: the same route every run.
func _decorate() -> void:
	var layer := Node2D.new()
	layer.name = "Decor"
	layer.z_index = 1
	add_child(layer)
	var occupied: Dictionary = {}
	for spawn in _spawns:
		occupied[(spawn as Dictionary).cell] = true
	var shrubs: Array[String] = ["bush", "grass", "grass", "grass", "mushroom_red", "rock", "cactus", "fence"]
	var decorated: int = 0
	for cell in _solid.keys():
		var spot: Vector2i = cell
		if _solid.has(spot + Vector2i.UP) or occupied.has(spot) or occupied.has(spot + Vector2i.UP):
			continue
		if _slopes.has(spot) or _walls.has(spot):
			continue
		var roll: int = absi(int(sin(float(spot.x) * 12.9898 + float(spot.y) * 78.233) * 43758.5453))
		if roll % 100 > 34:
			continue
		var name: String = shrubs[roll % shrubs.size()]
		var art := PalimActors.sprite("tiles", name, 64.0)
		art.position = Vector2(float(spot.x) * CELL + CELL * 0.5, float(spot.y) * CELL + CELL - 28.0)
		art.modulate = Color(1, 1, 1, 0.92)
		layer.add_child(art)
		decorated += 1
	if OS.is_debug_build():
		print("PALIM decor: %d pieces on %d surface cells" % [decorated, _solid.size()])


func _build_camera() -> void:
	camera = Camera2D.new()
	camera.name = "Camera"
	camera.zoom = Vector2(0.9, 0.9)
	camera.position_smoothing_enabled = false
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = _width
	camera.limit_bottom = _height
	camera.global_position = spawn_point + Vector2(0, -110)
	_cam = camera.global_position
	add_child(camera)
	camera.make_current()


func _build_atmosphere() -> void:
	_ambient = GPUParticles2D.new()
	_ambient.amount = int(style.get("weather", 24))
	_ambient.lifetime = 6.0
	_ambient.preprocess = 3.0
	_ambient.local_coords = false
	_ambient.emitting = true
	_ambient.texture = PalimAtlas.tex("tiles", "star")
	_ambient.z_index = 8
	_ambient.position = Vector2(0.0, -360.0)
	var material := ParticleProcessMaterial.new()
	material.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	material.emission_box_extents = Vector3(760.0, 420.0, 0.0)
	var kind: String = str(style.get("ambient", "motes"))
	if kind == "fireflies":
		material.gravity = Vector3(0.0, -6.0, 0.0)
		material.initial_velocity_min = 2.0
		material.initial_velocity_max = 14.0
	elif kind == "vapour":
		material.gravity = Vector3(6.0, -22.0, 0.0)
		material.initial_velocity_min = 4.0
		material.initial_velocity_max = 18.0
	elif kind == "petals":
		material.gravity = Vector3(18.0, 26.0, 0.0)
		material.initial_velocity_min = 6.0
		material.initial_velocity_max = 22.0
	elif kind == "embers":
		material.gravity = Vector3(10.0, -14.0, 0.0)
		material.initial_velocity_min = 4.0
		material.initial_velocity_max = 20.0
	else:
		material.gravity = Vector3(14.0, -6.0, 0.0)
		material.initial_velocity_min = 3.0
		material.initial_velocity_max = 16.0
	material.spread = 40.0
	material.scale_min = 0.04
	material.scale_max = 0.16
	material.color = style.get("ambient_color", Color(1, 1, 1, 0.7))
	material.damping_min = 2.0
	material.damping_max = 12.0
	_ambient.process_material = material
	camera.add_child(_ambient)

	# The print texture: paper grain and a vignette, so every district looks
	# printed rather than rendered. Cheap: two static textures, no shader.
	var print_layer := CanvasLayer.new()
	print_layer.layer = 6
	add_child(print_layer)
	var grain := TextureRect.new()
	grain.texture = load("res://assets/palim/art/paper.png")
	grain.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	grain.stretch_mode = TextureRect.STRETCH_TILE
	grain.set_anchors_preset(Control.PRESET_FULL_RECT)
	grain.modulate = Color(1, 1, 1, 0.10)
	grain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	print_layer.add_child(grain)
	var vignette := TextureRect.new()
	vignette.texture = load("res://assets/palim/art/vignette.png")
	vignette.set_anchors_preset(Control.PRESET_FULL_RECT)
	vignette.stretch_mode = TextureRect.STRETCH_SCALE
	vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	print_layer.add_child(vignette)


func _build_ui() -> void:
	_ui = CanvasLayer.new()
	_ui.layer = 20
	_ui.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_ui)

	_hud = PalimGameHud.new()
	_hud.accent = style.get("accent", Color(0.85, 1.0, 0.4))
	add_child(_hud)
	_hud.axis_changed.connect(func(value: float) -> void: hero.touch_axis = value)
	_hud.jump_changed.connect(func(held: bool) -> void:
		if hero == null:
			return
		hero.jump_held = held
		if held:
			hero.want_jump = true)
	_hud.roll_changed.connect(func(held: bool) -> void:
		if hero == null:
			return
		hero.roll_held = held
		if held:
			hero.want_roll = true)
	_hud.interact_pressed.connect(_on_interact)
	_hud.pause_pressed.connect(_toggle_pause)
	_hud.set_rings(0)
	_hud.set_gates(0, gates.size())
	_hud.set_trials(0, trials.size())


func _show_intro() -> void:
	_intro = Control.new()
	_intro.set_anchors_preset(Control.PRESET_FULL_RECT)
	_intro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_intro.theme = PalimKit.theme()
	_ui.add_child(_intro)
	var accent: Color = style.get("accent", PalimKit.LIME)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 40)
	margin.add_theme_constant_override("margin_top", 78)
	margin.add_theme_constant_override("margin_right", 40)
	margin.add_theme_constant_override("margin_bottom", 40)
	_intro.add_child(margin)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(560, 0)
	card.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	card.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	card.add_theme_stylebox_override("panel", PalimKit.glass_box(accent, 14, 18))
	margin.add_child(card)

	var box := PalimKit.stack(6)
	card.add_child(box)
	var row := PalimKit.row(8)
	row.add_child(PalimKit.chip(str(data.get("place", "")).to_upper(), accent, PalimKit.INK))
	row.add_child(PalimKit.eyebrow("ROUTE %d" % int(data.get("number", 1)), PalimKit.MUTED))
	box.add_child(row)
	box.add_child(PalimKit.display(str(data.get("title", "")), 34))
	box.add_child(PalimKit.txt(str(data.get("tagline", "")), 14, PalimKit.PAPER, 520))
	var topic: Dictionary = Content.topic(_active_topic())
	if not topic.is_empty():
		box.add_child(PalimKit.txt("WAEC \u00b7 %s" % str(topic.get("title", "")), 12, accent, 520))

	var tween := create_tween()
	tween.tween_interval(2.8)
	tween.tween_property(_intro, "modulate:a", 0.0, 0.7)
	tween.tween_callback(func() -> void:
		if _intro != null:
			_intro.queue_free()
			_intro = null)


# --------------------------------------------------------------------------
# Run
# --------------------------------------------------------------------------

func _process(delta: float) -> void:
	if running and not get_tree().paused:
		elapsed += delta
		if _hud != null:
			_hud.set_time(elapsed)
	_update_camera(delta)
	_update_backdrop()
	_update_prompt()
	_check_guides()
	if hero != null and not _finished:
		if hero.global_position.y > _height + 420.0:
			_respawn("The creek took you back")


func _update_camera(delta: float) -> void:
	if camera == null or hero == null:
		return
	var look: float = clampf(hero.velocity.x * 0.30, -200.0, 260.0)
	var desired := Vector2(hero.global_position.x + look, hero.global_position.y - 118.0)
	desired.y = clampf(desired.y, 240.0, _ground_y - 96.0)
	# Fast horizontal follow for speed, slow vertical follow so a jump breathes.
	_cam.x = lerpf(_cam.x, desired.x, 1.0 - exp(-9.0 * delta))
	_cam.y = lerpf(_cam.y, desired.y, 1.0 - exp(-3.4 * delta))
	var target: Vector2 = _cam
	_shake = maxf(_shake - delta * 3.4, 0.0)
	if _shake > 0.0:
		target += Vector2(sin(elapsed * 74.0) * _shake * 14.0, cos(elapsed * 61.0) * _shake * 9.0)
	camera.global_position = target
	var speed: float = absf(hero.velocity.x)
	var zoom: float = 0.90 if speed < 640.0 else lerpf(0.90, 0.82, clampf((speed - 640.0) / 300.0, 0.0, 1.0))
	camera.zoom = camera.zoom.lerp(Vector2(zoom, zoom), 2.4 * delta)


func _update_backdrop() -> void:
	if camera == null:
		return
	var center: Vector2 = camera.get_screen_center_position()
	for layer in _backdrop:
		var holder: Node2D = layer["holder"]
		var height: float = float(layer["height"])
		holder.global_position = Vector2(
			center.x * (1.0 - float(layer["factor"])),
			_ground_y - float(layer["lift"]) - height)


func _update_prompt() -> void:
	var found: PalimActors.KnowledgeGate = null
	for gate in gates:
		var candidate: PalimActors.KnowledgeGate = gate
		if candidate.near and not candidate.solved:
			found = candidate
			break
	_active_gate = found
	if _hud == null:
		return
	if found != null:
		_hud.set_prompt("%s \u00b7 read the terminal" % found.label, true)
	else:
		_hud.set_prompt("", false)


func _active_topic() -> String:
	if not requested_topic.is_empty() and PalimLevels.subject_of(requested_topic) == str(data.get("subject", "")):
		return requested_topic
	return str(data.get("topic", ""))


func _gate_topic(spec: Dictionary, index: int) -> String:
	var topic: String = _active_topic()
	if PalimLevels.subject_of(topic) == str(data.get("subject", "")) and not topic.is_empty():
		return topic
	return str(spec.get("topic", ""))


func _on_interact() -> void:
	if _active_gate == null or _finished or _panel != null:
		return
	var gate: PalimActors.KnowledgeGate = _active_gate
	_panel = PalimChallengePanel.new()
	_panel.topic_id = gate.topic_id
	_panel.quiz_index = int(gate.get_meta("quiz_index", 0))
	_panel.gate_label = gate.label
	_panel.accent = style.get("accent", PalimKit.LIME)
	_panel.answered.connect(_on_gate_answered.bind(gate))
	_panel.closed.connect(_on_panel_closed)
	_ui.add_child(_panel)
	hero.frozen = true
	get_tree().paused = true
	_hud.set_prompt("", false)


func _on_panel_closed() -> void:
	# Leaving a terminal without answering must never leave the run paused.
	_panel = null
	if hero != null:
		hero.frozen = false
	get_tree().paused = false


func _on_gate_answered(correct: bool, earned: int, gate: PalimActors.KnowledgeGate) -> void:
	_panel = null
	hero.frozen = false
	get_tree().paused = false
	gates_answered += 1
	if correct:
		gates_correct += 1
		marks += earned
		gate.open()
		_hud.toast("Gate open \u00b7 +%d XP" % (12 + earned * 8))
		var gained: Dictionary = Progress.record_gate(gate.topic_id, 1, 1, earned)
		if _hud != null and int(gained.get("mastery", 0)) > 0:
			_hud.toast("Mastery %d%% \u00b7 gate open" % int(gained.get("mastery", 0)))
	else:
		_hud.toast("The gate holds \u00b7 read the note and try again")
		Progress.record_gate(gate.topic_id, 0, 1, 0)
		_flash_reaction(gate.topic_id)
	_hud.set_gates(gates_correct, gates.size())


## A failed gate gets a reaction, not a scolding: the joke lands, then the card
## says exactly which idea the question was testing, and the run continues.
func _flash_reaction(topic_id: String) -> void:
	if _overlay != null or _lesson_card != null:
		return
	var topic: Dictionary = Content.topic(topic_id)
	var ideas: Array = topic.get("key_ideas", [])
	var hint: String = str(ideas[0]) if not ideas.is_empty() else "Read the field note again before you answer."
	var holder := Control.new()
	holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.theme = PalimKit.theme()
	_ui.add_child(holder)
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 300)
	margin.add_theme_constant_override("margin_right", 300)
	margin.add_theme_constant_override("margin_bottom", 26)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(margin)
	var bottom := VBoxContainer.new()
	bottom.alignment = BoxContainer.ALIGNMENT_END
	margin.add_child(bottom)
	var card := PalimKit.glass(PalimKit.MANGO, 14)
	bottom.add_child(card)
	var row := PalimKit.row(12)
	var sticker := TextureRect.new()
	sticker.texture = load("res://assets/palim/art/shatter.png")
	sticker.custom_minimum_size = Vector2(62, 62)
	sticker.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sticker.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	row.add_child(sticker)
	var col := PalimKit.stack(2)
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_child(PalimKit.txt("LA SHATTER \U0001F62D", 15, PalimKit.MANGO, 800))
	col.add_child(PalimKit.txt("That one no land. " + hint, 11, PalimKit.PAPER, 500))
	row.add_child(col)
	card.add_child(row)
	holder.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(holder, "modulate:a", 1.0, 0.18)
	tween.tween_interval(4.2)
	tween.tween_property(holder, "modulate:a", 0.0, 0.4)
	tween.tween_callback(holder.queue_free)


func _on_gate_prompt(_visible_now: bool, _gate: PalimActors.KnowledgeGate) -> void:
	pass


func _on_trial_solved(kind: String, earned: int) -> void:
	trials_solved += 1
	marks += earned
	_trial_log[kind] = int(_trial_log.get(kind, 0)) + 1
	var topic: String = _active_topic()
	var gained: Dictionary = Progress.record_gate(topic, 1, 1, earned)
	_hud.set_trials(trials_solved, trials.size())
	_hud.toast("%s solved \u00b7 mastery %d%%" % [kind.to_lower(), int(gained.get("mastery", 0))])
	_shake = 0.25


func _on_ring(value: int) -> void:
	rings += value
	hero.rings += value
	if _hud != null:
		_hud.set_rings(rings)


func _on_scattered(at: Vector2, count: int) -> void:
	_lost_rings = true
	_shake = 0.5
	var props := get_node_or_null("Props")
	if props == null:
		return
	for i in mini(count, 16):
		var ring := PalimActors.DroppedRing.new()
		ring.position = at
		var angle: float = TAU * float(i) / float(maxi(mini(count, 16), 1))
		ring.launch(Vector2(cos(angle) * 240.0, -380.0 - sin(angle) * 120.0))
		ring.taken.connect(_on_ring.bind(1))
		props.add_child(ring)


func _on_shard(value: int) -> void:
	shards += value
	if _hud != null:
		_hud.set_shards(shards)


func _on_checkpoint(_node: Node) -> void:
	var checkpoint := _node as PalimActors.Checkpoint
	if checkpoint == null:
		return
	checkpoint_point = checkpoint.global_position + Vector2(0, -6)
	_hud.toast("Checkpoint saved")
	PalimSfx.play(self, "gem", -10.0)


func _on_landed(impact: float) -> void:
	if impact > 820.0:
		_shake = 0.4
		PalimSfx.play(self, "bump", -12.0)


func _on_hurt() -> void:
	_shake = 0.7
	PalimSfx.play(self, "hurt", -4.0)
	if _lost_rings:
		_lost_rings = false
		_hud.toast("Ring guard gone \u00b7 catch them")
		return
	_respawn("Back on the route")


func _respawn(message: String = "Back on the route") -> void:
	retries += 1
	hero.respawn(checkpoint_point)
	_cam = checkpoint_point + Vector2(0, -118)
	hero.rings = 0
	rings = 0
	_hud.set_rings(rings)
	_hud.toast(message)
	camera.global_position = _cam


func _on_goal() -> void:
	if _finished:
		return
	_finished = true
	running = false
	hero.frozen = true
	var par: int = int(data.get("par_seconds", 180))
	var summary: Dictionary = {
		"level_id": str(data.get("id", "")),
		"level": str(data.get("title", "")),
		"topic": _active_topic(),
		"place": str(data.get("place", "")),
		"district": str(data.get("district", "")),
		"seconds": elapsed,
		"rings": rings,
		"coins": rings,
		"shards": shards,
		"gates": gates_correct,
		"gate_total": gates.size(),
		"trials": trials_solved,
		"trial_total": trials.size(),
		"marks": marks,
		"retries": retries,
		"under_par": elapsed <= float(par),
	}
	var record_id: String = requested_stage if not requested_stage.is_empty() else str(data.get("id", ""))
	summary["level_id"] = record_id
	var record: Dictionary = Progress.record_level(record_id, summary)
	Progress.set_last_stage(record_id)
	summary["mastery"] = int(record.get("mastery", 0))
	summary["xp"] = int(record.get("xp", 0))
	_show_results(summary)
	run_finished.emit(summary)


func _next_stage(summary: Dictionary) -> Dictionary:
	var stage_id: String = str(summary.get("level_id", ""))
	if not stage_id.begins_with("camp."):
		return {}
	var current := PalimCampaign.stage_of(stage_id)
	if current.is_empty():
		return {}
	var following := PalimCampaign.stage(str(current.get("subject", "")), int(current.get("index", 0)) + 1)
	return following


func _show_results(summary: Dictionary) -> void:
	var accent: Color = style.get("accent", PalimKit.LIME)
	_overlay = Control.new()
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_overlay.theme = PalimKit.theme()
	_ui.add_child(_overlay)

	var dim := ColorRect.new()
	dim.color = Color(0.03, 0.05, 0.08, 0.84)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.add_child(center)

	var card := PalimKit.card(PalimKit.INK_2, 28, 26)
	card.custom_minimum_size = Vector2(820, 0)
	center.add_child(card)
	var box := PalimKit.stack(14)
	card.add_child(box)

	var head := PalimKit.row(12)
	head.add_child(PalimKit.chip("ROUTE CLEAR", accent, PalimKit.INK))
	head.add_child(PalimKit.grow())
	head.add_child(PalimKit.eyebrow(str(summary.get("place", "")).to_upper(), PalimKit.MUTED))
	box.add_child(head)
	box.add_child(PalimKit.display(str(summary.get("level", "Route clear")), 34))

	var stats := PalimKit.row(22)
	stats.add_child(PalimKit.stat("TIME", PalimKit.mmss(int(summary.get("seconds", 0)))))
	stats.add_child(PalimKit.stat("RINGS", str(summary.get("rings", 0))))
	stats.add_child(PalimKit.stat("SHARDS", str(summary.get("shards", 0))))
	stats.add_child(PalimKit.stat("TRIALS", "%d/%d" % [int(summary.get("trials", 0)), int(summary.get("trial_total", 0))]))
	stats.add_child(PalimKit.stat("GATES", "%d/%d" % [int(summary.get("gates", 0)), int(summary.get("gate_total", 0))]))
	stats.add_child(PalimKit.stat("MARKS", str(summary.get("marks", 0))))
	box.add_child(stats)

	var mastery := PalimKit.card(PalimKit.INK_3, 16, 18)
	var mastery_box := PalimKit.stack(8)
	mastery_box.add_child(PalimKit.eyebrow("LEARNING RECORDED", accent))
	mastery_box.add_child(PalimKit.txt(
		"%s mastery is now %d%%. +%d XP. Saved to this learner's profile." % [
			str(Content.topic(str(summary.get("topic", ""))).get("title", "Topic")),
			int(summary.get("mastery", 0)),
			int(summary.get("xp", 0)),
		], 15, PalimKit.PAPER, 470))
	mastery_box.add_child(PalimKit.meter(float(summary.get("mastery", 0)), accent, 10))
	mastery.add_child(mastery_box)
	box.add_child(mastery)

	var reaction := PalimGameUI.panel(Color(0, 0, 0, 0), Color(accent.r, accent.g, accent.b, 0.4), 10, 16)
	var rrow := PalimKit.row(12)
	var sticker := TextureRect.new()
	sticker.texture = load("res://assets/palim/art/peace.png")
	sticker.custom_minimum_size = Vector2(84, 84)
	sticker.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sticker.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rrow.add_child(sticker)
	var rcol := PalimKit.stack(1)
	rcol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rcol.add_child(PalimKit.txt("LA PEACE ✌", 18, accent, 800))
	rcol.add_child(PalimKit.txt("You carried it. Nothing learned disappears.", 11, PalimKit.MUTED, 550))
	rrow.add_child(rcol)
	reaction.add_child(rrow)
	box.add_child(reaction)

	var buttons := PalimKit.row(12)
	var next_stage := _next_stage(summary)
	if not next_stage.is_empty():
		var go := PalimKit.button("Next stage \u00b7 %s" % str(next_stage.get("place", "")), "primary")
		go.pressed.connect(func() -> void:
			PalimGameLevel.requested_level = str(data.get("id", ""))
			PalimGameLevel.requested_topic = str(next_stage.get("topic", ""))
			PalimGameLevel.requested_stage = str(next_stage.get("id", ""))
			get_tree().paused = false
			get_tree().reload_current_scene())
		buttons.add_child(go)
	var next: Dictionary = PalimLevels.next_level(str(summary.get("level_id", "")))
	if not next.is_empty() and next_stage.is_empty():
		var go := PalimKit.button("Next district \u00b7 %s" % str(next.get("place", "")), "primary")
		go.pressed.connect(func() -> void:
			PalimGameLevel.requested_level = str(next.get("id", ""))
			PalimGameLevel.requested_topic = ""
			get_tree().paused = false
			get_tree().reload_current_scene())
		buttons.add_child(go)
	var again := PalimKit.small_button("Run it again", "quiet")
	again.pressed.connect(func() -> void:
		get_tree().paused = false
		get_tree().reload_current_scene())
	buttons.add_child(again)
	var world := PalimKit.small_button("World map", "quiet")
	world.pressed.connect(func() -> void:
		get_tree().paused = false
		Hub.open_subject = str(data.get("subject", ""))
		get_tree().change_scene_to_file("res://scenes/game/hub.tscn"))
	buttons.add_child(world)
	var hub := PalimKit.small_button("Hub", "quiet")
	hub.pressed.connect(func() -> void:
		get_tree().paused = false
		Hub.open_subject = ""
		get_tree().change_scene_to_file("res://scenes/game/hub.tscn"))
	buttons.add_child(hub)
	box.add_child(buttons)


# --------------------------------------------------------------------------
# Pause, resume, system back
# --------------------------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if _lesson_card != null:
		if event.is_action_pressed("interact") or event.is_action_pressed("jump") or event.is_action_pressed("pause"):
			if not event.is_action_pressed("pause"):
				_advance_lesson()
				get_viewport().set_input_as_handled()
				return
		return
	if event.is_action_pressed("pause"):
		_toggle_pause()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("interact"):
		_on_interact()
		get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	# Android: leaving the app or pressing system back must pause the run, not
	# throw it away, and coming back must not leave the game running in a menu.
	match what:
		NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_GO_BACK_REQUEST:
			if running and not _finished and _overlay == null and _panel == null and is_inside_tree():
				_toggle_pause()
		NOTIFICATION_APPLICATION_PAUSED:
			if running and not _finished and _overlay == null and _panel == null and is_inside_tree():
				_toggle_pause()
		NOTIFICATION_APPLICATION_FOCUS_IN, NOTIFICATION_APPLICATION_RESUMED:
			if hero != null and not hero.frozen:
				get_tree().paused = false


func _toggle_pause() -> void:
	if _finished or _panel != null:
		return
	if _overlay != null:
		return
	get_tree().paused = true
	hero.frozen = true
	_overlay = Control.new()
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_overlay.theme = PalimKit.theme()
	_ui.add_child(_overlay)
	var accent: Color = style.get("accent", PalimKit.LIME)

	var dim := ColorRect.new()
	dim.color = Color(0.03, 0.05, 0.08, 0.80)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.add_child(center)
	var card := PalimKit.card(PalimKit.INK_2, 26, 24)
	center.add_child(card)
	var box := PalimKit.stack(12)
	card.add_child(box)
	box.add_child(PalimKit.eyebrow("PAUSED", accent))
	box.add_child(PalimKit.display(str(data.get("title", "")), 30))
	box.add_child(PalimKit.txt("Rings %d \u00b7 shards %d \u00b7 gates %d of %d \u00b7 trials %d of %d" % [
		rings, shards, gates_correct, gates.size(), trials_solved, trials.size()], 14, PalimKit.MUTED, 460))
	var topic: Dictionary = Content.topic(_active_topic())
	if not topic.is_empty():
		box.add_child(PalimKit.txt("%s \u00b7 %s" % [str(topic.get("title", "")),
			str(topic.get("formula", ""))], 13, accent, 460))

	var resume := PalimKit.button("Back to the route", "primary")
	resume.pressed.connect(_close_pause)
	box.add_child(resume)
	var restart := PalimKit.small_button("Restart the route", "quiet")
	restart.pressed.connect(func() -> void:
		get_tree().paused = false
		get_tree().reload_current_scene())
	box.add_child(restart)
	var quit := PalimKit.small_button("Quit to title", "quiet")
	quit.pressed.connect(func() -> void:
		get_tree().paused = false
		get_tree().change_scene_to_file("res://scenes/game/title.tscn"))
	box.add_child(quit)


func _close_pause() -> void:
	if _overlay != null:
		_overlay.queue_free()
		_overlay = null
	get_tree().paused = false
	if hero != null:
		hero.frozen = false
