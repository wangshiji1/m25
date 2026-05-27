class_name DifficultyManager
extends Node

signal difficulty_changed(new_difficulty: String)
signal batch_adjustment_completed(category: String, count: int)

enum DifficultyLevel {
	EASY,
	NORMAL,
	HARD,
	NIGHTMARE,
	CUSTOM
}

var current_difficulty: String = "NORMAL"
var custom_multipliers: Dictionary = {}

var difficulty_presets: Dictionary = {
	"EASY": {
		"enemy_health_multiplier": 0.6,
		"enemy_damage_multiplier": 0.5,
		"enemy_speed_multiplier": 0.8,
		"enemy_respawn_multiplier": 1.5,
		"trap_frequency_multiplier": 0.5,
		"trap_damage_multiplier": 0.5,
		"switch_repeat_multiplier": 0.5,
		"reward_multiplier": 1.5,
		"checkpoint_frequency": 1.5
	},
	"NORMAL": {
		"enemy_health_multiplier": 1.0,
		"enemy_damage_multiplier": 1.0,
		"enemy_speed_multiplier": 1.0,
		"enemy_respawn_multiplier": 1.0,
		"trap_frequency_multiplier": 1.0,
		"trap_damage_multiplier": 1.0,
		"switch_repeat_multiplier": 1.0,
		"reward_multiplier": 1.0,
		"checkpoint_frequency": 1.0
	},
	"HARD": {
		"enemy_health_multiplier": 1.5,
		"enemy_damage_multiplier": 1.3,
		"enemy_speed_multiplier": 1.2,
		"enemy_respawn_multiplier": 0.7,
		"trap_frequency_multiplier": 1.5,
		"trap_damage_multiplier": 1.5,
		"switch_repeat_multiplier": 2.0,
		"reward_multiplier": 0.8,
		"checkpoint_frequency": 0.7
	},
	"NIGHTMARE": {
		"enemy_health_multiplier": 2.5,
		"enemy_damage_multiplier": 2.0,
		"enemy_speed_multiplier": 1.5,
		"enemy_respawn_multiplier": 0.4,
		"trap_frequency_multiplier": 2.5,
		"trap_damage_multiplier": 2.5,
		"switch_repeat_multiplier": 3.0,
		"reward_multiplier": 0.5,
		"checkpoint_frequency": 0.4
	}
}

func get_difficulty_levels() -> Array[String]:
	return ["EASY", "NORMAL", "HARD", "NIGHTMARE", "CUSTOM"]

func get_difficulty_name(level: String) -> String:
	match level:
		"EASY":
			return "简单"
		"NORMAL":
			return "普通"
		"HARD":
			return "困难"
		"NIGHTMARE":
			return "噩梦"
		"CUSTOM":
			return "自定义"
		_:
			return level

func set_difficulty(level: String, trigger_manager: TriggerManager, event_manager: EventManager) -> void:
	if not difficulty_presets.has(level) and level != "CUSTOM":
		return
	
	current_difficulty = level
	emit_signal("difficulty_changed", level)
	
	var multipliers = difficulty_presets.get(level, custom_multipliers)
	
	_apply_enemy_adjustments(trigger_manager, multipliers)
	_apply_trap_adjustments(trigger_manager, multipliers)
	_apply_switch_adjustments(trigger_manager, multipliers)
	_apply_checkpoint_adjustments(trigger_manager, multipliers)
	_apply_event_adjustments(event_manager, multipliers)
	
	EventBus.send_log("难度已调整为: %s" % get_difficulty_name(level))

func _apply_enemy_adjustments(trigger_manager: TriggerManager, multipliers: Dictionary) -> void:
	var enemy_spawns = trigger_manager.get_triggers_by_type("ENEMY_SPAWN")
	var count = 0
	
	for trigger in enemy_spawns:
		var params = trigger.parameters
		if params.has("max_health"):
			params["max_health"] = int(params["max_health"] * multipliers.get("enemy_health_multiplier", 1.0))
		if params.has("respawn_time"):
			params["respawn_time"] = max(1.0, params["respawn_time"] * multipliers.get("enemy_respawn_multiplier", 1.0))
		if params.has("damage"):
			params["damage"] = int(params["damage"] * multipliers.get("enemy_damage_multiplier", 1.0))
		if params.has("speed"):
			params["speed"] = params["speed"] * multipliers.get("enemy_speed_multiplier", 1.0)
		
		trigger_manager.update_trigger(trigger.trigger_id, params)
		count += 1
	
	emit_signal("batch_adjustment_completed", "enemies", count)

