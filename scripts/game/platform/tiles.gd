class_name PalimTiles
extends RefCounted
## Builds the platformer TileSet from the Kenney tilesheet, and answers the one
## question a hand-authored level needs: "which 8-way terrain piece is this cell?"

const TILE: int = 64
const SOURCE_ID: int = 0
const SOLID_LAYER: int = 0
const PALETTES: PackedStringArray = ["mathematics", "physics", "chemistry", "biology", "english", "grass", "stone", "sand", "snow", "purple"]
## Which Kenney terrain shape family a district draws with. The recolour pass
## changes the palette; this keeps the atlas lookups on real sprite names.
const BASE_ART: Dictionary = {
	"mathematics": "grass", "physics": "stone", "chemistry": "grass",
	"biology": "grass", "english": "purple",
}

const VARIANTS: PackedStringArray = [
	"block", "block_top", "block_bottom", "block_left", "block_right",
	"block_top_left", "block_top_right", "block_bottom_left", "block_bottom_right",
	"block_center", "vertical_top", "vertical_middle", "vertical_bottom",
	"horizontal_left", "horizontal_middle", "horizontal_right",
	"ramp_short_a", "ramp_short_b", "ramp_long_a", "ramp_long_b", "ramp_long_c",
]

const HALF: float = TILE / 2.0
static var _cache: Dictionary = {}
static var _ledge_alt: Dictionary = {}


static func build(palette: String) -> TileSet:
	var key: String = palette if PALETTES.has(palette) else "grass"
	if _cache.has(key):
		return _cache[key]

	var tileset := TileSet.new()
	tileset.tile_size = Vector2i(TILE, TILE)
	tileset.add_physics_layer()
	tileset.set_physics_layer_collision_layer(SOLID_LAYER, 1)
	tileset.set_physics_layer_collision_mask(SOLID_LAYER, 0)

	var source := TileSetAtlasSource.new()
	source.texture = PalimAtlas.district_sheet(key)
	source.texture_region_size = Vector2i(TILE, TILE)
	tileset.add_source(source, SOURCE_ID)

	# The district sheets keep the Kenney layout, so the atlas lookups below are
	# shared with the untouched pack. Only the palette differs.
	var tile_group: String = str(BASE_ART.get(key, key))

	for suffix in VARIANTS:
		_add(source, "terrain_%s_%s" % [tile_group, suffix], _polygon_for(suffix))

	for brick in ["bricks_brown", "brick_brown", "bricks_grey", "brick_grey"]:
		_add(source, brick, _square())

	# A ledge you can jump through from below: the same grass ledge art, but as an
	# alternative tile with a one-way collision so it never blocks a jump.
	var ledge: Vector2i = coords("terrain_%s_horizontal_middle" % tile_group)
	if source.has_tile(ledge):
		var alt: int = source.create_alternative_tile(ledge)
		var data: TileData = source.get_tile_data(ledge, alt)
		data.set_collision_polygons_count(SOLID_LAYER, 1)
		data.set_collision_polygon_points(SOLID_LAYER, 0, PackedVector2Array([
			Vector2(-HALF, -HALF + 6.0), Vector2(HALF, -HALF + 6.0), Vector2(HALF, -HALF + 22.0), Vector2(-HALF, -HALF + 22.0),
		]))
		data.set_collision_polygon_one_way(SOLID_LAYER, 0, true)
		_ledge_alt[key] = alt

	_cache[key] = tileset
	return tileset


## Atlas coordinates and alternative id of the one-way ledge for a palette.
static func ledge(palette: String) -> Array:
	var base: String = str(BASE_ART.get(palette, "grass"))
	return [coords("terrain_%s_horizontal_middle" % base), int(_ledge_alt.get(palette, 0))]


static func coords(sprite: String) -> Vector2i:
	var region: Rect2i = PalimAtlas.rect("tiles", sprite)
	return Vector2i(region.position.x / TILE, region.position.y / TILE)


## Which terrain piece belongs in a cell, given which neighbours are solid.
static func terrain(palette: String, up: bool, down: bool, left: bool, right: bool) -> String:
	var key: String = str(BASE_ART.get(palette, "grass"))
	var suffix: String = "block_center"
	if up and down and left and right:
		suffix = "block_center"
	elif not up and down and left and right:
		suffix = "block_top"
	elif up and not down and left and right:
		suffix = "block_bottom"
	elif up and down and not left and right:
		suffix = "block_left"
	elif up and down and left and not right:
		suffix = "block_right"
	elif not up and not left:
		suffix = "block_top_left"
	elif not up and not right:
		suffix = "block_top_right"
	elif not down and not left:
		suffix = "block_bottom_left"
	elif not down and not right:
		suffix = "block_bottom_right"
	elif not up and not down and left and right:
		suffix = "vertical_middle"
	elif up and down and not left and not right:
		suffix = "horizontal_middle"
	elif not left and not right:
		suffix = "horizontal_middle"
	elif not up and not down:
		suffix = "vertical_middle"
	else:
		suffix = "block"
	return "terrain_%s_%s" % [key, suffix]


static func _add(source: TileSetAtlasSource, sprite: String, polygon: PackedVector2Array, one_way: bool = false) -> void:
	var tile_coords: Vector2i = coords(sprite)
	if PalimAtlas.rect("tiles", sprite).size == Vector2i.ZERO:
		push_warning("PALIM: missing terrain tile " + sprite)
		return
	if not source.has_tile(tile_coords):
		source.create_tile(tile_coords)
	var data: TileData = source.get_tile_data(tile_coords, 0)
	data.set_collision_polygons_count(SOLID_LAYER, 1)
	data.set_collision_polygon_points(SOLID_LAYER, 0, polygon)
	data.set_collision_polygon_one_way(SOLID_LAYER, 0, one_way)


static func _square() -> PackedVector2Array:
	return PackedVector2Array([
		Vector2(-HALF, -HALF), Vector2(HALF, -HALF), Vector2(HALF, HALF), Vector2(-HALF, HALF),
	])


static func _polygon_for(suffix: String) -> PackedVector2Array:
	match suffix:
		"ramp_short_b":
			# Surface runs from the top-left corner down to the bottom-right.
			return PackedVector2Array([Vector2(-HALF, -HALF), Vector2(HALF, HALF), Vector2(-HALF, HALF)])
		"ramp_long_a":
			return PackedVector2Array([Vector2(-HALF, -HALF), Vector2(HALF, 0.0), Vector2(HALF, HALF), Vector2(-HALF, HALF)])
		"ramp_long_b":
			return PackedVector2Array([Vector2(-HALF, 0.0), Vector2(HALF, HALF), Vector2(-HALF, HALF)])
		_:
			return _square()
