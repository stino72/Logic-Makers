class_name ToggleUI
extends Control

var toggle_name: String = "Toggle"
var toggle_default: bool = false

var is_mouse_overlapping: bool = false

@onready var label: Label = $Label
@onready var check_button: CheckButton = $CheckButton

func _ready() -> void:
	label.text = toggle_name
	check_button.button_pressed = toggle_default


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("place") and is_mouse_overlapping:
		check_button.button_pressed = !check_button.button_pressed


func _on_mouse_entered() -> void:
	is_mouse_overlapping = true


func _on_mouse_exited() -> void:
	is_mouse_overlapping = false
