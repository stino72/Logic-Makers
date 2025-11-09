extends Node

signal preview_changed(preview: bool)

var is_preview: bool = false

var is_editing_text: bool = false

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("toggle preview"):
		is_preview = !is_preview
		preview_changed.emit(is_preview)
