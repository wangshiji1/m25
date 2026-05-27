class_name EditorController
extends Node

var current_level: LevelData
var tile_manager: TileManager
var layer_manager: LayerManager
var trigger_manager: TriggerManager
var event_manager: EventManager
var asset_importer: AssetImporter
var resource_packer: ResourcePacker
var save_manager: SaveManager
var difficulty_manager: DifficultyManager
var simulation_manager: SimulationManager
var encrypted_packer: EncryptedPacker

var is_panning: bool = false
var pan_start: Vector2 = Vector2.ZERO

func _ready():
	tile_manager = TileManager.new()
	layer_manager = LayerManager.new()
	trigger_manager = TriggerManager.new()
	event_manager = EventManager.new()
	asset_importer = AssetImporter.new()
	resource_packer = ResourcePacker.new()
	save_manager = SaveManager.new()
	difficulty_manager = DifficultyManager.new()
	simulation_manager = SimulationManager.new()
	encrypted_packer = EncryptedPacker.new()
	
	add_child(tile_manager)
	add_child(layer_manager)
	add_child(trigger_manager)
	add_child(event_manager)
	add_child(asset_importer)
	add_child(resource_packer)
	add_child(save_manager)
	add_child(difficulty_manager)
	add_child(simulation_manager)
	add_child(encrypted_packer)
	
	trigger_manager.set_event_manager(event_manager)
	simulation_manager.setup(current_level, trigger_manager, event_manager, tile_manager, layer_manager)
	
	_create_default_level()

func _create_default_level() -> void:
	current_level = LevelData.new()
	current_level.level_id = "level_001"
	current_level.level_name = "New Level"
	current_level.grid_size = Vector2i(256, 256)
	current_level.tile_size = 16
	current_level.spawn_point = Vector2i(10, 10)
	
	var ground_layer = layer_manager.add_layer("Ground")
	ground_layer.z_index = 0
	var collision_layer = layer_manager.add_layer("Collision")
	collision_layer.z_index = 10
	var decoration_layer = layer_manager.add_layer("Decoration")
	decoration_layer.z_index = 20
	
	_create_default_tiles()

func _create_default_tiles() -> void:
	var tile_ids := [
		{"id": "tile_grass", "name": "草地", "color": Color(0.4, 0.8, 0.4)},
		{"id": "tile_dirt", "name": "泥土", "color": Color(0.6, 0.4, 0.3)},
		{"id": "tile_stone", "name": "石头", "color": Color(0.5, 0.5, 0.5)},
		{"id": "tile_water", "name": "水", "color": Color(0.3, 0.5, 0.9)},
		{"id": "tile_sand", "name": "沙地", "color": Color(0.9, 0.8, 0.5)},
		{"id": "tile_brick", "name": "砖块", "color": Color(0.8, 0.4, 0.3)},
		{"id": "tile_wood", "name": "木板", "color": Color(0.6, 0.4, 0.2)},
		{"id": "tile_ice", "name": "冰面", "color": Color(0.7, 0.9, 1.0)},
		{"id": "tile_lava", "name": "岩浆", "color": Color(1.0, 0.4, 0.1)},
		{"id": "tile_snow", "name": "雪地", "color": Color(0.95, 0.95, 1.0)},
	]
	
	for tile_info in tile_ids:
		var tile := TileAsset.new()
		tile.tile_id = tile_info.id
		tile.name = tile_info.name
		tile.collision = tile_info.id != "tile_water" and tile_info.id != "tile_lava"
		tile.texture = _create_color_texture(tile_info.color)
		tile_manager.add_tile(tile)

func _create_color_texture(color: Color) -> Texture2D:
	var image := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	for x in range(16):
		for y in range(16):
			var noise := randf() * 0.1
			var c := Color(
				clamp(color.r + noise - 0.05, 0, 1),
				clamp(color.g + noise - 0.05, 0, 1),
				clamp(color.b + noise - 0.05, 0, 1)
			)
			image.set_pixel(x, y, c)
	
	return ImageTexture.create_from_image(image)

func new_level() -> void:
	layer_manager.clear_all_layers()
	trigger_manager.clear()
	event_manager.clear()
	_create_default_level()
	EventBus.send_log("已创建新关卡")

func save_level_to_slot(slot_index: int) -> void:
	_update_level_data()
	save_manager.save_slot(slot_index, current_level, tile_manager)

func load_level_from_slot(slot_index: int) -> void:
	var save_data = save_manager.load_slot(slot_index)
	if save_data.is_empty():
		return
	
	_load_level_from_data(save_data.get("level_data", {}))
	EventBus.send_log("已加载存档: 槽位 %d" % slot_index)

func export_level() -> void:
	_update_level_data()
	resource_packer.export_level(current_level, tile_manager)

func export_level_json() -> void:
	_update_level_data()
	resource_packer.export_to_json(current_level, tile_manager)

func _update_level_data() -> void:
	current_level.layers.clear()
	for i in range(layer_manager.get_layer_count()):
		current_level.add_layer(layer_manager.get_layer(i))
	
	current_level.triggers.clear()
	for trigger in trigger_manager.get_triggers():
		current_level.add_trigger(trigger)
	
	current_level.events.clear()
	for event in event_manager.get_events():
		current_level.add_event(event)
	
	current_level.tileset_ids = tile_manager.get_tileset_ids()

