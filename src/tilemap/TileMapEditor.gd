class_name TileMapEditor
extends Node2D

signal tile_placed_at(grid_pos, tile_id, layer_index)
signal tile_erased_at(grid_pos, layer_index)

var grid_size: int = 16
var zoom: float = 1.0
var camera_pos: Vector2 = Vector2.ZERO

var current_level: LevelData
var tile_manager: TileManager
var layer_manager: LayerManager
var grid: Node2D

func _ready():
	grid = Node2D.new()
	add_child(grid)

func setup(level: LevelData, tile_mgr: TileManager, layer_mgr: LayerManager) -> void:
	current_level = level
	tile_manager = tile_mgr
	layer_manager = layer_mgr
	grid_size = level.tile_size
	queue_redraw()

func world_to_grid(world_pos: Vector2) -> Vector2i:
	return Vector2i(
		int(floor((world_pos.x + camera_pos.x) / (grid_size * zoom))),
		int(floor((world_pos.y + camera_pos.y) / (grid_size * zoom)))
	)

func grid_to_world(grid_pos: Vector2i) -> Vector2:
	return Vector2(
		grid_pos.x * grid_size * zoom - camera_pos.x,
		grid_pos.y * grid_size * zoom - camera_pos.y
	)

func paint_tile(grid_pos: Vector2i, tile_id: String, layer_index: int) -> void:
	if layer_index < 0 or layer_index >= layer_manager.get_layer_count():
		return
	if layer_manager.get_layer(layer_index).locked:
		return
	
	layer_manager.get_layer(layer_index).set_tile(grid_pos, tile_id)
	GameState.emit_signal("tile_placed", grid_pos, tile_id, layer_index)
	emit_signal("tile_placed_at", grid_pos, tile_id, layer_index)
	queue_redraw()

func erase_tile(grid_pos: Vector2i, layer_index: int) -> void:
	if layer_index < 0 or layer_index >= layer_manager.get_layer_count():
		return
	if layer_manager.get_layer(layer_index).locked:
		return
	
	layer_manager.get_layer(layer_index).remove_tile(grid_pos)
	GameState.emit_signal("tile_erased", grid_pos, layer_index)
	emit_signal("tile_erased_at", grid_pos, layer_index)
	queue_redraw()

func fill_area(start_pos: Vector2i, end_pos: Vector2i, tile_id: String, layer_index: int) -> void:
	if layer_index < 0 or layer_index >= layer_manager.get_layer_count():
		return
	if layer_manager.get_layer(layer_index).locked:
		return
	
	var min_x = min(start_pos.x, end_pos.x)
	var max_x = max(start_pos.x, end_pos.x)
	var min_y = min(start_pos.y, end_pos.y)
	var max_y = max(start_pos.y, end_pos.y)
	
	for x in range(min_x, max_x + 1):
		for y in range(min_y, max_y + 1):
			paint_tile(Vector2i(x, y), tile_id, layer_index)

func flood_fill(start_pos: Vector2i, tile_id: String, layer_index: int) -> void:
	if layer_index < 0 or layer_index >= layer_manager.get_layer_count():
		return
	if layer_manager.get_layer(layer_index).locked:
		return
	
	var target_tile = layer_manager.get_layer(layer_index).get_tile(start_pos)
	if target_tile == tile_id:
		return
	
	var to_fill: Array[Vector2i] = [start_pos]
	var filled: Array[Vector2i] = []
	
	while to_fill.size() > 0:
		var pos = to_fill.pop_back()
		if pos in filled:
			continue
		if layer_manager.get_layer(layer_index).get_tile(pos) != target_tile:
			continue
		
		filled.append(pos)
		layer_manager.get_layer(layer_index).set_tile(pos, tile_id)
		
		to_fill.append(Vector2i(pos.x + 1, pos.y))
		to_fill.append(Vector2i(pos.x - 1, pos.y))
		to_fill.append(Vector2i(pos.x, pos.y + 1))
		to_fill.append(Vector2i(pos.x, pos.y - 1))
	
	queue_redraw()

func clear_layer(layer_index: int) -> void:
	if layer_index >= 0 and layer_index < layer_manager.get_layer_count():
		layer_manager.get_layer(layer_index).clear()
		queue_redraw()

func _draw() -> void:
	if current_level == null:
		return
	
	_draw_grid()
	
	var layers_to_draw: Array = []
	for i in range(layer_manager.get_layer_count()):
		var layer = layer_manager.get_layer(i)
		if layer.visible:
			layers_to_draw.append({"index": i, "layer": layer, "z_index": layer.z_index})
	
	layers_to_draw.sort_custom(func(a, b): return a.z_index < b.z_index)
	
	for layer_data in layers_to_draw:
		var layer = layer_data.layer
		var layer_index = layer_data.index
		
		for pos in layer.tiles.keys():
			var tile_id = layer.tiles[pos]
			var tile = tile_manager.get_tile(tile_id)
			if tile == null or not tile.has_texture():
				continue
			
			var world_pos = grid_to_world(pos)
			var draw_rect := Rect2(world_pos, Vector2(grid_size * zoom, grid_size * zoom))
			draw_texture_rect(tile.texture, draw_rect, false, Color.WHITE)
	
	_draw_selected_layer_highlight()

func _draw_grid() -> void:
	if zoom < 0.5:
		return
	
	var grid_color = Color(0.5, 0.5, 0.5, 0.3)
	var grid_color_strong = Color(0.7, 0.7, 0.7, 0.5)
	
	var step := grid_size * zoom
	var start_x = int(floor(-camera_pos.x / step) * step) + camera_pos.x
	var start_y = int(floor(-camera_pos.y / step) * step) + camera_pos.y
	
	for x in range(start_x, get_viewport_rect().size.x, step):
		var line_pos = int(x)
		var color = grid_color if int(x - camera_pos.x) % (step * 8) != 0 else grid_color_strong
		draw_line(Vector2(line_pos, 0), Vector2(line_pos, get_viewport_rect().size.y), color)
	
	for y in range(start_y, get_viewport_rect().size.y, step):
		var line_pos = int(y)
		var color = grid_color if int(y - camera_pos.y) % (step * 8) != 0 else grid_color_strong
		draw_line(Vector2(0, line_pos), Vector2(get_viewport_rect().size.x, line_pos), color)

func _draw_selected_layer_highlight() -> void:
	var highlight_color = Color(1, 0, 0, 0.1)
	var current_layer_data = layer_manager.get_layer(GameState.current_layer)
	if current_layer_data == null or not current_layer_data.visible:
		return
	
	for pos in current_layer_data.tiles.keys():
		var world_pos = grid_to_world(pos)
		var draw_rect := Rect2(world_pos, Vector2(grid_size * zoom, grid_size * zoom))
		draw_rect(draw_rect, highlight_color, true)
