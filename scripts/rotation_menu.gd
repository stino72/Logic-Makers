extends PopupMenu

@onready var block_edit_menu: BlockEditMenu = $".."

func _on_index_pressed(index: int) -> void:
	block_edit_menu.editing_gate.rotate_gate(index)
