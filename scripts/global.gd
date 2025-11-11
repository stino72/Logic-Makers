extends Node

signal preview_changed(preview: bool)

var is_preview: bool = false

var is_editing_text: bool = false

var loaded_file_path: String = "res://local save files/"
var loaded_file_name: String = "Logic.json"

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("toggle preview"):
		set_preview(!is_preview)


func set_preview(state: bool) -> void:
	is_preview = state
	preview_changed.emit(is_preview)
