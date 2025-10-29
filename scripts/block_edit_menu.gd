extends PopupMenu


func _ready() -> void:
	add_submenu_node_item("Change Type", $"block menu", 3)
	add_submenu_node_item("Change Color", $"Color menu", 4)
	add_separator("", 5)
	add_item("Delete", 6)


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("new gate"):
		toggle_menu()


func toggle_menu() -> void:
	position = position + Vector2i(get_mouse_position())
	if not visible:
		popup(Rect2i(position, Vector2i(200, 0)))
	else:
		hide()


func _on_index_pressed(index: int) -> void:
	if index == 1:
		toggle_item_checked(1)
	elif index == 5:
		print("Delete")
