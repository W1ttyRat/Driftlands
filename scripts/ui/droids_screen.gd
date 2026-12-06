extends Control
## The Droids menu (R): the "no screen clutter" controls from the one-pager. Shows how many droids
## you have and what they are doing, draws them all Normal, Small or Hidden (hidden ones keep
## working), and calls them all back into your inventory with what they carry.

var _summary: Label
var _list: Label
var _view_buttons: Array[Button] = []
var _recall: Button

func _ready() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0.0941176, 0.0784314, 0.145098, 0.45)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	var panel := PanelContainer.new()
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.custom_minimum_size = Vector2(420, 0)
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)

	var title := Label.new()
	title.text = "Droids"
	title.theme_type_variation = &"Title"
	box.add_child(title)
	_summary = Label.new()
	_summary.name = "Summary"
	box.add_child(_summary)
	_list = Label.new()
	_list.name = "List"
	_list.theme_type_variation = &"Hint"
	box.add_child(_list)

	var show_label := Label.new()
	show_label.text = "Show droids"
	show_label.theme_type_variation = &"Header"
	box.add_child(show_label)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	box.add_child(row)
	var group := ButtonGroup.new()
	for v in Droid.View.values():
		var b := Button.new()
		b.text = Droid.View.keys()[v].capitalize()
		b.name = b.text
		b.toggle_mode = true
		b.button_group = group
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(90, 0)
		b.toggled.connect(func(on: bool) -> void:
			if on:
				Droid.view = v
				for d in droids():
					d.apply_view())
		row.add_child(b)
		_view_buttons.append(b)

	_recall = Button.new()
	_recall.name = "Recall"
	_recall.text = "Call all back"
	_recall.focus_mode = Control.FOCUS_NONE
	_recall.tooltip_text = "Every droid flies to you and goes back into your inventory, with what it carries."
	_recall.pressed.connect(recall_all)
	box.add_child(_recall)

	var help := Label.new()
	help.text = "Hidden and small droids keep working. R / Esc: close"
	help.theme_type_variation = &"Hint"
	box.add_child(help)
	visibility_changed.connect(_refresh)

func droids() -> Array:
	return get_tree().get_nodes_in_group("droids")

func recall_all() -> void:
	for d in droids():
		d.recall()
	_refresh()

func _process(_delta: float) -> void:
	if visible:
		_refresh()

func _refresh() -> void:
	if _summary == null:
		return
	for i in _view_buttons.size():
		_view_buttons[i].set_pressed_no_signal(i == Droid.view)
	var all := droids()
	_recall.disabled = all.is_empty()
	if all.is_empty():
		_summary.text = "No droids yet."
		_list.text = "Craft one in the Machines tab (2 iron ingots + 1 gold ingot)\nand place it on an island: it gathers there by itself."
		return
	var counts := {}
	var per_island := {}
	for d in all:
		var what: String = d.activity()
		counts[what] = counts.get(what, 0) + 1
		var where: String = d.island.name.to_lower().replace("island", "island ") if d.island else "?"
		per_island[where] = per_island.get(where, 0) + 1
	var places := []
	for where in per_island:
		places.append("%d on %s" % [per_island[where], where])
	_summary.text = "%d droid%s: %s" % [all.size(), "" if all.size() == 1 else "s", ", ".join(places)]
	var lines := []
	for what in counts:
		lines.append("%d %s" % [counts[what], what])
	_list.text = ", ".join(lines)
