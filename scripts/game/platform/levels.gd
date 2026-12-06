class_name PalimLevels
extends RefCounted
## The five districts, authored as tile maps. A level is a list of 24-wide
## segments stitched left to right; every segment has its own shape, so no two
## districts share a platform layout. The legend is the whole level editor:
##
##   g  ground (everything below is filled solid)     #  solid block
##   W  brick pillar (solid)        a, b, /  ramps    =  ledge you jump through
##   P  player spawn                F  finish flag    K  checkpoint
##   1, 2  knowledge gate (quiz)    S  spring         >  dash pad
##   M  moving platform             m  vertical lift
##   c  ring                        *  knowledge shard
##   E  walker                      B  flyer          ^  spikes
##   ~  breakable brick (roll through it)
##   Q  tally bridge (mathematics)  R  mass on a plate (physics)
##   V  pH match (chemistry)        L  light vine (biology)
##   D  set the word (english)      n  sign
##
## Markers 1, 2, Q, R, V, L and D stand on the ground: their x is the encounter
## and their cell's bottom is the floor. Gatehouses are built from the marker,
## so a level never traps the player behind a hand-placed wall again.

const HEIGHT: int = 18
const WIDTH: int = 24

const MATHEMATICS_SEGMENTS: Array = [
	# 1 — the market opens: a sign, a ring arc, the first ledge.
	[
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"           c c c        ",
		"          =======       ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"  P    n          c     ",
		"gggggggggggggggggggggggg",
		"gggggggggggggggggggggggg",
		"gggggggggggggggggggggggg",
	],
	# 2 — spring line: take the spring and the high line of rings.
	[
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"              *         ",
		"             ===        ",
		"                        ",
		"        c c             ",
		"       =====            ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"  S            c c      ",
		"gggggggggggggggggggggggg",
		"gggggggggggggggggggggggg",
		"gggggggggggggggggggggggg",
	],
	# 3 — the route splits: shards up top, spikes and a walker down low.
	[
		"                        ",
		"                        ",
		"                        ",
		"      *   *             ",
		"     =======            ",
		"                        ",
		"                        ",
		"                c c     ",
		"               =====    ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"         ^^^      E     ",
		"ggggg   gggggggggggggggg",
		"ggggg   gggggggggggggggg",
		"ggggg   gggggggggggggggg",
	],
	# 4 — the tally bridge: a fourteen-tile chasm and three values.
	[
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"    Q                   ",
		"ggggg                   ",
		"ggggg                   ",
		"ggggg                   ",
	],
	# 5 — after the chasm: checkpoint, ferry and two walkers.
	[
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"        c c c           ",
		"       =======          ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"   K    M      E  E     ",
		"gggggggggg  gggggggggggg",
		"gggggggggg  gggggggggggg",
		"gggggggggg  gggggggggggg",
	],
	# 6 — climb: three ledges and a flyer guarding the shard.
	[
		"                        ",
		"                        ",
		"      c c c             ",
		"     ========           ",
		"                        ",
		"                c c     ",
		"               =====    ",
		"                        ",
		"        *               ",
		"       ====             ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"               B        ",
		"gggggggggggggggggggggggg",
		"gggggggggggggggggggggggg",
		"gggggggggggggggggggggggg",
	],
	# 7 — the tally gate. Answer to open the ledger arch.
	[
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"        1               ",
		"gggggggggggggggggggggggg",
		"gggggggggggggggggggggggg",
		"gggggggggggggggggggggggg",
	],
	# 8 — the harvest gate and the finish.
	[
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"     2          F       ",
		"gggggggggggggggggggggggg",
		"gggggggggggggggggggggggg",
		"gggggggggggggggggggggggg",
	],
]

