class_name UserInterface
extends Control

var Debug: Control
var DebugText: Label

@export var debug_info_enabled: bool = false
var debug_info: Array[DebugInfo] = []

var delta_sum: float = 0.0

class DebugInfo:
	var origin_node: String
	var prop_name: String
	var data: Variant
	
	func _init(o: String, p: String, d: Variant) -> void:
		origin_node = o
		prop_name = p
		data = d
	
	func set_data(d: Variant) -> void:
		data = d
	
	func get_data() -> String:
		return prop_name + ": " + str(data)
	
	func get_origin() -> String:
		return origin_node + ": "
	
	func get_text() -> String:
		return get_origin() + get_data()
	
	func print_text() -> void:
		print(get_text())

func add_debug_info(origin_node: String, prop_name: String, data: Variant) -> DebugInfo:
	var debug: DebugInfo = DebugInfo.new(origin_node, prop_name, data)
	debug_info.append(debug)
	return debug

func remove_debug_info(origin_node: String, prop_name: String) -> void:
	for index in range(debug_info.size()):
		if (
			debug_info[index].origin_node == origin_node and
			debug_info[index].prop_name == prop_name):
				debug_info.remove_at(index)
				return

func clear_debug_info() -> void:
	debug_info.clear()

func _update_debug_info() -> void:
	DebugText.text = ""
	var checked_nodes: Array[String] = []
	for index in range(debug_info.size()):
		var debug_origin_node := debug_info[index].origin_node
		# If this is the first time that we have seen this node,
		# display its name.
		if checked_nodes.find(debug_origin_node) == -1:
			DebugText.text += debug_info[index].get_origin()
			DebugText.text += '\n'
			checked_nodes.append(debug_origin_node)
		# Check to make sure that the previous node is the same node as
		# this node. Allows appending debug info in the wrong order.
		if (checked_nodes.back() != debug_origin_node):
			DebugText.text += "(" + debug_origin_node + "): "
		DebugText.text += debug_info[index].get_data()
		DebugText.text += '\n'

func _ready() -> void:
	Debug = find_child("Debug")
	DebugText = Debug.find_child("DebugText")
	if not debug_info_enabled:
		Debug.visible = false

func _process(delta: float) -> void:
	if debug_info_enabled:
		# Redraw at 30 fps
		if delta_sum > (1.0 / 30.0):
			_update_debug_info()
			delta_sum = 0.0
		else: delta_sum += delta
