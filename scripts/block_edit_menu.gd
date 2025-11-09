class_name BlockEditMenu
extends PopupMenu

var editing_gate: LogicGate

func _ready() -> void:
	add_submenu_node_item("Change Type", $"block menu", 5)
	add_submenu_node_item("Change Color", $"Color menu", 6)
	add_separator("", 7)
	@warning_ignore("int_as_enum_without_match", "int_as_enum_without_cast")
	add_item("Move", 8, KEY_MASK_CTRL | KEY_X)
	add_separator("", 9)
	add_item("Delete", 10, KEY_DELETE)
	
	@warning_ignore("int_as_enum_without_match", "int_as_enum_without_cast")
	set_item_accelerator(1, KEY_MASK_CTRL | KEY_E)


func toggle_menu(gate: LogicGate) -> void:
	set_item_checked(1, gate.show_configurator)
	
	var buildzone: BuildZone = get_tree().get_nodes_in_group("build zone")[0]
	buildzone.menus.close_all()
	
	position = position + Vector2i(get_mouse_position())
	if not visible:
		editing_gate = gate
		popup(Rect2i(position, Vector2i(200, 0)))
		set_disabled(gate)
	else:
		hide()


func set_disabled(gate: LogicGate) -> void:
	set_item_disabled(1, not gate.has_configurator)
	set_item_disabled(2, not gate.has_configurator)
	set_item_disabled(3, not gate.has_configurator)
	
	set_item_disabled(6, not gate.color_able)


func _on_index_pressed(index: int) -> void:
	var buildzone: BuildZone = get_tree().get_nodes_in_group("build zone")[0]
	
	match index:
		1: # show configure
			editing_gate.show_configurator = !editing_gate.show_configurator
			
		2: # reset configurator value
			editing_gate.set_logic_gate_data(editing_gate.logic_gate_data)
			
		3: # reset configurator posistion
			editing_gate.configurator.position = Vector2.ZERO
			editing_gate.configurator.update_line()
			
		8: # move
			editing_gate.pick_up()
			buildzone.highlight.hide()
			buildzone.current_gate = editing_gate
			
		10: # delete
			editing_gate.delete()
			
			buildzone.highlight.hide()
			buildzone.over_lapping_gate = null
