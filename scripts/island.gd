@tool
extends Node2D
# One island: its land (Data, painted by hand) and its trees, rocks and ore (Objects). Edit each island on its own.
@onready var data: TileMapLayer = $Data
@onready var objects: TileMapLayer = $Objects
