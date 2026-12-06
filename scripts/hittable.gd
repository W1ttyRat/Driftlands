extends StaticBody2D
# Anything the sword can hit: tree, rock, skeleton. Dies after `hits` damage and gives `drop` to the player
# (or to whoever hit it, if they pass `collect`: a droid keeps what it gathers).
@export var hits := 3
@onready var max_hits := hits
@export var drop: ItemData
@export var drop_count := 1
## A held tool with this tool_type does its full power here: "axe", "pickaxe" or "sword".
@export var weak_to := ""

func set_hover(on: bool) -> void:
	Highlight.set_on(self, on)

func take_hit(dmg := 1, collect := Callable()) -> void:
	if hits <= 0:
		return
	hits -= dmg
	HealthBar.update(self, hits, max_hits)
	modulate = Color(1, 0.4, 0.4)
	create_tween().tween_property(self, "modulate", Color.WHITE, 0.15)
	if hits > 0:
		return
	if drop and collect.is_valid():
		collect.call(drop, drop_count)
	elif drop:
		PlayerData.give(drop, drop_count)
	var layer := get_parent() as TileMapLayer
	if layer:
		layer.erase_cell(layer.local_to_map(position)) # scene tile: erasing the cell frees the instance
	else:
		queue_free()
