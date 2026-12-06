class_name PalimGameLevel
extends Node2D
## One playable route. It paints the authored tile map, drops in the actors,
## follows the hero with a look-ahead camera, and owns the run: hearts, the
## checkpoint, the knowledge gates and the finish.

signal run_finished(summary)

const CELL: int = 64
const HERO_GROUP: String = "hero"

## Set before the scene loads. Kept on the class so no extra singleton is needed.
static var requested_level: String = "level_01_market"

var data: Dictionary = {}
var hero: PalimHero
var camera: Camera2D
var terrain: TileMapLayer
var gates: Array = []
var rows: Array[String] = []

var coins: int = 0
var shards: int = 0
var hearts: int = 3
var gates_answered: int = 0
var gates_correct: int = 0
var marks: int = 0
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
var _finished: bool = false
var _width: int = 0
var _height: int = 0


func _ready() -> void:
	_ensure_actions()
	data = PalimLevels.get_level(requested_level)
	if data.is_empty():
		data = PalimLevels.level_number(1)
	rows = PalimLevels.rows(str(data.get("segments", "")))
	_width = rows[0].length() * CELL if not rows.is_empty() else 0
	_height = rows.size() * CELL

	_build_backdrop()
	_build_terrain()
	_build_actors()
	_build_camera()
	_build_ui()
	running = true
	if _hud != null:
		_hud.toast("%s \u00b7 %s" % [str(data.get("place", "")), str(data.get("title", ""))])


## Keyboard and gamepad defaults, defined here so the project file stays free of
## hand-written InputMap blobs. The touch pad merges into the same fields.
func _ensure_actions() -> void:
	_action("move_left", [KEY_A, KEY_LEFT], [JOY_BUTTON_DPAD_LEFT])
	_action("move_right", [KEY_D, KEY_RIGHT], [JOY_BUTTON_DPAD_RIGHT])
	_action("jump", [KEY_SPACE, KEY_Z], [JOY_BUTTON_A])
	_action("roll", [KEY_SHIFT, KEY_X], [JOY_BUTTON_B])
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

func _build_backdrop() -> void:
	var sky_layer := CanvasLayer.new()
	sky_layer.layer = -100
	add_child(sky_layer)
	var gradient := Gradient.new()
	gradient.set_color(0, Color("79c2ea"))
	gradient.set_color(1, Color("d9edff"))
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

	# Baked, seamless strips (tools/bake_backgrounds.py) so nothing bands or seams.
	_backdrop.append(_make_layer("clouds", 0.10, -10.0, 1.0))
	_backdrop.append(_make_layer("hills_far", 0.40, 322.0, 1.0))
	_backdrop.append(_make_layer("hills_near", 0.64, 404.0, 1.0))


func _make_layer(file: String, factor: float, y_offset: float, alpha: float, tint: Color = Color(1, 1, 1)) -> Dictionary:
	var holder := Node2D.new()
	holder.z_index = -90 + _backdrop.size()
	add_child(holder)

	var texture: Texture2D = load("res://assets/palim/bg/%s.png" % file)
	var strip := TextureRect.new()
	strip.texture = texture
	strip.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	strip.stretch_mode = TextureRect.STRETCH_TILE
	strip.size = Vector2(_width * factor + 3600.0, float(texture.get_height()))
	strip.position = Vector2(-1400.0, y_offset)
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	strip.modulate = Color(tint.r, tint.g, tint.b, alpha)
	holder.add_child(strip)
	return {"node": holder, "factor": factor}


