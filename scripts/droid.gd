class_name Droid
extends Node2D
## A droid. Placed on an island, it flies to the nearest tree, rock or berry bush there, chops, mines or picks it
## (1 damage a second), keeps what drops, and once it carries CAPACITY items (or the island is
## empty) it flies to the player and hands them over. Then it starts again. With nothing to do it
## hovers next to the player. It flies, so water and bridges don't matter, it blocks nothing and
## nothing can hurt it. The Droids menu (R, droids_screen.gd) shrinks or hides all of them and can
## call them all back into your inventory.

enum View { NORMAL, SMALL, HIDDEN }
enum State { IDLE, GO, GATHER, DELIVER, RECALL }

## How every droid is drawn; set from the Droids menu. Hidden droids keep working.
static var view := View.NORMAL

const CAPACITY := 10      # it heads back once it carries this many items
const SPEED := 40.0       # px/s
const RECALL_SPEED := 90.0
const HIT_EVERY := 1.0    # s between hits; a droid hits for 1
const RETRY := 2.0        # s between hand-over tries while your inventory is full
const NEAR := 3.0         # px: close enough to its work spot
const HAND_OVER := 16.0   # px from the player: close enough to hand items over
const FOLLOW := 22.0      # px: idle, it stays this close to the player
const HOVER := -12.0      # the sprite floats this far above its shadow

var item: ItemData        # the droid item, given back when it is called back
var island: Node2D        # the island it works on (null for the placement ghost: it does nothing)
var state := State.IDLE
var target: Node2D        # the tree or rock it is flying to or working on
var carried: Dictionary[ItemData, int] = {}
var _wait := 0.0
var _bob := 0.0
var _warned := false      # "Inventory full!" said once per wait, not every retry
var sprite: AnimatedSprite2D
@onready var player: Node2D = get_tree().get_first_node_in_group("player")

func _ready() -> void:
	var tex: Texture2D = load("res://art/units/droid.png")
	var frames := SpriteFrames.new()
	frames.set_animation_speed("default", 10.0)
	for i in tex.get_width() / 16:
		var f := AtlasTexture.new()
		f.atlas = tex
		f.region = Rect2(i * 16, 0, 16, 16)
		frames.add_frame("default", f)
	sprite = AnimatedSprite2D.new()
	sprite.sprite_frames = frames
	sprite.position.y = HOVER
	add_child(sprite)
	sprite.play()

## Puts it to work on `on_island`. Called by the placer.
func start(on_island: Node2D) -> void:
	island = on_island
	add_to_group("droids")

## Flies back to the player and goes into your inventory, with what it carries.
func recall() -> void:
	_go(State.RECALL)
	target = null

func carried_count() -> int:
	var n := 0
	for it in carried:
		n += carried[it]
	return n

## What it is doing, for the Droids menu.
func activity() -> String:
	match state:
		State.GO, State.GATHER:
			return "gathering"
		State.DELIVER:
			return "waiting: your inventory is full" if _warned else "bringing items"
		State.RECALL:
			return "coming back"
	return "idle"

func _draw() -> void:  # shadow
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.4))
	draw_circle(Vector2.ZERO, 5.0, Color(0, 0, 0, 0.25))

## Draws it as `view` says. The Droids menu calls this on every droid when you change it.
func apply_view() -> void:
	visible = view != View.HIDDEN
	scale = Vector2.ONE * (0.5 if view == View.SMALL else 1.0)

func _process(delta: float) -> void:
	apply_view()
	_bob += delta
	sprite.position.y = HOVER + sin(_bob * 4.0)
	if island == null or player == null:
		return
	match state:
		State.IDLE:
			target = _find_target() if carried_count() < CAPACITY else null
			if target:
				_go(State.GO)
			elif carried_count() > 0:
				_go(State.DELIVER)
			elif global_position.distance_to(player.global_position) > FOLLOW * 1.5:
				_fly_to(player.global_position, SPEED, delta, FOLLOW)
		State.GO:
			if not _alive(target):  # gone: the player (or regrowth rules) took it first
				target = null
				_go(State.IDLE)
			elif _fly_to(_spot(target), SPEED, delta, NEAR):
				_go(State.GATHER)
				_wait = HIT_EVERY
		State.GATHER:
			_gather(delta)
		State.DELIVER:
			if _fly_to(player.global_position, SPEED, delta, HAND_OVER):
				_wait -= delta
				if _wait <= 0.0:
					_hand_over()
					if carried.is_empty():
						_go(State.IDLE)
					else:
						_wait = RETRY
		State.RECALL:
			if _fly_to(player.global_position, RECALL_SPEED, delta, HAND_OVER):
				_wait -= delta
				if _wait <= 0.0 and not _come_home():
					_wait = RETRY

func _gather(delta: float) -> void:
	if not _alive(target):
		target = null
		_go(State.IDLE)
		return
	_wait -= delta
	if _wait > 0.0:
		return
	_wait += HIT_EVERY
	target.take_hit(1, _collect)
	if not _alive(target):
		target = null
		_go(State.IDLE)

func _collect(it: ItemData, n: int) -> void:
	carried[it] = carried.get(it, 0) + n

## The nearest tree, rock or berry bush on its island that drops something and no other droid is after.
func _find_target() -> Node2D:
	var taken := get_tree().get_nodes_in_group("droids").filter(
		func(d: Node) -> bool: return d != self).map(func(d: Node) -> Variant: return d.target)  # Variant: may be freed
	var best: Node2D = null
	for o in island.objects.get_children():
		if _alive(o) and o.drop != null and not taken.has(o):
			if best == null or global_position.distance_squared_to(o.global_position) < global_position.distance_squared_to(best.global_position):
				best = o
	return best

func _alive(o: Variant) -> bool:
	return is_instance_valid(o) and "hits" in o and o.hits > 0

## Where it hovers while working: at the front of the target, so y-sort draws it in front.
func _spot(o: Node2D) -> Vector2:
	return o.global_position + Vector2(0, 3)

## Moves toward `dest`; true once within `near`.
func _fly_to(dest: Vector2, speed: float, delta: float, near: float) -> bool:
	if global_position.distance_to(dest) <= near:
		return true
	var step := global_position.move_toward(dest, speed * delta)
	if absf(step.x - global_position.x) > 0.01:
		sprite.flip_h = step.x < global_position.x
	global_position = step
	return global_position.distance_to(dest) <= near

func _go(s: State) -> void:
	state = s
	_wait = 0.0
	_warned = false

## Gives the player what fits. Items with no room at all are kept, without a message every retry.
func _hand_over() -> void:
	var inv := PlayerData.inventory
	for it in carried.keys():
		if inv.space_for(it, PlayerData.fill_order(it)) == 0:
			if not _warned:
				PlayerData.inventory_full.emit(it)
			_warned = true
			continue
		var left := PlayerData.give(it, carried[it])
		if left == 0:
			carried.erase(it)
		else:
			carried[it] = left
			_warned = true

## Called back: goes into the inventory with everything it carries, or stays if that doesn't all fit.
func _come_home() -> bool:
	var back: Array = [[item, 1]] if item else []
	for it in carried:
		back.append([it, carried[it]])
	var inv := PlayerData.inventory
	var before := inv.snapshot()
	for pair in back:
		if inv.add(pair[0], pair[1], PlayerData.fill_order(pair[0])) > 0:
			inv.restore(before)
			if not _warned:
				PlayerData.inventory_full.emit(pair[0])
			_warned = true
			return false
	for pair in back:
		PlayerData.gained.emit(pair[0], pair[1])
	remove_from_group("droids")
	queue_free()
	return true
