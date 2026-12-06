extends Sprite2D
# A coin lying on the ground: pops out, then flies to the player when close and adds to PlayerData.coins.
const TEXTURE := preload("res://Tiny Adventure Pack Plus/Other/Items/Misc/Coin.png")
const MAGNET := 40.0

var _age := 0.0
@onready var player: Node2D = get_tree().get_first_node_in_group("player")

static func drop(parent: Node, at: Vector2) -> void:
	var c := Sprite2D.new()
	c.set_script(load("res://scripts/coin.gd"))
	parent.add_child(c)
	c.global_position = at
	var land := at + Vector2.from_angle(randf() * TAU) * randf_range(6.0, 14.0)
	c.create_tween().tween_property(c, "global_position", land, 0.25)

func _ready() -> void:
	texture = TEXTURE

func _process(delta: float) -> void:
	_age += delta
	if _age < 0.4 or not player:
		return  # let the pop-out finish first
	var d := player.global_position + Vector2(0, -6) - global_position
	if d.length() < 5.0:
		PlayerData.add_coins(1)
		queue_free()
	elif d.length() < MAGNET:
		global_position += d.normalized() * 120.0 * delta
