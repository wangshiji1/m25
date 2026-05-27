class_name TileManager
extends Node

signal tile_added(tile_id)
signal tile_removed(tile_id)
signal tileset_imported(tileset_id)

var tiles: Dictionary = {}
var tilesets: Dictionary = {}

func add_tile(tile: TileAsset) -> void:
	tiles[tile.tile_id] = tile
	emit_signal("tile_added", tile.tile_id)

func remove_tile(tile_id: String) -> void:
	if tiles.has(tile_id):
		tiles.erase(tile_id)
		emit_signal("tile_removed", tile_id)

func get_tile(tile_id: String) -> TileAsset:
	return tiles.get(tile_id, null)

func get_tile_texture(tile_id: String) -> Texture2D:
	var tile = get_tile(tile_id)
	if tile != null:
		return tile.texture
	return null

func get_tile_list() -> Array[TileAsset]:
	return tiles.values()

func has_tile(tile_id: String) -> bool:
	return tiles.has(tile_id)

func clear() -> void:
	tiles.clear()
	tilesets.clear()

func import_tileset(tileset_id: String, tiles: Array[TileAsset]) -> void:
	for tile in tiles:
		add_tile(tile)
	tilesets[tileset_id] = true
	emit_signal("tileset_imported", tileset_id)

func get_tileset_ids() -> Array[String]:
	return tilesets.keys()

func load_tile_from_texture(tile_id: String, texture: Texture2D, properties: Dictionary = {}) -> TileAsset:
	var tile := TileAsset.new()
	tile.tile_id = tile_id
	tile.texture = texture
	tile.name = properties.get("name", tile_id)
	tile.collision = properties.get("collision", false)
	tile.breakable = properties.get("breakable", false)
	tile.slope = properties.get("slope", false)
	tile.slope_angle = properties.get("slope_angle", 0)
	tile.properties = properties
	add_tile(tile)
	return tile
