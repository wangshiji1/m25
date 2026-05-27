class_name SaveManager
extends Node

signal save_completed(slot_index: int)
signal load_completed(slot_index: int)
signal save_failed(error_message: String)
signal load_failed(error_message: String)

var save_path: String = "user://saves/"
var max_slots: int = 10

func save_slot(slot_index: int, level: LevelData, tile_manager: TileManager) -> bool:
	if slot_index < 0 or slot_index >= max_slots:
		emit_signal("save_failed", "存档槽位无效")
		return false
	
	if level == null:
		emit_signal("save_failed", "关卡数据为空")
		return false
	
	_dir_check()
	
	var file_name = "save_slot_%d.sav" % slot_index
	var full_path = "%s%s" % [save_path, file_name]
	
	var save_data: Dictionary = {}
	save_data["slot_index"] = slot_index
	save_data["timestamp"] = Time.get_unix_time_from_system()
	save_data["version"] = 1
	
	var level_data: Dictionary = {}
	level_data["level_id"] = level.level_id
	level_data["level_name"] = level.level_name
	level_data["grid_size"] = {"x": level.grid_size.x, "y": level.grid_size.y}
	level_data["tile_size"] = level.tile_size
	level_data["spawn_point"] = {"x": level.spawn_point.x, "y": level.spawn_point.y}
	level_data["tileset_ids"] = level.tileset_ids
	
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
	level_data["layers"] = layers_data
	
	var triggers_data: Array = []
	for trigger in level.triggers:
		var trigger_dict: Dictionary = {}
		trigger_dict["trigger_id"] = trigger.trigger_id
		trigger_dict["trigger_type"] = trigger.trigger_type
		trigger_dict["position"] = {"x": trigger.position.x, "y": trigger.position.y}
		trigger_dict["parameters"] = trigger.parameters
		trigger_dict["target_events"] = trigger.target_events
		triggers_data.append(trigger_dict)
	level_data["triggers"] = triggers_data
	
	var events_data: Array = []
	for event in level.events:
		var event_dict: Dictionary = {}
		event_dict["event_id"] = event.event_id
		event_dict["event_type"] = event.event_type
		event_dict["trigger_id"] = event.trigger_id
		event_dict["parameters"] = event.parameters
		event_dict["enabled"] = event.enabled
		events_data.append(event_dict)
	level_data["events"] = events_data
	
	save_data["level_data"] = level_data
	
	var file := FileAccess.open(full_path, FileAccess.WRITE)
	if file == null:
		emit_signal("save_failed", "无法创建存档文件")
		return false
	
	var json_str = JSON.stringify(save_data, "\t")
	file.store_string(json_str)
	file.close()
	
	EventBus.send_log("存档成功: 槽位 %d" % slot_index)
	emit_signal("save_completed", slot_index)
	return true

func load_slot(slot_index: int) -> Dictionary:
	if slot_index < 0 or slot_index >= max_slots:
		emit_signal("load_failed", "存档槽位无效")
		return {}
	
	var file_name = "save_slot_%d.sav" % slot_index
	var full_path = "%s%s" % [save_path, file_name]
	
	if not FileAccess.file_exists(full_path):
		emit_signal("load_failed", "存档不存在: 槽位 %d" % slot_index)
		return {}
	
	var file := FileAccess.open(full_path, FileAccess.READ)
	if file == null:
		emit_signal("load_failed", "无法打开存档文件")
		return {}
	
	var json_str = file.get_as_text()
	file.close()
	
	var json = JSON.new()
	var parse_result = json.parse(json_str)
	if parse_result != OK:
		emit_signal("load_failed", "存档数据损坏")
		return {}
	
	var save_data = json.data
	EventBus.send_log("读档成功: 槽位 %d" % slot_index)
	emit_signal("load_completed", slot_index)
	return save_data

func get_slot_info(slot_index: int) -> Dictionary:
	if slot_index < 0 or slot_index >= max_slots:
		return {}
	
	var file_name = "save_slot_%d.sav" % slot_index
	var full_path = "%s%s" % [save_path, file_name]
	
	if not FileAccess.file_exists(full_path):
		return {"exists": false, "slot_index": slot_index}
	
	var file := FileAccess.open(full_path, FileAccess.READ)
	if file == null:
		return {"exists": false, "slot_index": slot_index}
	
	var json_str = file.get_as_text()
	file.close()
	
	var json = JSON.new()
	var parse_result = json.parse(json_str)
	if parse_result != OK:
		return {"exists": true, "corrupted": true, "slot_index": slot_index}
	
	var data = json.data
	return {
		"exists": true,
		"slot_index": slot_index,
		"timestamp": data.get("timestamp", 0),
		"level_name": data.get("level_data", {}).get("level_name", "Unknown"),
		"level_id": data.get("level_data", {}).get("level_id", "")
	}

func delete_slot(slot_index: int) -> bool:
	if slot_index < 0 or slot_index >= max_slots:
		return false
	
	var file_name = "save_slot_%d.sav" % slot_index
	var full_path = "%s%s" % [save_path, file_name]
	
	if FileAccess.file_exists(full_path):
		DirAccess.remove(full_path)
		EventBus.send_log("已删除存档: 槽位 %d" % slot_index)
		return true
	return false

func get_all_slots_info() -> Array:
	var slots: Array = []
	for i in range(max_slots):
		slots.append(get_slot_info(i))
	return slots

func _dir_check() -> void:
	if not DirAccess.dir_exists(save_path):
		DirAccess.make_dir_recursive(save_path)

func set_save_path(path: String) -> void:
	save_path = path
	if not save_path.ends_with("/"):
		save_path += "/"
