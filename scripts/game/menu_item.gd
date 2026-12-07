class_name MenuItem extends Button

@export var label: String

@export var options: Array

@export var prefix: String

var option_index: int = 0

signal item_updated

func get_option() -> Variant:
	return options[option_index]

func _pressed() -> void:
	option_index = (option_index + 1) % options.size()
	if options[option_index] is String:
		self.text = label + options[option_index]
	else:
		self.text = label + str(options[option_index]) + prefix
	item_updated.emit()
