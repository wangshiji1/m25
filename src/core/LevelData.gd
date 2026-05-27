class_name LevelData
extends RefCounted

@export var level_id: String = ""
@export var level_name: String = "New Level"
@export var grid_size: Vector2i = Vector2i(256, 256)
@export var tile_size: int = 16
@export var spawn_point: Vector2i = Vector2i.ZERO
@export var layers: Array[LayerData] = []
@export var triggers: Array[TriggerData] = []
@export var events: Array[GameEvent] = []
@export var tileset_ids: Array[String] = []

func add_layer(layer: LayerData) -> void:
	layers.append(layer)

func remove_layer(index: int) -> void:
	if index >= 0 and index < layers.size():
		layers.remove_at(index)

func add_trigger(trigger: TriggerData) -> void:
	triggers.append(trigger)

func remove_trigger(trigger_id: String) -> void:
	for i in range(triggers.size() - 1, -1, -1):
		if triggers[i].trigger_id == trigger_id:
			triggers.remove_at(i)

func add_event(event: GameEvent) -> void:
	events.append(event)

func remove_event(event_id: String) -> void:
	for i in range(events.size() - 1, -1, -1):
		if events[i].event_id == event_id:
			events.remove_at(i)

func clear() -> void:
	layers.clear()
	triggers.clear()
	events.clear()

func duplicate() -> LevelData:
	var copy := LevelData.new()
	copy.level_id = level_id
	copy.level_name = level_name
	copy.grid_size = grid_size
	copy.tile_size = tile_size
	copy.spawn_point = spawn_point
	copy.tileset_ids = tileset_ids.duplicate()
	for layer in layers:
		copy.layers.append(layer.duplicate())
	for trigger in triggers:
		copy.triggers.append(trigger.duplicate())
	for event in events:
		copy.events.append(event.duplicate())
	return copy
