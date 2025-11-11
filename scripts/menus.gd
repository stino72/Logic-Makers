class_name Menus
extends Node

func _ready() -> void:
	close_all()


func close_all() -> void:
	for i: PopupMenu in get_children():
		i.hide()
