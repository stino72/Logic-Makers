class_name Select
extends Control

@onready var icon: NinePatchRect = $icon

var active: bool = true

func _ready() -> void:
	icon.hide()


func _on_mouse_entered() -> void:
	if not active:
		return
	icon.show()


func _on_mouse_exited() -> void:
	icon.hide()
