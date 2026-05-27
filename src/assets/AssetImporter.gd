class_name AssetImporter
extends Node

signal assets_imported(asset_count: int)
signal import_failed(error_message: String)
signal tileset_imported(tileset_id: String, tile_count: int)

var supported_formats: Array[String] = [".png", ".jpg", ".bmp", ".tga"]
var imported_assets: Dictionary = {}

func can_import(file_path: String) -> bool:
	var ext = file_path.get_extension().to_lower()
	return supported_formats.has("." + ext)

func import_texture(file_path: String) -> Texture2D:
	if not FileAccess.file_exists(file_path):
		emit_signal("import_failed", "文件不存在: %s" % file_path)
		return null
	
	if not can_import(file_path):
		emit_signal("import_failed", "不支持的文件格式: %s" % file_path)
		return null
	
	var image := Image.new()
	var error = image.load(file_path)
	if error != OK:
		emit_signal("import_failed", "图片加载失败: %s" % file_path)
		return null
	
	if image.is_compressed():
		image.decompress()
	
	var texture := ImageTexture.create_from_image(image)
	imported_assets[file_path] = texture
	EventBus.send_log("导入素材: %s (%dx%d)" % [file_path.get_file(), image.get_width(), image.get_height()])
	return texture

func import_tileset(file_path: String, tile_width: int = 16, tile_height: int = 16, manager: TileManager) -> int:
	if not FileAccess.file_exists(file_path):
		emit_signal("import_failed", "文件不存在: %s" % file_path)
		return 0
	
	var image := Image.new()
	var error = image.load(file_path)
	if error != OK:
		emit_signal("import_failed", "图片加载失败: %s" % file_path)
		return 0
	
	if image.is_compressed():
		image.decompress()
	
	var texture := ImageTexture.create_from_image(image)
	var tileset_id = file_path.get_file().get_basename()
	
	var tiles_added: int = 0
	var grid_width = image.get_width() / tile_width
	var grid_height = image.get_height() / tile_height
	
	for gy in range(grid_height):
		for gx in range(grid_width):
			var region := Rect2(gx * tile_width, gy * tile_height, tile_width, tile_height)
			
			var tile_image := image.get_region(region)
			var tile_texture := ImageTexture.create_from_image(tile_image)
			
			var tile_id := "%s_%d_%d" % [tileset_id, gx, gy]
			if not manager.has_tile(tile_id):
				var tile := TileAsset.new()
				tile.tile_id = tile_id
				tile.name = "Tile_%d_%d" % [gx, gy]
				tile.texture = tile_texture
				tile.texture_path = file_path
				manager.add_tile(tile)
				tiles_added += 1
	
	if tiles_added > 0:
		imported_assets[file_path] = texture
		emit_signal("tileset_imported", tileset_id, tiles_added)
		emit_signal("assets_imported", tiles_added)
		EventBus.send_log("导入瓦片集: %s (共 %d 个瓦片)" % [file_path.get_file(), tiles_added])
	
	return tiles_added

func import_single_tile(file_path: String, tile_id: String, manager: TileManager) -> bool:
	var texture = import_texture(file_path)
	if texture == null:
		return false
	
	var tile := TileAsset.new()
	tile.tile_id = tile_id if not tile_id.is_empty() else file_path.get_file().get_basename()
	tile.name = tile.tile_id
	tile.texture = texture
	tile.texture_path = file_path
	manager.add_tile(tile)
	return true

func get_imported_assets() -> Dictionary:
	return imported_assets

func get_imported_texture(file_path: String) -> Texture2D:
	return imported_assets.get(file_path, null)

func clear_imported_assets() -> void:
	imported_assets.clear()
