class_name MainView
extends Control

var editor_controller: EditorController
var tile_map_editor: TileMapEditor
var trigger_renderer: TriggerRenderer
var event_renderer: EventRenderer
var sub_viewport: SubViewport

var zoom: float = 2.0
var camera_pos: Vector2 = Vector2.ZERO
var is_panning: bool = false
var pan_start: Vector2 = Vector2.ZERO

var render_container: Control

func setup(controller: EditorController) -> void:
	editor_controller = controller
	_build_ui()
	_setup_renderers()

func _build_ui() -> void:
	render_container = Control.new()
	render_container.set_anchors_preset(Control.PRESET_FULL_RECT)
	render_container.mouse_filter = Control.MOUSE_FILTER_STOP
	render_container.gui_input.connect(_on_render_gui_input)
	add_child(render_container)
	
	sub_viewport = SubViewport.new()
	sub_viewport.size = Vector2i(1600, 1200)
	sub_viewport.own_world_3d = true
	render_container.add_child(sub_viewport)
	
	var viewport_texture := SubViewportContainer.new()
	viewport_texture.sub_viewport = sub_viewport
	viewport_texture.stretch = true
	viewport_texture.set_anchors_preset(Control.PRESET_FULL_RECT)
	viewport_texture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	render_container.add_child(viewport_texture)

func _setup_renderers() -> void:
	tile_map_editor = TileMapEditor.new()
	sub_viewport.add_child(tile_map_editor)
	
	trigger_renderer = TriggerRenderer.new()
	sub_viewport.add_child(trigger_renderer)
	
	event_renderer = EventRenderer.new()
	sub_viewport.add_child(event_renderer)
	
	_refresh_renderers()

func _refresh_renderers() -> void:
	if editor_controller == null:
		return
	
	tile_map_editor.setup(
		editor_controller.current_level,
		editor_controller.tile_manager,
		editor_controller.layer_manager
	)
	trigger_renderer.setup(editor_controller.trigger_manager, editor_controller.current_level.tile_size)
	event_renderer.setup(editor_controller.event_manager, editor_controller.current_level.tile_size)
	
	_sync_zoom_and_camera()

func _sync_zoom_and_camera() -> void:
	if tile_map_editor:
		tile_map_editor.zoom = zoom
		tile_map_editor.camera_pos = camera_pos
		tile_map_editor.queue_redraw()
	if trigger_renderer:
		trigger_renderer.zoom = zoom
		trigger_renderer.camera_pos = camera_pos
		trigger_renderer.queue_redraw()
	if event_renderer:
		event_renderer.zoom = zoom
		event_renderer.camera_pos = camera_pos
		event_renderer.queue_redraw()

func _on_render_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_MIDDLE:
			if event.pressed:
				is_panning = true
				pan_start = event.position - camera_pos
			else:
				is_panning = false
		
		elif event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			if not GameState.selected_trigger_type.is_empty():
				_place_trigger(event.position)
			elif not GameState.selected_tile_id.is_empty():
				_paint_tile(event.position)
		
		elif event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			_erase_tile(event.position)
	
	elif event is InputEventMouseMotion:
		if is_panning:
			camera_pos = event.position - pan_start
			_sync_zoom_and_camera()
	
	elif event is InputEventMagnifyGesture:
		var new_zoom = zoom * event.factor
		zoom = clamp(new_zoom, 0.25, 16.0)
		_sync_zoom_and_camera()

func _paint_tile(world_pos: Vector2) -> void:
	if tile_map_editor == null or editor_controller == null:
		return
	
	var grid_pos = tile_map_editor.world_to_grid(world_pos)
	var brush = GameState.brush_size
	
	for dx in range(brush):
		for dy in range(brush):
			var pos = grid_pos + Vector2i(dx, dy)
			tile_map_editor.paint_tile(pos, GameState.selected_tile_id, GameState.current_layer)

func _erase_tile(world_pos: Vector2) -> void:
	if tile_map_editor == null:
		return
	
	var grid_pos = tile_map_editor.world_to_grid(world_pos)
	tile_map_editor.erase_tile(grid_pos, GameState.current_layer)

func _place_trigger(world_pos: Vector2) -> void:
	if tile_map_editor == null or editor_controller == null:
		return
	
	var grid_pos = tile_map_editor.world_to_grid(world_pos)
	editor_controller.trigger_manager.create_trigger(GameState.selected_trigger_type, grid_pos)
	trigger_renderer.queue_redraw()

func set_zoom(new_zoom: float) -> void:
	zoom = clamp(new_zoom, 0.25, 16.0)
	_sync_zoom_and_camera()

func zoom_in() -> void:
	set_zoom(zoom * 1.2)

func zoom_out() -> void:
	set_zoom(zoom / 1.2)

func reset_view() -> void:
	zoom = 2.0
	camera_pos = Vector2.ZERO
	_sync_zoom_and_camera()

func refresh_editor() -> void:
	_refresh_renderers()
