extends Control

var editor_controller: EditorController
var main_view: MainView
var tile_palette: TilePalette
var layer_panel: LayerPanel
var trigger_panel: TriggerPanel
var event_panel: EventPanel
var advanced_panel: AdvancedPanel
var toolbar: Toolbar
var log_panel: LogPanel

var file_dialog: FileDialog
var simulation_timer: Timer

@onready var main_view_container: SubViewportContainer = $RootVBox/HSplitter/CenterContainer/MainViewContainer
@onready var tile_palette_container: VBoxContainer = $RootVBox/HSplitter/LeftPanel/TilePaletteContainer
@onready var layer_panel_container: VBoxContainer = $RootVBox/HSplitter/LeftPanel/LayerPanelContainer
@onready var trigger_panel_container: VBoxContainer = $RootVBox/HSplitter/RightPanel/TriggerPanelContainer
@onready var event_panel_container: VBoxContainer = $RootVBox/HSplitter/RightPanel/EventPanelContainer
@onready var advanced_panel_container: VBoxContainer = $RootVBox/HSplitter/RightPanel/AdvancedPanelContainer
@onready var toolbar_container: HBoxContainer = $RootVBox/ToolbarContainer
@onready var log_panel_container: VBoxContainer = $RootVBox/HSplitter/RightPanel/LogPanelContainer

func _ready():
	editor_controller = EditorController.new()
	add_child(editor_controller)
	
	_setup_toolbar()
	_setup_main_view()
	_setup_tile_palette()
	_setup_layer_panel()
	_setup_trigger_panel()
	_setup_event_panel()
	_setup_advanced_panel()
	_setup_log_panel()
	
	_setup_file_dialog()
	_setup_simulation_timer()

func _setup_advanced_panel() -> void:
	advanced_panel = AdvancedPanel.new()
	advanced_panel_container.add_child(advanced_panel)
	advanced_panel.setup(editor_controller)
	advanced_panel.simulation_started.connect(_on_simulation_started)
	advanced_panel.simulation_stopped.connect(_on_simulation_stopped)

func _setup_simulation_timer() -> void:
	simulation_timer = Timer.new()
	simulation_timer.wait_time = 0.1
	simulation_timer.timeout.connect(_on_simulation_timeout)
	add_child(simulation_timer)

func _setup_main_view() -> void:
	main_view = MainView.new()
	main_view_container.add_child(main_view)
	main_view.setup(editor_controller)

func _setup_tile_palette() -> void:
	tile_palette = TilePalette.new()
	tile_palette_container.add_child(tile_palette)
	tile_palette.setup(editor_controller.tile_manager)
	tile_palette.tile_selected.connect(_on_tile_selected)

func _setup_layer_panel() -> void:
	layer_panel = LayerPanel.new()
	layer_panel_container.add_child(layer_panel)
	layer_panel.setup(editor_controller.layer_manager)

func _setup_trigger_panel() -> void:
	trigger_panel = TriggerPanel.new()
	trigger_panel_container.add_child(trigger_panel)
	trigger_panel.setup(editor_controller.trigger_manager)
	trigger_panel.trigger_type_selected.connect(_on_trigger_type_selected)

func _setup_event_panel() -> void:
	event_panel = EventPanel.new()
	event_panel_container.add_child(event_panel)
	event_panel.setup(editor_controller.event_manager)
	event_panel.event_type_selected.connect(_on_event_type_selected)

func _setup_toolbar() -> void:
	toolbar = Toolbar.new()
	toolbar_container.add_child(toolbar)
	toolbar.new_level_requested.connect(_on_new_level)
	toolbar.save_requested.connect(_on_save)
	toolbar.load_requested.connect(_on_load)
	toolbar.export_requested.connect(_on_export)
	toolbar.export_json_requested.connect(_on_export_json)
	toolbar.import_tileset_requested.connect(_on_import_tileset)
	toolbar.zoom_in_requested.connect(_on_zoom_in)
	toolbar.zoom_out_requested.connect(_on_zoom_out)
	toolbar.reset_view_requested.connect(_on_reset_view)

func _setup_log_panel() -> void:
	log_panel = LogPanel.new()
	log_panel_container.add_child(log_panel)

func _setup_file_dialog() -> void:
	file_dialog = FileDialog.new()
	file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	file_dialog.title = "选择文件"
	add_child(file_dialog)

