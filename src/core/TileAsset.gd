class_name TileAsset
extends RefCounted

@export var tile_id: String = ""
@export var name: String = "New Tile"
@export var texture_path: String = ""
@export var collision: bool = false
@export var breakable: bool = false
@export var slope: bool = false
@export var slope_angle: int = 0
@export var properties: Dictionary = {}

var texture: Texture2D

func has_texture() -> bool:
	return texture != null

func duplicate() -> TileAsset:
	var copy := TileAsset.new()
	copy.tile_id = tile_id
	copy.name = name
	copy.texture_path = texture_path
	copy.collision = collision
	copy.breakable = breakable
	copy.slope = slope
	copy.slope_angle = slope_angle
	copy.properties = properties.duplicate()
	copy.texture = texture
	return copy
