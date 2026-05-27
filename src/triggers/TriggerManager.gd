class_name TriggerManager
extends Node

signal trigger_added(trigger_id)
signal trigger_removed(trigger_id)
signal trigger_updated(trigger_id)
signal trigger_fired(trigger_id, trigger_data)

var triggers: Dictionary = {}
var event_manager: EventManager = null

func set_event_manager(manager: EventManager) -> void:
	event_manager = manager

func add_trigger(trigger: TriggerData) -> void:
	triggers[trigger.trigger_id] = trigger
	emit_signal("trigger_added", trigger.trigger_id)
	GameState.emit_signal("trigger_placed", trigger)

func remove_trigger(trigger_id: String) -> void:
	if triggers.has(trigger_id):
		triggers.erase(trigger_id)
		emit_signal("trigger_removed", trigger_id)
		GameState.emit_signal("trigger_removed", trigger_id)

func get_trigger(trigger_id: String) -> TriggerData:
	return triggers.get(trigger_id, null)

func get_triggers() -> Array[TriggerData]:
	return triggers.values()

func get_triggers_by_type(type: String) -> Array[TriggerData]:
	var result: Array[TriggerData] = []
	for trigger in triggers.values():
		if trigger.trigger_type == type:
			result.append(trigger)
	return result

func update_trigger(trigger_id: String, parameters: Dictionary) -> void:
	if triggers.has(trigger_id):
		triggers[trigger_id].parameters = parameters
		emit_signal("trigger_updated", trigger_id)

func link_event_to_trigger(trigger_id: String, event_id: String) -> void:
	if triggers.has(trigger_id):
		if not event_id in triggers[trigger_id].target_events:
			triggers[trigger_id].target_events.append(event_id)

func unlink_event_from_trigger(trigger_id: String, event_id: String) -> void:
	if triggers.has(trigger_id):
		triggers[trigger_id].target_events.erase(event_id)

func fire_trigger(trigger_id: String, activator: Object = null) -> void:
	if not triggers.has(trigger_id):
		return
	
	var trigger = triggers[trigger_id]
	EventBus.send_log("触发器触发: %s" % trigger_id)
	emit_signal("trigger_fired", trigger_id, trigger.parameters)
	
	if event_manager != null:
		for event_id in trigger.target_events:
			event_manager.execute_event(event_id, activator, trigger.parameters)

func get_linked_events(trigger_id: String) -> Array[String]:
	if triggers.has(trigger_id):
		return triggers[trigger_id].target_events
	return []

func get_trigger_types() -> Array[String]:
	return ["ENEMY_SPAWN", "TOGGLE_SWITCH", "PRESSURE_PLATE", "CHECKPOINT", "WARP", "DOOR", "CUSTOM"]

func get_trigger_type_name(type: String) -> String:
	match type:
		"ENEMY_SPAWN":
			return "怪物刷新点"
		"TOGGLE_SWITCH":
			return "开关机关"
		"PRESSURE_PLATE":
			return "压力板"
		"CHECKPOINT":
			return "检查点"
		"WARP":
			return "传送门"
		"DOOR":
			return "门"
		"CUSTOM":
			return "自定义"
		_:
			return type

func get_trigger_type_color(type: String) -> Color:
	match type:
		"ENEMY_SPAWN":
			return Color(1, 0.3, 0.3)
		"TOGGLE_SWITCH":
			return Color(1, 0.8, 0.2)
		"PRESSURE_PLATE":
			return Color(0.8, 0.4, 0.8)
		"CHECKPOINT":
			return Color(0.3, 1, 0.3)
		"WARP":
			return Color(0.3, 0.6, 1)
		"DOOR":
			return Color(0.8, 0.6, 0.3)
		"CUSTOM":
			return Color(0.6, 0.6, 0.6)
		_:
			return Color(1, 1, 1)

func create_trigger(type: String, position: Vector2i) -> TriggerData:
	var trigger := TriggerData.new()
	trigger.trigger_id = "trigger_%d" % triggers.size()
	trigger.trigger_type = type
	trigger.position = position
	trigger.parameters = _get_default_parameters(type)
	add_trigger(trigger)
	return trigger

func _get_default_parameters(type: String) -> Dictionary:
	match type:
		"ENEMY_SPAWN":
			return {
				"enemy_type": "slime",
				"respawn_time": 5.0,
				"patrol_range": 100.0,
				"max_health": 10
			}
		"TOGGLE_SWITCH":
			return {
				"initial_state": false,
				"one_shot": false,
				"linked_doors": []
			}
		"PRESSURE_PLATE":
			return {
				"activated_by_player": true,
				"activated_by_enemy": false,
				"weight_threshold": 0.0,
				"linked_events": []
			}
		"CHECKPOINT":
			return {
				"activated": false,
				"checkpoint_name": "checkpoint_1"
			}
		"WARP":
			return {
				"target_level": "",
				"target_spawn": Vector2i.ZERO,
				"warp_type": "instant"
			}
		"DOOR":
			return {
				"is_open": false,
				"key_required": false,
				"key_id": "",
				"linked_switch": ""
			}
		"CUSTOM":
			return {
				"script_path": "",
				"custom_data": {}
			}
		_:
			return {}

func clear() -> void:
	triggers.clear()
