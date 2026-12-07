extends Control

@onready var window_button: MenuItem = find_child("WindowButton")

@onready var framerate_button: MenuItem = find_child("FramerateButton")

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		event = event as InputEventKey
		if event.pressed and event.keycode == KEY_ESCAPE:
			visible = !visible

func _on_play_button_pressed() -> void:
	visible = false


func _on_quit_button_pressed() -> void:
	# Close the game
	get_tree().quit()


func _on_framerate_button_item_updated() -> void:
	var value: Variant = framerate_button.get_option()
	if value is String:
		GlobalData.Settings.FrameLimit = 0
	else:
		GlobalData.Settings.FrameLimit = value as int
	# Make sure to broadcast change
	GlobalData.settings_updated.emit()


func _on_window_button_item_updated() -> void:
	var value: String = window_button.get_option()
	match (value):
		"Windowed":
			GlobalData.Settings.WindowMode = (
				GlobalData.WindowModeValue.WINDOWED
			)
		"Fullscreen":
			GlobalData.Settings.WindowMode = (
				GlobalData.WindowModeValue.FULLSCREEN
			)
	# Make sure to broadcast change
	GlobalData.settings_updated.emit()
