class_name LayerManager
extends Node

signal layer_added(layer_index)
signal layer_removed(layer_index)
signal layer_visibility_changed(layer_index, visible)
signal layer_locked_changed(layer_index, locked)
signal layers_reordered()

var layers: Array[LayerData] = []

func get_layer_count() -> int:
	return layers.size()

func get_layer(index: int) -> LayerData:
	if index >= 0 and index < layers.size():
		return layers[index]
	return null

func add_layer(name: String = "") -> LayerData:
	var layer := LayerData.new()
	layer.name = name if not name.is_empty() else "Layer_%d" % layers.size()
	layer.z_index = layers.size() - 1
	layers.append(layer)
	emit_signal("layer_added", layers.size() - 1)
	return layer

func remove_layer(index: int) -> void:
	if index >= 0 and index < layers.size():
		layers.remove_at(index)
		emit_signal("layer_removed", index)

func move_layer(from_index: int, to_index: int) -> void:
	if from_index < 0 or from_index >= layers.size():
		return
	if to_index < 0 or to_index >= layers.size():
		return
	if from_index == to_index:
		return
	
	var layer := layers[from_index]
	layers.remove_at(from_index)
	layers.insert(to_index, layer)
	emit_signal("layers_reordered")

func set_layer_visible(index: int, visible: bool) -> void:
	if index >= 0 and index < layers.size():
		layers[index].visible = visible
		emit_signal("layer_visibility_changed", index, visible)

func set_layer_locked(index: int, locked: bool) -> void:
	if index >= 0 and index < layers.size():
		layers[index].locked = locked
		emit_signal("layer_locked_changed", index, locked)

func set_layer_name(index: int, name: String) -> void:
	if index >= 0 and index < layers.size():
		layers[index].name = name

func clear_all_layers() -> void:
	layers.clear()
	emit_signal("layer_removed", -1)

func duplicate_layer(index: int) -> LayerData:
	if index >= 0 and index < layers.size():
		var copy := layers[index].duplicate()
		copy.name = copy.name + "_copy"
		layers.append(copy)
		emit_signal("layer_added", layers.size() - 1)
		return copy
	return null
