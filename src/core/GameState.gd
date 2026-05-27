extends Node

signal level_changed(new_level_id)
signal layer_changed(layer_index)
signal tile_placed(grid_pos, tile_id, layer_index)
signal tile_erased(grid_pos, layer_index)
signal trigger_placed(trigger_data)
signal trigger_removed(trigger_id)
signal event_placed(event_data)
signal event_removed(event_id)

var selected_tile_id: String = ""
var selected_trigger_type: String = ""
var selected_event_type: String = ""
var current_layer: int = 0
var brush_size: int = 1
var is_painting: bool = false
var is_erasing: bool = false

func set_selected_tile(tile_id: String) -> void:
	selected_tile_id = tile_id
	selected_trigger_type = ""
	selected_event_type = ""
	emit_signal("tile_placed", Vector2i.ZERO, tile_id, -1)

func set_selected_trigger(trigger_type: String) -> void:
	selected_trigger_type = trigger_type
	selected_tile_id = ""
	selected_event_type = ""

func set_selected_event(event_type: String) -> void:
	selected_event_type = event_type
	selected_tile_id = ""
	selected_trigger_type = ""

func set_current_layer(layer: int) -> void:
	current_layer = layer
	emit_signal("layer_changed", layer)

func set_brush_size(size: int) -> void:
	brush_size = clamp(size, 1, 10)