func _on_tile_selected(tile_id: String) -> void:
	EventBus.send_log("已选择地块: %s" % tile_id)

func _on_trigger_type_selected(type: String) -> void:
	EventBus.send_log("已选择触发器类型: %s" % type)

func _on_event_type_selected(type: String) -> void:
	EventBus.send_log("已选择事件类型: %s" % type)

func _on_new_level() -> void:
	editor_controller.new_level()
	main_view.refresh_editor()
	layer_panel._refresh_layers()

func _on_save() -> void:
	_show_save_dialog()

func _on_load() -> void:
	_show_load_dialog()

func _on_export() -> void:
	editor_controller.export_level()

func _on_export_json() -> void:
	editor_controller.export_level_json()

func _on_import_tileset() -> void:
	file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	file_dialog.title = "导入瓦片图集"
	file_dialog.file_types = PackedStringArray("*.png", "*.jpg", "*.bmp", "*.tga")
	file_dialog.file_selected.connect(_on_tileset_file_selected)
	file_dialog.popup_centered()

func _on_tileset_file_selected(path: String) -> void:
	var count = editor_controller.import_tileset_file(path, 16, 16)
	tile_palette._refresh_tiles()
	EventBus.send_log("已导入 %d 个瓦片" % count)

func _on_zoom_in() -> void:
	main_view.zoom_in()

func _on_zoom_out() -> void:
	main_view.zoom_out()

func _on_reset_view() -> void:
	main_view.reset_view()

func _show_save_dialog() -> void:
	var dialog := ConfirmationDialog.new()
	dialog.title = "保存关卡"
	dialog.dialog_text = "选择存档槽位 (0-9):"
	
	var spin := SpinBox.new()
	spin.min_value = 0
	spin.max_value = 9
	spin.value = 0
	dialog.add_child(spin)
	
	dialog.confirmed.connect(func(): 
		editor_controller.save_level_to_slot(int(spin.value))
	)
	
	add_child(dialog)
	dialog.popup_centered()

func _show_load_dialog() -> void:
	var slots_info = editor_controller.get_save_slots_info()
	
	var dialog := ConfirmationDialog.new()
	dialog.title = "加载存档"
	
	var list := VBoxContainer.new()
	for slot in slots_info:
		var row := HBoxContainer.new()
		var label := Label.new()
		if slot.get("exists", false):
			label.text = "槽位 %d: %s" % [
				slot.slot_index,
				slot.get("level_name", "Unknown")
			]
		else:
			label.text = "槽位 %d: 空" % slot.slot_index
		row.add_child(label)
		list.add_child(row)
	
	dialog.add_child(list)
	dialog.dialog_text = "请在下方选择要加载的槽位"
	
	var spin := SpinBox.new()
	spin.min_value = 0
	spin.max_value = 9
	spin.value = 0
	list.add_child(spin)
	
	dialog.confirmed.connect(func():
		editor_controller.load_level_from_slot(int(spin.value))
		main_view.refresh_editor()
		layer_panel._refresh_layers()
		trigger_panel._refresh_trigger_list()
		event_panel._refresh_event_list()
	)
	
	add_child(dialog)
	dialog.popup_centered()

func _on_simulation_started() -> void:
	simulation_timer.start()

func _on_simulation_stopped() -> void:
	simulation_timer.stop()
	if advanced_panel:
		advanced_panel.update_simulation_status()

func _on_simulation_timeout() -> void:
	if advanced_panel:
		advanced_panel.update_simulation_status()
	
	if not editor_controller.is_simulating():
		simulation_timer.stop()
		if advanced_panel:
			advanced_panel.update_simulation_status()

func _unhandled_input(event: InputEvent) -> void:
	if not editor_controller.is_simulating():
		return
	
	if event is InputEventKey and event.pressed:
		match event.keycode:
			KEY_W, KEY_UP:
				editor_controller.move_simulation_player(Vector2i(0, -1))
			KEY_S, KEY_DOWN:
				editor_controller.move_simulation_player(Vector2i(0, 1))
			KEY_A, KEY_LEFT:
				editor_controller.move_simulation_player(Vector2i(-1, 0))
			KEY_D, KEY_RIGHT:
				editor_controller.move_simulation_player(Vector2i(1, 0))
			KEY_ESCAPE:
				editor_controller.stop_simulation()
				simulation_timer.stop()
				if advanced_panel:
					advanced_panel.update_simulation_status()
