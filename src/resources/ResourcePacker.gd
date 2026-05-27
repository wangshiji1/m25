class_name ResourcePacker
extends Node

signal export_completed(file_path: String)
signal export_failed(error_message: String)
signal pack_progress(progress: float, message: String)

var export_path: String = "user://exports/"

func export_level(level: LevelData, tile_manager: TileManager) -> bool:
	if level == null:
		emit_signal("export_failed", "关卡数据为空")
		return false
	
	var file_name = "%s.level" % level.level_id
	var full_path = "%s%s" % [export_path, file_name]
	
	_dir_check()
	
	var level_dict = _serialize_level(level, tile_manager)
	
	var file := FileAccess.open(full_path, FileAccess.WRITE)
	if file == null:
		emit_signal("export_failed", "无法创建文件: %s" % full_path)
		return false
	
	var json_str = JSON.stringify(level_dict, "\t")
	file.store_string(json_str)
	file.close()
	
	EventBus.send_log("关卡导出成功: %s" % full_path)
	emit_signal("export_completed", full_path)
	return true

func export_to_json(level: LevelData, tile_manager: TileManager, custom_path: String = "") -> bool:
	if level == null:
		emit_signal("export_failed", "关卡数据为空")
		return false
	
	var file_path = custom_path if not custom_path.is_empty() else "%s%s.json" % [export_path, level.level_id]
	
	_dir_check()
	
	var level_dict = _serialize_level(level, tile_manager)
	
	var file := FileAccess.open(file_path, FileAccess.WRITE)
	if file == null:
		emit_signal("export_failed", "无法创建文件: %s" % file_path)
		return false
	
	var json_str = JSON.stringify(level_dict, "\t")
	file.store_string(json_str)
	file.close()
	
	EventBus.send_log("JSON导出成功: %s" % file_path)
	emit_signal("export_completed", file_path)
	return true

func pack_resources(level: LevelData, tile_manager: TileManager) -> PackedByteArray:
	var level_dict = _serialize_level(level, tile_manager)
	var json_str = JSON.stringify(level_dict)
	return json_str.to_utf8_buffer()

func set_export_path(path: String) -> void:
	export_path = path
	if not export_path.ends_with("/"):
		export_path += "/"

func _dir_check() -> void:
	if not DirAccess.dir_exists(export_path):
		DirAccess.make_dir_recursive(export_path)

func _serialize_level(level: LevelData, tile_manager: TileManager) -> Dictionary:
	var data: Dictionary = {}
	
	data["version"] = 1
	data["level_id"] = level.level_id
	data["level_name"] = level.level_name
	data["grid_size"] = {"x": level.grid_size.x, "y": level.grid_size.y}
	data["tile_size"] = level.tile_size
	data["spawn_point"] = {"x": level.spawn_point.x, "y": level.spawn_point.y}
	data["tileset_ids"] = level.tileset_ids
	
	var layers_data: Array = []
	for layer in level.layers:
		var layer_dict: Dictionary = {}
		layer_dict["name"] = layer.name
		layer_dict["visible"] = layer.visible
		layer_dict["locked"] = layer.locked
		layer_dict["z_index"] = layer.z_index
		
		var tiles_data: Array = []
		for pos in layer.tiles.keys():
			var tile_id = layer.tiles[pos]
			tiles_data.append({
				"x": pos.x,
				"y": pos.y,
				"tile_id": tile_id
			})
		layer_dict["tiles"] = tiles_data
		layers_data.append(layer_dict)
	data["layers"] = layers_data
	
	var triggers_data: Array = []
	for trigger in level.triggers:
		var trigger_dict: Dictionary = {}
		trigger_dict["trigger_id"] = trigger.trigger_id
		trigger_dict["trigger_type"] = trigger.trigger_type
		trigger_dict["position"] = {"x": trigger.position.x, "y": trigger.position.y}
		trigger_dict["parameters"] = trigger.parameters
		trigger_dict["target_events"] = trigger.target_events
		triggers_data.append(trigger_dict)
	data["triggers"] = triggers_data
	
	var events_data: Array = []
	for event in level.events:
		var event_dict: Dictionary = {}
		event_dict["event_id"] = event.event_id
		event_dict["event_type"] = event.event_type
		event_dict["trigger_id"] = event.trigger_id
		event_dict["parameters"] = event.parameters
		event_dict["enabled"] = event.enabled
		events_data.append(event_dict)
	data["events"] = events_data
	
	var used_tile_ids: Array = []
	for layer in level.layers:
		for tile_id in layer.tiles.values():
			if not tile_id in used_tile_ids:
				used_tile_ids.append(tile_id)
	
	var tiles_data: Array = []
	for tile_id in used_tile_ids:
		var tile = tile_manager.get_tile(tile_id)
		if tile != null:
			var tile_dict: Dictionary = {}
			tile_dict["tile_id"] = tile.tile_id
			tile_dict["name"] = tile.name
			tile_dict["texture_path"] = tile.texture_path
			tile_dict["collision"] = tile.collision
			tile_dict["breakable"] = tile.breakable
			tile_dict["slope"] = tile.slope
			tile_dict["slope_angle"] = tile.slope_angle
			tile_dict["properties"] = tile.properties
			tiles_data.append(tile_dict)
	data["used_tiles"] = tiles_data
	
	return data

func load_level_from_file(file_path: String) -> Dictionary:
	if not FileAccess.file_exists(file_path):
		EventBus.send_log("文件不存在: %s" % file_path)
		return {}
	
	var file := FileAccess.open(file_path, FileAccess.READ)
	if file == null:
		EventBus.send_log("无法打开文件: %s" % file_path)
		return {}
	
	var json_str = file.get_as_text()
	file.close()
	
	var json = JSON.new()
	var parse_result = json.parse(json_str)
	if parse_result != OK:
		EventBus.send_log("JSON解析失败: %s" % json.get_error_message())
		return {}
	
	return json.data
