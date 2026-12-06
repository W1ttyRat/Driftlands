extends CanvasLayer
## Hotbar, pickup messages, crafting queue, and the menus: Tab / I = inventory, Q = crafting,
## R = droids, and the machine screen when you click a machine (furnace, drill). One menu at a time; Esc closes it.
## Also the boss bar (top centre, while the Golem is awake) and the win screen when it is beaten.

@onready var hotbar: Control = $Hotbar
@onready var toasts: VBoxContainer = $Toasts
@onready var inventory: Control = $InventoryScreen
@onready var crafting: Control = $CraftingScreen
@onready var machine: Control = $MachineScreen
@onready var droids: Control = $DroidsScreen
@onready var win: Control = $WinScreen
@onready var menus: Array[Control] = [inventory, crafting, machine, droids, win]
var boss_bar: Control
var _boss_value: ProgressBar

func _ready() -> void:
	for m in menus:
		m.hide()
	PlayerData.machine_opened.connect(func(m: Node) -> void:
		machine.open_for(m)
		open(machine))
	machine.close_requested.connect(open.bind(null))
	PlayerData.gained.connect(func(item: ItemData, n: int) -> void: toast("+%d %s" % [n, item.name]))
	_build_status()
	PlayerData.died.connect(func(lost: int) -> void: toast("You died, back at base (-%d coins)" % lost))
	PlayerData.inventory_full.connect(func(_item: ItemData) -> void: toast("Inventory full!"))
	PlayerData.notice.connect(toast)
	PlayerData.won.connect(_on_won)
	win.close_requested.connect(open.bind(null))
	tree_exiting.connect(func() -> void:
		PlayerData.notice.disconnect(toast)
		PlayerData.won.disconnect(_on_won))
	_build_boss_bar()

## Hearts and the coin counter, top left.
func _build_status() -> void:
	var box := HBoxContainer.new()
	box.position = Vector2(16, 16)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(box)
	var hearts: Array[TextureRect] = []
	for i in PlayerData.MAX_HEALTH:
		var h := TextureRect.new()
		h.texture = load("res://Tiny Adventure Pack Plus/Other/Items/Misc/Heart.png")
		h.custom_minimum_size = Vector2(28, 28)
		h.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		h.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		box.add_child(h)
		hearts.append(h)
	var coin := TextureRect.new()
	coin.texture = load("res://Tiny Adventure Pack Plus/Other/Items/Misc/Coin.png")
	coin.custom_minimum_size = Vector2(20, 28)
	coin.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	coin.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var count := Label.new()
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(12, 0)
	for n in [spacer, coin, count]:
		box.add_child(n)
	var refresh := func() -> void:
		for i in hearts.size():
			hearts[i].modulate = Color.WHITE if i < PlayerData.health else Color(0.2, 0.2, 0.2, 0.6)
		count.text = str(PlayerData.coins)
	PlayerData.health_changed.connect(refresh)
	PlayerData.coins_changed.connect(refresh)
	# A freed HUD must not stay connected: its labels are gone when the signal fires.
	tree_exiting.connect(func() -> void:
		PlayerData.health_changed.disconnect(refresh)
		PlayerData.coins_changed.disconnect(refresh))
	refresh.call()

func _on_won(seconds: float) -> void:
	win.show_time(seconds)
	open(win)

## "Stone Golem" and its health, top centre, shown while it is awake.
func _build_boss_bar() -> void:
	boss_bar = VBoxContainer.new()
	boss_bar.name = "BossBar"
	boss_bar.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	boss_bar.position.y = 16
	boss_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	boss_bar.hide()
	add_child(boss_bar)
	var name_label := Label.new()
	name_label.text = "Stone Golem"
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	boss_bar.add_child(name_label)
	_boss_value = ProgressBar.new()
	_boss_value.custom_minimum_size = Vector2(320, 12)
	_boss_value.show_percentage = false
	_boss_value.theme_type_variation = &"FuelBar"
	boss_bar.add_child(_boss_value)
	boss_bar.position.x -= 160

func _process(_delta: float) -> void:
	var boss: Node = get_tree().get_first_node_in_group("boss")
	boss_bar.visible = boss != null and boss.awake()
	if boss_bar.visible:
		_boss_value.max_value = boss.max_hits
		_boss_value.value = boss.hits

# _input, not _unhandled_input: with a menu open the GUI would eat Tab for focus changes.
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and PlayerData.menu_open:
		open(null)
	elif get_viewport().gui_get_focus_owner() is LineEdit:
		return  # typing in a search or amount box: letters are text, not hotkeys
	elif event.is_action_pressed("inventory"):
		toggle(inventory)
	elif event.is_action_pressed("crafting"):
		toggle(crafting)
	elif event.is_action_pressed("droids"):
		toggle(droids)
	else:
		return
	get_viewport().set_input_as_handled()

func toggle(menu: Control) -> void:
	open(null if menu.visible else menu)

## Shows `menu` (or nothing) and hides the other one.
func open(menu: Control) -> void:
	var focus := get_viewport().gui_get_focus_owner()
	if focus:
		focus.release_focus()
	for m in menus:
		m.visible = m == menu
	hotbar.visible = menu != inventory and menu != machine  # those screens have their own hotbar
	PlayerData.menu_open = menu != null

func toast(text: String) -> void:
	var label := Label.new()
	label.text = text
	toasts.add_child(label)
	var tw := label.create_tween()
	tw.tween_interval(1.5)
	tw.tween_property(label, "modulate:a", 0.0, 0.5)
	tw.tween_callback(label.queue_free)
