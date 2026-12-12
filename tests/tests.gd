extends Node
## Automated checks. Run headless from the project folder:
##   Godot_v4.7.2-stable_win64_console.exe --headless --path . res://tests/tests.tscn
## Exit code = number of failed checks. Add `-- --shots=<folder>` (without --headless)
## to also save screenshots of the hotbar, the inventory, crafting and machine screens.

const WOOD := preload("res://data/items/wood.tres")
const STONE := preload("res://data/items/stone.tres")
const AXE := preload("res://data/items/stone_axe.tres")
const SWORD := preload("res://data/items/stone_sword.tres")
const PICK_RECIPE := preload("res://data/recipes/stone_pickaxe.tres")
const AXE_RECIPE := preload("res://data/recipes/stone_axe.tres")
const IRON_ORE := preload("res://data/items/iron_ore.tres")
const GOLD_ORE := preload("res://data/items/gold_ore.tres")
const MARKET_ITEM := preload("res://data/items/market.tres")
const BLOCK_RECIPE := preload("res://data/recipes/bridge_block.tres")
const BLOCK := preload("res://data/items/bridge_block.tres")
const INGOT := preload("res://data/items/iron_ingot.tres")
const FURNACE_ITEM := preload("res://data/items/furnace.tres")
const FURNACE_RECIPE := preload("res://data/recipes/furnace.tres")
const FURNACE_SCENE := preload("res://scenes/buildings/furnace.tscn")
const DRILL_ITEM := preload("res://data/items/drill.tres")
const DRILL_RECIPE := preload("res://data/recipes/drill.tres")
const GOLD_INGOT := preload("res://data/items/gold_ingot.tres")
const IRON_PICK := preload("res://data/items/iron_pickaxe.tres")
const IRON_SWORD := preload("res://data/items/iron_sword.tres")
const IRON_PICK_RECIPE := preload("res://data/recipes/iron_pickaxe.tres")
const IRON_SWORD_RECIPE := preload("res://data/recipes/iron_sword.tres")
const DROID_ITEM := preload("res://data/items/droid.tres")
const DROID_RECIPE := preload("res://data/recipes/droid.tres")
const GOLEM_CORE := preload("res://data/items/golem_core.tres")
const BERRIES := preload("res://data/items/berries.tres")

var failures := 0
var checks := 0
var world_done := false
var chain_drill: Node  # kept for the screenshots

