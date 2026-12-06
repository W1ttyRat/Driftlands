class_name Reticle
extends Node2D
## Forager-style aim: an X at the mouse, a dotted line from the player, and L corners on whatever a click would hit.
## Child of the player. The OS cursor is hidden while playing and comes back when a menu is open.

var _hidden := false

func _ready() -> void:
	top_level = true  # draw in world coordinates
	z_index = 100

func _exit_tree() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _process(_delta: float) -> void:
	var want_hidden := not PlayerData.menu_open
	if want_hidden != _hidden:
		_hidden = want_hidden
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN if want_hidden else Input.MOUSE_MODE_VISIBLE
	queue_redraw()

func _draw() -> void:
	if not _hidden:
		return
	var player := get_parent() as Node2D
	var mouse := get_global_mouse_position()
	var from: Vector2 = player.global_position + Vector2(0, -8)
	var dist := from.distance_to(mouse)
	var dir := from.direction_to(mouse)
	var d := 6.0
	while d < dist - 4.0:
		draw_rect(Rect2((from + dir * d).round(), Vector2.ONE), Color(1, 1, 1, 0.7))
		d += 4.0
	var best := Rect2()
	var best_d := INF
	for t in player.hovered:  # corners only on the hovered object nearest the mouse
		if is_instance_valid(t):
			var b := _bounds(t)
			var dd := b.get_center().distance_to(mouse)
			if dd < best_d:
				best = b
				best_d = dd
	if best_d < INF:
		_corners(best)
	for pass_ in 2:  # dark outline first, white on top
		var col := Color(0.1, 0.1, 0.12) if pass_ == 0 else Color.WHITE
		var w := 3.0 if pass_ == 0 else 1.0
		draw_line(mouse + Vector2(-2, -2), mouse + Vector2(2, 2), col, w)
		draw_line(mouse + Vector2(-2, 2), mouse + Vector2(2, -2), col, w)

## World-space box of the first sprite under `node`.
func _bounds(node: Node2D) -> Rect2:
	for c in node.get_children():
		if c is Sprite2D:
			return c.global_transform * c.get_rect()
		if c is AnimatedSprite2D and c.sprite_frames:
			var size: Vector2 = c.sprite_frames.get_frame_texture(c.animation, c.frame).get_size()
			var pos: Vector2 = c.offset - (size / 2 if c.centered else Vector2.ZERO)
			return c.global_transform * Rect2(pos, size)
	return Rect2(node.global_position - Vector2(8, 8), Vector2(16, 16))

func _corners(r: Rect2) -> void:
	r = r.grow(1).abs()
	var l := 3.0
	for pass_ in 2:
		var col := Color(0.1, 0.1, 0.12) if pass_ == 0 else Color.WHITE
		var w := 3.0 if pass_ == 0 else 1.0
		for corner in [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]:
			var sx := 1.0 if corner.x == r.position.x else -1.0
			var sy := 1.0 if corner.y == r.position.y else -1.0
			draw_line(corner, corner + Vector2(sx * l, 0), col, w)
			draw_line(corner, corner + Vector2(0, sy * l), col, w)
