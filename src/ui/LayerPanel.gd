class_name LayerPanel
extends VBoxContainer

signal layer_selected(layer_index: int)
signal layer_visibility_toggled(layer_index: int, visible: bool)
signal layer_locked_toggled(layer_index: int, locked: bool)

var layer_manager: LayerManager
var selected_layer: int = 0

var layer_list_container: VBoxContainer
var add_layer_button: Button
var remove_layer_button: Button
var scroll_container: ScrollContainer

func setup(manager: LayerManager) -> void:
	layer_manager = manager
	layer_manager.layer_added.connect(_on_layer_added)
	layer_manager.layer_removed.connect(_on_layer_removed)
	layer_manager.layers_reordered.connect(_on_layers_reordered)
	_build_ui()
	_refresh_layers()

func _build_ui() -> void:
	var button_row := HBoxContainer.new()
	button_row.add_theme_constant_override("separation", 4)
	add_child(button_row)
	
	add_layer_button = Button.new()
	add_layer_button.text = "+ 新建图层"
	add_layer_button.custom_minimum_size = Vector2(80, 28)
	add_layer_button.pressed.connect(_on_add_layer_pressed)
	button_row.add_child(add_layer_button)
	
	remove_layer_button = Button.new()
	remove_layer_button.text = "- 删除"
	remove_layer_button.custom_minimum_size = Vector2(60, 28)
	remove_layer_button.pressed.connect(_on_remove_layer_pressed)
	button_row.add_child(remove_layer_button)
	
	scroll_container = ScrollContainer.new()
	scroll_container.custom_minimum_size = Vector2(0, 150)
	scroll_container.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll_container)
	
	layer_list_container = VBoxContainer.new()
	layer_list_container.add_theme_constant_override("separation", 2)
	scroll_container.add_child(layer_list_container)

func _refresh_layers() -> void:
	for child in layer_list_container.get_children():
		child.queue_free()
	
	for i in range(layer_manager.get_layer_count()):
		var layer = layer_manager.get_layer(i)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 4)
		
		var visibility_btn := Button.new()
		visibility_btn.text = "👁" if layer.visible else "⬛"
		visibility_btn.custom_minimum_size = Vector2(28, 24)
		visibility_btn.pressed.connect(_on_visibility_pressed.bind(i))
		row.add_child(visibility_btn)
		
		var lock_btn := Button.new()
		lock_btn.text = "🔓" if not layer.locked else "🔒"
		lock_btn.custom_minimum_size = Vector2(28, 24)
		lock_btn.pressed.connect(_on_lock_pressed.bind(i))
		row.add_child(lock_btn)
		
		var name_label := Label.new()
		name_label.text = layer.name
		name_label.custom_minimum_size = Vector2(80, 24)
		row.add_child(name_label)
		
		row.gui_input.connect(_on_layer_gui_input.bind(i))
		
		if i == selected_layer:
			row.modulate = Color(0.8, 0.9, 1.0)
		
		layer_list_container.add_child(row)

func _on_visibility_pressed(index: int) -> void:
	var layer = layer_manager.get_layer(index)
	if layer:
		layer_manager.set_layer_visible(index, not layer.visible)
		_refresh_layers()

func _on_lock_pressed(index: int) -> void:
	var layer = layer_manager.get_layer(index)
	if layer:
		layer_manager.set_layer_locked(index, not layer.locked)
		_refresh_layers()

func _on_layer_gui_input(event: InputEvent, index: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		selected_layer = index
		GameState.set_current_layer(index)
		emit_signal("layer_selected", index)
		_refresh_layers()

func _on_layer_added(index: int) -> void:
	_refresh_layers()

func _on_layer_removed(index: int) -> void:
	_refresh_layers()

func _on_layers_reordered() -> void:
	_refresh_layers()

func _on_add_layer_pressed() -> void:
	layer_manager.add_layer()

func _on_remove_layer_pressed() -> void:
	if layer_manager.get_layer_count() > 1:
		layer_manager.remove_layer(selected_layer)
