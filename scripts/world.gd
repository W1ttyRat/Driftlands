@tool
extends Node2D
# Dual grid: Ground is drawn half a cell off from Data. Each Ground cell picks its tile
# from the 4 Data cells around it (order TL TR BL BR, "1" = land). Paint land in Data.
# shortcut: no tile for the two diagonal-only patterns (1001, 0110), keep island outlines without them.
const TILES := {
	"1111": Vector2i(2, 0), "0000": Vector2i(1, 0),
	"1110": Vector2i(0, 1), "1100": Vector2i(1, 1), "1101": Vector2i(2, 1),
	"1010": Vector2i(0, 2), "0101": Vector2i(2, 2),
	"1011": Vector2i(0, 3), "0011": Vector2i(1, 3), "0111": Vector2i(2, 3),
	"0001": Vector2i(3, 2), "0010": Vector2i(4, 2), "0100": Vector2i(3, 3), "1000": Vector2i(4, 3),
}

@onready var ground: TileMapLayer = $Ground
@onready var buildings: Node2D = $Buildings
@onready var droids: Node2D = $Droids
## Island 1 (the base), island 2 (gold, skeletons) and island 3 (the Stone Golem's arena). Each has its own
## Data and Objects layers; regrowth is counted per island and skips the arena.
@onready var islands: Array[Node2D] = [$Island1, $Island2, $Island3]

func _ready() -> void:
	_paint_ground()
	if not Engine.is_editor_hint():
		for i in islands:
			i.data.hide()
		add_to_group("world")  # machines (the drill) find the grid through this

## Adds land cells (bridge blocks, kept in island 1's land) and redraws the shoreline and water collision around them.
func add_land(cells: Array[Vector2i]) -> void:
	for c in cells:
		islands[0].data.set_cell(c, 0, Vector2i(2, 0))
	_paint_ground()

func _paint_ground() -> void:
	var r := Rect2i()
	for i in islands:
		r = r.merge(i.data.get_used_rect())
	r = r.grow(1)
	for y in range(r.position.y, r.end.y + 1):
		for x in range(r.position.x, r.end.x + 1):
			var key := ""
			for c in [Vector2i(x - 1, y - 1), Vector2i(x, y - 1), Vector2i(x - 1, y), Vector2i(x, y)]:
				key += "1" if is_land(c) else "0"
			if not TILES.has(key):
				push_warning("No tile for corner pattern %s at %s" % [key, Vector2i(x, y)])
			ground.set_cell(Vector2i(x, y), 0, TILES.get(key, TILES["0000"]))

# --- Grid helpers for placing buildings and regrowing resources (cells of the Data/Objects grid) ---

func cell_at(global_pos: Vector2) -> Vector2i:
	var layer: TileMapLayer = islands[0].objects
	return layer.local_to_map(layer.to_local(global_pos))

## The cell's centre in world space. Buildings and resources stand with their base on it.
func cell_center(cell: Vector2i) -> Vector2:
	return islands[0].objects.to_global(islands[0].objects.map_to_local(cell))

## The island whose land holds `cell` (bridge cells belong to island 1), or island 1 for water.
func island_at(cell: Vector2i) -> Node2D:
	for i in islands:
		if i.data.get_cell_source_id(cell) != -1:
			return i
	return islands[0]

func is_land(cell: Vector2i) -> bool:
	return islands.any(func(i: Node2D) -> bool: return i.data.get_cell_source_id(cell) != -1)

## Water with land on one of its 4 sides: where a bridge block can go.
func can_bridge(cell: Vector2i) -> bool:
	return not is_land(cell) and [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT].any(
		func(d: Vector2i) -> bool: return is_land(cell + d))

## Every land cell of every island.
func land_cells() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for i in islands:
		out.append_array(i.data.get_used_cells())
	return out

## The tree, rock or iron rock standing on `cell`, or null.
func object_at(cell: Vector2i) -> Node:
	for i in islands:
		for o in i.objects.get_children():
			if cell_at(o.global_position) == cell:
				return o
	return null

func building_at(cell: Vector2i) -> Node:
	for b in buildings.get_children():
		if cell_at(b.global_position) == cell:
			return b
	return null

## Land with nothing on it: no tree/rock/ore, no building, and no body (player, enemy) in the way.
func is_free(cell: Vector2i) -> bool:
	if not is_land(cell) or islands.any(func(i: Node2D) -> bool: return i.objects.get_cell_source_id(cell) != -1) or building_at(cell):
		return false
	var q := PhysicsShapeQueryParameters2D.new()
	var box := RectangleShape2D.new()
	box.size = Vector2(14, 14)
	q.shape = box
	q.transform = Transform2D(0.0, cell_center(cell))
	return get_world_2d().direct_space_state.intersect_shape(q, 1).is_empty()
