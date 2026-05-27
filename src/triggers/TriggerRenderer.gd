class_name TriggerRenderer
extends Node2D

signal trigger_selected(trigger_id)

var trigger_manager: TriggerManager
var grid_size: int = 16
var zoom: float = 1.0
var camera_pos: Vector2 = Vector2.ZERO
var selected_trigger: String = ""

func setup(manager: TriggerManager, tile_size: int) -> void:
	trigger_manager = manager
	grid_size = tile_size
	queue_redraw()

func grid_to_world(grid_pos: Vector2i) -> Vector2:
	return Vector2(
		grid_pos.x * grid_size * zoom - camera_pos.x,
		grid_pos.y * grid_size * zoom - camera_pos.y
	)

func _draw() -> void:
	if trigger_manager == null:
		return
	
	for trigger in trigger_manager.get_triggers():
		var world_pos = grid_to_world(trigger.position)
		var color = trigger_manager.get_trigger_type_color(trigger.trigger_type)
		var size = grid_size * zoom * 0.8
		var rect := Rect2(world_pos + Vector2(grid_size * zoom * 0.1, grid_size * zoom * 0.1), Vector2(size, size))
		
		draw_rect(rect, color, true)
		
		if trigger.trigger_id == selected_trigger:
			var highlight_rect := Rect2(world_pos - Vector2(2, 2), Vector2(grid_size * zoom + 4, grid_size * zoom + 4))
			draw_rect(highlight_rect, Color(1, 1, 0), false, 2.0)
		
		var label = trigger_manager.get_trigger_type_name(trigger.trigger_type).left(2)
		var font = ThemeDB.fallback_font
		var font_size = int(8 * zoom)
		var text_rect := Rect2(world_pos.x, world_pos.y + grid_size * zoom * 0.3, grid_size * zoom, grid_size * zoom)
		draw_string(font, text_rect.position + Vector2(text_rect.size.x / 2.0, 0), label, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size, Color.WHITE)

func get_trigger_at(world_pos: Vector2) -> String:
	if trigger_manager == null:
		return ""
	
	var grid_pos: Vector2i = Vector2i(
		int(floor((world_pos.x + camera_pos.x) / (grid_size * zoom))),
		int(floor((world_pos.y + camera_pos.y) / (grid_size * zoom)))
	)
	
	for trigger in trigger_manager.get_triggers():
		if trigger.position == grid_pos:
			return trigger.trigger_id
	
	return ""

func set_selected(trigger_id: String) -> void:
	selected_trigger = trigger_id
	queue_redraw()
