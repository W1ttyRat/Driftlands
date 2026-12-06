extends Node2D
## A boulder the Golem throws. The node sits where it will land and draws a growing shadow there,
## so you can see it coming; the rock flies in an arc from the Golem's hands and lands after
## FLIGHT seconds. Standing within HIT_RADIUS of the spot then costs 1 heart.

const FLIGHT := 1.0
const HIT_RADIUS := 12.0
const ARC := 40.0   # px the rock rises above the straight line at mid-flight
const TEXTURE := preload("res://art/icons/stone.png")

var _from := Vector2.ZERO   # start, relative to the landing spot
var _t := 0.0
var landed := false
var rock: Sprite2D
@onready var player: Node2D = get_tree().get_first_node_in_group("player")

func launch(from: Vector2, to: Vector2) -> void:
	global_position = to
	_from = from - to
	rock = Sprite2D.new()
	rock.texture = TEXTURE
	rock.position = _from
	add_child(rock)
	z_index = 1

func _process(delta: float) -> void:
	if landed:
		return
	_t = minf(_t + delta / FLIGHT, 1.0)
	rock.position = _from.lerp(Vector2(0, -4), _t) + Vector2(0, -ARC * 4.0 * _t * (1.0 - _t))
	rock.rotation += delta * 6.0
	queue_redraw()
	if _t >= 1.0:
		landed = true
		if player and player.global_position.distance_to(global_position) <= HIT_RADIUS:
			player.hurt(global_position)
		var tw := create_tween()
		tw.tween_property(self, "modulate:a", 0.0, 0.3)
		tw.tween_callback(queue_free)

func _draw() -> void:  # where it will land: the circle it hits, darkening as the rock comes down
	draw_circle(Vector2.ZERO, HIT_RADIUS * (0.4 + 0.6 * _t), Color(0, 0, 0, 0.18 + 0.25 * _t))
