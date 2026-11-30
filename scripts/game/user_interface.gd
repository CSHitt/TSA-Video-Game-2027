class_name UserInterface
extends Control

var state: UserInterfaceState = UserInterfaceState.HIDDEN

# Create paused variable in order to expose paused state
# more easily; avoids comparing UserInterfaceState enums.
var is_paused: bool = false

enum UserInterfaceState {
	HIDDEN = 0,
	MAIN,
	PAUSED,
	LOADING,
	GAME
}

@onready var Debug: Control = 			$Debug
@onready var DebugText: Label = 		$Debug/DebugText

@onready var PauseMenu: Control = 		$MenuMargin/PauseMenu
@onready var PauseMenuGraphics: Control = (
	find_child("PauseMenuGraphics")
)
@onready var GraphicsOptions: Control = find_child("GraphicsOptions")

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

func show_interface(
	interface: UserInterfaceState = UserInterfaceState.GAME):
	state = interface
	
	self.visible = (interface != UserInterfaceState.HIDDEN)
	self.is_paused = (interface == UserInterfaceState.PAUSED)
	
	PauseMenu.visible = (interface == UserInterfaceState.PAUSED)
	
	# If the game is paused, pause the Game node
	if is_paused:
		GlobalData.Game.World.process_mode = Node.PROCESS_MODE_DISABLED
	else:
		GlobalData.Game.World.process_mode = Node.PROCESS_MODE_INHERIT

func hide_interface() -> void:
	show_interface(UserInterfaceState.HIDDEN)

func _ready() -> void:
	if not debug_info_enabled:
		Debug.visible = false
	
	show_interface(UserInterfaceState.PAUSED)

func _process(delta: float) -> void:
	if debug_info_enabled:
		# Redraw at 30 fps
		if delta_sum > (1.0 / 30.0):
			_update_debug_info()
			delta_sum = 0.0
		else: delta_sum += delta
	
	if Input.is_action_just_pressed("ui_cancel"):
		if is_paused:
			show_interface(UserInterfaceState.GAME)
		else:
			show_interface(UserInterfaceState.PAUSED)