func _apply_trap_adjustments(trigger_manager: TriggerManager, multipliers: Dictionary) -> void:
	var pressure_plates = trigger_manager.get_triggers_by_type("PRESSURE_PLATE")
	var count = 0
	
	for trigger in pressure_plates:
		var params = trigger.parameters
		if params.has("damage"):
			params["damage"] = int(params["damage"] * multipliers.get("trap_damage_multiplier", 1.0))
		if params.has("frequency"):
			params["frequency"] = params["frequency"] * multipliers.get("trap_frequency_multiplier", 1.0)
		
		trigger_manager.update_trigger(trigger.trigger_id, params)
		count += 1
	
	emit_signal("batch_adjustment_completed", "traps", count)

func _apply_switch_adjustments(trigger_manager: TriggerManager, multipliers: Dictionary) -> void:
	var switches = trigger_manager.get_triggers_by_type("TOGGLE_SWITCH")
	var count = 0
	
	for trigger in switches:
		var params = trigger.parameters
		if params.has("repeat_count"):
			params["repeat_count"] = int(params["repeat_count"] * multipliers.get("switch_repeat_multiplier", 1.0))
		
		trigger_manager.update_trigger(trigger.trigger_id, params)
		count += 1
	
	emit_signal("batch_adjustment_completed", "switches", count)

func _apply_checkpoint_adjustments(trigger_manager: TriggerManager, multipliers: Dictionary) -> void:
	var checkpoints = trigger_manager.get_triggers_by_type("CHECKPOINT")
	var count = checkpoints.size()
	
	emit_signal("batch_adjustment_completed", "checkpoints", count)

func _apply_event_adjustments(event_manager: EventManager, multipliers: Dictionary) -> void:
	var events = event_manager.get_events()
	var count = 0
	
	for event in events:
		var params = event.parameters
		if params.has("reward_amount"):
			params["reward_amount"] = int(params["reward_amount"] * multipliers.get("reward_multiplier", 1.0))
			event_manager.update_event(event.event_id, params)
			count += 1
	
	emit_signal("batch_adjustment_completed", "events", count)

func batch_adjust_enemies(trigger_manager: TriggerManager, health_mult: float = 1.0, damage_mult: float = 1.0, speed_mult: float = 1.0, respawn_mult: float = 1.0) -> void:
	var enemy_spawns = trigger_manager.get_triggers_by_type("ENEMY_SPAWN")
	
	for trigger in enemy_spawns:
		var params = trigger.parameters
		if params.has("max_health"):
			params["max_health"] = int(params["max_health"] * health_mult)
		if params.has("damage"):
			params["damage"] = int(params["damage"] * damage_mult)
		if params.has("speed"):
			params["speed"] = params["speed"] * speed_mult
		if params.has("respawn_time"):
			params["respawn_time"] = max(1.0, params["respawn_time"] * respawn_mult)
		trigger_manager.update_trigger(trigger.trigger_id, params)
	
	EventBus.send_log("批量调整敌人属性: 共 %d 个敌人" % enemy_spawns.size())

func batch_adjust_traps(trigger_manager: TriggerManager, damage_mult: float = 1.0, frequency_mult: float = 1.0) -> void:
	var traps = trigger_manager.get_triggers_by_type("PRESSURE_PLATE")
	
	for trigger in traps:
		var params = trigger.parameters
		if params.has("damage"):
			params["damage"] = int(params["damage"] * damage_mult)
		if params.has("frequency"):
			params["frequency"] = params["frequency"] * frequency_mult
		trigger_manager.update_trigger(trigger.trigger_id, params)
	
	EventBus.send_log("批量调整机关: 共 %d 个机关" % traps.size())

func batch_adjust_respawn_times(trigger_manager: TriggerManager, multiplier: float) -> void:
	var enemy_spawns = trigger_manager.get_triggers_by_type("ENEMY_SPAWN")
	
	for trigger in enemy_spawns:
		var params = trigger.parameters
		if params.has("respawn_time"):
			params["respawn_time"] = max(1.0, params["respawn_time"] * multiplier)
		trigger_manager.update_trigger(trigger.trigger_id, params)
	
	EventBus.send_log("批量调整重生时间: 共 %d 个敌人" % enemy_spawns.size())

func set_custom_multiplier(key: String, value: float) -> void:
	custom_multipliers[key] = value

func get_current_multipliers() -> Dictionary:
	return difficulty_presets.get(current_difficulty, custom_multipliers)
