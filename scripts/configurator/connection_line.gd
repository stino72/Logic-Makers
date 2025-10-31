extends Control

var toggle_name: String = "Toggle Name"
var toggle_default: bool = false

@onready var label: Label = $Label
@onready var check_button: CheckButton = $CheckButton

func _ready() -> void:
	label.text = toggle_name
	check_button.button_pressed = toggle_default
