class_name SimulationManager
extends Node

signal simulation_started
signal simulation_stopped
signal simulation_error(error_message: String)
signal player_position_changed(position: Vector2i)
signal trigger_activated(trigger_id: String)
signal event_executed(event_id: String)

var is_simulating: bool = false
var simulation_speed: float = 1.0
var simulation_time: float = 0.0

var simulated_player: Dictionary = {}
var current_level: LevelData
var trigger_manager: TriggerManager
var event_manager: EventManager
var tile_manager: TileManager
var layer_manager: LayerManager

var simulation_timers: Array = []

func setup(level: LevelData, triggers: TriggerManager, events: EventManager, tiles: TileManager, layers: LayerManager) -> void:
	current_level = level
	trigger_manager = triggers
	event_manager = events
	tile_manager = tiles
	layer_manager = layers

func start_simulation() -> bool:
	if current_level == null:
		emit_signal("simulation_error", "没有可模拟的关卡数据")
		return false
	
	is_simulating = true
	simulation_time = 0.0
	simulation_timers.clear()
	
	simulated_player = {
		"position": current_level.spawn_point,
		"health": 100,
		"max_health": 100,
		"items": [],
		"score": 0,
		"is_alive": true
	}
	
	_initialize_enemies()
	
	EventBus.send_log("开始模拟关卡: %s" % current_level.level_name)
	emit_signal("simulation_started")
	emit_signal("player_position_changed", simulated_player.position)
	
	return true

func stop_simulation() -> void:
	is_simulating = false
	simulation_timers.clear()
	EventBus.send_log("停止模拟")
	emit_signal("simulation_stopped")

func _process(delta: float) -> void:
	if not is_simulating:
		return
	
	simulation_time += delta * simulation_speed
	_update_timers(delta * simulation_speed)

func _update_timers(delta: float) -> void:
	for i in range(simulation_timers.size() - 1, -1, -1):
		var timer = simulation_timers[i]
		timer["time_remaining"] -= delta
		
		if timer["time_remaining"] <= 0:
			_process_timer_expired(timer)
			simulation_timers.remove_at(i)

func _process_timer_expired(timer: Dictionary) -> void:
	match timer["type"]:
		"enemy_respawn":
			_respawn_enemy(timer["trigger_id"])
		"event_delay":
			_execute_delayed_event(timer["event_id"])

func move_player(direction: Vector2i) -> void:
	if not is_simulating or not simulated_player.get("is_alive", true):
		return
	
	var new_position = simulated_player.position + direction
	
	if _is_valid_position(new_position):
		simulated_player.position = new_position
		emit_signal("player_position_changed", new_position)
		_check_triggers_at_position(new_position)
		_check_win_condition()

func _is_valid_position(pos: Vector2i) -> bool:
	for i in range(layer_manager.get_layer_count()):
		var layer = layer_manager.get_layer(i)
		if not layer.visible:
			continue
		
		var tile_id = layer.get_tile(pos)
		if not tile_id.is_empty():
			var tile = tile_manager.get_tile(tile_id)
			if tile != null and tile.collision:
				return false
	
	return true

func _check_triggers_at_position(pos: Vector2i) -> void:
	for trigger in trigger_manager.get_triggers():
		if trigger.position == pos:
			_activate_trigger(trigger)

func _activate_trigger(trigger: TriggerData) -> void:
	EventBus.send_log("激活触发器: %s (%s)" % [trigger.trigger_id, trigger.trigger_type])
	emit_signal("trigger_activated", trigger.trigger_id)
	
	match trigger.trigger_type:
		"CHECKPOINT":
			trigger.parameters["activated"] = true
			trigger_manager.update_trigger(trigger.trigger_id, trigger.parameters)
		
		"PRESSURE_PLATE":
			var damage = trigger.parameters.get("damage", 0)
			if damage > 0:
				_damage_player(damage)
		
		"WARP":
			var target_level = trigger.parameters.get("target_level", "")
			var target_spawn = trigger.parameters.get("target_spawn", Vector2i.ZERO)
			if not target_level.is_empty():
				EventBus.send_log("传送至关卡: %s" % target_level)
			elif target_spawn != Vector2i.ZERO:
				simulated_player.position = target_spawn
				emit_signal("player_position_changed", target_spawn)
		
		"DOOR":
			var is_open = trigger.parameters.get("is_open", false)
			if not is_open:
				_damage_player(10)
	
	trigger_manager.fire_trigger(trigger.trigger_id)

func _damage_player(amount: int) -> void:
	var health = simulated_player.get("health", 100)
	health -= amount
	simulated_player["health"] = max(0, health)
	
	EventBus.send_log("玩家受到伤害: %d (剩余: %d)" % [amount, health])
	
	if health <= 0:
		simulated_player["is_alive"] = false
		EventBus.send_log("玩家死亡!")
		stop_simulation()

func _check_win_condition() -> void:
	var win_events = event_manager.get_events_by_type("LEVEL_COMPLETE")
	for event in win_events:
		if event.enabled:
			EventBus.send_log("★ 关卡完成!")
			stop_simulation()
			return

func _initialize_enemies() -> void:
	var enemy_spawns = trigger_manager.get_triggers_by_type("ENEMY_SPAWN")
	for spawn in enemy_spawns:
		var respawn_time = spawn.parameters.get("respawn_time", 5.0)
		simulation_timers.append({
			"type": "enemy_respawn",
			"trigger_id": spawn.trigger_id,
			"time_remaining": respawn_time
		})

func _respawn_enemy(trigger_id: String) -> void:
	var trigger = trigger_manager.get_trigger(trigger_id)
	if trigger == null:
		return
	
	var enemy_type = trigger.parameters.get("enemy_type", "slime")
	var health = trigger.parameters.get("max_health", 10)
	
	EventBus.send_log("敌人刷新: %s (HP: %d)" % [enemy_type, health])
	
	var respawn_time = trigger.parameters.get("respawn_time", 5.0)
	simulation_timers.append({
		"type": "enemy_respawn",
		"trigger_id": trigger_id,
		"time_remaining": respawn_time
	})

func _execute_delayed_event(event_id: String) -> void:
	event_manager.execute_event(event_id)
	emit_signal("event_executed", event_id)

func add_delayed_event(event_id: String, delay: float) -> void:
	simulation_timers.append({
		"type": "event_delay",
		"event_id": event_id,
		"time_remaining": delay
	})

func set_simulation_speed(speed: float) -> void:
	simulation_speed = clamp(speed, 0.1, 10.0)

func get_simulation_status() -> Dictionary:
	return {
		"is_simulating": is_simulating,
		"simulation_time": simulation_time,
		"simulation_speed": simulation_speed,
		"player": simulated_player
	}
