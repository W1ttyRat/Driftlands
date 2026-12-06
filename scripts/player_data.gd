extends Node
## Autoload "PlayerData": the player's inventory and hotbar selection, reachable from the
## player, the HUD and (later) machines. Slots 0..HOTBAR-1 are the hotbar, the rest the bag.

signal selected_changed
signal health_changed
signal coins_changed
## The player ran out of hearts and was sent back to the base; `lost` coins were taken.
signal died(lost: int)
signal gained(item: ItemData, amount: int)
signal inventory_full(item: ItemData)
## A building with a menu (the furnace) was clicked; the HUD opens its screen.
signal machine_opened(machine: Node)
## A short message for the screen ("The Golem calls for help!").
signal notice(text: String)
## The Stone Golem is beaten: the game is won. `seconds` = play time so far.
signal won(seconds: float)

const HOTBAR := 8
const BAG := 24
const MAX_HEALTH := 5

var inventory := Inventory.new(HOTBAR + BAG)
var selected := 0
var health := MAX_HEALTH
var coins := 0
## The inventory or crafting screen is open: the player stands still (typing in search must not walk).
var menu_open := false
## Seconds played this session (menus included).
var play_time := 0.0
var has_won := false

func hotbar_slots() -> Array:
	return range(HOTBAR)

func bag_slots() -> Array:
	return range(HOTBAR, HOTBAR + BAG)

func is_hotbar(i: int) -> bool:
	return i < HOTBAR

## New tools, buildings and food go to the hotbar first so they are ready to use; resources go to the
## bag first, so wood and stone do not push into the slots you set up.
func fill_order(item: ItemData) -> Array:
	if item.kind != ItemData.Kind.RESOURCE:
		return hotbar_slots() + bag_slots()
	return bag_slots() + hotbar_slots()

## Puts items in the inventory. Returns how many did not fit (those are lost).
func give(item: ItemData, amount := 1) -> int:
	var left := inventory.add(item, amount, fill_order(item))
	if left < amount:
		gained.emit(item, amount - left)
	if left > 0:
		inventory_full.emit(item)
	return left

## The item in the selected hotbar slot, or null.
func held() -> ItemData:
	var s := inventory.get_stack(selected)
	return s.item if s else null

func _process(delta: float) -> void:
	play_time += delta

## Called when the Golem is beaten. The win screen shows once.
func win() -> void:
	if has_won:
		return
	has_won = true
	won.emit(play_time)

func add_coins(n: int) -> void:
	coins += n
	coins_changed.emit()

## Returns true when that was the last heart (health is then already refilled, 10% of coins lost).
func damage(n := 1) -> bool:
	health = maxi(health - n, 0)
	if health > 0:
		health_changed.emit()
		return false
	var lost := coins / 10
	coins -= lost
	health = MAX_HEALTH
	health_changed.emit()
	coins_changed.emit()
	died.emit(lost)
	return true

## Eats one of the held food if the player is missing hearts. Returns false (nothing eaten) otherwise.
func eat() -> bool:
	var item := held()
	if item == null or item.kind != ItemData.Kind.FOOD or health >= MAX_HEALTH:
		return false
	inventory.take(selected)
	health = mini(health + item.heals, MAX_HEALTH)
	health_changed.emit()
	return true

func select(i: int) -> void:
	selected = posmod(i, HOTBAR)
	selected_changed.emit()

## Shift+click: hotbar <-> bag.
func quick_move(i: int) -> void:
	inventory.transfer(i, bag_slots() if is_hotbar(i) else hotbar_slots())

func split(i: int) -> void:
	inventory.split(i, bag_slots() + hotbar_slots())

func open_machine(machine: Node) -> void:
	machine_opened.emit(machine)

func sort_bag() -> void:
	inventory.sort_range(HOTBAR, HOTBAR + BAG)

func _unhandled_input(event: InputEvent) -> void:
	for i in HOTBAR:
		if event.is_action_pressed("hotbar_%d" % (i + 1)):
			select(i)
			return
	if event.is_action_pressed("hotbar_next"):
		select(selected + 1)
	elif event.is_action_pressed("hotbar_prev"):
		select(selected - 1)
