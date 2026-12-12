class_name FloatText
extends Node2D
## A short-lived label that rises and fades in the world, with an optional item icon: "+3 [wood]" on
## pickup, "Needs pickaxe" when you hit something with the wrong tool.

## Shows `text` (and `icon`) at world position `at`, as a child of `parent`'s parent (so it does not
## move with `parent`). Popups alive at the same time stack upwards instead of overlapping.
static func spawn(parent: Node2D, at: Vector2, text: String, icon: Texture2D = null, color := Color.WHITE) -> void:
	var f := FloatText.new()
	f.z_index = 20
	parent.get_parent().add_child(f)
	f.add_to_group("float_text")
	f.global_position = at - Vector2(0, 11.0 * (parent.get_tree().get_nodes_in_group("float_text").size() - 1))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 2)
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 10)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color(0.1, 0.08, 0.15))
	label.add_theme_constant_override("outline_size", 4)
	row.add_child(label)
	if icon:
		var tex := TextureRect.new()
		tex.texture = icon
		tex.custom_minimum_size = Vector2(14, 14)
		tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		row.add_child(tex)
	f.add_child(row)
	row.position = Vector2(-row.get_combined_minimum_size().x / 2.0, 0.0)
	var tw := f.create_tween().set_parallel()
	tw.tween_property(f, "position:y", f.position.y - 16.0, 0.9)
	tw.tween_property(f, "modulate:a", 0.0, 0.4).set_delay(0.5)
	tw.chain().tween_callback(f.queue_free)
