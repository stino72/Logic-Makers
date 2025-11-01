class_name Menus
extends Node

func close_all() -> void:
	for i: PopupMenu in get_children():
		i.hide()
