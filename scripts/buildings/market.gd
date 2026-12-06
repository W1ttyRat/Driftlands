extends Building
## Sells what you put in its slot for coins (ItemData.sell_value) and sells bridge blocks for coins.

const SELL := 0
const BRIDGE_BLOCK := preload("res://data/items/bridge_block.tres")
@export var block_cost := 2

func _init() -> void:
	inventory = Inventory.new(1)
	inventory.filters = {SELL: func(it: ItemData) -> bool: return it.sell_value > 0}

func _process(_delta: float) -> void:
	var s := inventory.get_stack(SELL)
	if s == null:
		return
	PlayerData.add_coins(s.item.sell_value * s.count)
	inventory.slots[SELL] = null
	inventory.changed.emit()

func slot_labels() -> Array[String]:
	return ["Sell"]

func actions() -> Array[Dictionary]:
	return [{"text": "Buy bridge block", "cost": block_cost, "call": buy_block}]

## Returns false (nothing changes) without enough coins or room in the inventory.
func buy_block() -> bool:
	if PlayerData.coins < block_cost or PlayerData.give(BRIDGE_BLOCK) > 0:
		return false
	PlayerData.add_coins(-block_cost)
	return true

func status() -> String:
	return ""

func working_text() -> String:
	return "Put items in the Sell slot. You have %d coins." % PlayerData.coins

func info() -> String:
	return "Pays: wood 1, stone 1, iron ore 3, iron ingot 8, gold ore 10. A bridge block goes on water next to land."