func _build_terrain() -> void:
	var palette: String = str(data.get("palette", "grass"))
	for y in rows.size():
		var line: String = rows[y]
		for x in line.length():
			var ch: String = line[x]
			match ch:
				"g":
					for yy in range(y, rows.size()):
						_solid[Vector2i(x, yy)] = true
				"#":
					_solid[Vector2i(x, y)] = true
				"W":
					_solid[Vector2i(x, y)] = true
					_walls[Vector2i(x, y)] = true
				"a", "b", "/":
					_slopes[Vector2i(x, y)] = ch
					for yy in range(y, rows.size()):
						_solid[Vector2i(x, yy)] = true
				"=":
					_planks[Vector2i(x, y)] = true
				_:
					if ch != " ":
						_spawns.append({"kind": ch, "cell": Vector2i(x, y)})

	terrain = TileMapLayer.new()
	terrain.name = "Terrain"
	terrain.tile_set = PalimTiles.build(palette)
	add_child(terrain)

	for cell in _solid.keys():
		_paint_solid(cell as Vector2i, palette)
	for cell in _walls.keys():
		terrain.set_cell(cell as Vector2i, PalimTiles.SOURCE_ID, PalimTiles.coords("bricks_brown"))
	var ledge: Array = PalimTiles.ledge(palette)
	for cell in _planks.keys():
		terrain.set_cell(cell as Vector2i, PalimTiles.SOURCE_ID, ledge[0], ledge[1])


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

	for spawn in _spawns:
		var entry: Dictionary = spawn
		var cell: Vector2i = entry.cell
		var kind: String = str(entry.kind)
		var center := Vector2(cell.x * CELL + CELL * 0.5, cell.y * CELL + CELL * 0.5)
		var feet := Vector2(center.x, cell.y * CELL + CELL)

		match kind:
			"P":
				spawn_point = feet
				checkpoint_point = feet
			"c":
				var coin := PalimActors.Coin.new()
				coin.position = center
				coin.taken.connect(_on_coin)
				props.add_child(coin)
			"*":
				var shard := PalimActors.Shard.new()
				shard.position = center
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
			"K":
				var checkpoint := PalimActors.Checkpoint.new()
				checkpoint.position = feet
				checkpoint.activated.connect(_on_checkpoint.bind(checkpoint))
				props.add_child(checkpoint)
			"E":
				var walker := PalimActors.Walker.new()
				walker.position = feet
				props.add_child(walker)
			"B":
				var flyer := PalimActors.Flyer.new()
				flyer.position = center
				props.add_child(flyer)
			"M":
				var mover := PalimActors.MovingPlatform.new()
				mover.position = center
				props.add_child(mover)
			"n":
				var sign := PalimActors.Sign.new()
				sign.position = feet
				props.add_child(sign)
			"F":
				var goal := PalimActors.Goal.new()
				goal.position = feet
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
				if index < gates_data.size():
					var spec: Dictionary = gates_data[index]
					gate.topic_id = str(spec.get("topic", ""))
					gate.label = str(spec.get("label", "Gate"))
					gate.set_meta("quiz_index", int(spec.get("quiz", 0)))
				gate.prompt_changed.connect(_on_gate_prompt.bind(gate))
				props.add_child(gate)
				gates.append(gate)

	_decorate()

	hero = PalimHero.new()
	hero.name = "Hero"
	hero.position = spawn_point
	hero.add_to_group(HERO_GROUP)
	hero.z_index = 2
	hero.landed.connect(_on_landed)
	hero.was_hurt.connect(_on_hurt)
	add_child(hero)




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
	var shrubs: Array[String] = ["bush", "grass", "grass", "grass", "mushroom_red", "mushroom_brown", "rock", "cactus", "fence"]
	var decorated: int = 0
	for cell in _solid.keys():
		var spot: Vector2i = cell
		if _solid.has(spot + Vector2i.UP) or occupied.has(spot) or occupied.has(spot + Vector2i.UP):
			continue
		if _slopes.has(spot):
			continue
		var roll: int = absi(int(sin(float(spot.x) * 12.9898 + float(spot.y) * 78.233) * 43758.5453))
		if roll % 100 > 30:
			continue
		var name: String = shrubs[roll % shrubs.size()]
		var art := PalimActors.sprite("tiles", name, 64.0)
		art.position = Vector2(float(spot.x) * CELL + CELL * 0.5, float(spot.y) * CELL + CELL - 28.0)
		layer.add_child(art)
		decorated += 1
	if OS.is_debug_build():
		print("PALIM decor: %d pieces on %d surface cells" % [decorated, _solid.size()])



func _build_camera() -> void:
	camera = Camera2D.new()
	camera.name = "Camera"
	camera.zoom = Vector2(0.9, 0.9)
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 7.0
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = _width
	camera.limit_bottom = _height
	camera.global_position = spawn_point + Vector2(0, -140)
	add_child(camera)
	camera.make_current()