func check(ok: bool, what: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", what)

func _ready() -> void:
	test_add_and_stack()
	test_remove()
	test_move()
	test_split_transfer_sort()
	test_recipe()
	test_player_data()
	test_crafting_queue()
	test_slot_rules()
	await test_furnace()
	test_iron_gold_gear()
	await test_mobs()
	await test_island_2()
	await test_droids()
	await test_golem()
	await test_berries()
	await test_world()
	check(world_done, "the world play-through ran to the end (no script error)")
	print("%d/%d checks passed" % [checks - failures, checks])
	get_tree().quit(failures)

# --- Inventory --------------------------------------------------------------

func describe(inv: Inventory) -> String:
	var parts := []
	for s in inv.slots:
		parts.append("%s:%d" % [s.item.id, s.count] if s else "-")
	return " ".join(parts)

func test_add_and_stack() -> void:
	var inv := Inventory.new(4)
	check(inv.add(WOOD, 150) == 0 and describe(inv) == "wood:99 wood:51 - -", "add splits into stacks of 99")
	check(inv.add(WOOD, 10) == 0 and describe(inv) == "wood:99 wood:61 - -", "add tops up before using a new slot")
	check(inv.add(AXE, 2) == 0 and describe(inv) == "wood:99 wood:61 stone_axe:1 stone_axe:1", "tools do not stack")
	check(inv.add(STONE, 5) == 5, "a full inventory returns what did not fit")
	var small := Inventory.new(3)
	check(small.add(WOOD, 5, [2, 0]) == 0 and describe(small) == "- - wood:5", "add follows the slot order")

func test_remove() -> void:
	var inv := Inventory.new(3)
	inv.add(WOOD, 5, [0])
	inv.add(WOOD, 5, [2])
	check(inv.remove(WOOD, 7) and describe(inv) == "wood:3 - -", "remove takes from the last slots first")
	check(not inv.remove(WOOD, 4) and describe(inv) == "wood:3 - -", "remove with too few changes nothing")

func test_move() -> void:
	var inv := Inventory.new(4)
	inv.add(WOOD, 98, [0])
	inv.add(WOOD, 5, [1])
	inv.add(STONE, 4, [2])
	inv.move(1, 0)
	check(describe(inv) == "wood:99 wood:4 stone:4 -", "drop on the same item merges what fits")
	inv.move(2, 0)
	check(describe(inv) == "stone:4 wood:4 wood:99 -", "drop on a different item swaps")
	inv.move(0, 3)
	check(describe(inv) == "- wood:4 wood:99 stone:4", "drop on an empty slot moves")
	inv.move(2, 0, 10)
	check(describe(inv) == "wood:10 wood:4 wood:89 stone:4", "moving part of a stack")

func test_split_transfer_sort() -> void:
	var inv := Inventory.new(6)
	inv.add(WOOD, 7, [0])
	inv.split(0, [3, 4])
	check(describe(inv) == "wood:4 - - wood:3 - -", "split moves half to the first empty slot in order")
	inv.add(WOOD, 2, [5])
	inv.transfer(0, [3, 4, 5])
	check(describe(inv) == "- - - wood:7 - wood:2", "transfer tops up the first matching stack in the targets")
	inv.add(STONE, 5, [1])
	inv.add(AXE, 1, [2])
	inv.add(WOOD, 4, [4])
	inv.sort_range(2, 6)
	check(describe(inv) == "- stone:5 stone_axe:1 wood:13 - -", "sort merges and orders tools first, outside the range untouched")

func test_recipe() -> void:
	var inv := Inventory.new(3)
	inv.add(WOOD, 7)
	inv.add(STONE, 5)
	check(AXE_RECIPE.costs(2) == {WOOD: 6, STONE: 4}, "costs scale with the amount")
	check(AXE_RECIPE.max_crafts(inv) == 2, "max_crafts is limited by the scarcest input")
	check(inv.space_for(WOOD) == 92 + 99 and inv.space_for(AXE) == 1, "space_for counts top-ups and empty slots")

func reset_player() -> void:
	var inv := PlayerData.inventory
	for i in inv.size():
		inv.slots[i] = null
	inv.changed.emit()
	PlayerData.select(0)

func test_player_data() -> void:
	reset_player()
	PlayerData.give(WOOD, 3)
	PlayerData.give(AXE)
	check(PlayerData.inventory.get_stack(PlayerData.HOTBAR).item == WOOD, "resources go to the bag first")
	check(PlayerData.inventory.get_stack(0).item == AXE and PlayerData.held() == AXE, "tools go to the hotbar first")
	PlayerData.select(-1)
	check(PlayerData.selected == PlayerData.HOTBAR - 1, "hotbar selection wraps around")
	PlayerData.quick_move(0)
	check(PlayerData.inventory.get_stack(0) == null and PlayerData.inventory.count(AXE) == 1, "shift+click sends a hotbar item to the bag")
	reset_player()

func test_crafting_queue() -> void:
	reset_player()
	PlayerData.give(WOOD, 7)
	PlayerData.give(STONE, 5)
	check(not Crafting.enqueue(AXE_RECIPE, 3), "cannot queue more than you can pay for")
	check(Crafting.enqueue(AXE_RECIPE, 2), "queue 2 axes")
	check(PlayerData.inventory.count(WOOD) == 1 and PlayerData.inventory.count(STONE) == 1, "queuing takes the ingredients straight away")
	Crafting._process(1.0)
	check(PlayerData.inventory.count(AXE) == 0 and Crafting.queue[0].count == 2, "nothing arrives before the craft time")
	Crafting._process(2.1)
	check(PlayerData.inventory.count(AXE) == 1 and Crafting.queue[0].count == 1, "first axe arrives after 3 s")
	check(is_equal_approx(Crafting.queue[0].time_left, 2.9), "the 0.1 s overshoot counts towards the next item")
	check(Crafting.cancel(0) and Crafting.queue.is_empty() and PlayerData.inventory.count(WOOD) == 4 and PlayerData.inventory.count(STONE) == 3, "cancel refunds the axe not made yet")

	# Full inventory: the job waits instead of losing the item.
	Crafting.enqueue(AXE_RECIPE, 1)
	var inv := PlayerData.inventory
	var free_slot := -1
	for i in inv.size():
		if inv.get_stack(i) == null:
			inv.slots[i] = ItemStack.new(SWORD)
			free_slot = i
	Crafting._process(3.1)
	check(Crafting.queue.size() == 1 and Crafting.queue[0].waiting, "a finished craft waits while the inventory is full")
	inv.slots[free_slot] = null
	check(Crafting.queue[0].time_left == 0.0, "waiting time is not banked for the next item")
	Crafting._process(0.0)
	check(Crafting.queue.is_empty() and inv.count(AXE) == 2, "it lands as soon as there is room")

	# Cancelling when the refund does not fit keeps the job instead of destroying the ingredients.
	reset_player()
	PlayerData.give(WOOD, 3)
	PlayerData.give(STONE, 2)
	Crafting.enqueue(AXE_RECIPE, 1)
	var filled: Array[int] = []
	for i in inv.size():
		if inv.get_stack(i) == null:
			inv.slots[i] = ItemStack.new(SWORD)
			filled.append(i)
	check(not Crafting.cancel(0) and Crafting.queue.size() == 1, "cancel is refused when the refund does not fit")
	check(inv.count(WOOD) == 0 and inv.count(STONE) == 0 and inv.count(SWORD) == inv.size(), "a refused cancel leaves the inventory as it was")
	inv.slots[filled[0]] = null
	check(not Crafting.cancel(0) and inv.count(WOOD) == 0, "a refund that only partly fits is refused too")
	inv.slots[filled[1]] = null
	check(Crafting.cancel(0) and Crafting.queue.is_empty() and inv.count(WOOD) == 3 and inv.count(STONE) == 2, "cancel works once there is room")
	reset_player()

func test_slot_rules() -> void:
	var a := Inventory.new(2)
	var b := Inventory.new(2)
	b.filters = {0: func(it: ItemData) -> bool: return it == WOOD}
	a.add(STONE, 5, [0])
	a.add(WOOD, 4, [1])
	a.move_to(0, b, 0)
	check(b.get_stack(0) == null and a.get_stack(0).count == 5, "a slot rule blocks the wrong item")
	a.move_to(1, b, 0, 3)
	check(describe(a) == "stone:5 wood:1" and describe(b) == "wood:3 -", "move part of a stack into another inventory")
	a.transfer(0, [], b)
	check(describe(a) == "- wood:1" and describe(b) == "wood:3 stone:5", "transfer to another inventory picks slots that accept it")
	b.move_to(1, a, 1)
	check(describe(a) == "- stone:5" and describe(b) == "wood:3 wood:1", "drop on a different item swaps across inventories")
	check(b.space_for(STONE) == 0 and b.space_for(WOOD) == 96 + 98, "space_for respects slot rules")

func test_furnace() -> void:
	var f: Node = FURNACE_SCENE.instantiate()
	add_child(f)
	f.set_process(false)  # driven by hand below
	var inv: Inventory = f.inventory
	check(inv.add(WOOD, 2) == 0 and inv.get_stack(0).item == WOOD, "wood goes into the fuel slot by itself")
	check(inv.add(STONE, 1) == 1, "the furnace takes no stone (not fuel, nothing to smelt)")
	check(inv.add(IRON_ORE, 5) == 0 and inv.get_stack(1).count == 5, "ore goes into the input slot")
	f._process(0.1)
	check(f.is_lit() and inv.get_stack(0).count == 1 and is_equal_approx(f.burn_left, 7.9), "it lights and burns one wood")
	f._process(3.95)
	check(inv.get_stack(2) != null and inv.get_stack(2).item == INGOT and inv.get_stack(1).count == 3, "2 iron ore make 1 ingot in 4 s")
	f._process(4.0)
	check(inv.get_stack(2).count == 2 and inv.get_stack(1).count == 1, "second ingot")
	f._process(1.0)
	check(not f.is_lit() and f.status().begins_with("Needs 2 Iron Ore") and inv.get_stack(0).count == 1, "1 ore is not enough: it stops and keeps its wood")
	var burn: float = f.burn_left
	f._process(5.0)
	check(f.burn_left == burn, "no fuel burns while it is idle")
	inv.slots[2].count = INGOT.max_stack
	inv.add(IRON_ORE, 1)
	f._process(0.1)
	check(not f.is_lit() and f.status() == "Output is full.", "a full output stops it")
	inv.slots[2].count = 2

	reset_player()
	f.item = FURNACE_ITEM
	var full := PlayerData.inventory
	for i in full.size():
		full.slots[i] = ItemStack.new(AXE)
	check(not f.pick_up() and is_instance_valid(f) and inv.get_stack(2).count == 2, "pick up is refused when it all doesn't fit")
	reset_player()
	check(f.pick_up(), "pick up works with room")
	check(full.count(FURNACE_ITEM) == 1 and full.count(INGOT) == 2 and full.count(WOOD) == 1 and full.count(IRON_ORE) == 2, "pick up returns the furnace and everything in it")
	await get_tree().process_frame
	check(not is_instance_valid(f), "the picked-up furnace is gone")
	reset_player()

# Gold ingot in the furnace, and the iron pickaxe and sword: recipes, sell value, damage.
func test_iron_gold_gear() -> void:
	var f: Node = FURNACE_SCENE.instantiate()
	add_child(f)
	f.set_process(false)
	var inv: Inventory = f.inventory
	inv.add(WOOD, 1)
	check(inv.add(GOLD_ORE, 4) == 0 and inv.get_stack(1).item == GOLD_ORE, "gold ore goes into the furnace's smelt slot")
	f._process(4.9)
	check(inv.get_stack(2) == null, "no gold ingot before 5 s")
	f._process(0.2)
	check(inv.get_stack(2) != null and inv.get_stack(2).item == GOLD_INGOT and inv.get_stack(1).count == 2, "2 gold ore make 1 gold ingot in 5 s")
	check(f.info().contains("Gold Ore -> 1 Gold Ingot"), "the furnace screen lists the gold smelt")
	f.free()
	check(GOLD_INGOT.sell_value > 2 * GOLD_ORE.sell_value, "a gold ingot sells for more than the 2 ore it took")
	var market: Node = load("res://scenes/buildings/market.tscn").instantiate()
	add_child(market)
	check(market.inventory.add(GOLD_INGOT, 1) == 0 and market.info().contains("gold ingot 25"), "the Market takes gold ingots and its help text lists their price")
	market.free()

	var book: Array = Crafting.BOOK.recipes
	check(book.has(IRON_PICK_RECIPE) and book.has(IRON_SWORD_RECIPE), "the iron pickaxe and sword are in the crafting menu")
	check(IRON_PICK_RECIPE.category == Recipe.Category.TOOLS and IRON_SWORD_RECIPE.category == Recipe.Category.WEAPONS, "pickaxe under Tools, sword under Weapons")
	reset_player()
	PlayerData.give(INGOT, 3)
	PlayerData.give(WOOD, 2)
	check(IRON_PICK_RECIPE.by_hand() and IRON_PICK_RECIPE.max_crafts(PlayerData.inventory) == 1 and IRON_SWORD_RECIPE.max_crafts(PlayerData.inventory) == 1, "3 iron ingots + 2 wood pay for one of them, by hand")
	check(Crafting.enqueue(IRON_SWORD_RECIPE, 1), "queue an iron sword")
	Crafting._process(4.1)
	check(PlayerData.inventory.count(IRON_SWORD) == 1 and PlayerData.inventory.count(INGOT) == 0, "the iron sword arrives after 4 s")

	var player: Node = load("res://scenes/player.tscn").instantiate()
	var gold_rock: Node = load("res://scenes/gold_rock.tscn").instantiate()
	var skeleton: Node = load("res://scenes/skeleton.tscn").instantiate()
	reset_player()
	PlayerData.give(IRON_PICK)
	check(player._damage_to(gold_rock) == 3, "the iron pickaxe hits a gold rock for 3 (gold rock: 2 swings instead of 3)")
	check(player._damage_to(skeleton) == 1, "the pickaxe does nothing special to a skeleton")
	reset_player()
	PlayerData.give(IRON_SWORD)
	check(player._damage_to(skeleton) >= skeleton.hits, "the iron sword kills a skeleton in one hit")
	for n in [player, gold_rock, skeleton]:
		n.free()
	reset_player()

# --- Mobs ----------------------------------------------------------------

func test_mobs() -> void:
	reset_player()
	PlayerData.coins = 0
	var world: Node = load("res://scenes/world.tscn").instantiate()
	add_child(world)
	for i in 5:
		await get_tree().physics_frame
	world.get_node("Spawner").set_process(false)
	var player: Node2D = world.get_node("Player")
	var mob: Node2D = world.get_node("Skeleton")
	for i in world.islands:
		i.objects.clear()  # trees and rocks would block the straight path
	await get_tree().physics_frame
	player.global_position = mob.global_position + Vector2(-40, 0)  # the skeleton stands at the east shore
	var start := mob.global_position.distance_to(player.global_position)
	for i in 30:
		await get_tree().physics_frame
	check(mob.global_position.distance_to(player.global_position) < start - 10, "a skeleton in sight chases the player")
	for i in 120:
		await get_tree().physics_frame
	check(PlayerData.health < PlayerData.MAX_HEALTH, "a skeleton touching the player costs hearts")
	check(PlayerData.health >= PlayerData.MAX_HEALTH - 2, "hearts are lost one per second at most (grace period)")
	# Dying: back at the spawn point with full hearts and 10% fewer coins.
	PlayerData.coins = 50
	player.invulnerable = 0.0
	PlayerData.health = 1
	player.hurt(mob.global_position)
	check(PlayerData.health == PlayerData.MAX_HEALTH and PlayerData.coins == 45, "dying refills hearts and costs 10% of the coins")
	check(player.global_position == player.spawn_point, "dying sends the player back to the base")
	# Killing it drops 2-4 coins that the player picks up.
	PlayerData.coins = 0
	player.global_position = mob.global_position
	mob.take_hit(3)
	for i in 90:
		await get_tree().physics_frame
	check(PlayerData.coins >= 2 and PlayerData.coins <= 4, "a dead skeleton drops 2-4 coins the player picks up (got %d)" % PlayerData.coins)
	check(not is_instance_valid(mob) or mob.is_queued_for_deletion(), "the skeleton is gone")
	var spawner: Node = world.get_node("Spawner")
	var mobs := func() -> int: return get_tree().get_nodes_in_group("mobs").size()
	check(spawner.spawn_mob() and mobs.call() == 1, "the spawner puts a new skeleton on land")
	spawner._mob_time = spawner.mob_interval
	spawner._process(0.0)
	check(mobs.call() == 2, "the timed spawn adds a skeleton")
	spawner._mob_time = spawner.mob_interval
	spawner._process(0.0)
	check(mobs.call() == 2, "no more than max_mobs skeletons")
	world.queue_free()
	await get_tree().process_frame
	PlayerData.coins = 0

# --- Island 2: bridge, gold rocks, skeletons ----------------------------------

func test_island_2() -> void:
	reset_player()
	PlayerData.coins = 0
	var world: Node = load("res://scenes/world.tscn").instantiate()
	add_child(world)
	for i in 5:
		await get_tree().physics_frame
	var spawner: Node = world.get_node("Spawner")
	spawner.set_process(false)
	var gap := Vector2i(15, 5)
	check(not world.is_land(gap) and world.is_land(Vector2i(14, 5)) and world.is_land(Vector2i(20, 5)), "island 2 is separate land across the water")
	# The Market sells only what you put in and confirm; bridge blocks are crafted for coins.
	var market: Node = MARKET_ITEM.building.instantiate()
	world.buildings.add_child(market)
	market.global_position = world.cell_center(Vector2i(8, 8))
	check(market.inventory.accepts(0, GOLD_ORE) and not market.inventory.accepts(0, FURNACE_ITEM), "the market takes only items that sell")
	PlayerData.coins = 0
	market.inventory.add(GOLD_ORE, 5)
	var ui: Control = market.controls()
	add_child(ui)
	for i in 2:
		await get_tree().process_frame
	check(PlayerData.coins == 0 and market.inventory.count(GOLD_ORE) == 5, "nothing is sold until Sell is pressed")
	var slider: HSlider = ui.get_child(0)
	check(slider.max_value == 5 and (ui.get_child(1) as Label).text == "Sell 1 for 10 coins", "the slider goes up to the stack and shows the price")
	slider.value = 3
	await get_tree().process_frame
	check((ui.get_child(1) as Label).text == "Sell 3 for 30 coins", "the label follows the slider")
	(ui.get_child(2) as Button).pressed.emit()
	check(PlayerData.coins == 30 and market.inventory.count(GOLD_ORE) == 2, "Sell pays the chosen amount and keeps the rest")
	check(not market.sell(9) and PlayerData.coins == 30, "selling more than is there is refused")
	(ui.get_child(3) as Button).pressed.emit()
	check(PlayerData.coins == 50 and market.inventory.get_stack(0) == null, "Sell all pays for the whole stack")
	ui.queue_free()
	PlayerData.coins = 1
	check(not Crafting.can_queue(BLOCK_RECIPE, 1), "a bridge block needs 2 coins")
	PlayerData.coins = 13
	check(Crafting.enqueue(BLOCK_RECIPE, 6) and PlayerData.coins == 1, "queuing 6 bridge blocks takes 12 coins")
	check(Crafting.cancel(0) and PlayerData.coins == 13, "cancelling gives the coins back")
	Crafting.enqueue(BLOCK_RECIPE, 6)
	for i in 8:
		Crafting._process(1.0)
	check(PlayerData.inventory.count(BLOCK) == 6 and Crafting.queue.is_empty(), "the bridge blocks are crafted")
	var player: Node2D = world.get_node("Player")
	var placer: Node = world.get_node("Placer")
	select_item(BLOCK)
	player.global_position = world.cell_center(Vector2i(14, 5))
	check(not placer.can_place(Vector2i(17, 5)), "a bridge block needs land next to it")
	for x in range(15, 20):
		player.global_position = world.cell_center(Vector2i(x - 1, 5))
		check(placer.place(Vector2i(x, 5)), "a bridge block goes on water next to land (%d)" % x)
	check(PlayerData.inventory.count(BLOCK) == 1 and not placer.can_place(Vector2i(20, 5)), "the blocks are used up and land is not water")
	await get_tree().physics_frame
	player.global_position = world.cell_center(Vector2i(14, 5))
	Input.action_press("move_right")
	for i in 130:
		await get_tree().physics_frame
	Input.action_release("move_right")
	check(player.global_position.x > world.cell_center(Vector2i(20, 5)).x, "the player walks across the finished bridge")
	world.get_node("Skeleton").free()  # it would hurt and push the player mid-swing
	player.knock = Vector2.ZERO  # a touch on the bridge walk would still push them off the rock
	var gold: Array = world.islands[1].objects.get_children().filter(func(n: Node) -> bool: return n.drop == GOLD_ORE)
	check(gold.size() >= 1, "island 2 has gold rocks")
	reset_player()
	await stand_next_to(player, gold[0])
	for i in 4:
		await swing(player, "right")
	check(PlayerData.inventory.count(GOLD_ORE) == 0, "a gold rock takes 5 hits by hand")
	await swing(player, "right")
	check(PlayerData.inventory.count(GOLD_ORE) == 2, "a gold rock gives 2 gold ore")
	var island_2: Node2D = world.islands[1]
	var before: int = island_2.objects.get_used_cells().size()
	check(spawner.spawn(1) and island_2.objects.get_used_cells().size() == before + 1, "regrowth works on island 2")
	for m in get_tree().get_nodes_in_group("mobs"):
		check(island_2.data.get_cell_source_id(world.cell_at(m.global_position)) != -1, "skeletons start on island 2")
	for m in get_tree().get_nodes_in_group("mobs"):
		m.free()
	for i in 10:
		spawner.spawn_mob()
	for m in get_tree().get_nodes_in_group("mobs"):
		check(world.is_land(world.cell_at(m.global_position)), "spawned skeletons stand on land")
	world.queue_free()
	await get_tree().process_frame
	PlayerData.coins = 0

# --- Droids ----------------------------------------------------------------

func droid_count() -> int:
	return get_tree().get_nodes_in_group("droids").size()

func test_droids() -> void:
	reset_player()
	Droid.view = Droid.View.NORMAL
	var world: Node = load("res://scenes/world.tscn").instantiate()
	add_child(world)
	for i in 5:
		await get_tree().physics_frame
	world.get_node("Spawner").set_process(false)
	for m in get_tree().get_nodes_in_group("mobs"):
		m.free()
	var player: Node2D = world.get_node("Player")
	var placer: Node = world.get_node("Placer")
	var hud: CanvasLayer = world.get_node("HUD")
	var shots := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shots="):
			shots = arg.trim_prefix("--shots=")

	# Craft one: 2 iron ingots + 1 gold ingot, Machines tab.
	check(Crafting.BOOK.recipes.has(DROID_RECIPE) and DROID_RECIPE.category == Recipe.Category.MACHINES, "the droid is in the Machines tab")
	PlayerData.give(INGOT, 4)
	PlayerData.give(GOLD_INGOT, 2)
	check(Crafting.enqueue(DROID_RECIPE, 2), "queue 2 droids")
	for i in 13:
		Crafting._process(1.0)
	check(PlayerData.inventory.count(DROID_ITEM) == 2 and PlayerData.inventory.count(INGOT) == 0, "2 droids crafted")

	# Place one: it works on the island it was placed on. The placement ghost does nothing.
	select_item(DROID_ITEM)
	await get_tree().physics_frame
	await get_tree().physics_frame
	check(placer.ghost != null and droid_count() == 0, "a droid in hand shows a ghost, which is not a working droid")
	var home: Vector2i = world.cell_at(player.global_position)
	var cell := free_cell_near(world, placer, home)
	check(placer.place(cell) and droid_count() == 1 and PlayerData.inventory.count(DROID_ITEM) == 1, "place a droid")
	var d1: Droid = get_tree().get_nodes_in_group("droids")[0]
	check(d1.island == world.islands[0] and d1.get_parent() == world.droids and world.building_at(cell) == null, "it works island 1 and is not a building on its cell")
	check(world.is_free(cell), "it blocks nothing")

	# It gathers on its own and brings what it gets to the player.
	var gathered := func() -> int: return PlayerData.inventory.count(WOOD) + PlayerData.inventory.count(STONE) + PlayerData.inventory.count(IRON_ORE) + PlayerData.inventory.count(BERRIES)
	await fast_until(func() -> bool: return d1.state == Droid.State.GATHER, 20000)
	check(d1.state == Droid.State.GATHER and d1.target.get_parent() == world.islands[0].objects, "it flies to a tree or rock on its island and works on it")
	await fast_until(func() -> bool: return gathered.call() > 0, 60000)
	check(gathered.call() >= Droid.CAPACITY, "it brings the player a full load (%d items)" % gathered.call())
	check(d1.carried.is_empty(), "it hands over everything it carried")

	# A second droid never works the same tree or rock.
	select_item(DROID_ITEM)
	player.global_position = d1.global_position
	cell = free_cell_near(world, placer, world.cell_at(player.global_position))
	check(placer.place(cell) and droid_count() == 2, "place a second droid")
	var d2: Droid = get_tree().get_nodes_in_group("droids").filter(func(d: Node) -> bool: return d != d1)[0]
	await fast_until(func() -> bool: return d1.state == Droid.State.GATHER and d2.state == Droid.State.GATHER, 20000)
	check(d1.target != null and d2.target != null and d1.target != d2.target, "two droids work different trees or rocks")
	# The player takes a droid's tree or rock from under it: it moves on, without engine errors.
	var stolen: Node = d1.target
	stolen.take_hit(99)
	await get_tree().process_frame
	await get_tree().process_frame
	check(not is_instance_valid(stolen) and (d1.target == null or d1.target != stolen), "a droid whose target is gone picks another one")

	# The Droids menu: R opens it, it counts them, and Small / Hidden apply to all of them.
	hud._input(action_event("droids"))
	await get_tree().process_frame
	var menu: Control = hud.get_node("DroidsScreen")
	check(menu.visible and PlayerData.menu_open, "R opens the Droids menu")
	check((menu.find_child("Summary", true, false) as Label).text == "2 droids: 2 on island 1", "it counts the droids per island")
	check((menu.find_child("List", true, false) as Label).text.contains("gathering"), "it says what they are doing")
	(menu.find_child("Small", true, false) as Button).button_pressed = true
	await get_tree().process_frame
	check(Droid.view == Droid.View.SMALL and d1.scale == Vector2(0.5, 0.5) and d2.scale == Vector2(0.5, 0.5), "Small shrinks every droid")
	if shots != "":
		hud._input(action_event("droids"))
		await get_tree().process_frame
		await save_shot(shots + "/droids_world.png")
		hud._input(action_event("droids"))
		await get_tree().process_frame
		await save_shot(shots + "/droids_menu.png")
	(menu.find_child("Hidden", true, false) as Button).button_pressed = true
	await get_tree().process_frame
	check(not d1.visible and not d2.visible, "Hidden hides every droid")
	var before: int = gathered.call()
	await fast_until(func() -> bool: return gathered.call() > before, 60000)
	check(gathered.call() > before, "hidden droids keep working")
	(menu.find_child("Normal", true, false) as Button).button_pressed = true
	await get_tree().process_frame
	check(d1.visible and d1.scale == Vector2.ONE, "Normal shows them again")

	# Call all back: refused while they don't fit, then they come home with what they carry.
	var inv := PlayerData.inventory
	var filled: Array[int] = []
	for i in inv.size():
		if inv.get_stack(i) == null:
			inv.slots[i] = ItemStack.new(AXE)
			filled.append(i)
	(menu.find_child("Recall", true, false) as Button).pressed.emit()
	await fast_until(func() -> bool: return d1.global_position.distance_to(player.global_position) <= Droid.HAND_OVER, 20000)
	for i in 30:
		await get_tree().process_frame
	check(droid_count() == 2 and is_instance_valid(d1) and d1.state == Droid.State.RECALL, "with a full inventory they wait instead of vanishing")
	for i in filled:
		inv.slots[i] = null
	inv.changed.emit()
	await fast_until(func() -> bool: return droid_count() == 0, 20000)
	check(droid_count() == 0 and inv.count(DROID_ITEM) == 2, "once there is room, both droids are back in the inventory")
	check((menu.find_child("Recall", true, false) as Button).disabled, "Call all back is greyed out with no droids")
	hud._input(action_event("droids"))
	await get_tree().process_frame
	check(not menu.visible and not PlayerData.menu_open, "R closes the Droids menu")
	Droid.view = Droid.View.NORMAL
	world.queue_free()
	await get_tree().process_frame
	reset_player()

# --- Island 3 and the Stone Golem --------------------------------------------

func test_golem() -> void:
	reset_player()
	PlayerData.coins = 0
	PlayerData.has_won = false
	PlayerData.health = PlayerData.MAX_HEALTH
	var world: Node = load("res://scenes/world.tscn").instantiate()
	add_child(world)
	for i in 5:
		await get_tree().physics_frame
	var spawner: Node = world.get_node("Spawner")
	spawner.set_process(false)
	for m in get_tree().get_nodes_in_group("mobs"):
		m.free()
	var player: Node2D = world.get_node("Player")
	var hud: CanvasLayer = world.get_node("HUD")
	var golem: Golem = world.get_node("Golem")
	var shots := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shots="):
			shots = arg.trim_prefix("--shots=")
	var notices: Array[String] = []
	var listen := func(t: String) -> void: notices.append(t)
	PlayerData.notice.connect(listen)

	# Island 3: an arena past island 2, across water, where nothing regrows and no skeleton appears.
	var arena: Node2D = world.islands[2]
	check(world.islands.size() == 3 and arena.arena and world.island_at(Vector2i(41, 5)) == arena, "island 3 is the arena")
	check(world.is_land(Vector2i(36, 5)) and not world.is_land(Vector2i(33, 5)) and world.is_land(Vector2i(30, 5)), "water between island 2 and island 3 (a bridge to build)")
	check(arena.objects.get_used_cells().is_empty(), "the arena is bare")
	spawner._time = spawner.interval
	spawner._process(0.01)
	check(arena.objects.get_used_cells().is_empty(), "nothing regrows in the arena")
	for i in 20:
		spawner.spawn_mob()
	check(get_tree().get_nodes_in_group("mobs").all(func(m: Node2D) -> bool: return world.island_at(world.cell_at(m.global_position)) != arena), "no skeletons spawn in the arena")
	for m in get_tree().get_nodes_in_group("mobs"):
		m.free()
	check(world.island_at(world.cell_at(golem.global_position)) == arena, "the Golem stands on island 3")

	# It sleeps until you come close; then the boss bar shows.
	await get_tree().process_frame
	check(golem.state == Golem.State.SLEEP and not hud.boss_bar.visible, "the Golem sleeps and there is no boss bar")
	player.global_position = golem.global_position + Vector2(-70, 0)
	for i in 3:
		await get_tree().physics_frame
	await get_tree().process_frame
	check(golem.awake() and hud.boss_bar.visible, "coming close wakes it and shows the boss bar")
	golem.set_physics_process(false)  # driven by hand from here
	player.set_physics_process(false)

	# Only the iron sword hurts it.
	reset_player()
	PlayerData.give(SWORD)
	golem.take_hit(player._damage_to(golem))
	check(golem.hits == 30 and notices.has("Clink! Only an iron sword hurts the Golem."), "a stone sword only clinks, and says why")
	golem.take_hit(1)
	check(golem.hits == 30, "bare hands do nothing")
	reset_player()
	PlayerData.give(IRON_SWORD)
	golem.take_hit(player._damage_to(golem))
	check(golem.hits == 27, "the iron sword hits it for 3")

	# Slam: shown for a second, then 2 hearts if you are inside the circle.
	player.global_position = golem.global_position + Vector2(-20, 0)
	player.invulnerable = 0.0
	golem._start(Golem.State.SLAM)
	golem._physics_process(Golem.SLAM_WINDUP * 0.5)
	check(PlayerData.health == 5 and golem.state == Golem.State.SLAM, "nothing lands during the slam's wind-up")
	if shots != "":
		await save_shot(shots + "/golem_slam.png")
	golem._physics_process(Golem.SLAM_WINDUP * 0.6)
	check(PlayerData.health == 3 and golem.state == Golem.State.CHASE, "the slam takes 2 hearts inside the circle")
	player.global_position = golem.global_position + Vector2(-Golem.SLAM_RADIUS - 8, 0)
	player.invulnerable = 0.0
	golem._start(Golem.State.SLAM)
	golem._physics_process(Golem.SLAM_WINDUP + 0.1)
	check(PlayerData.health == 3, "stepping out of the circle dodges it")

	# Throw: a boulder lands where you stood, a second later.
	player.invulnerable = 0.0
	var boulder: Node2D = golem.throw_at(player.global_position)
	if shots != "":
		for i in 30:
			await get_tree().process_frame
		await save_shot(shots + "/golem_throw.png")
	await fast_until(func() -> bool: return boulder.landed, 3000)
	check(PlayerData.health == 2, "a boulder that lands on you takes 1 heart")
	player.invulnerable = 0.0
	boulder = golem.throw_at(player.global_position + Vector2(40, 0))
	await fast_until(func() -> bool: return boulder.landed, 3000)
	check(PlayerData.health == 2, "a boulder that lands next to you misses")

	# At half health it calls 2 skeletons, once.
	for i in 4:
		golem.take_hit(3)
	check(golem.hits == 15 and get_tree().get_nodes_in_group("mobs").size() == 2 and notices.has("The Golem calls for help!"), "at half health it calls 2 skeletons")
	golem.take_hit(3)
	check(get_tree().get_nodes_in_group("mobs").size() == 2, "only once")
	get_tree().get_nodes_in_group("mobs")[0].free()  # one killed, one still about

	# Dying resets the fight: full health, asleep at home. So does running off the island.
	golem.global_position += Vector2(10, 10)
	player.invulnerable = 0.0
	player.hurt(golem.global_position, 5)
	check(golem.state == Golem.State.SLEEP and golem.hits == 30 and golem.global_position == golem.home and not golem.summoned, "the player dying resets the Golem")
	await get_tree().process_frame
	check(get_tree().get_nodes_in_group("mobs").is_empty() and golem.minions.is_empty(), "and the skeletons it called go away, so retries don't pile them up")
	check(player.global_position == player.spawn_point and PlayerData.health == 5, "and the player is back at base with full hearts")
	golem.state = Golem.State.CHASE
	golem.hits = 12
	player.global_position = golem.home + Vector2(-Golem.LEASH - 10, 0)
	golem._physics_process(0.016)
	check(golem.state == Golem.State.SLEEP and golem.hits == 30, "leaving the island resets it too")

	# Beating it: the Golem core, 50 coins, and the win screen, which Keep playing closes.
	golem.state = Golem.State.CHASE
	golem.hits = 3
	reset_player()
	PlayerData.give(IRON_SWORD)
	PlayerData.coins = 0
	golem.take_hit(player._damage_to(golem))
	await get_tree().process_frame
	var win: Control = hud.get_node("WinScreen")
	check(golem.state == Golem.State.DEAD and PlayerData.has_won, "the iron sword beats the Golem")
	check(PlayerData.inventory.count(GOLEM_CORE) == 1 and PlayerData.coins == 50, "it gives the Golem core and 50 coins")
	check(win.visible and PlayerData.menu_open and (win.find_child("Time", true, false) as Label).text.begins_with("You defeated the Stone Golem after"), "the win screen shows, with the play time")
	if shots != "":
		await save_shot(shots + "/win.png")
	(win.find_child("KeepPlaying", true, false) as Button).pressed.emit()
	await get_tree().process_frame
	check(not win.visible and not PlayerData.menu_open, "Keep playing closes it and the game goes on")
	PlayerData.win()
	await get_tree().process_frame
	check(not win.visible, "the win screen shows only once")
	await fast_until(func() -> bool: return world.get_node_or_null("Golem") == null, 3000)  # not the freed golem itself
	await get_tree().process_frame
	check(not is_instance_valid(golem) and not hud.boss_bar.visible, "the Golem crumbles and the boss bar goes")

	PlayerData.notice.disconnect(listen)
	PlayerData.has_won = false
	PlayerData.coins = 0
	world.queue_free()
	await get_tree().process_frame
	reset_player()

# --- Berries ---------------------------------------------------------------

func test_berries() -> void:
	reset_player()
	PlayerData.health = PlayerData.MAX_HEALTH
	var world: Node = load("res://scenes/world.tscn").instantiate()
	add_child(world)
	for i in 5:
		await get_tree().physics_frame
	world.get_node("Spawner").set_process(false)
	for m in get_tree().get_nodes_in_group("mobs"):
		m.free()
	var player: Node2D = world.get_node("Player")
	var spawner: Node = world.get_node("Spawner")
	var shots := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shots="):
			shots = arg.trim_prefix("--shots=")

	# Berry bushes grow on the starting island, and come back there with regrowth.
	var bushes: Array = world.islands[0].objects.get_children().filter(func(n: Node) -> bool: return n.drop == BERRIES)
	check(bushes.size() == 3, "island 1 starts with 3 berry bushes")
	check(spawner.weights.has(5) and not spawner.gold_weights.has(5), "berry bushes regrow on island 1 only")
	check(BERRIES.kind == ItemData.Kind.FOOD and BERRIES.heals == 1 and BERRIES.sell_value == 1, "berries are food: 1 heart, sell for 1 coin")
	var market: Node = MARKET_ITEM.building.instantiate()
	check(market.inventory.accepts(0, BERRIES) and market.info().contains("berries 1"), "the Market takes berries and lists their price")
	market.free()

	# One swing by hand picks a bush: 2 berries, straight to the hotbar so they are ready to eat.
	var bush: Node2D = bushes[0]
	await stand_next_to(player, bush)
	await swing(player, "right")
	await get_tree().physics_frame
	check(PlayerData.inventory.count(BERRIES) == 2 and PlayerData.inventory.get_stack(0).item == BERRIES, "a bush gives 2 berries, into the hotbar")
	check(not is_instance_valid(bush), "the picked bush is gone")

	# Eating: only while holding food and missing hearts.
	PlayerData.select(0)
	check(not PlayerData.eat() and PlayerData.inventory.count(BERRIES) == 2, "at full hearts nothing is eaten")
	PlayerData.health = 3
	check(PlayerData.eat() and PlayerData.health == 4 and PlayerData.inventory.count(BERRIES) == 1, "eating a berry gives 1 heart and uses it")
	player.want_attack = true
	await get_tree().physics_frame
	check(PlayerData.health == 5 and PlayerData.inventory.count(BERRIES) == 0 and not player.swinging, "holding berries while hurt, a click eats one instead of swinging")
	PlayerData.give(BERRIES, 2)
	player.want_attack = true
	await get_tree().physics_frame
	check(PlayerData.inventory.count(BERRIES) == 2 and player.swinging, "at full hearts the click swings as usual")
	while player.swinging:
		await get_tree().process_frame
	# A machine there still opens: the click only eats when it would otherwise swing.
	var furnace: Node2D = FURNACE_SCENE.instantiate()
	world.buildings.add_child(furnace)
	var face: String = player._aim()  # wherever the (headless) mouse points
	furnace.global_position = player.global_position + player.CHEST + player.DIRS[face] * player.REACH + Vector2(0, 4)
	await get_tree().physics_frame
	PlayerData.health = 3
	player.want_attack = true
	await get_tree().physics_frame
	check(PlayerData.menu_open and PlayerData.health == 3 and PlayerData.inventory.count(BERRIES) == 2, "holding berries while hurt, a click on a machine opens it instead of eating")
	world.get_node("HUD").open(null)
	furnace.free()
	PlayerData.health = 5
	PlayerData.health = 2
	PlayerData.give(SWORD)
	PlayerData.select(1)
	check(PlayerData.held() == SWORD and not PlayerData.eat() and PlayerData.health == 2, "food in another slot is not eaten")
	var inv := Inventory.new(2)
	inv.add(BERRIES, 1)
	inv.add(WOOD, 1)
	inv.sort_range(0, 2)
	check(describe(inv) == "wood:1 berries:1", "Sort puts food after resources")

	if shots != "":
		PlayerData.select(0)
		PlayerData.health = 3
		PlayerData.eat()
		player.global_position = bushes[1].global_position + Vector2(-14, 4)
		for i in 20:
			await get_tree().process_frame
		await save_shot(shots + "/berries.png")

	PlayerData.health = PlayerData.MAX_HEALTH
	world.queue_free()
	await get_tree().process_frame
	reset_player()

# --- In the real world scene -----------------------------------------------

func swing(player: Node, face: String) -> void:
	await get_tree().physics_frame
	player._swing(face)
	while player.swinging:
		await get_tree().process_frame

# Stand left of the target so a swing to the right lands on it.
func stand_next_to(player: Node2D, target: Node2D) -> void:
	player.global_position = target.global_position + Vector2(-12, 3)
	await get_tree().physics_frame

func test_world() -> void:
	var world: Node = load("res://scenes/world.tscn").instantiate()
	add_child(world)
	for i in 5:  # scene tiles (trees, rocks) are instanced a frame or two after the layer enters the tree
		await get_tree().physics_frame
	var player: Node2D = world.get_node("Player")
	var hud: CanvasLayer = world.get_node("HUD")
	world.get_node("Spawner").set_process(false)  # regrowth is tested on its own below
	world.get_node("Skeleton").free()  # mobs have their own test; here they would hurt the player mid-test
	var objects: TileMapLayer = world.get_node("Island1/Objects")
	var trees: Array = objects.get_children().filter(func(n: Node) -> bool: return n.drop == WOOD)
	var rocks: Array = objects.get_children().filter(func(n: Node) -> bool: return n.drop == STONE)
	check(trees.size() >= 2 and rocks.size() >= 1, "world has trees and rocks")

	var shots := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shots="):
			shots = arg.trim_prefix("--shots=")

	# Bare hands: 3 swings per tree.
	var tree1: Node2D = trees[0]
	await stand_next_to(player, tree1)
	await swing(player, "right")
	await swing(player, "right")
	check(is_instance_valid(tree1) and tree1.hits == 1, "bare hands do 1 damage to a tree")
	await swing(player, "right")
	await get_tree().process_frame
	check(not is_instance_valid(tree1), "tree is gone after 3 bare-hand swings")
	check(PlayerData.inventory.count(WOOD) == 3, "a tree gives 3 wood")

	# Rock for stone.
	var rock: Node2D = rocks[0]
	await stand_next_to(player, rock)
	for i in 3:
		await swing(player, "right")
	check(PlayerData.inventory.count(STONE) == 3, "a rock gives 3 stone")

	# Craft an axe through the crafting screen (Q).
	var screen: Control = hud.get_node("InventoryScreen")
	var crafting: Control = hud.get_node("CraftingScreen")
	Input.parse_input_event(action_event("crafting"))
	await get_tree().process_frame
	check(crafting.visible and not screen.visible and PlayerData.menu_open, "Q opens the crafting screen")
	var start_pos := player.global_position
	Input.action_press("move_right")
	for i in 5:
		await get_tree().physics_frame
	Input.action_release("move_right")
	check(player.global_position == start_pos, "the player stands still while a menu is open")

	var grid: GridContainer = crafting.find_child("Grid", true, false)
	var search: LineEdit = crafting.find_child("Search", true, false)
	check(grid.get_child_count() == Crafting.recipes().size(), "All shows every recipe")
	crafting._categories[Recipe.Category.TOOLS].button_pressed = true
	await get_tree().process_frame
	check(grid.get_child_count() == 3, "Tools shows the axe and both pickaxes")
	search.text = "pick"
	search.text_changed.emit("pick")
	await get_tree().process_frame
	check(grid.get_child_count() == 2, "search finds both pickaxes")
	search.text = "stone pick"
	search.text_changed.emit("stone pick")
	await get_tree().process_frame
	check(grid.get_child_count() == 1 and grid.get_child(0).tooltip_text == "Stone Pickaxe", "a longer search finds just the stone pickaxe")
	search.text = "zzz"
	search.text_changed.emit("zzz")
	await get_tree().process_frame
	check(grid.get_child_count() == 0 and crafting.find_child("NoMatches", true, false).visible, "search with no hits says so")
	crafting._categories[Recipe.Category.WEAPONS].button_pressed = true
	await get_tree().process_frame
	check(search.text == "" and grid.get_child_count() == 2, "picking a category clears the search (Weapons: both swords)")

	crafting._categories[Recipe.Category.TOOLS].button_pressed = true
	await get_tree().process_frame
	var axe_tile: Button = crafting._tiles[AXE_RECIPE]
	var pick_tile: Button = crafting._tiles[PICK_RECIPE]
	check(axe_tile.modulate.a == 1.0 and pick_tile.modulate.a == 1.0, "recipes you can afford are bright")
	pick_tile.button_pressed = true
	await get_tree().process_frame
	var craft_button: Button = crafting.find_child("Craft", true, false)
	var table: GridContainer = crafting.find_child("Table", true, false)
	check(crafting.find_child("ItemName", true, false).text == "Stone Pickaxe" and not craft_button.disabled, "picking a tile shows it, Craft is on")
	crafting.find_child("Plus", true, false).pressed.emit()
	check(table.get_child_count() == 12 and (table.get_child(6) as Label).text == "6", "amount 2 doubles the totals")
	check((table.get_child(7) as Label).theme_type_variation == &"Missing" and craft_button.disabled, "missing wood is red and Craft is off")
	axe_tile.button_pressed = true
	await get_tree().process_frame
	check(crafting.find_child("Qty", true, false).text == "1", "picking another recipe resets the amount")
	craft_button.pressed.emit()
	check(Crafting.queue.size() == 1 and PlayerData.inventory.count(WOOD) == 0, "Craft queues the axe and takes the wood")
	check(pick_tile.modulate.a < 1.0, "the pickaxe dims once you cannot afford it")
	await get_tree().process_frame
	var queue_row: HBoxContainer = hud.get_node("CraftQueue")
	check(queue_row.get_child_count() == 1, "the queue shows at the bottom right")
	Input.parse_input_event(action_event("ui_cancel"))
	await get_tree().process_frame
	check(not crafting.visible and not PlayerData.menu_open, "Esc closes the crafting screen")
	Engine.time_scale = 10.0
	while not Crafting.queue.is_empty():
		await get_tree().process_frame
	Engine.time_scale = 1.0
	await get_tree().process_frame
	check(PlayerData.inventory.count(AXE) == 1 and PlayerData.inventory.get_stack(0).item == AXE, "the crafted axe lands in hotbar slot 1")
	check(PlayerData.inventory.count(STONE) == 1 and queue_row.get_child_count() == 0, "crafting used 2 stone and the queue is empty")

	Input.parse_input_event(action_event("inventory"))
	await get_tree().process_frame
	check(screen.visible and not hud.get_node("Hotbar").visible, "Tab opens the inventory and hides the bottom hotbar")
	# Drag the axe from hotbar slot 1 to slot 3 in the screen, then pick it with key 3.
	var slots: Array = screen.find_children("*", "Panel", true, false).filter(func(s: Node) -> bool: return s.hotbar)
	slots[2]._drop_data(Vector2.ZERO, {"inv": PlayerData.inventory, "slot": 0})
	check(PlayerData.inventory.get_stack(2).item == AXE and PlayerData.inventory.get_stack(0) == null, "drag and drop moves the axe")
	check(slots[2].icon.texture == AXE.icon and slots[0].icon.texture == null, "slots redraw after a move")
	Input.parse_input_event(action_event("inventory"))
	await get_tree().process_frame
	check(not screen.visible, "Tab closes the inventory")
	Input.parse_input_event(action_event("hotbar_3"))
	await get_tree().process_frame
	check(PlayerData.held() == AXE, "key 3 selects the axe")

	# With the axe: 2 swings per tree.
	var tree2: Node2D = trees[1]
	await stand_next_to(player, tree2)
	await swing(player, "right")
	check(is_instance_valid(tree2) and tree2.hits == 1, "the axe does 2 damage to a tree")
	await swing(player, "right")
	await get_tree().process_frame
	check(not is_instance_valid(tree2), "tree is gone after 2 axe swings")

	# The axe is no better than hands against a rock.
	var rock2: Node2D = rocks[1] if rocks.size() > 1 else null
	if rock2:
		await stand_next_to(player, rock2)
		await swing(player, "right")
		check(rock2.hits == 2, "the axe does only 1 damage to a rock")

	await test_furnace_in_world(world, player, hud)
	await test_drill_chain(world, player, hud)
	world_done = true

	if shots != "":
		PlayerData.give(STONE, 40)
		PlayerData.give(SWORD)
		world.get_node("Island1/Objects").get_child(0).set_hover(true)  # show the outline shader
		await get_tree().create_timer(0.3).timeout
		await save_shot(shots + "/game.png")
		hud.toggle(screen)
		await get_tree().create_timer(0.1).timeout
		await save_shot(shots + "/inventory.png")
		PlayerData.give(WOOD, 20)
		hud.toggle(crafting)
		crafting._categories[Recipe.Category.TOOLS].button_pressed = true
		crafting._tiles[PICK_RECIPE].button_pressed = true
		Crafting.enqueue(AXE_RECIPE, 2)
		crafting.find_child("Plus", true, false).pressed.emit()
		await get_tree().create_timer(0.2).timeout
		await save_shot(shots + "/crafting.png")
		hud.open(null)
		PlayerData.give(FURNACE_ITEM)
		PlayerData.give(IRON_ORE, 6)
		PlayerData.select(PlayerData.inventory.slots.find_custom(func(st: ItemStack) -> bool: return st != null and st.item == FURNACE_ITEM))
		player.global_position = world.cell_center(Vector2i(7, 4)) + Vector2(0, 6)
		await get_tree().physics_frame
		var placer: Node = world.get_node("Placer")
		var spot := free_cell_near(world, placer, Vector2i(7, 4))
		placer.place(spot)
		var f: Node = world.building_at(spot)
		f.inventory.add(WOOD, 3)
		f.inventory.add(IRON_ORE, 4)
		await get_tree().create_timer(1.5).timeout
		await save_shot(shots + "/furnace_world.png")
		f.interact()
		await get_tree().create_timer(0.6).timeout
		await save_shot(shots + "/furnace.png")
		hud.open(null)
		chain_drill.interact()
		await get_tree().create_timer(0.3).timeout
		await save_shot(shots + "/drill.png")

## A free cell next to `around` that the placer can reach.
func free_cell_near(world: Node, placer: Node, around: Vector2i) -> Vector2i:
	for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, -1), Vector2i(1, -1), Vector2i(-1, -1), Vector2i(2, 0)]:
		if placer.can_place(around + d):
			return around + d
	return Vector2i(-99, -99)

