class_name PalimStyle
extends RefCounted
## The PALIM art direction in data: one entry per district. The level reads this
## for its sky, parallax stack, light, ambient weather and UI accent, so a
## district is a place with its own colour and weather — not the same map tinted.

const DISTRICTS: Dictionary = {
	"mathematics": {
		"place": "Ọjà-Ìlé",
		"codename": "THE LEDGER YARD",
		"accent": Color("C9F75B"),
		"sky_top": Color("5696d6"),
		"sky_bottom": Color("fae2be"),
		"light": Color(1.0, 0.985, 0.95),
		"ambient": "motes",
		"ambient_color": Color(1.0, 0.92, 0.72, 0.85),
		"weather": 26,
		"palette": "mathematics",
		"layers": [
			{"file": "clouds", "factor": 0.10, "lift": 300.0, "alpha": 0.55, "scale": 0.9},
			{"file": "far", "factor": 0.28, "lift": 118.0, "alpha": 0.7, "scale": 0.82},
			{"file": "mid", "factor": 0.52, "lift": 34.0, "alpha": 0.8, "scale": 0.72},
			{"file": "near", "factor": 0.82, "lift": 18.0, "alpha": 0.58, "scale": 0.82},
		],
	},
	"physics": {
		"place": "Ìnà Ridge",
		"codename": "THE GRID",
		"accent": Color("7CC7FF"),
		"sky_top": Color("2b4d78"),
		"sky_bottom": Color("e2cac4"),
		"light": Color(0.94, 0.95, 1.0),
		"ambient": "embers",
		"ambient_color": Color(1.0, 0.78, 0.55, 0.8),
		"weather": 20,
		"palette": "physics",
		"layers": [
			{"file": "clouds", "factor": 0.08, "lift": 330.0, "alpha": 0.45, "scale": 0.9},
			{"file": "far", "factor": 0.24, "lift": 150.0, "alpha": 0.7, "scale": 0.82},
			{"file": "mid", "factor": 0.48, "lift": 52.0, "alpha": 0.8, "scale": 0.72},
			{"file": "near", "factor": 0.80, "lift": 20.0, "alpha": 0.58, "scale": 0.82},
		],
	},
	"chemistry": {
		"place": "Sábà Works",
		"codename": "THE WORKS",
		"accent": Color("8B7CF6"),
		"sky_top": Color("225a68"),
		"sky_bottom": Color("cee0ce"),
		"light": Color(0.92, 1.0, 0.97),
		"ambient": "vapour",
		"ambient_color": Color(0.86, 1.0, 0.92, 0.55),
		"weather": 22,
		"palette": "chemistry",
		"layers": [
			{"file": "clouds", "factor": 0.09, "lift": 310.0, "alpha": 0.5, "scale": 0.9},
			{"file": "far", "factor": 0.26, "lift": 136.0, "alpha": 0.7, "scale": 0.82},
			{"file": "mid", "factor": 0.50, "lift": 40.0, "alpha": 0.8, "scale": 0.72},
			{"file": "near", "factor": 0.84, "lift": 18.0, "alpha": 0.58, "scale": 0.82},
		],
	},
	"biology": {
		"place": "Ẹgàn Creek",
		"codename": "THE CREEK CLINIC",
		"accent": Color("6EE7B7"),
		"sky_top": Color("3c7e8c"),
		"sky_bottom": Color("e8eec6"),
		"light": Color(0.95, 1.0, 0.94),
		"ambient": "fireflies",
		"ambient_color": Color(0.95, 1.0, 0.6, 0.9),
		"weather": 30,
		"palette": "biology",
		"layers": [
			{"file": "clouds", "factor": 0.07, "lift": 320.0, "alpha": 0.42, "scale": 0.9},
			{"file": "far", "factor": 0.25, "lift": 140.0, "alpha": 0.7, "scale": 0.82},
			{"file": "mid", "factor": 0.50, "lift": 44.0, "alpha": 0.8, "scale": 0.72},
			{"file": "near", "factor": 0.86, "lift": 20.0, "alpha": 0.58, "scale": 0.82},
		],
	},
	"english": {
		"place": "Ìwé Lane",
		"codename": "THE PRESS CLUB",
		"accent": Color("FFB347"),
		"sky_top": Color("604a84"),
		"sky_bottom": Color("facabe"),
		"light": Color(1.0, 0.94, 0.95),
		"ambient": "petals",
		"ambient_color": Color(1.0, 0.78, 0.86, 0.85),
		"weather": 24,
		"palette": "english",
		"layers": [
			{"file": "clouds", "factor": 0.09, "lift": 300.0, "alpha": 0.5, "scale": 0.9},
			{"file": "far", "factor": 0.27, "lift": 132.0, "alpha": 0.7, "scale": 0.82},
			{"file": "mid", "factor": 0.52, "lift": 38.0, "alpha": 0.8, "scale": 0.72},
			{"file": "near", "factor": 0.88, "lift": 18.0, "alpha": 0.58, "scale": 0.82},
		],
	},
}

const ORDER: PackedStringArray = ["mathematics", "english", "physics", "biology", "chemistry"]


static func district(id: String) -> Dictionary:
	if DISTRICTS.has(id):
		return DISTRICTS[id]
	return DISTRICTS["mathematics"]


static func accent(id: String) -> Color:
	return Color(district(id).get("accent", Color("C9F75B")))


## Two flat colours for the sky, as a baked-free gradient in code.
static func sky_gradient(id: String) -> Gradient:
	var spec: Dictionary = district(id)
	var gradient := Gradient.new()
	gradient.set_color(0, spec.get("sky_top", Color("79c2ea")))
	gradient.set_color(1, spec.get("sky_bottom", Color("d9edff")))
	return gradient
