class_name LogPanel
extends VBoxContainer

var log_text: TextEdit
var clear_button: Button

func _ready():
	_build_ui()
	EventBus.log_message.connect(_on_log_message)

func _build_ui() -> void:
	var header_row := HBoxContainer.new()
	header_row.add_theme_constant_override("separation", 8)
	add_child(header_row)
	
	var title := Label.new()
	title.text = "日志输出"
	header_row.add_child(title)
	
	header_row.add_child(Control.new())
	
	clear_button = Button.new()
	clear_button.text = "清空"
	clear_button.custom_minimum_size = Vector2(60, 24)
	clear_button.pressed.connect(clear_logs)
	header_row.add_child(clear_button)
	
	log_text = TextEdit.new()
	log_text.custom_minimum_size = Vector2(0, 100)
	log_text.editable = false
	log_text.wrap_mode = TextEdit.WRAP_WORD_SMART
	add_child(log_text)

func _on_log_message(message: String) -> void:
	log_text.text += "[%s] %s\n" % [
		Time.get_time_string_from_system(),
		message
	]
	log_text.scroll_vertical = log_text.get_line_count()

func clear_logs() -> void:
	log_text.text = ""
