class_name PalimAtlas
extends RefCounted
## One place that knows where every pixel of the Kenney "New Platformer Pack"
## (CC0, kenney.nl) lives. The rectangles come from the pack's own TextureAtlas
## XML, converted to data/atlas.json by tools/import_art.py.

const SHEET_DIR: String = "res://assets/kenney/new-platformer/sheets/"
const ATLAS_PATH: String = "res://data/atlas.json"

static var _atlas: Dictionary = {}
static var _sheets: Dictionary = {}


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
