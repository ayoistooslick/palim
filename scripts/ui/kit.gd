class_name PalimKit
extends RefCounted
## PALIM visual language: night city, warm paper, chunky touch targets.
## Everything is drawn from styles, fonts and primitives so the app ships no
## UI raster art and stays crisp on every Android density.

static var INK: Color = Color("080A12")
static var INK_2: Color = Color("10131F")
static var INK_3: Color = Color("191D2C")
static var INK_4: Color = Color("2A3145")
static var PAPER: Color = Color("F6F1E4")
static var MUTED: Color = Color("8D93A8")
static var LIME: Color = Color("C9F75B")
static var VIOLET: Color = Color("8B7CF6")
static var CLAY: Color = Color("FF7A5C")
static var MANGO: Color = Color("FFB347")
static var SKY: Color = Color("7CC7FF")
static var MINT: Color = Color("6EE7B7")
static var ROSE: Color = Color("FF9EC4")

const UI_FONT: String = "res://assets/fonts/Inter.ttf"
const DISPLAY_FONT: String = "res://assets/fonts/Fraunces.ttf"

static var _font_cache: Dictionary = {}


static func ui_font(weight: int = 450) -> Font:
	return _variation(UI_FONT, weight)


static func display_font(weight: int = 620) -> Font:
	return _variation(DISPLAY_FONT, weight)


static func _variation(path: String, weight: int) -> Font:
	var key: String = "%s#%d" % [path, weight]
	if _font_cache.has(key):
		return _font_cache[key]
	if not ResourceLoader.exists(path):
		return ThemeDB.fallback_font
	var base: Font = load(path) as Font
	if base == null:
		return ThemeDB.fallback_font
	var fv := FontVariation.new()
	fv.base_font = base
	fv.variation_opentype = {"wght": weight}
	_font_cache[key] = fv
	return fv


static func accent_color(name: String) -> Color:
	match name:
		"mango":
			return MANGO
		"sky":
			return SKY
		"violet":
			return VIOLET.lightened(0.15)
		"mint":
			return MINT
		"clay":
			return CLAY
		"rose":
			return ROSE
		"paper":
			return PAPER
		_:
			return LIME


static func theme() -> Theme:
	var t := Theme.new()
	t.default_font = ui_font(450)
	t.default_font_size = 18
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0, 0, 0, 0)
	t.set_stylebox("panel", "PanelContainer", bg)
	t.set_stylebox("panel", "Panel", bg)
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	var le := StyleBoxFlat.new()
	le.bg_color = INK_3
	le.border_color = INK_4
	le.set_border_width_all(1)
	le.set_corner_radius_all(16)
	le.content_margin_left = 18
	le.content_margin_right = 18
	le.content_margin_top = 16
	le.content_margin_bottom = 16
	t.set_stylebox("normal", "LineEdit", le)
	t.set_color("font_color", "LineEdit", PAPER)
	t.set_color("font_placeholder_color", "LineEdit", MUTED)
	t.set_color("caret_color", "LineEdit", LIME)
	t.set_font("font", "LineEdit", ui_font(500))
	t.set_font_size("font_size", "LineEdit", 20)
	return t


# --------------------------------------------------------------------------
# Text
# --------------------------------------------------------------------------

static func txt(text: String, size: int = 18, color: Color = PAPER, weight: int = 450) -> Label:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_override("font", ui_font(weight))
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_constant_override("line_spacing", 7)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l


static func display(text: String, size: int = 40, color: Color = PAPER, weight: int = 640) -> Label:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_override("font", display_font(weight))
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_constant_override("line_spacing", 3)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l


static func eyebrow(text: String, color: Color = LIME) -> Label:
	var l := txt(text.to_upper(), 11, color, 750)
	l.add_theme_constant_override("outline_size", 0)
	return l


static func mono(text: String, size: int = 16, color: Color = PAPER) -> Label:
	var l := txt(text, size, color, 500)
	l.add_theme_constant_override("line_spacing", 4)
	return l


# --------------------------------------------------------------------------
# Layout
# --------------------------------------------------------------------------

static func stack(sep: int = 12) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", sep)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return v


static func row(sep: int = 12) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", sep)
	h.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return h


static func spacer(height: int = 12) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, height)
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return c


static func grow() -> Control:
	var c := Control.new()
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	return c


static func divider(color: Color = INK_4) -> ColorRect:
	var r := ColorRect.new()
	r.color = color
	r.custom_minimum_size = Vector2(0, 1)
	r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return r


static func dot(color: Color, size: int = 8) -> PanelContainer:
	var p := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = color
	sb.set_corner_radius_all(99)
	p.add_theme_stylebox_override("panel", sb)
	p.custom_minimum_size = Vector2(size, size)
	return p


static func card(bg: Color = INK_2, pad: int = 20, radius: int = 24) -> PanelContainer:
	var p := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = pad
	sb.content_margin_right = pad
	sb.content_margin_top = pad
	sb.content_margin_bottom = pad
	p.add_theme_stylebox_override("panel", sb)
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return p


static func card_outlined(border: Color = INK_4, pad: int = 20) -> PanelContainer:
	var p := card(INK_2, pad)
	var sb: StyleBoxFlat = p.get_theme_stylebox("panel")
	sb.border_color = border
	sb.set_border_width_all(1)
	return p


static func glass(accent: Color = LIME, pad: int = 18) -> PanelContainer:
	var p := card(Color("141827"), pad)
	var sb: StyleBoxFlat = p.get_theme_stylebox("panel")
	sb.border_color = Color(accent.r, accent.g, accent.b, 0.35)
	sb.set_border_width_all(1)
	sb.shadow_color = Color(0, 0, 0, 0.35)
	sb.shadow_size = 10
	sb.shadow_offset = Vector2(0, 6)
	return p


