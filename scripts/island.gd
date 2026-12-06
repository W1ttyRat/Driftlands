@tool
extends Node2D
# One island: its land (Data, painted by hand) and its trees, rocks and ore (Objects). Edit each island on its own.
## An arena (island 3, the Stone Golem's): nothing regrows there and no skeletons appear.
@export var arena := false
@onready var data: TileMapLayer = $Data
@onready var objects: TileMapLayer = $Objects
