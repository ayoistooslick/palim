class_name PalimSfx
extends RefCounted
## Fire-and-forget sound. Props ask for a name; the player frees itself.

const STREAMS: Dictionary = {
	"coin": "res://assets/kenney/new-platformer/sounds/sfx_coin.ogg",
	"jump": "res://assets/kenney/new-platformer/sounds/sfx_jump.ogg",
	"spring": "res://assets/kenney/new-platformer/sounds/sfx_jump-high.ogg",
	"hurt": "res://assets/kenney/new-platformer/sounds/sfx_hurt.ogg",
	"gem": "res://assets/kenney/new-platformer/sounds/sfx_gem.ogg",
	"gate": "res://assets/kenney/new-platformer/sounds/sfx_magic.ogg",
	"select": "res://assets/kenney/new-platformer/sounds/sfx_select.ogg",
	"bump": "res://assets/kenney/new-platformer/sounds/sfx_bump.ogg",
}


static func play(node: Node, key: String, volume_db: float = -7.0) -> void:
	if node == null or not node.is_inside_tree() or not STREAMS.has(key):
		return
	var player := AudioStreamPlayer.new()
	player.stream = load(str(STREAMS[key]))
	player.volume_db = volume_db
	node.add_child(player)
	player.finished.connect(player.queue_free)
	player.play()
