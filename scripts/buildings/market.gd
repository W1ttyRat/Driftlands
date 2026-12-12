extends Building
## Put items in the Sell slot, pick an amount on the slider and press Sell: they turn into
## coins (ItemData.sell_value each). Nothing is sold until the button is pressed.

const SELL := 0

var _slider: HSlider
var _label: Label
var _button: Button
var _all_button: Button

func _init() -> void:
	inventory = Inventory.new(1)
	inventory.filters = {SELL: func(it: ItemData) -> bool: return it.sell_value > 0}

func slot_labels() -> Array[String]:
	return ["Sell"]

## The amount slider, what it would pay, and the Sell button (shown by the machine screen).
func controls() -> Control:
	var box := VBoxContainer.new()
	_slider = HSlider.new()
	_slider.custom_minimum_size = Vector2(150, 20)
	_slider.min_value = 1
	_slider.step = 1
	_label = Label.new()
	_button = Button.new()
	_button.text = "Sell"
	_button.pressed.connect(func() -> void: sell(int(_slider.value)))
	_all_button = Button.new()
	_all_button.text = "Sell all"
	_all_button.pressed.connect(func() -> void: sell(inventory.get_stack(SELL).count))
	for c in [_slider, _label, _button, _all_button]:
		box.add_child(c)
	return box

func _process(_delta: float) -> void:
	if not is_instance_valid(_slider):
		return
	var s := inventory.get_stack(SELL)
	_slider.max_value = maxi(s.count if s else 1, 1)
	_slider.editable = s != null and s.count > 1
	_button.disabled = s == null
	_all_button.disabled = s == null
	if s == null:
		_label.text = "Nothing to sell"
		return
	_label.text = "Sell %d for %d coins" % [int(_slider.value), int(_slider.value) * s.item.sell_value]

## Sells `amount` of what is in the slot. Returns false if there is not that much.
func sell(amount: int) -> bool:
	var s := inventory.get_stack(SELL)
	if s == null or amount < 1 or amount > s.count:
		return false
	PlayerData.add_coins(amount * s.item.sell_value)
	inventory.take(SELL, amount)
	return true

func working_text() -> String:
	return "You have %d coins." % PlayerData.coins

func info() -> String:
	return "Pays: wood 1, stone 1, iron ore 3, iron ingot 8, gold ore 10, gold ingot 25, berries 1. Craft bridge blocks for coins in the crafting menu (Q)."
