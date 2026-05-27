class_name LayerData
extends RefCounted

@export var name: String = "Layer"
@export var visible: bool = true
@export var locked: bool = false
@export var z_index: int = 0
var tiles: Dictionary = {}

func has_tile(pos: Vector2i) -> bool:
	return tiles.has(pos)

func set_tile(pos: Vector2i, tile_id: String) -> void:
	tiles[pos] = tile_id

func remove_tile(pos: Vector2i) -> void:
	if tiles.has(pos):
		tiles.erase(pos)

func get_tile(pos: Vector2i) -> String:
	return tiles.get(pos, "")

func clear() -> void:
	tiles.clear()

func duplicate() -> LayerData:
	var copy := LayerData.new()
	copy.name = name
	copy.visible = visible
	copy.locked = locked
	copy.z_index = z_index
	copy.tiles = tiles.duplicate()
	return copy
