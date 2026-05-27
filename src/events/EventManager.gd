class_name EventManager
extends Node

signal event_added(event_id)
signal event_removed(event_id)
signal event_updated(event_id)
signal event_executed(event_id, result)

var events: Dictionary = {}

func execute_event(event_id: String, activator: Object = null, trigger_params: Dictionary = {}) -> void:
	if not events.has(event_id):
		return
	
	var event = events[event_id]
	if not event.enabled:
		return
	
	EventBus.send_log("执行事件: %s (%s)" % [event_id, event.event_type])
	
	var result: Dictionary = {"success": true}
	
	match event.event_type:
		"LEVEL_COMPLETE":
			result = _execute_level_complete(event, activator, trigger_params)
		"ENEMY_KILL":
			result = _execute_enemy_kill(event, activator, trigger_params)
		"COLLECT_ITEM":
			result = _execute_collect_item(event, activator, trigger_params)
		"TOGGLE_ACTIVE":
			result = _execute_toggle_active(event, activator, trigger_params)
		"TELEPORT":
			result = _execute_teleport(event, activator, trigger_params)
		"DIALOGUE":
			result = _execute_dialogue(event, activator, trigger_params)
		"CUSTOM":
			result = _execute_custom(event, activator, trigger_params)
	
	emit_signal("event_executed", event_id, result)

func _execute_level_complete(event: GameEvent, activator: Object, trigger_params: Dictionary) -> Dictionary:
	EventBus.send_log("★ 关卡完成!")
	return {"success": true, "message": "level_complete"}

func _execute_enemy_kill(event: GameEvent, activator: Object, trigger_params: Dictionary) -> Dictionary:
	var params = event.parameters
	params.current_count = params.get("current_count", 0) + 1
	
	if params.current_count >= params.required_kills:
		EventBus.send_log("已击杀所有目标敌人!")
		return {"success": true, "completed": true}
	else:
		EventBus.send_log("击杀敌人 %d/%d" % [params.current_count, params.required_kills])
		return {"success": true, "completed": false}

func _execute_collect_item(event: GameEvent, activator: Object, trigger_params: Dictionary) -> Dictionary:
	var params = event.parameters
	params.current_count = params.get("current_count", 0) + 1
	
	if params.current_count >= params.required_count:
		EventBus.send_log("已收集所有物品!")
		return {"success": true, "completed": true}
	else:
		EventBus.send_log("收集物品 %d/%d" % [params.current_count, params.required_count])
		return {"success": true, "completed": false}

func _execute_toggle_active(event: GameEvent, activator: Object, trigger_params: Dictionary) -> Dictionary:
	var params = event.parameters
	var target_path = params.get("target_node_path", "")
	var new_state = params.get("set_active", true)
	
	if params.get("toggle_mode", true):
		new_state = not new_state
		params.set_active = new_state
	
	EventBus.send_log("切换节点状态: %s -> %s" % [target_path, new_state])
	return {"success": true, "target": target_path, "active": new_state}

func _execute_teleport(event: GameEvent, activator: Object, trigger_params: Dictionary) -> Dictionary:
	var params = event.parameters
	var target_pos = params.get("target_position", Vector2i.ZERO)
	var target_level = params.get("target_level", "")
	
	if not target_level.is_empty():
		EventBus.send_log("传送到关卡: %s" % target_level)
	else:
		EventBus.send_log("传送到位置: (%d, %d)" % [target_pos.x, target_pos.y])
	
	return {"success": true, "target_position": target_pos, "target_level": target_level}

func _execute_dialogue(event: GameEvent, activator: Object, trigger_params: Dictionary) -> Dictionary:
	var params = event.parameters
	var speaker = params.get("speaker_name", "")
	var text = params.get("dialogue_text", "")
	
	EventBus.send_log("[%s]: %s" % [speaker, text])
	return {"success": true, "speaker": speaker, "text": text}

func _execute_custom(event: GameEvent, activator: Object, trigger_params: Dictionary) -> Dictionary:
	var params = event.parameters
	EventBus.send_log("执行自定义事件: %s" % params.get("script_path", "unknown"))
	return {"success": true, "custom_data": params.get("parameters", {})}

func add_event(event: GameEvent) -> void:
	events[event.event_id] = event
	emit_signal("event_added", event.event_id)
	GameState.emit_signal("event_placed", event)

func remove_event(event_id: String) -> void:
	if events.has(event_id):
		events.erase(event_id)
		emit_signal("event_removed", event_id)
		GameState.emit_signal("event_removed", event_id)

func get_event(event_id: String) -> GameEvent:
	return events.get(event_id, null)

func get_events() -> Array[GameEvent]:
	return events.values()

func get_events_by_type(type: String) -> Array[GameEvent]:
	var result: Array[GameEvent] = []
	for event in events.values():
		if event.event_type == type:
			result.append(event)
	return result

func get_events_for_trigger(trigger_id: String) -> Array[GameEvent]:
	var result: Array[GameEvent] = []
	for event in events.values():
		if event.trigger_id == trigger_id:
			result.append(event)
	return result

func update_event(event_id: String, parameters: Dictionary) -> void:
	if events.has(event_id):
		events[event_id].parameters = parameters
		emit_signal("event_updated", event_id)

func toggle_event_enabled(event_id: String) -> void:
	if events.has(event_id):
		events[event_id].enabled = not events[event_id].enabled
		emit_signal("event_updated", event_id)

func get_event_types() -> Array[String]:
	return ["LEVEL_COMPLETE", "ENEMY_KILL", "COLLECT_ITEM", "TOGGLE_ACTIVE", "TELEPORT", "DIALOGUE", "CUSTOM"]

func get_event_type_name(type: String) -> String:
	match type:
		"LEVEL_COMPLETE":
			return "通关条件"
		"ENEMY_KILL":
			return "击杀敌人"
		"COLLECT_ITEM":
			return "收集物品"
		"TOGGLE_ACTIVE":
			return "激活/取消激活"
		"TELEPORT":
			return "传送"
		"DIALOGUE":
			return "对话"
		"CUSTOM":
			return "自定义"
		_:
			return type

func create_event(type: String, trigger_id: String) -> GameEvent:
	var event := GameEvent.new()
	event.event_id = "event_%d" % events.size()
	event.event_type = type
	event.trigger_id = trigger_id
	event.parameters = _get_default_parameters(type)
	add_event(event)
	return event

func _get_default_parameters(type: String) -> Dictionary:
	match type:
		"LEVEL_COMPLETE":
			return {
				"next_level": "",
				"show_victory_screen": true,
				"save_progress": true
			}
		"ENEMY_KILL":
			return {
				"target_enemies": [],
				"required_kills": 1,
				"on_complete_trigger": ""
			}
		"COLLECT_ITEM":
			return {
				"item_id": "",
				"required_count": 1,
				"current_count": 0,
				"on_complete_trigger": ""
			}
		"TOGGLE_ACTIVE":
			return {
				"target_node_path": "",
				"set_active": true,
				"toggle_mode": true
			}
		"TELEPORT":
			return {
				"target_position": Vector2i.ZERO,
				"target_level": "",
				"fade_transition": true,
				"fade_color": Color.BLACK
			}
		"DIALOGUE":
			return {
				"dialogue_id": "",
				"speaker_name": "",
				"dialogue_text": "",
				"pause_game": true
			}
		"CUSTOM":
			return {
				"script_path": "",
				"function_name": "",
				"parameters": {}
			}
		_:
			return {}

func clear() -> void:
	events.clear()
