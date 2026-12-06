extends Control
## Shown once, when the Stone Golem is beaten: the end of the prototype. Says how long it took;
## Keep playing (or Esc) closes it and the game goes on, islands, machines and droids included.

signal close_requested

var _time: Label

func _ready() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0.0941176, 0.0784314, 0.145098, 0.6)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	var panel := PanelContainer.new()
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.custom_minimum_size = Vector2(440, 0)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)

	var title := Label.new()
	title.text = "You beat Driftlands!"
	title.theme_type_variation = &"Title"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	var icon := TextureRect.new()
	icon.texture = load("res://art/icons/golem_core.png")
	icon.custom_minimum_size = Vector2(48, 48)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	box.add_child(icon)
	_time = Label.new()
	_time.name = "Time"
	_time.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_time)
	var more := Label.new()
	more.text = "The Golem core is in your inventory. Your islands keep running:\nkeep building, or quit when you like."
	more.theme_type_variation = &"Hint"
	more.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(more)
	var keep := Button.new()
	keep.name = "KeepPlaying"
	keep.text = "Keep playing"
	keep.focus_mode = Control.FOCUS_NONE
	keep.pressed.connect(close_requested.emit)
	box.add_child(keep)

## Fills in the play time before the screen opens.
func show_time(seconds: float) -> void:
	var s := int(seconds)
	_time.text = "You defeated the Stone Golem after %d min %02d s." % [s / 60, s % 60]
