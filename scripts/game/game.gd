extends Node

func update_settings():
	# Set frame limit
	Engine.max_fps = GlobalData.Settings.FrameLimit
	# Set window mode
	DisplayServer.window_set_mode(GlobalData.Settings.WindowMode)

func _on_settings_updated():
	update_settings()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	GlobalData.settings_updated.connect(_on_settings_updated)
	update_settings()
	pass # Replace with function body.
