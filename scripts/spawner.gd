extends Node
## Regrows the island, Forager-style: every `interval` seconds, while there are fewer than
## `max_resources` trees, rocks and ore, it puts a random one on a free land cell that is not
## right next to the player.

## Scene tile ids from tileset.tres (Scenes Collection, source 1) -> relative chance.
## 1 = tree, 2 = rock, 3 = iron rock, 4 = gold rock, 5 = berry bush. `weights` is island 1's table, `gold_weights` island 2's.
@export var weights: Dictionary[int, int] = {1: 40, 2: 30, 3: 18, 5: 12}
@export var gold_weights: Dictionary[int, int] = {2: 30, 3: 20, 4: 50}
@export var interval := 6.0
@export var max_resources := 14

## Skeletons spawn on any land, bridges included, and come back too, so there is always something to fight for coins.
@export var mob_scene: PackedScene
@export var mob_interval := 20.0
@export var max_mobs := 2

const SOURCE := 1

@onready var world: Node2D = get_parent()
@onready var player: Node2D = world.get_node("Player")

var _time := 0.0
var _mob_time := 0.0

func _process(delta: float) -> void:
	_mob_time += delta
	if _mob_time >= mob_interval:
		_mob_time = 0.0
		if mob_scene and get_tree().get_nodes_in_group("mobs").size() < max_mobs:
			spawn_mob()
	_time += delta
	if _time < interval:
		return
	_time = 0.0
	for i in world.islands.size():
		if not world.islands[i].arena and world.islands[i].objects.get_used_cells().size() < max_resources:
			spawn(i)

## Puts one weighted-random resource on a random free cell of island `island`. Returns false if no cell was free.
func spawn(island := 0) -> bool:
	var cells: Array = world.islands[island].data.get_used_cells().filter(func(c: Vector2i) -> bool:
		return world.is_free(c) and world.cell_center(c).distance_to(player.global_position) > 24.0)
	if cells.is_empty():
		return false
	world.islands[island].objects.set_cell(cells.pick_random(), SOURCE, Vector2i.ZERO, _pick(weights if island == 0 else gold_weights))
	return true

## Puts a mob on a free land cell (any island but the arena, bridges included) at least 5 cells from the player. Returns false if none was free.
func spawn_mob() -> bool:
	var cells: Array = world.land_cells().filter(func(c: Vector2i) -> bool:
		return not world.island_at(c).arena and world.is_free(c) and world.cell_center(c).distance_to(player.global_position) > 80.0)
	if cells.is_empty():
		return false
	var mob: Node2D = mob_scene.instantiate()
	world.add_child(mob)
	mob.global_position = world.cell_center(cells.pick_random())
	return true

func _pick(table: Dictionary) -> int:
	var total := 0
	for w in table.values():
		total += w
	var roll := randi() % total
	for id in table:
		roll -= table[id]
		if roll < 0:
			return id
	return table.keys()[0]