const PHYSICS_SEGMENTS: Array = [
	# 1 — the ridge starts high and steps down toward the rail.
	[
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"          c c           ",
		"         =====          ",
		"                        ",
		"                        ",
		"  P   n                 ",
		"gggggggggggg            ",
		"gggggggggggg            ",
		"gggggggggggg            ",
	],
	# 2 — the drop, and a ledge line that skirts the walker.
	[
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"          c c c         ",
		"         =======        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                       E",
		"            gggggggggggg",
		"            gggggggggggg",
		"            gggggggggggg",
	],
	# 3 — mass on a plate: push the crate onto the plate.
	[
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"   R            E       ",
		"gggggggggggggggggggggggg",
		"gggggggggggggggggggggggg",
		"gggggggggggggggggggggggg",
	],
	# 4 — the lift: a vertical platform up to the calibration line.
	[
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"          c c           ",
		"         =====          ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"      m                 ",
		"                        ",
		"gggggggggg      gggggggg",
		"gggggggggg      gggggggg",
		"gggggggggg      gggggggg",
	],
	# 5 — checkpoint, breakable wall, and the shard behind it.
	[
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"        *               ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"  K        ~   ~        ",
		"gggggggggggggggggggggggg",
		"gggggggggggggggggggggggg",
		"gggggggggggggggggggggggg",
	],
	# 6 — the calibration gate under the mast.
	[
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"        1               ",
		"gggggggggggggggggggggggg",
		"gggggggggggggggggggggggg",
		"gggggggggggggggggggggggg",
	],
	# 7 — the funicular run: dash pad, springs, a pit of spikes.
	[
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"           c c c        ",
		"          =======       ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"  >                    S",
		"ggggggggg     ^^^^  gggg",
		"ggggggggg     ^^^^  gggg",
		"ggggggggg     ^^^^  gggg",
	],
	# 8 — the mast gate, then the ridge line.
	[
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"     2          F       ",
		"gggggggggggggggggggggggg",
		"gggggggggggggggggggggggg",
		"gggggggggggggggggggggggg",
	],
]

const CHEMISTRY_SEGMENTS: Array = [
	# 1 — the works yard: pipes, rings and a first acid trench.
	[
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"          c c           ",
		"         =====          ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"  P  n E                ",
		"gggggggggggg   ggggggggg",
		"gggggggggggg   ggggggggg",
		"gggggggggggg   ggggggggg",
	],
	# 2 — pH match: the vat blocks the way to the dye floor.
	[
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"   V                    ",
		"gggggggggggggggggggggggg",
		"gggggggggggggggggggggggg",
		"gggggggggggggggggggggggg",
	],
	# 3 — the gantry: two moving platforms over the outfall.
	[
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"        c c c           ",
		"       =======          ",
		"                        ",
		"                        ",
		"                        ",
		"     M        M         ",
		"ggggggg            ggggg",
		"ggggggg            ggggg",
		"ggggggg            ggggg",
	],
	# 4 — checkpoint and a breakable boiler wall.
	[
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                  *     ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"  K    ~       B        ",
		"gggggggggggggggggggggggg",
		"gggggggggggggggggggggggg",
		"gggggggggggggggggggggggg",
	],
	# 5 — the first works gate.
	[
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"        1               ",
		"gggggggggggggggggggggggg",
		"gggggggggggggggggggggggg",
		"gggggggggggggggggggggggg",
	],
	# 6 — the vat shaft: springs up a stack of pipes.
	[
		"                        ",
		"                        ",
		"        c c c           ",
		"       ======           ",
		"                        ",
		"                c c     ",
		"               =====    ",
		"                        ",
		"      c c               ",
		"     =====              ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"          S             ",
		"gggggggggggggggggggggggg",
		"gggggggggggggggggggggggg",
		"gggggggggggggggggggggggg",
	],
	# 7 — the outfall cross: flyers and a narrow ledge run.
	[
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"          *             ",
		"                        ",
		"                        ",
		"          c c           ",
		"         =====          ",
		"                        ",
		"                        ",
		"    B             B     ",
		"                        ",
		"ggggg     ggggg    ggggg",
		"ggggg     ggggg    ggggg",
		"ggggg     ggggg    ggggg",
	],
	# 8 — the water gate and the works finish.
	[
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"     2          F       ",
		"gggggggggggggggggggggggg",
		"gggggggggggggggggggggggg",
		"gggggggggggggggggggggggg",
	],
]

