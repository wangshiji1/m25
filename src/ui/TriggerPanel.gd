class_name TriggerPanel
extends VBoxContainer

signal trigger_type_selected(type: String)
signal trigger_created(type: String, position: Vector2i)

var trigger_manager: TriggerManager
var selected_trigger_type: String = "ENEMY_SPAWN"

var trigger_type_option: OptionButton
var trigger_list: VBoxContainer
var create_trigger_button: Button
var scroll_container: ScrollContainer

func setup(manager: TriggerManager) -> void:
	trigger_manager = manager
	trigger_manager.trigger_added.connect(_on_trigger_changed)
	trigger_manager.trigger_removed.connect(_on_trigger_changed)
	_build_ui()
	_refresh_trigger_list()

func _build_ui() -> void:
	var type_row := HBoxContainer.new()
	type_row.add_theme_constant_override("separation", 4)
	add_child(type_row)
	
	var type_label := Label.new()
	type_label.text = "类型:"
	type_row.add_child(type_label)
	
	trigger_type_option = OptionButton.new()
	for type in trigger_manager.get_trigger_types():
		trigger_type_option.add_item(trigger_manager.get_trigger_type_name(type))
	trigger_type_option.item_selected.connect(_on_trigger_type_changed)
	type_row.add_child(trigger_type_option)
	
	create_trigger_button = Button.new()
	create_trigger_button.text = "+ 添加"
	create_trigger_button.custom_minimum_size = Vector2(60, 24)
	create_trigger_button.pressed.connect(_on_create_trigger_pressed)
	type_row.add_child(create_trigger_button)
	
	scroll_container = ScrollContainer.new()
	scroll_container.custom_minimum_size = Vector2(0, 120)
	scroll_container.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll_container)
	
	trigger_list = VBoxContainer.new()
	trigger_list.add_theme_constant_override("separation", 2)
	scroll_container.add_child(trigger_list)

func _refresh_trigger_list() -> void:
	for child in trigger_list.get_children():
		child.queue_free()
	
	for trigger in trigger_manager.get_triggers():
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 4)
		
		var color_rect := ColorRect.new()
		color_rect.color = trigger_manager.get_trigger_type_color(trigger.trigger_type)
		color_rect.custom_minimum_size = Vector2(12, 12)
		row.add_child(color_rect)
		
		var label := Label.new()
		label.text = "%s (%d,%d)" % [
			trigger_manager.get_trigger_type_name(trigger.trigger_type),
			trigger.position.x,
			trigger.position.y
		]
		label.custom_minimum_size = Vector2(120, 24)
		row.add_child(label)
		
		var delete_btn := Button.new()
		delete_btn.text = "✕"
		delete_btn.custom_minimum_size = Vector2(28, 24)
		delete_btn.pressed.connect(_on_delete_trigger.bind(trigger.trigger_id))
		row.add_child(delete_btn)
		
		trigger_list.add_child(row)

func _on_trigger_type_changed(index: int) -> void:
	var types = trigger_manager.get_trigger_types()
	if index >= 0 and index < types.size():
		selected_trigger_type = types[index]
		GameState.set_selected_trigger(selected_trigger_type)
		emit_signal("trigger_type_selected", selected_trigger_type)

func _on_delete_trigger(trigger_id: String) -> void:
	trigger_manager.remove_trigger(trigger_id)

func _on_trigger_changed(_trigger_id: String) -> void:
	_refresh_trigger_list()

func _on_create_trigger_pressed() -> void:
	emit_signal("trigger_created", selected_trigger_type, Vector2i.ZERO)
