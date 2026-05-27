class_name TriggerData
extends RefCounted

enum TriggerType {
	ENEMY_SPAWN,
	TOGGLE_SWITCH,
	PRESSURE_PLATE,
	CHECKPOINT,
	WARP,
	DOOR,
	CUSTOM
}

@export var trigger_id: String = ""
@export var trigger_type: String = "ENEMY_SPAWN"
@export var position: Vector2i = Vector2i.ZERO
@export var parameters: Dictionary = {}
@export var target_events: Array[String] = []

func get_type_name() -> String:
	return trigger_type

func duplicate() -> TriggerData:
	var copy := TriggerData.new()
	copy.trigger_id = trigger_id
	copy.trigger_type = trigger_type
	copy.position = position
	copy.parameters = parameters.duplicate()
	copy.target_events = target_events.duplicate()
	return copy
