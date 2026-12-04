class_name PalimScreen
extends Control
## Base class for every full-screen view. Subclasses implement build().
## Navigation goes through the "nav" group so screens never import each other's parents.

var app: Node = null
var scroll: ScrollContainer = null
var box: VBoxContainer = null
## Optional arguments set by the caller before the screen enters the tree.
var subject_id: String = ""
var topic_id: String = ""


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_PASS
	app = get_tree().get_first_node_in_group("nav")
	build()


func build() -> void:
	pass


## Creates the padded, scrollable page frame. Returns the content column.
func page(title_text: String = "", kicker: String = "", show_back: bool = true) -> VBoxContainer:
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 22)
	margin.add_theme_constant_override("margin_right", 22)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_bottom", 10)
	add_child(margin)

	scroll = PalimKit.scroll()
	margin.add_child(scroll)

	box = PalimKit.stack(18)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(box)

	if title_text != "":
		var head := PalimKit.row(14)
		if show_back:
			var b := PalimKit.button("\u2190", "quiet")
			b.custom_minimum_size = Vector2(52, 52)
			b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			b.tooltip_text = "Back"
			b.pressed.connect(back)
			head.add_child(b)
		var titles := PalimKit.stack(4)
		titles.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if kicker != "":
			titles.add_child(PalimKit.eyebrow(kicker, PalimKit.MUTED))
		titles.add_child(PalimKit.display(title_text, 30))
		head.add_child(titles)
		box.add_child(head)
		box.add_child(PalimKit.spacer(2))
	return box


func go(screen: Control) -> void:
	if app != null and app.has_method("push"):
		app.call("push", screen)


func back() -> void:
	if app != null and app.has_method("pop"):
		app.call("pop")


func toast(message: String, tone: String = "lime") -> void:
	if app != null and app.has_method("toast"):
		app.call("toast", message, tone)


func scroll_to_top() -> void:
	if scroll != null:
		scroll.scroll_vertical = 0