const BIOLOGY_SEGMENTS: Array = [
	# 1 — the creek: stepping ledges over water, rings strung between.
	[
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"         c c c          ",
		"        =======         ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"  P  n                  ",
		"gggggggg                ",
		"gggggggg                ",
		"gggggggg                ",
	],
	# 2 — the vine cliff: light grows the way up.
	[
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"           ###          ",
		"           ###          ",
		"           ###          ",
		"           ###          ",
		"        L  ###     E    ",
		"ggggggggggg#####gggggggg",
		"ggggggggggg#####gggggggg",
		"ggggggggggg#####gggggggg",
	],
	# 3 — the boardwalk: checkpoint, flyers, and a shard detour.
	[
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"          *             ",
		"         ===            ",
		"                        ",
		"                        ",
		"                        ",
		"                c c     ",
		"               =====    ",
		"                        ",
		"                        ",
		"  K      B        B     ",
		"gggggggggggggggggggggggg",
		"gggggggggggggggggggggggg",
		"gggggggggggggggggggggggg",
	],
	# 4 — the creek gate.
	[
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"        1               ",
		"gggggggggggggggggggggggg",
		"gggggggggggggggggggggggg",
		"gggggggggggggggggggggggg",
	],
	# 5 — the long crossing: three ledges, no floor under them.
	[
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"            c c         ",
		"           =====        ",
		"                        ",
		"     c c                ",
		"    =====               ",
		"                        ",
		"                        ",
		"                        ",
		"                  c     ",
		"gggggg                 g",
		"gggggg                 g",
		"gggggg                 g",
	],
	# 6 — the ferry and the seed vault: a vertical lift to shards.
	[
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"          * *           ",
		"         =====          ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"      m                 ",
		"                        ",
		"gggggggggg     ggggggggg",
		"gggggggggg     ggggggggg",
		"gggggggggg     ggggggggg",
	],
	# 7 — the ecology gate.
	[
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"        2               ",
		"gggggggggggggggggggggggg",
		"gggggggggggggggggggggggg",
		"gggggggggggggggggggggggg",
	],
	# 8 — the creek clinic finish.
	[
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"             F          ",
		"gggggggggggggggggggggggg",
		"gggggggggggggggggggggggg",
		"gggggggggggggggggggggggg",
	],
]

const ENGLISH_SEGMENTS: Array = [
	# 1 — the lane: rooftops, a gap, and the first ring line.
	[
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"         c c c          ",
		"        =======         ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"  P  n                  ",
		"gggggggggggg   ggggggggg",
		"gggggggggggg   ggggggggg",
		"gggggggggggg   ggggggggg",
	],
	# 2 — a print-room wall you have to roll through.
	[
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"              c         ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"           ~~~          ",
		"gggggggggggggggggggggggg",
		"gggggggggggggggggggggggg",
		"gggggggggggggggggggggggg",
	],
	# 3 — set the word: the press door will not open for a guess.
	[
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"   D                    ",
		"gggggggggggggggggggggggg",
		"gggggggggggggggggggggggg",
		"gggggggggggggggggggggggg",
	],
	# 4 — the press gate.
	[
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"        1               ",
		"gggggggggggggggggggggggg",
		"gggggggggggggggggggggggg",
		"gggggggggggggggggggggggg",
	],
	# 5 — the mail run: checkpoint, dash pad, one long rooftop jump.
	[
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"           c c          ",
		"          =====         ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"  K   >                 ",
		"gggggg                 g",
		"gggggg                 g",
		"gggggg                 g",
	],
	# 6 — the wire walk: flyers over a press courtyard.
	[
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"        *               ",
		"                        ",
		"                        ",
		"                c c     ",
		"               =====    ",
		"                        ",
		"                        ",
		"                        ",
		"    B             B     ",
		"                        ",
		"gggggg     ggggg    gggg",
		"gggggg     ggggg    gggg",
		"gggggg     ggggg    gggg",
	],
	# 7 — the final edition gate.
	[
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"        2               ",
		"gggggggggggggggggggggggg",
		"gggggggggggggggggggggggg",
		"gggggggggggggggggggggggg",
	],
	# 8 — the lane finish, under the radio mast.
	[
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"                        ",
		"             F          ",
		"gggggggggggggggggggggggg",
		"gggggggggggggggggggggggg",
		"gggggggggggggggggggggggg",
	],
]