func _build_ui() -> void:
	_ui = CanvasLayer.new()
	_ui.layer = 20
	_ui.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_ui)

	_hud = PalimGameHud.new()
	add_child(_hud)
	_hud.axis_changed.connect(func(value: float) -> void: hero.touch_axis = value)
	_hud.jump_changed.connect(func(held: bool) -> void:
		if hero == null:
			return
		hero.jump_held = held
		if held:
			hero.want_jump = true)
	_hud.roll_pressed.connect(func() -> void:
		if hero != null:
			hero.want_roll = true)
	_hud.interact_pressed.connect(_on_interact)
	_hud.pause_pressed.connect(_toggle_pause)
	_hud.set_hearts(hearts)
	_hud.set_gates(0, gates.size())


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
	if hero != null and not _finished:
		if hero.global_position.y > _height + 320.0:
			_respawn()


func _update_camera(delta: float) -> void:
	if camera == null or hero == null:
		return
	var look: float = clampf(hero.velocity.x * 0.28, -190.0, 240.0)
	var target := Vector2(hero.global_position.x + look, hero.global_position.y - 150.0)
	_shake = maxf(_shake - delta * 3.2, 0.0)
	if _shake > 0.0:
		target += Vector2(sin(elapsed * 74.0) * _shake * 12.0, cos(elapsed * 61.0) * _shake * 8.0)
	camera.global_position = target


func _update_backdrop() -> void:
	if camera == null:
		return
	var center: Vector2 = camera.get_screen_center_position()
	var view_height: float = 720.0 / camera.zoom.y
	var top: float = center.y - view_height * 0.5
	for layer in _backdrop:
		var holder: Node2D = layer["node"]
		holder.global_position = Vector2(center.x * (1.0 - float(layer["factor"])), top)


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


func _on_interact() -> void:
	if _active_gate == null or _finished or _panel != null:
		return
	var gate: PalimActors.KnowledgeGate = _active_gate
	_panel = PalimChallengePanel.new()
	_panel.topic_id = gate.topic_id
	_panel.quiz_index = int(gate.get_meta("quiz_index", 0))
	_panel.gate_label = gate.label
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
		_hud.toast("Gate holds \u00b7 read the note and try again")
		Progress.record_gate(gate.topic_id, 0, 1, 0)
	_hud.set_gates(gates_correct, gates.size())


func _on_gate_prompt(_visible_now: bool, _gate: PalimActors.KnowledgeGate) -> void:
	pass


func _on_coin(value: int) -> void:
	coins += value
	if _hud != null:
		_hud.set_coins(coins)


func _on_shard(value: int) -> void:
	shards += value
	if _hud != null:
		_hud.set_shards(shards)


func _on_checkpoint(_node: Node) -> void:
	var checkpoint := _node as PalimActors.Checkpoint
	if checkpoint == null:
		return
	checkpoint_point = checkpoint.global_position + Vector2(0, -6)
	hearts = 3
	_hud.set_hearts(hearts)
	_hud.toast("Checkpoint saved")


func _on_landed(impact: float) -> void:
	if impact > 780.0:
		_shake = 0.35
		PalimSfx.play(self, "bump", -12.0)


func _on_hurt() -> void:
	_shake = 0.6
	PalimSfx.play(self, "hurt", -4.0)
	hearts -= 1
	_hud.set_hearts(hearts)
	if hearts <= 0:
		_respawn()


func _respawn() -> void:
	hero.respawn(checkpoint_point)
	hearts = 3
	_hud.set_hearts(hearts)
	_hud.toast("Back on the route")
	camera.global_position = checkpoint_point + Vector2(0, -150)


func _on_goal() -> void:
	if _finished:
		return
	_finished = true
	running = false
	hero.frozen = true
	var par: int = int(data.get("par_seconds", 150))
	var summary: Dictionary = {
		"level_id": str(data.get("id", "")),
		"level": str(data.get("title", "")),
		"topic": str(data.get("topic", "")),
		"place": str(data.get("place", "")),
		"seconds": elapsed,
		"coins": coins,
		"shards": shards,
		"gates": gates_correct,
		"gate_total": gates.size(),
		"marks": marks,
		"under_par": elapsed <= float(par),
	}
	var record: Dictionary = Progress.record_level(str(data.get("id", "")), summary)
	summary["mastery"] = int(record.get("mastery", 0))
	summary["xp"] = int(record.get("xp", 0))
	_show_results(summary)
	run_finished.emit(summary)


