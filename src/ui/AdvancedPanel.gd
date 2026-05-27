class_name AdvancedPanel
extends VBoxContainer

signal difficulty_changed(new_difficulty: String)
signal simulation_started
signal simulation_stopped
signal encrypted_export_requested

var editor_controller: EditorController

var difficulty_option: OptionButton
var apply_difficulty_button: Button

var simulation_start_button: Button
var simulation_stop_button: Button
var simulation_speed_spin: SpinBox
var simulation_status_label: Label

var encrypt_export_button: Button
var encryption_key_edit: LineEdit

func setup(controller: EditorController) -> void:
	editor_controller = controller
	_build_ui()

func _build_ui() -> void:
	_add_section_title("难度设置")
	
	var difficulty_row := HBoxContainer.new()
	difficulty_row.add_theme_constant_override("separation", 4)
	add_child(difficulty_row)
	
	difficulty_option = OptionButton.new()
	for level in editor_controller.get_difficulty_levels():
		difficulty_option.add_item(editor_controller.get_difficulty_name(level))
	difficulty_option.selected = 1
	difficulty_row.add_child(difficulty_option)
	
	apply_difficulty_button = Button.new()
	apply_difficulty_button.text = "应用"
	apply_difficulty_button.custom_minimum_size = Vector2(50, 24)
	apply_difficulty_button.pressed.connect(_on_apply_difficulty_pressed)
	difficulty_row.add_child(apply_difficulty_button)
	
	var batch_row := HBoxContainer.new()
	batch_row.add_theme_constant_override("separation", 4)
	add_child(batch_row)
	
	var batch_enemy_button = Button.new()
	batch_enemy_button.text = "批量调整敌人"
	batch_enemy_button.custom_minimum_size = Vector2(90, 24)
	batch_enemy_button.pressed.connect(_on_batch_enemies_pressed)
	batch_row.add_child(batch_enemy_button)
	
	var batch_trap_button = Button.new()
	batch_trap_button.text = "批量调整机关"
	batch_trap_button.custom_minimum_size = Vector2(90, 24)
	batch_trap_button.pressed.connect(_on_batch_traps_pressed)
	batch_row.add_child(batch_trap_button)
	
	_add_section_title("模拟预览")
	
	var sim_row := HBoxContainer.new()
	sim_row.add_theme_constant_override("separation", 4)
	add_child(sim_row)
	
	simulation_start_button = Button.new()
	simulation_start_button.text = "▶ 开始"
	simulation_start_button.custom_minimum_size = Vector2(60, 24)
	simulation_start_button.pressed.connect(_on_start_simulation_pressed)
	sim_row.add_child(simulation_start_button)
	
	simulation_stop_button = Button.new()
	simulation_stop_button.text = "■ 停止"
	simulation_stop_button.custom_minimum_size = Vector2(60, 24)
	simulation_stop_button.disabled = true
	simulation_stop_button.pressed.connect(_on_stop_simulation_pressed)
	sim_row.add_child(simulation_stop_button)
	
	var speed_row := HBoxContainer.new()
	speed_row.add_theme_constant_override("separation", 4)
	add_child(speed_row)
	
	var speed_label = Label.new()
	speed_label.text = "速度:"
	speed_row.add_child(speed_label)
	
	simulation_speed_spin = SpinBox.new()
	simulation_speed_spin.min_value = 0.1
	simulation_speed_spin.max_value = 10.0
	simulation_speed_spin.value = 1.0
	simulation_speed_spin.step = 0.1
	simulation_speed_spin.custom_minimum_size = Vector2(70, 24)
	simulation_speed_spin.value_changed.connect(_on_simulation_speed_changed)
	speed_row.add_child(simulation_speed_spin)
	
	simulation_status_label = Label.new()
	simulation_status_label.text = "未开始"
	simulation_status_label.custom_minimum_size = Vector2(0, 24)
	add_child(simulation_status_label)
	
	var controls_row := HBoxContainer.new()
	controls_row.add_theme_constant_override("separation", 2)
	add_child(controls_row)
	
	var controls_label = Label.new()
	controls_label.text = "WASD/方向键移动"
	controls_row.add_child(controls_label)
	
	_add_section_title("加密导出")
	
	var key_row := HBoxContainer.new()
	key_row.add_theme_constant_override("separation", 4)
	add_child(key_row)
	
	var key_label = Label.new()
	key_label.text = "密钥:"
	key_row.add_child(key_label)
	
	encryption_key_edit = LineEdit.new()
	encryption_key_edit.text = "PixelLevelEditor2024"
	encryption_key_edit.custom_minimum_size = Vector2(150, 24)
	key_row.add_child(encryption_key_edit)
	
	encrypt_export_button = Button.new()
	encrypt_export_button.text = "🔒 加密导出"
	encrypt_export_button.custom_minimum_size = Vector2(100, 28)
	encrypt_export_button.pressed.connect(_on_encrypt_export_pressed)
	add_child(encrypt_export_button)

func _add_section_title(text: String) -> void:
	var label = Label.new()
	label.text = "--- %s ---" % text
	label.add_theme_color_override("font_color", Color(0.6, 0.8, 1.0))
	add_child(label)

func _on_apply_difficulty_pressed() -> void:
	var levels = editor_controller.get_difficulty_levels()
	var index = difficulty_option.selected
	if index >= 0 and index < levels.size():
		editor_controller.set_difficulty(levels[index])
		emit_signal("difficulty_changed", levels[index])

func _on_batch_enemies_pressed() -> void:
	editor_controller.batch_adjust_enemies(1.2, 1.2, 1.0, 0.8)

func _on_batch_traps_pressed() -> void:
	editor_controller.batch_adjust_traps(1.3, 1.2)

func _on_start_simulation_pressed() -> void:
	if editor_controller.start_simulation():
		simulation_start_button.disabled = true
		simulation_stop_button.disabled = false
		simulation_status_label.text = "运行中..."
		emit_signal("simulation_started")

func _on_stop_simulation_pressed() -> void:
	editor_controller.stop_simulation()
	simulation_start_button.disabled = false
	simulation_stop_button.disabled = true
	simulation_status_label.text = "已停止"
	emit_signal("simulation_stopped")

func _on_simulation_speed_changed(value: float) -> void:
	editor_controller.set_simulation_speed(value)

func _on_encrypt_export_pressed() -> void:
	editor_controller.set_encryption_key(encryption_key_edit.text)
	editor_controller.export_encrypted_level()
	emit_signal("encrypted_export_requested")

func update_simulation_status() -> void:
	var status = editor_controller.get_simulation_status()
	if status.get("is_simulating", false):
		var player = status.get("player", {})
		var pos = player.get("position", Vector2i.ZERO)
		var health = player.get("health", 100)
		simulation_status_label.text = "玩家位置: (%d,%d) HP: %d" % [pos.x, pos.y, health]
	else:
		simulation_status_label.text = "未开始"
		simulation_start_button.disabled = false
		simulation_stop_button.disabled = true