func shift_click(slot: Control) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	e.shift_pressed = true
	slot._gui_input(e)

func slot_holding(screen: Node, inv: Inventory, item: ItemData) -> Control:
	for s in screen.find_children("*", "Panel", true, false):
		if s.inventory == inv and s.inventory.get_stack(s.index) and s.inventory.get_stack(s.index).item == item:
			return s
	return null

func test_furnace_in_world(world: Node, player: Node2D, hud: CanvasLayer) -> void:
	var objects: TileMapLayer = world.get_node("Island1/Objects")
	var placer: Node = world.get_node("Placer")
	var inv := PlayerData.inventory

	# Iron rocks and regrowth.
	var irons: Array = objects.get_children().filter(func(n: Node) -> bool: return n.drop == IRON_ORE)
	check(irons.size() == 2, "the island starts with 2 iron rocks")
	await stand_next_to(player, irons[0])
	for i in 4:
		await swing(player, "right")
	check(inv.count(IRON_ORE) == 2, "an iron rock takes 4 hits and gives 2 iron ore")
	var before := objects.get_used_cells().size()
	check(world.get_node("Spawner").spawn(), "regrowth finds a free cell")
	check(objects.get_used_cells().size() == before + 1, "regrowth adds a tree, rock or iron rock")

	# Craft a furnace; it lands in the hotbar.
	PlayerData.give(STONE, 8)
	PlayerData.give(WOOD, 4)
	check(Crafting.enqueue(FURNACE_RECIPE), "queue a furnace (8 stone, 2 wood)")
	Engine.time_scale = 10.0
	while not Crafting.queue.is_empty():
		await get_tree().process_frame
	Engine.time_scale = 1.0
	var slot := inv.slots.find_custom(func(st: ItemStack) -> bool: return st != null and st.item == FURNACE_ITEM)
	check(slot >= 0 and slot < PlayerData.HOTBAR, "the furnace lands in the hotbar")
	PlayerData.select(slot)

	# Placing it.
	player.global_position = world.cell_center(Vector2i(7, 4)) + Vector2(0, 6)
	for i in 2:
		await get_tree().physics_frame
	check(placer.ghost != null, "holding a building shows a ghost of it")
	check(not placer.place(Vector2i(0, 0)), "can't place on water")
	check(not placer.place(world.cell_at(player.global_position)), "can't place where the player stands")
	var tree_cell: Vector2i = objects.get_used_cells()[0]
	check(not placer.place(tree_cell), "can't place on a tree or rock")
	check(not placer.place(Vector2i(13, 8)), "can't place out of reach")
	var spot := free_cell_near(world, placer, Vector2i(7, 4))
	check(placer.place(spot), "places on a free cell in reach")
	var furnace: Node2D = world.building_at(spot)
	check(furnace != null and inv.count(FURNACE_ITEM) == 0, "the furnace is in the world and used up from the hotbar")
	check(not world.is_free(spot), "a placed building fills its cell")
	await get_tree().physics_frame
	await get_tree().physics_frame
	check(placer.ghost == null, "the ghost goes away with nothing to place")

	# Clicking it opens its screen instead of swinging.
	await stand_next_to(player, furnace)
	player.use("right")
	await get_tree().process_frame
	var screen: Control = hud.get_node("MachineScreen")
	check(screen.visible and PlayerData.menu_open, "clicking the furnace opens its screen")

	var stone_slot := slot_holding(screen, inv, STONE)
	var fuel_slot: Control = screen.machine_slots[0]
	if stone_slot:
		check(not fuel_slot._can_drop_data(Vector2.ZERO, {"inv": inv, "slot": stone_slot.index}), "stone can't be dropped in the fuel slot")
	shift_click(slot_holding(screen, inv, IRON_ORE))
	shift_click(slot_holding(screen, inv, WOOD))
	check(furnace.inventory.get_stack(1).item == IRON_ORE and furnace.inventory.get_stack(0).item == WOOD, "shift+click sends ore to the input and wood to the fuel slot")
	Engine.time_scale = 10.0
	var frames := 0
	while furnace.inventory.get_stack(2) == null and frames < 600:
		await get_tree().process_frame
		frames += 1
	Engine.time_scale = 1.0
	check(furnace.inventory.get_stack(2) != null and furnace.inventory.get_stack(2).item == INGOT, "the furnace smelts an iron ingot")
	shift_click(screen.machine_slots[2])
	check(inv.count(INGOT) == 1 and furnace.inventory.get_stack(2) == null, "shift+click takes the ingot out")

	screen.find_child("PickUp", true, false).pressed.emit()
	await get_tree().process_frame
	check(not is_instance_valid(furnace) and inv.count(FURNACE_ITEM) == 1, "Pick up gives the furnace back")
	check(not screen.visible and not PlayerData.menu_open, "and closes the screen")

