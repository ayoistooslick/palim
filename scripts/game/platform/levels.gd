class_name PalimLevels
extends RefCounted
## The levels of PALIM, authored as tile maps. Each segment is sixteen rows of a
## side-scrolling route; segments are stitched left to right. The legend is the
## whole level editor:
##
##   g  ground surface (everything below is filled solid)   #  solid block
##   W  brick wall (solid)           a  shallow ramp, upper half     b  shallow ramp, lower half
##   /  steep ramp down              =  wooden platform you can jump through
##   P  player spawn                 F  finish flag
##   1  knowledge gate A             2  knowledge gate B
##   K  checkpoint                   S  spring
##   c  coin                         *  knowledge shard (worth more)
##   E  walker enemy                 B  flying enemy
##   ^  spikes                       M  moving platform
##   n  sign

const HEIGHT: int = 16

const SEGMENTS: Array = [
	# 1 — the market opens. A sign, coins, a first platform overhead.
	[
		"                          ",
		"                          ",
		"                          ",
		"                          ",
		"                          ",
		"                          ",
		"                          ",
		"                          ",
		"               c c c      ",
		"            =========     ",
		"                          ",
		"                          ",
		"  P     n          c   c  ",
		"gggggggggggggggggggggggggg",
		"                          ",
		"                          ",
	],
	# 2 — the first gap, and a high line for anyone who trusts their jump.
	[
		"                          ",
		"                          ",
		"                          ",
		"                          ",
		"                          ",
		"                          ",
		"                          ",
		"        c c               ",
		"       =====              ",
		"                          ",
		"                    c c   ",
		"                   =====  ",
		"                          ",
		"ggggggggg   ggggggggggggg ",
		"                          ",
		"                          ",
	],
	# 3 — the street drops away. Momentum carries you down the ramp.
	[
		"                          ",
		"                          ",
		"                          ",
		"                          ",
		"                          ",
		"                          ",
		"                          ",
		"                          ",
		"                          ",
		"                          ",
		"                          ",
		"              c c         ",
		"ggggggggggggab       E    ",
		"gggggggggggggggggggggggggg",
		"                          ",
		"                          ",
	],
	# 4 — spike run: take the ground and jump, or climb for the shards.
	[
		"                          ",
		"                          ",
		"                          ",
		"                          ",
		"            c c c         ",
		"           =======        ",
		"                          ",
		"                          ",
		"     c c                  ",
		"    =====                 ",
		"                          ",
		"                          ",
		"     ^^^            c c   ",
		"gggggggggggggggggggggggggg",
		"                          ",
		"                          ",
	],
	# 5 — a checkpoint, a walker, and the first tally gate.
	[
		"                          ",
		"                          ",
		"                          ",
		"                          ",
		"                          ",
		"                          ",
		"           WWW            ",
		"           WWW            ",
		"           WWW            ",
		"           WWW            ",
		"    K       1       E     ",
		"            1             ",
		"gggggggggggggggggggggggggg",
		"                          ",
		"                          ",
	],
	# 6 — spring line up to the shards, the harvest gate, then the flag.
	[
		"                          ",
		"                          ",
		"                          ",
		"                          ",
		"                          ",
		"      * * *               ",
		"     =======              ",
		"             WWW          ",
		"             WWW          ",
		"             WWW          ",
		"             WWW          ",
		"    S         2      F    ",
		"              2           ",
		"gggggggggggggggggggggggggg",
		"                          ",
		"                          ",
	],
]

const RIDGE_SEGMENTS: Array = [
	[
		"                          ",
		"                          ",
		"                          ",
		"                          ",
		"                          ",
		"                          ",
		"                          ",
		"                          ",
		"                          ",
		"                 c c      ",
		"                =====     ",
		"  P      n   c            ",
		"gggggggggggggggggggggggggg",
		"                          ",
		"                          ",
		"                          ",
	],
	[
		"                          ",
		"                          ",
		"                          ",
		"                          ",
		"                          ",
		"                          ",
		"            c c           ",
		"           ====           ",
		"                          ",
		"                          ",
		"                          ",
		"             M            ",
		"                          ",
		"gggggggggggg    gggggggggg",
		"                          ",
		"                          ",
	],
	[
		"                          ",
		"                          ",
		"                          ",
		"                          ",
		"                          ",
		"        * *               ",
		"       =====              ",
		"                          ",
		"                          ",
		"                  c c     ",
		"                 ====     ",
		"                          ",
		"    S        ^^^          ",
		"gggggggggggggggggggggggggg",
		"                          ",
		"                          ",
	],
	[
		"                          ",
		"                          ",
		"                          ",
		"                          ",
		"                          ",
		"                          ",
		"                          ",
		"                          ",
		"        WWW    WWW        ",
		"        WWW    WWW        ",
		"        WWW    WWW        ",
		"  K      1     2          ",
		"         1     2     F    ",
		"gggggggggggggggggggggggggg",
		"                          ",
		"                          ",
	],
]

const LEVELS: Array = [
	{
		"id": "level_01_market",
		"number": 1,
		"title": "The Board That Lied",
		"place": "Ọjà-Ìlé",
		"district": "mathematics",
		"palette": "grass",
		"topic": "math.number_bases",
		"gates": [
			{"topic": "math.number_bases", "quiz": 0, "label": "Tally Gate"},
			{"topic": "math.number_bases", "quiz": 1, "label": "Harvest Gate"},
		],
		"par_seconds": 150,
	},
	{
		"id": "level_02_ridge",
		"number": 2,
		"title": "The Fan That Would Not Fit",
		"place": "Ìnà Ridge",
		"district": "physics",
		"palette": "stone",
		"segments": "ridge",
		"topic": "phys.measurement",
		"gates": [
			{"topic": "phys.measurement", "quiz": 0, "label": "Calibration Gate"},
			{"topic": "phys.measurement", "quiz": 1, "label": "Mast Gate"},
		],
		"par_seconds": 165,
	},
]


static func catalog() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for raw in LEVELS:
		out.append(raw)
	return out


static func for_topic(topic: String) -> Dictionary:
	## The level an episode about this topic should launch.
	for level in LEVELS:
		if str(level.get("topic", "")) == topic:
			return level
	return LEVELS[0]


static func get_level(level_id: String) -> Dictionary:
	for raw in LEVELS:
		if str(raw.get("id", "")) == level_id:
			return raw
	return {}


static func level_number(number: int) -> Dictionary:
	for raw in LEVELS:
		if int(raw.get("number", 0)) == number:
			return raw
	return {}


static func next_level(level_id: String) -> Dictionary:
	var current: Dictionary = get_level(level_id)
	for raw in LEVELS:
		if int(raw.get("number", 0)) == int(current.get("number", 0)) + 1:
			return raw
	return {}


## Stitches every segment into one map, left to right. Each segment is padded to
## its own widest row, so a short row never shifts the rest of the level.
static func rows(_segments: String = "") -> Array[String]:
	var source: Array = RIDGE_SEGMENTS if _segments == "ridge" else SEGMENTS
	var map: Array[String] = []
	for y in HEIGHT:
		map.append("")
	for segment in source:
		var width: int = 0
		for row in segment:
			width = maxi(width, str(row).length())
		for y in HEIGHT:
			var text: String = str(segment[y]) if y < segment.size() else ""
			map[y] += text.rpad(width, " ")
	return map


static func columns() -> int:
	var rows_data: Array[String] = rows()
	return 0 if rows_data.is_empty() else rows_data[0].length()
