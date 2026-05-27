class_name EventRenderer
extends Node2D

signal event_selected(event_id)

var event_manager: EventManager
var grid_size: int = 16
var zoom: float = 1.0
var camera_pos: Vector2 = Vector2.ZERO
var selected_event: String = ""
var visible: bool = true

func setup(manager: EventManager, tile_size: int) -> void:
	event_manager = manager
	grid_size = tile_size
	queue_redraw()

func _draw() -> void:
	if event_manager == null or not visible:
		return
	
	for event in event_manager.get_events():
		var color = Color(0.3, 0.8, 1, 0.6)
		var label = "E"
		
		if event.event_type == "LEVEL_COMPLETE":
			color = Color(1, 0.8, 0.3, 0.6)
			label = "★"
		elif event.event_type == "ENEMY_KILL":
			color = Color(1, 0.3, 0.3, 0.6)
			label = "☠"
		elif event.event_type == "COLLECT_ITEM":
			color = Color(0.3, 1, 0.3, 0.6)
			label = "◆"
		
		var font = ThemeDB.fallback_font
		var font_size = int(14 * zoom)
		
		if event.event_id == selected_event:
			draw_rect(
				Rect2(Vector2(20, 20), Vector2(font_size * 2, font_size * 2)),
				Color(1, 1, 0, 0.3),
				true
			)

func toggle_visible() -> void:
	visible = !visible
	queue_redraw()

func set_selected(event_id: String) -> void:
	selected_event = event_id
	queue_redraw()