const LEVELS: Array = [
	{
		"id": "level_01_market",
		"number": 1,
		"title": "The Board That Lied",
		"place": "Ọjà-Ìlé",
		"district": "mathematics",
		"subject": "mathematics",
		"palette": "mathematics",
		"shape": "mathematics",
		"topic": "math.number_bases",
		"tagline": "Every stall settles on tallies. One board is lying.",
		"gates": [
			{"topic": "math.number_bases", "quiz": 0, "label": "Tally Gate"},
			{"topic": "math.number_bases", "quiz": 1, "label": "Harvest Gate"},
		],
		"trials": {
			"tally": [
				{"prompt": "1101 in base two", "options": [13, 11, 9], "answer": 13, "span": 14},
			],
		},
		"notices": [
			{"col": 8, "row": 12, "title": "Ledger Yard rule",
				"lines": ["Every tally here is written in the base of the trade:",
					"farmers count in twos, weavers in tens. Read the base before the digits."]},
			{"col": 16, "row": 11, "title": "Chasm ledger",
				"lines": ["Three pads, three values. One matches the board.",
					"A wrong tally is struck out — and so are you."]},
		],
		"par_seconds": 190,
	},
	{
		"id": "level_02_ridge",
		"number": 2,
		"title": "The Fan That Would Not Fit",
		"place": "Ìnà Ridge",
		"district": "physics",
		"subject": "physics",
		"palette": "physics",
		"shape": "physics",
		"topic": "phys.newton_laws",
		"tagline": "The mast cooling fan is jammed on its rail. Move the mass.",
		"gates": [
			{"topic": "phys.newton_laws", "quiz": 0, "label": "Calibration Gate"},
			{"topic": "phys.newton_laws", "quiz": 1, "label": "Mast Gate"},
		],
		"trials": {
			"crate": [{"crates": 1, "plate": 4.5, "barrier": 7.5}],
		},
		"notices": [
			{"col": 7, "row": 12, "title": "The Grid",
				"lines": ["Push a mass and you feel its inertia. Push against friction",
					"and you learn why the fan will not shift on its own."]},
			{"col": 13, "row": 11, "title": "Rail note",
				"lines": ["The pressure plate needs weight, not speed.",
					"Get behind the crate and run into it."]},
		],
		"par_seconds": 205,
	},
	{
		"id": "level_03_works",
		"number": 3,
		"title": "The River Remembers",
		"place": "Sábà Works",
		"district": "chemistry",
		"subject": "chemistry",
		"palette": "chemistry",
		"shape": "chemistry",
		"topic": "chem.ph_indicators",
		"tagline": "A vat is off its pH and the outfall is running green.",
		"gates": [
			{"topic": "chem.ph_indicators", "quiz": 0, "label": "Works Gate"},
			{"topic": "chem.ph_indicators", "quiz": 1, "label": "Water Gate"},
		],
		"trials": {
			"indicator": [
				{"ph": 10, "reagents": [
					{"name": "Lime juice", "ph": 2},
					{"name": "Soap solution", "ph": 11},
					{"name": "Rain water", "ph": 7},
				]},
			],
		},
		"notices": [
			{"col": 4, "row": 12, "title": "Universal indicator",
				"lines": ["red 1-3 · orange 4-5 · yellow 6 · green 7",
					"blue 8-10 · violet 11-14. The vat's colour is its pH."]},
			{"col": 14, "row": 12, "title": "Dyer's proverb",
				"lines": ["The river remembers what you put in it.",
					"Neutralise before you pour."]},
		],
		"par_seconds": 200,
	},
	{
		"id": "level_04_creek",
		"number": 4,
		"title": "The Wilting Plot",
		"place": "Ẹgàn Creek",
		"district": "biology",
		"subject": "biology",
		"palette": "biology",
		"shape": "biology",
		"topic": "bio.photosynthesis",
		"tagline": "The floating farm has gone pale. The light is still there.",
		"gates": [
			{"topic": "bio.photosynthesis", "quiz": 0, "label": "Creek Gate"},
			{"topic": "bio.photosynthesis", "quiz": 1, "label": "Clinic Gate"},
		],
		"trials": {
			"vine": [{"motes": 3, "height": 5}],
		},
		"notices": [
			{"col": 15, "row": 11, "title": "Clinic board",
				"lines": ["6CO₂ + 6H₂O + light → C₆H₁₂O₆ + 6O₂",
					"A vine with no light makes no sugar, and no sugar means no growth."]},
			{"col": 9, "row": 12, "title": "Farm log",
				"lines": ["The plot went pale when the shade netting went up.",
					"Carry the light back to it."]},
		],
		"par_seconds": 195,
	},
	{
		"id": "level_05_lane",
		"number": 5,
		"title": "The Late Edition",
		"place": "Ìwé Lane",
		"district": "english",
		"subject": "english",
		"palette": "english",
		"shape": "english",
		"topic": "engl.word_formation",
		"tagline": "The front page is set except for one word, and the press is waiting.",
		"gates": [
			{"topic": "engl.word_formation", "quiz": 0, "label": "Press Gate"},
			{"topic": "engl.word_formation", "quiz": 1, "label": "Final Edition"},
		],
		"trials": {
			"word": [
				{"word": "PRESS", "hint": "the machine that inks a newspaper",
					"decoys": ["S", "T"]},
			],
		},
		"notices": [
			{"col": 6, "row": 12, "title": "Compositor's rule",
				"lines": ["Type is set letter by letter, left to right.",
					"One wrong sort and the whole line is broken up."]},
			{"col": 12, "row": 11, "title": "Front page",
				"lines": ["The headline is missing a word.",
					"Read the clue. Set the letters in order."]},
		],
		"par_seconds": 185,
	},
]


