class_name Toolbar
extends HBoxContainer

signal new_level_requested
signal save_requested
signal load_requested
signal export_requested
signal export_json_requested
signal import_tileset_requested
signal zoom_in_requested
signal zoom_out_requested
signal reset_view_requested

var new_level_button: Button
var save_button: Button
var load_button: Button
var export_button: Button
var export_json_button: Button
var import_tileset_button: Button
var zoom_in_button: Button
var zoom_out_button: Button
var reset_view_button: Button

func _ready():
	_build_ui()

func _build_ui() -> void:
	add_theme_constant_override("separation", 2)
	
	new_level_button = _create_button("🆕 新建")
	new_level_button.pressed.connect(_on_new_level_pressed)
	add_child(new_level_button)
	
	save_button = _create_button("💾 保存")
	save_button.pressed.connect(_on_save_pressed)
	add_child(save_button)
	
	load_button = _create_button("📂 加载")
	load_button.pressed.connect(_on_load_pressed)
	add_child(load_button)
	
	_add_separator()
	
	export_button = _create_button("📦 导出")
	export_button.pressed.connect(_on_export_pressed)
	add_child(export_button)
	
	export_json_button = _create_button("📄 JSON")
	export_json_button.pressed.connect(_on_export_json_pressed)
	add_child(export_json_button)
	
	_add_separator()
	
	import_tileset_button = _create_button("🖼 导入素材")
	import_tileset_button.pressed.connect(_on_import_tileset_pressed)
	add_child(import_tileset_button)
	
	_add_separator()
	
	zoom_in_button = _create_button("🔍+")
	zoom_in_button.custom_minimum_size = Vector2(40, 32)
	zoom_in_button.pressed.connect(_on_zoom_in_pressed)
	add_child(zoom_in_button)
	
	zoom_out_button = _create_button("🔍-")
	zoom_out_button.custom_minimum_size = Vector2(40, 32)
	zoom_out_button.pressed.connect(_on_zoom_out_pressed)
	add_child(zoom_out_button)
	
	reset_view_button = _create_button("🔄 重置")
	reset_view_button.pressed.connect(_on_reset_view_pressed)
	add_child(reset_view_button)

func _create_button(text: String) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(80, 32)
	return btn

func _add_separator() -> void:
	var sep := VSeparator.new()
	sep.custom_minimum_size = Vector2(8, 32)
	add_child(sep)

func _on_new_level_pressed() -> void:
	emit_signal("new_level_requested")

func _on_save_pressed() -> void:
	emit_signal("save_requested")

func _on_load_pressed() -> void:
	emit_signal("load_requested")

func _on_export_pressed() -> void:
	emit_signal("export_requested")

func _on_export_json_pressed() -> void:
	emit_signal("export_json_requested")

func _on_import_tileset_pressed() -> void:
	emit_signal("import_tileset_requested")

func _on_zoom_in_pressed() -> void:
	emit_signal("zoom_in_requested")

func _on_zoom_out_pressed() -> void:
	emit_signal("zoom_out_requested")

func _on_reset_view_pressed() -> void:
	emit_signal("reset_view_requested")
