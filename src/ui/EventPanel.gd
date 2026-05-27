class_name EventPanel
extends VBoxContainer

signal event_type_selected(type: String)

var event_manager: EventManager

var event_type_option: OptionButton
var event_list: VBoxContainer
var create_event_button: Button
var scroll_container: ScrollContainer

func setup(manager: EventManager) -> void:
	event_manager = manager
	event_manager.event_added.connect(_on_event_changed)
	event_manager.event_removed.connect(_on_event_changed)
	_build_ui()
	_refresh_event_list()

func _build_ui() -> void:
	var type_row := HBoxContainer.new()
	type_row.add_theme_constant_override("separation", 4)
	add_child(type_row)
	
	var type_label := Label.new()
	type_label.text = "类型:"
	type_row.add_child(type_label)
	
	event_type_option = OptionButton.new()
	for type in event_manager.get_event_types():
		event_type_option.add_item(event_manager.get_event_type_name(type))
	event_type_option.item_selected.connect(_on_event_type_changed)
	type_row.add_child(event_type_option)
	
	create_event_button = Button.new()
	create_event_button.text = "+ 添加"
	create_event_button.custom_minimum_size = Vector2(60, 24)
	create_event_button.pressed.connect(_on_create_event_pressed)
	type_row.add_child(create_event_button)
	
	scroll_container = ScrollContainer.new()
	scroll_container.custom_minimum_size = Vector2(0, 120)
	scroll_container.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll_container)
	
	event_list = VBoxContainer.new()
	event_list.add_theme_constant_override("separation", 2)
	scroll_container.add_child(event_list)

func _refresh_event_list() -> void:
	for child in event_list.get_children():
		child.queue_free()
	
	for event in event_manager.get_events():
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 4)
		
		var type_label := Label.new()
		type_label.text = event_manager.get_event_type_name(event.event_type)
		type_label.custom_minimum_size = Vector2(80, 24)
		row.add_child(type_label)
		
		var trigger_label := Label.new()
		trigger_label.text = "Trigger: %s" % event.trigger_id.left(8)
		trigger_label.custom_minimum_size = Vector2(80, 24)
		row.add_child(trigger_label)
		
		var enabled_btn := Button.new()
		enabled_btn.text = "✓" if event.enabled else "✗"
		enabled_btn.custom_minimum_size = Vector2(28, 24)
		enabled_btn.pressed.connect(_on_toggle_event_enabled.bind(event.event_id))
		row.add_child(enabled_btn)
		
		var delete_btn := Button.new()
		delete_btn.text = "✕"
		delete_btn.custom_minimum_size = Vector2(28, 24)
		delete_btn.pressed.connect(_on_delete_event.bind(event.event_id))
		row.add_child(delete_btn)
		
		event_list.add_child(row)

func _on_event_type_changed(index: int) -> void:
	var types = event_manager.get_event_types()
	if index >= 0 and index < types.size():
		GameState.set_selected_event(types[index])
		emit_signal("event_type_selected", types[index])

func _on_delete_event(event_id: String) -> void:
	event_manager.remove_event(event_id)

func _on_toggle_event_enabled(event_id: String) -> void:
	event_manager.toggle_event_enabled(event_id)

func _on_event_changed(_event_id: String) -> void:
	_refresh_event_list()

func _on_create_event_pressed() -> void:
	var types = event_manager.get_event_types()
	var index = event_type_option.selected
	if index >= 0 and index < types.size():
		event_manager.create_event(types[index], "")