static func catalog() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for raw in LEVELS:
		out.append(raw)
	return out


static func shapes() -> Dictionary:
	return {
		"mathematics": MATHEMATICS_SEGMENTS,
		"physics": PHYSICS_SEGMENTS,
		"chemistry": CHEMISTRY_SEGMENTS,
		"biology": BIOLOGY_SEGMENTS,
		"english": ENGLISH_SEGMENTS,
	}


static func subject_of(topic: String) -> String:
	var prefix: String = topic.split(".")[0] if topic.contains(".") else ""
	match prefix:
		"math":
			return "mathematics"
		"phys":
			return "physics"
		"chem":
			return "chemistry"
		"bio":
			return "biology"
		"engl":
			return "english"
	return ""


## The district a topic belongs to. Every one of the 157 syllabus topics lands
## on a playable level this way, so the whole curriculum is reachable.
static func for_topic(topic: String) -> Dictionary:
	var subject: String = subject_of(topic)
	for level in LEVELS:
		if str(level.get("subject", "")) == subject:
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


## Stitches a district's segments into one map, left to right. Each segment is
## padded to its own widest row, so a short row never shifts the rest.
static func rows(shape: String = "mathematics") -> Array[String]:
	var source: Array = shapes().get(shape, MATHEMATICS_SEGMENTS)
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
	_bridge_chasms(map)
	return map


## Segment seams can leave chasms far wider than any jump. Rather than trust
## each seam, raise a rock pillar in the middle of every impossible gap, leaving
## a jumpable gap at each end. The shape stays authored; the seams stay fair.
static func _bridge_chasms(map: Array[String]) -> void:
	if map.size() < 3:
		return
	var floor_row: int = map.size() - 3
	var width: int = map[0].length()
	var x: int = 0
	while x < width:
		if map[floor_row][x] != " ":
			x += 1
			continue
		var start: int = x
		while x < width and map[floor_row][x] == " ":
			x += 1
		if x - start <= 4:
			continue
		var edge: int = 3 if x - start >= 8 else 2
		var from: int = start + edge
		var to: int = x - edge
		for y in range(floor_row, map.size()):
			var line: String = map[y]
			for c in range(from, to):
				if line[c] == " ":
					line = line.substr(0, c) + "g" + line.substr(c + 1)
			map[y] = line
