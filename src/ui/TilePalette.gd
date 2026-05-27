class_name TilePalette
extends VBoxContainer

signal tile_selected(tile_id: String)

var tile_manager: TileManager
var selected_tile_id: String = ""

var grid_container: GridContainer
var scroll_container: ScrollContainer

func setup(manager: TileManager) -> void:
	tile_manager = manager
	_build_ui()
	_refresh_tiles()

func _build_ui() -> void:
	scroll_container = ScrollContainer.new()
	scroll_container.custom_minimum_size = Vector2(0, 200)
	scroll_container.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll_container)
	
	grid_container = GridContainer.new()
	grid_container.columns = 4
	grid_container.add_theme_constant_override("h_separation", 4)
	grid_container.add_theme_constant_override("v_separation", 4)
	scroll_container.add_child(grid_container)

func _refresh_tiles() -> void:
	for child in grid_container.get_children():
		child.queue_free()
	
	var tiles = tile_manager.get_tile_list()
	
	for tile in tiles:
		var button := TextureButton.new()
		button.stretch_mode = TextureButton.STRETCH_SCALE_ON_EXPAND
		button.custom_minimum_size = Vector2(48, 48)
		
		var texture_rect := TextureRect.new()
		if tile.has_texture():
			texture_rect.texture = tile.texture
			texture_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			texture_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			texture_rect.custom_minimum_size = Vector2(48, 48)
			button.add_child(texture_rect)
		else:
			var label := Label.new()
			label.text = tile.name.left(4)
			label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			button.add_child(label)
		
		button.toolTipText = "ID: %s\nName: %s" % [tile.tile_id, tile.name]
		button.pressed.connect(_on_tile_pressed.bind(tile.tile_id))
		grid_container.add_child(button)

func _on_tile_pressed(tile_id: String) -> void:
	selected_tile_id = tile_id
	emit_signal("tile_selected", tile_id)
	GameState.set_selected_tile(tile_id)
