extends StaticBody2D
# A bridge sign on the shore: click it with enough coins and land appears across the water to the next island.
@export var cost := 10
## Land cells (world grid) the bridge adds.
@export var cells: Array[Vector2i] = []

func set_hover(on: bool) -> void:
	Highlight.set_on(self, on)

## Returns true if the bridge was built (coins spent, sign gone).
func interact() -> bool:
	if PlayerData.coins < cost:
		return false
	PlayerData.add_coins(-cost)
	get_parent().add_land(cells)
	queue_free()
	return true