func _show_results(summary: Dictionary) -> void:
	_overlay = Control.new()
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_overlay.theme = PalimKit.theme()
	_ui.add_child(_overlay)

	var dim := ColorRect.new()
	dim.color = Color(0.03, 0.05, 0.08, 0.82)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.add_child(center)

	var card := PalimKit.card(PalimKit.INK_2, 28, 26)
	card.custom_minimum_size = Vector2(760, 0)
	center.add_child(card)
	var box := PalimKit.stack(14)
	card.add_child(box)

	var head := PalimKit.row(12)
	head.add_child(PalimKit.chip("ROUTE CLEAR", PalimKit.LIME, PalimKit.INK))
	head.add_child(PalimKit.grow())
	head.add_child(PalimKit.eyebrow(str(summary.get("place", "")).to_upper(), PalimKit.MUTED))
	box.add_child(head)
	box.add_child(PalimKit.display(str(summary.get("level", "Level complete")), 34))

	var stats := PalimKit.row(22)
	stats.add_child(PalimKit.stat("TIME", PalimKit.mmss(int(summary.get("seconds", 0)))))
	stats.add_child(PalimKit.stat("COINS", str(summary.get("coins", 0))))
	stats.add_child(PalimKit.stat("SHARDS", str(summary.get("shards", 0))))
	stats.add_child(PalimKit.stat("GATES", "%d/%d" % [int(summary.get("gates", 0)), int(summary.get("gate_total", 0))]))
	stats.add_child(PalimKit.stat("WAEC MARKS", str(summary.get("marks", 0))))
	box.add_child(stats)

	var mastery := PalimKit.card(PalimKit.INK_3, 16, 18)
	var mastery_box := PalimKit.stack(8)
	mastery_box.add_child(PalimKit.eyebrow("LEARNING RECORDED", PalimKit.LIME))
	mastery_box.add_child(PalimKit.txt(
		"%s mastery is now %d%%. +%d XP. Saved to this learner's profile." % [
			str(Content.topic(str(data.get("topic", ""))).get("title", "Topic")),
			int(summary.get("mastery", 0)),
			int(summary.get("xp", 0)),
		], 15, PalimKit.PAPER, 470))
	mastery_box.add_child(PalimKit.meter(float(summary.get("mastery", 0)), PalimKit.LIME, 10))
	mastery.add_child(mastery_box)
	box.add_child(mastery)

	var buttons := PalimKit.row(12)
	var next: Dictionary = PalimLevels.next_level(str(summary.get("level_id", "")))
	if not next.is_empty():
		var go := PalimKit.button("Next route \u00b7 %s" % str(next.get("place", "")), "primary")
		go.pressed.connect(func() -> void:
			PalimGameLevel.requested_level = str(next.get("id", ""))
			get_tree().paused = false
			get_tree().reload_current_scene())
		buttons.add_child(go)
	var again := PalimKit.small_button("Run it again", "quiet")
	again.pressed.connect(func() -> void:
		get_tree().paused = false
		get_tree().reload_current_scene())
	buttons.add_child(again)
	var hub := PalimKit.small_button("Learning hub", "quiet")
	hub.pressed.connect(func() -> void:
		get_tree().paused = false
		get_tree().change_scene_to_file("res://scenes/main.tscn"))
	buttons.add_child(hub)
	box.add_child(buttons)


# --------------------------------------------------------------------------
# Pause
# --------------------------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		_toggle_pause()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("interact"):
		_on_interact()
		get_viewport().set_input_as_handled()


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

	var dim := ColorRect.new()
	dim.color = Color(0.03, 0.05, 0.08, 0.78)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.add_child(center)
	var card := PalimKit.card(PalimKit.INK_2, 26, 24)
	center.add_child(card)
	var box := PalimKit.stack(12)
	card.add_child(box)
	box.add_child(PalimKit.eyebrow("PAUSED", PalimKit.LIME))
	box.add_child(PalimKit.display(str(data.get("title", "")), 30))
	box.add_child(PalimKit.txt("Gates answered: %d of %d. Coins: %d. Shards: %d." % [gates_correct, gates.size(), coins, shards], 14, PalimKit.MUTED, 460))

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
