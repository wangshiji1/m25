class_name EncryptedPacker
extends Node

signal export_encrypted_completed(file_path: String)
signal export_encrypted_failed(error_message: String)
signal decrypt_completed(file_path: String)
signal decrypt_failed(error_message: String)

var encryption_key: String = "PixelLevelEditor2024"
var encryption_iv: String = "1234567890123456"

var export_path: String = "user://encrypted_exports/"

func set_encryption_key(key: String) -> void:
	encryption_key = key
	if encryption_key.length() < 16:
		encryption_key = encryption_key.pad_zeros(16)
	elif encryption_key.length() > 32:
		encryption_key = encryption_key.substr(0, 32)

func export_encrypted_level(level: LevelData, tile_manager: TileManager) -> bool:
	if level == null:
		emit_signal("export_encrypted_failed", "关卡数据为空")
		return false
	
	var file_name = "%s.enc" % level.level_id
	var full_path = "%s%s" % [export_path, file_name]
	
	_dir_check()
	
	var level_dict = _serialize_level(level, tile_manager)
	var json_str = JSON.stringify(level_dict, "\t")
	
	var encrypted_data = _encrypt_data(json_str.to_utf8_buffer())
	
	var file := FileAccess.open(full_path, FileAccess.WRITE)
	if file == null:
		emit_signal("export_encrypted_failed", "无法创建加密文件: %s" % full_path)
		return false
	
	var header = _create_header()
	file.store_buffer(header)
	file.store_32(encrypted_data.size())
	file.store_buffer(encrypted_data)
	file.close()
	
	EventBus.send_log("加密关卡导出成功: %s" % full_path)
	emit_signal("export_encrypted_completed", full_path)
	return true

func load_encrypted_level(file_path: String) -> Dictionary:
	if not FileAccess.file_exists(file_path):
		emit_signal("decrypt_failed", "文件不存在: %s" % file_path)
		return {}
	
	var file := FileAccess.open(file_path, FileAccess.READ)
	if file == null:
		emit_signal("decrypt_failed", "无法打开文件: %s" % file_path)
		return {}
	
	var header = file.get_buffer(16)
	if not _verify_header(header):
		file.close()
		emit_signal("decrypt_failed", "文件格式无效: %s" % file_path)
		return {}
	
	var data_size = file.get_32()
	var encrypted_data = file.get_buffer(data_size)
	file.close()
	
	var decrypted_bytes = _decrypt_data(encrypted_data)
	if decrypted_bytes.size() == 0:
		emit_signal("decrypt_failed", "解密失败")
		return {}
	
	var json_str = decrypted_bytes.get_string_from_utf8()
	var json = JSON.new()
	var parse_result = json.parse(json_str)
	if parse_result != OK:
		emit_signal("decrypt_failed", "数据解析失败: %s" % json.get_error_message())
		return {}
	
	EventBus.send_log("解密关卡成功: %s" % file_path)
	emit_signal("decrypt_completed", file_path)
	return json.data

func verify_file_integrity(file_path: String) -> bool:
	if not FileAccess.file_exists(file_path):
		return false
	
	var file := FileAccess.open(file_path, FileAccess.READ)
	if file == null:
		return false
	
	var header = file.get_buffer(16)
	file.close()
	
	return _verify_header(header)

func _create_header() -> PackedByteArray:
	var header := PackedByteArray()
	var magic: Array = [0x50, 0x4C, 0x45, 0x44, 0x45, 0x56, 0x45, 0x4C, 0x45, 0x4E, 0x43, 0x00, 0x00, 0x00, 0x01, 0x00]
	for b in magic:
		header.append(b)
	return header

func _verify_header(header: PackedByteArray) -> bool:
	if header.size() < 16:
		return false
	
	var expected_magic: Array = [0x50, 0x4C, 0x45, 0x44, 0x45, 0x56, 0x45, 0x4C, 0x45, 0x4E, 0x43]
	for i in range(expected_magic.size()):
		if header[i] != expected_magic[i]:
			return false
	
	return true

func _encrypt_data(data: PackedByteArray) -> PackedByteArray:
	var result := PackedByteArray()
	var key_bytes = encryption_key.to_utf8_buffer()
	var key_index = 0
	
	for i in range(data.size()):
		var encrypted_byte = data[i] ^ key_bytes[key_index]
		result.append(encrypted_byte)
		
		key_index = (key_index + 1) % key_bytes.size()
	
	return result

func _decrypt_data(data: PackedByteArray) -> PackedByteArray:
	return _encrypt_data(data)

func _serialize_level(level: LevelData, tile_manager: TileManager) -> Dictionary:
	var data: Dictionary = {}
	
	data["version"] = 1
	data["level_id"] = level.level_id
	data["level_name"] = level.level_name
	data["grid_size"] = {"x": level.grid_size.x, "y": level.grid_size.y}
	data["tile_size"] = level.tile_size
	data["spawn_point"] = {"x": level.spawn_point.x, "y": level.spawn_point.y}
	data["tileset_ids"] = level.tileset_ids
	data["timestamp"] = Time.get_unix_time_from_system()
	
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

func export_to_encrypted_package(level: LevelData, tile_manager: TileManager, custom_path: String = "") -> bool:
	if not custom_path.is_empty():
		var old_path = export_path
		export_path = custom_path.get_base_dir() + "/"
		var result = export_encrypted_level(level, tile_manager)
		export_path = old_path
		return result
	
	return export_encrypted_level(level, tile_manager)

func _dir_check() -> void:
	if not DirAccess.dir_exists(export_path):
		DirAccess.make_dir_recursive(export_path)

func set_export_path(path: String) -> void:
	export_path = path
	if not export_path.ends_with("/"):
		export_path += "/"