## A standalone stylebox in the glass language, for panels built in world space.
static func glass_box(accent: Color = LIME, radius: int = 10, pad: int = 10) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.07, 0.08, 0.12, 0.92)
	sb.set_corner_radius_all(radius)
	sb.set_border_width_all(1)
	sb.border_color = Color(accent.r, accent.g, accent.b, 0.4)
	sb.content_margin_left = pad
	sb.content_margin_right = pad
	sb.content_margin_top = pad * 0.8
	sb.content_margin_bottom = pad * 0.8
	return sb


static func _box(bg: Color, radius: int = 16) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 18
	sb.content_margin_right = 18
	sb.content_margin_top = 12
	sb.content_margin_bottom = 12
	return sb


static func button(text: String, kind: String = "primary") -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, 58)
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", ui_font(700))
	b.add_theme_font_size_override("font_size", 17)
	var bg: Color = LIME
	var fg: Color = INK
	match kind:
		"ghost":
			bg = Color(0, 0, 0, 0)
			fg = PAPER
		"outline":
			bg = Color(0, 0, 0, 0)
			fg = PAPER
		"violet":
			bg = VIOLET
			fg = PAPER
		"quiet":
			bg = INK_3
			fg = PAPER
		"clay":
			bg = CLAY
			fg = INK
		"mango":
			bg = MANGO
			fg = INK
		_:
			bg = LIME
			fg = INK
	var normal := _box(bg, 18)
	if kind == "outline":
		normal.border_color = INK_4
		normal.set_border_width_all(1)
	var hover := _box(bg.lightened(0.08), 18)
	if kind == "outline":
		hover.border_color = LIME
		hover.set_border_width_all(1)
	var pressed := _box(bg.darkened(0.14), 18)
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", pressed)
	b.add_theme_stylebox_override("disabled", _box(INK_4, 18))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(k, fg)
	b.add_theme_color_override("font_disabled_color", MUTED)
	return b


static func small_button(text: String, kind: String = "quiet") -> Button:
	var b := button(text, kind)
	b.custom_minimum_size = Vector2(0, 46)
	b.add_theme_font_size_override("font_size", 14)
	var sb: StyleBoxFlat = b.get_theme_stylebox("normal")
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	return b


static func icon_button(glyph: String, kind: String = "quiet") -> Button:
	var b := button(glyph, kind)
	b.custom_minimum_size = Vector2(52, 52)
	b.add_theme_font_size_override("font_size", 22)
	return b


static func chip(text: String, color: Color = LIME, text_color: Color = INK) -> PanelContainer:
	var p := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = color
	sb.set_corner_radius_all(999)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 5
	sb.content_margin_bottom = 5
	p.add_theme_stylebox_override("panel", sb)
	p.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	var label := txt(text, 11, text_color, 750)
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	label.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	p.add_child(label)
	return p


static func tag(text: String, color: Color = LIME) -> PanelContainer:
	var p := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(color.r, color.g, color.b, 0.14)
	sb.border_color = Color(color.r, color.g, color.b, 0.45)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(999)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 4
	sb.content_margin_bottom = 4
	p.add_theme_stylebox_override("panel", sb)
	p.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	var label := txt(text.to_upper(), 10, color, 750)
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	label.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	p.add_child(label)
	return p


static func meter(value: float, color: Color = LIME, height: int = 8) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.min_value = 0.0
	bar.max_value = 100.0
	bar.value = clampf(value, 0.0, 100.0)
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, height)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var back := StyleBoxFlat.new()
	back.bg_color = Color(1, 1, 1, 0.09)
	back.set_corner_radius_all(99)
	var fill := StyleBoxFlat.new()
	fill.bg_color = color
	fill.set_corner_radius_all(99)
	bar.add_theme_stylebox_override("background", back)
	bar.add_theme_stylebox_override("fill", fill)
	return bar


static func stat(label: String, value: String, color: Color = PAPER) -> Control:
	var col := stack(2)
	col.add_child(eyebrow(label, MUTED))
	col.add_child(display(value, 26, color, 660))
	return col


static func scroll() -> ScrollContainer:
	var s := ScrollContainer.new()
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.size_flags_vertical = Control.SIZE_EXPAND_FILL
	return s


static func hrule_pad() -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, 4)
	return c


# --------------------------------------------------------------------------
# Content helpers
# --------------------------------------------------------------------------

static func subject_color(subject_id: String) -> Color:
	match subject_id:
		"mathematics":
			return LIME
		"english":
			return MANGO
		"physics":
			return SKY
		"biology":
			return MINT
		"chemistry":
			return VIOLET.lightened(0.2)
		_:
			return LIME


static func subject_glyph(subject_id: String) -> String:
	match subject_id:
		"mathematics":
			return "\u03a3"
		"english":
			return "Aa"
		"physics":
			return "\u26a1"
		"biology":
			return "\u2698"
		"chemistry":
			return "\u2697"
		_:
			return "\u25cf"


static func ordinal(value: int) -> String:
	var n: int = absi(value)
	var suffix := "th"
	if n % 100 < 11 or n % 100 > 13:
		match n % 10:
			1:
				suffix = "st"
			2:
				suffix = "nd"
			3:
				suffix = "rd"
	return "%d%s" % [value, suffix]


static func mmss(seconds: int) -> String:
	return "%d:%02d" % [seconds / 60, seconds % 60]