func _load_level_from_data(data: Dictionary) -> void:
	layer_manager.clear_all_layers()
	trigger_manager.clear()
	event_manager.clear()
	
	current_level.level_id = data.get("level_id", "level_001")
	current_level.level_name = data.get("level_name", "New Level")
	
	var grid_size_data = data.get("grid_size", {})
	current_level.grid_size = Vector2i(
		grid_size_data.get("x", 256),
		grid_size_data.get("y", 256)
	)
	current_level.tile_size = data.get("tile_size", 16)
	
	var spawn_data = data.get("spawn_point", {})
	current_level.spawn_point = Vector2i(
		spawn_data.get("x", 10),
		spawn_data.get("y", 10)
	)
	
	var layers_data = data.get("layers", [])
	for layer_data in layers_data:
		var layer := LayerData.new()
		layer.name = layer_data.get("name", "Layer")
		layer.visible = layer_data.get("visible", true)
		layer.locked = layer_data.get("locked", false)
		layer.z_index = layer_data.get("z_index", 0)
		
		var tiles_data = layer_data.get("tiles", [])
		for tile_data in tiles_data:
			var pos = Vector2i(tile_data.get("x", 0), tile_data.get("y", 0))
			var tile_id = tile_data.get("tile_id", "")
			layer.tiles[pos] = tile_id
		
		layer_manager.layers.append(layer)
	
	var triggers_data = data.get("triggers", [])
	for trigger_data in triggers_data:
		var trigger := TriggerData.new()
		trigger.trigger_id = trigger_data.get("trigger_id", "")
		trigger.trigger_type = trigger_data.get("trigger_type", "ENEMY_SPAWN")
		
		var pos_data = trigger_data.get("position", {})
		trigger.position = Vector2i(pos_data.get("x", 0), pos_data.get("y", 0))
		trigger.parameters = trigger_data.get("parameters", {})
		trigger.target_events = trigger_data.get("target_events", [])
		trigger_manager.add_trigger(trigger)
	
	var events_data = data.get("events", [])
	for event_data in events_data:
		var event := GameEvent.new()
		event.event_id = event_data.get("event_id", "")
		event.event_type = event_data.get("event_type", "LEVEL_COMPLETE")
		event.trigger_id = event_data.get("trigger_id", "")
		event.parameters = event_data.get("parameters", {})
		event.enabled = event_data.get("enabled", true)
		event_manager.add_event(event)

func import_tileset_file(file_path: String, tile_width: int = 16, tile_height: int = 16) -> int:
	return asset_importer.import_tileset(file_path, tile_width, tile_height, tile_manager)

func import_single_tile_file(file_path: String, tile_id: String) -> bool:
	return asset_importer.import_single_tile(file_path, tile_id, tile_manager)

func get_save_slots_info() -> Array:
	return save_manager.get_all_slots_info()

func get_tile_list() -> Array[TileAsset]:
	return tile_manager.get_tile_list()

func get_trigger_list() -> Array[TriggerData]:
	return trigger_manager.get_triggers()

func get_event_list() -> Array[GameEvent]:
	return event_manager.get_events()

func set_difficulty(level: String) -> void:
	difficulty_manager.set_difficulty(level, trigger_manager, event_manager)

func batch_adjust_enemies(health_mult: float = 1.0, damage_mult: float = 1.0, speed_mult: float = 1.0, respawn_mult: float = 1.0) -> void:
	difficulty_manager.batch_adjust_enemies(trigger_manager, health_mult, damage_mult, speed_mult, respawn_mult)

func batch_adjust_traps(damage_mult: float = 1.0, frequency_mult: float = 1.0) -> void:
	difficulty_manager.batch_adjust_traps(trigger_manager, damage_mult, frequency_mult)

func start_simulation() -> bool:
	_update_level_data()
	simulation_manager.setup(current_level, trigger_manager, event_manager, tile_manager, layer_manager)
	return simulation_manager.start_simulation()

func stop_simulation() -> void:
	simulation_manager.stop_simulation()

func is_simulating() -> bool:
	return simulation_manager.is_simulating

func move_simulation_player(direction: Vector2i) -> void:
	simulation_manager.move_player(direction)

func get_simulation_status() -> Dictionary:
	return simulation_manager.get_simulation_status()

func set_simulation_speed(speed: float) -> void:
	simulation_manager.set_simulation_speed(speed)

func export_encrypted_level() -> bool:
	_update_level_data()
	return encrypted_packer.export_encrypted_level(current_level, tile_manager)

func load_encrypted_level(file_path: String) -> Dictionary:
	return encrypted_packer.load_encrypted_level(file_path)

func set_encryption_key(key: String) -> void:
	encrypted_packer.set_encryption_key(key)

func get_difficulty_levels() -> Array[String]:
	return difficulty_manager.get_difficulty_levels()

func get_current_difficulty() -> String:
	return difficulty_manager.current_difficulty

func get_difficulty_name(level: String) -> String:
	return difficulty_manager.get_difficulty_name(level)
