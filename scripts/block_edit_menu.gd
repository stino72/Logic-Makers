class_name BlockEditMenu
extends PopupMenu

var editing_gate: LogicGate

func _ready() -> void:
	add_submenu_node_item("Change Type", $"block menu", 3)
	add_submenu_node_item("Change Color", $"Color menu", 4)
	add_separator("", 5)
	add_item("Delete", 6)


func toggle_menu(gate: LogicGate) -> void:
	var buildzone: BuildZone = get_tree().get_nodes_in_group("build zone")[0]
	buildzone.menus.close_all()
	
	position = position + Vector2i(get_mouse_position())
	if not visible:
		editing_gate = gate
		popup(Rect2i(position, Vector2i(200, 0)))
	else:
		hide()


func _on_index_pressed(index: int) -> void:
	if index == 1:
		toggle_item_checked(1)
	elif index == 5: # delete
		
		editing_gate.delete()
		
		var buildzone: BuildZone = get_tree().get_nodes_in_group("build zone")[0]
		buildzone.highlight.hide()
		buildzone.over_lapping_gate = null