## Wait (at 10x speed) until `done` returns true, at most `frames` frames.
func fast_until(done: Callable, frames := 3000) -> void:
	Engine.time_scale = 10.0
	var n := 0
	while not done.call() and n < frames:
		await get_tree().process_frame
		n += 1
	Engine.time_scale = 1.0

func select_item(item: ItemData) -> void:
	PlayerData.select(PlayerData.inventory.slots.find_custom(func(st: ItemStack) -> bool: return st != null and st.item == item))

func test_drill_chain(world: Node, player: Node2D, hud: CanvasLayer) -> void:
	var objects: TileMapLayer = world.get_node("Island1/Objects")
	var placer: Node = world.get_node("Placer")
	var inv := PlayerData.inventory

	# Room for an iron rock, a drill and a furnace in a row, the player below the drill,
	# and nothing else next to the drill.
	var row := Vector2i(-99, -99)
	for c: Vector2i in world.land_cells():
		var cells := [c, c + Vector2i(1, 0), c + Vector2i(2, 0), c + Vector2i(1, 1)]
		if cells.all(func(x: Vector2i) -> bool: return world.is_free(x)) and world.object_at(c + Vector2i(1, -1)) == null \
				and world.building_at(c + Vector2i(1, -1)) == null:
			row = c
			break
	check(row.x != -99, "the island has room for a rock, a drill and a furnace in a row")
	objects.set_cell(row, 1, Vector2i.ZERO, 3)  # an iron rock
	for i in 3:
		await get_tree().physics_frame
	player.global_position = world.cell_center(row + Vector2i(1, 1))
	await get_tree().physics_frame

	PlayerData.give(INGOT, 3)
	PlayerData.give(STONE, 6)
	check(Crafting.enqueue(DRILL_RECIPE), "queue a drill (3 iron ingots, 6 stone)")
	await fast_until(func() -> bool: return Crafting.queue.is_empty())
	check(inv.count(DRILL_ITEM) == 1, "the drill is crafted")
	select_item(DRILL_ITEM)
	check(placer.place(row + Vector2i(1, 0)), "place the drill next to the iron rock")
	var drill: Node = world.building_at(row + Vector2i(1, 0))
	chain_drill = drill
	await get_tree().process_frame
	await get_tree().process_frame
	check(drill.is_working() and drill.status() == "", "the drill starts mining the iron rock")

	await fast_until(func() -> bool: return drill.inventory.get_stack(0) != null, 600)
	check(drill.inventory.get_stack(0) != null and drill.inventory.get_stack(0).item == IRON_ORE, "with no machine next to it, the ore stays in the drill")
	check(world.object_at(row) != null, "the rock is not used up")

	select_item(FURNACE_ITEM)
	check(placer.place(row + Vector2i(2, 0)), "place a furnace on the drill's other side")
	var furnace: Node = world.building_at(row + Vector2i(2, 0))
	furnace.inventory.add(WOOD, 3)
	await fast_until(func() -> bool: return furnace.inventory.get_stack(2) != null)
	check(furnace.inventory.get_stack(2) != null and furnace.inventory.get_stack(2).item == INGOT, "rock -> drill -> furnace makes an iron ingot by itself")
	check(drill.inventory.get_stack(0).count == 1, "new ore went into the furnace, not the drill")

	drill.interact()
	await get_tree().process_frame
	var screen: Control = hud.get_node("MachineScreen")
	check(screen.visible and screen.machine_slots.size() == 1 and screen.find_child("Title", true, false).text == "Drill", "clicking the drill opens the machine screen with its one slot")
	check(screen.find_child("Info", true, false).text.contains("Sends it into the Furnace"), "the drill screen says where the ore goes")
	var ore_before := inv.count(IRON_ORE)
	shift_click(screen.machine_slots[0])
	check(inv.count(IRON_ORE) == ore_before + 1 and drill.inventory.get_stack(0) == null, "shift+click takes the drill's ore")
	hud.open(null)

	objects.erase_cell(row)
	await get_tree().process_frame
	await get_tree().process_frame
	check(not drill.is_working() and drill.status().begins_with("Place it next to"), "with the rock gone, the drill stops and says why")

func action_event(action: String) -> InputEventAction:
	var e := InputEventAction.new()
	e.action = action
	e.pressed = true
	return e

func save_shot(path: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(path)
	print("saved ", path)
