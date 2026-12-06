class_name PalimAtlas
extends RefCounted
## One place that knows where every pixel of the Kenney "New Platformer Pack"
## (CC0, kenney.nl) lives. The rectangles come from the pack's own TextureAtlas
## XML, converted to data/atlas.json by tools/import_art.py.

const SHEET_DIR: String = "res://assets/kenney/new-platformer/sheets/"
const ATLAS_PATH: String = "res://data/atlas.json"
const HERO_SHEET: String = "res://assets/palim/art/hero_sheet.png"
const HERO_MANIFEST: String = "res://assets/palim/art/hero.json"

static var _atlas: Dictionary = {}
static var _sheets: Dictionary = {}
static var _hero_manifest: Dictionary = {}


static func atlas() -> Dictionary:
	if _atlas.is_empty():
		var file := FileAccess.open(ATLAS_PATH, FileAccess.READ)
		if file == null:
			push_error("PALIM: %s is missing" % ATLAS_PATH)
			return {}
		var parsed: Variant = JSON.parse_string(file.get_as_text())
		file.close()
		if typeof(parsed) == TYPE_DICTIONARY:
			_atlas = parsed as Dictionary
	return _atlas


static func sheet(group: String) -> Texture2D:
	if not _sheets.has(group):
		_sheets[group] = load(SHEET_DIR + "spritesheet-%s-default.png" % group)
	return _sheets[group]


## A district-recoloured copy of the Kenney tile sheet. Falls back to the plain
## sheet if the forge has not run, so the game never fails to load.
static func district_sheet(palette: String) -> Texture2D:
	var key: String = "district:%s" % palette
	if not _sheets.has(key):
		var path: String = "res://assets/palim/sheets/tiles_%s.png" % palette
		if ResourceLoader.exists(path):
			_sheets[key] = load(path)
		else:
			_sheets[key] = sheet("tiles")
	return _sheets[key]


static func hero_manifest() -> Dictionary:
	if _hero_manifest.is_empty():
		var file := FileAccess.open(HERO_MANIFEST, FileAccess.READ)
		if file != null:
			var parsed: Variant = JSON.parse_string(file.get_as_text())
			file.close()
			if typeof(parsed) == TYPE_DICTIONARY:
				_hero_manifest = parsed as Dictionary
	return _hero_manifest


## Frames for the forged hero sheet: the manifest lists frame indices into a
## grid, which become AtlasTexture regions on one texture (one draw call).
static func hero_frames() -> SpriteFrames:
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	var manifest: Dictionary = hero_manifest()
	var sheet_tex: Texture2D = load(HERO_SHEET) if ResourceLoader.exists(HERO_SHEET) else null
	if sheet_tex == null:
		return frames
	var cell: Array = manifest.get("frame_size", [96, 96])
	var cols: int = int(manifest.get("columns", 6))
	var animations: Dictionary = manifest.get("animations", {})
	for key in animations.keys():
		var spec: Dictionary = animations[key]
		var name: String = str(key)
		frames.add_animation(name)
		frames.set_animation_speed(name, float(spec.get("fps", 10.0)))
		frames.set_animation_loop(name, bool(spec.get("loop", true)))
		for raw in spec.get("frames", []):
			var index: int = int(raw)
			var texture := AtlasTexture.new()
			texture.atlas = sheet_tex
			texture.region = Rect2i((index % cols) * int(cell[0]), (index / cols) * int(cell[1]),
				int(cell[0]), int(cell[1]))
			frames.add_frame(name, texture)
	return frames


static func has(group: String, sprite: String) -> bool:
	return atlas().get(group, {}).has(sprite)


static func rect(group: String, sprite: String) -> Rect2i:
	var raw: Array = atlas().get(group, {}).get(sprite, [])
	if raw.size() != 4:
		return Rect2i()
	return Rect2i(int(raw[0]), int(raw[1]), int(raw[2]), int(raw[3]))


static func tex(group: String, sprite: String) -> AtlasTexture:
	var texture := AtlasTexture.new()
	texture.atlas = sheet(group)
	var region := rect(group, sprite)
	if region.size == Vector2i.ZERO:
		push_warning("PALIM: unknown sprite %s/%s" % [group, sprite])
	texture.region = region
	return texture


## Builds SpriteFrames from a compact description:
## [{name = "run", group = "characters", frames = [...], fps = 12.0, loop = true}]
static func sprite_frames(animations: Array) -> SpriteFrames:
	var frames := SpriteFrames.new()
	frames.remove_animation("default")
	for entry in animations:
		var spec: Dictionary = entry
		var key: String = str(spec.get("name", "idle"))
		frames.add_animation(key)
		frames.set_animation_speed(key, float(spec.get("fps", 10.0)))
		frames.set_animation_loop(key, bool(spec.get("loop", true)))
		var group: String = str(spec.get("group", "characters"))
		var list: Array = spec.get("frames", [])
		for sprite in list:
			frames.add_frame(key, tex(group, str(sprite)))
	return frames
