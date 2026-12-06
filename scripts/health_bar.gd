class_name HealthBar
extends Node2D
## Small bar above a hittable/mob, shown once it has taken damage.

const W := 12.0
var frac := 1.0

## Creates the bar on first call, then updates it. `node` needs a Sprite2D/AnimatedSprite2D child.
static func update(node: Node2D, hits: int, max_hits: int) -> void:
	var bar := node.get_node_or_null("HealthBar") as HealthBar
	if not bar:
		bar = HealthBar.new()
		bar.name = "HealthBar"
		bar.z_index = 10
		var top := -16.0
		for c in node.get_children():
			if c is Sprite2D or c is AnimatedSprite2D:
				var tex: Texture2D = c.texture if c is Sprite2D else c.sprite_frames.get_frame_texture(c.animation, c.frame)
				var h := tex.get_height() if tex else 0
				top = c.position.y + (c.offset.y - (h / 2.0 if c.centered else 0.0)) * c.scale.y
		bar.position = Vector2(0, top - 4)
		node.add_child(bar)
	bar.frac = clampf(float(hits) / max_hits, 0.0, 1.0)
	bar.queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(-W / 2 - 1, -1, W + 2, 4), Color(0.1, 0.1, 0.1))
	draw_rect(Rect2(-W / 2, 0, W, 2), Color(0.45, 0.1, 0.1))
	draw_rect(Rect2(-W / 2, 0, W * frac, 2), Color(0.35, 0.85, 0.3))
