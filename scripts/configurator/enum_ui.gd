extends Control

var enum_name: String = "enum"
var options: Array[String] = ["empty"]
var default: int = 0

@onready var option_button: OptionButton = $OptionButton
@onready var label: Label = $Label

func _ready() -> void:
	label.text = enum_name
	
	for i: String in options:
		option_button.add_item(i)
	
	option_button.selected = default
