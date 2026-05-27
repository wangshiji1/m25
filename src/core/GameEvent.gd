class_name GameEvent
extends RefCounted

enum EventType {
	LEVEL_COMPLETE,
	ENEMY_KILL,
	COLLECT_ITEM,
	TOGGLE_ACTIVE,
	TELEPORT,
	DIALOGUE,
	CUSTOM
}

@export var event_id: String = ""
@export var event_type: String = "LEVEL_COMPLETE"
@export var trigger_id: String = ""
@export var parameters: Dictionary = {}
@export var enabled: bool = true

func duplicate() -> GameEvent:
	var copy := GameEvent.new()
	copy.event_id = event_id
	copy.event_type = event_type
	copy.trigger_id = trigger_id
	copy.parameters = parameters.duplicate()
	copy.enabled = enabled
	return copy
