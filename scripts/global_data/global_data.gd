# Replace with game name
# Using class_name exposes its members to autocomplete
class_name Global
extends Node

@onready var UserInterface := $"/root/Game/UserInterface"

# Settings

enum WindowModeValue {
	WINDOWED = DisplayServer.WINDOW_MODE_WINDOWED,
	FULLSCREEN = DisplayServer.WINDOW_MODE_FULLSCREEN
}

signal settings_updated

var Settings: Dictionary = {
	"WindowMode": WindowModeValue.WINDOWED,
	"FrameLimit": 0
}:
	set(value):
		Settings = value
		settings_updated.emit()
