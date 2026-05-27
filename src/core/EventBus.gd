extends Node

signal request_save
signal request_load
signal request_export
signal request_import_assets
signal log_message(message: String)

var log_messages: Array[String] = []

func send_log(message: String) -> void:
	log_messages.append(message)
	if log_messages.size() > 100:
		log_messages.pop_front()
	emit_signal("log_message", message)

func get_logs() -> Array[String]:
	return log_messages.duplicate()
