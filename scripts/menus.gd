class_name Menus
extends Node

@onready var block_menu: BlockMenu = $"block menu"
@onready var block_edit_menu: BlockEditMenu = $"block edit menu"

func _ready() -> void:
	close_all()


func close_all() -> void:
	for i: PopupMenu in get_children():
		if i.visible == false:
			continue
		
		i.hide()
		
		print("closed")
		i.set_position.call_deferred(Vector2i.ZERO) 
		await get_tree().process_frame
		print(i.position)
