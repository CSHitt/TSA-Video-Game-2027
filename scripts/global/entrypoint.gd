# Replace with game name
# Using class_name exposes its members to autocomplete
class_name Global
extends Node

var UserInterface: UserInterface

func _ready() -> void:
	UserInterface = find_child("UserInterface")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
