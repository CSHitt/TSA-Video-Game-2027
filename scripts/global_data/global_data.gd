# Replace with game name
# Using class_name exposes its members to autocomplete
class_name Global
extends Node

@onready var UserInterface: UserInterface = (
	get_tree().root.find_child(
		"UserInterface",
		true,
		false
	))

@onready var Game: GameClass = (
	get_tree().root.find_child(
		"Game",
		true,
		false
	))
