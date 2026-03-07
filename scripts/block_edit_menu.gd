class_name BlockEditMenu
extends PopupMenu

var editing_gate: LogicGate

var scale: float = 1

func _ready() -> void:
	add_submenu_node_item("Change Type", $"block menu", 5)
	add_submenu_node_item("Change Color", $"Color menu", 6)
	add_submenu_node_item("Set Rotation", $"Rotation menu", 7)
	add_separator("", 8)
	add_item("Move", 9)
	add_separator("", 10)
	add_item("Delete", 11)
	
	Global.mobile_set.connect(_on_mobile_set)


func _on_mobile_set(mobile: bool) -> void:
	if mobile == true:
		return
	
	@warning_ignore("int_as_enum_without_match", "int_as_enum_without_cast")
	set_item_accelerator(1, KEY_MASK_CTRL | KEY_E)
	@warning_ignore("int_as_enum_without_match", "int_as_enum_without_cast")
	set_item_accelerator(9, KEY_MASK_CTRL | KEY_X)
	set_item_accelerator(11, KEY_DELETE)


func set_popup_size(popup_size: float) -> void:
	content_scale_factor = popup_size
	for i: Node in get_children():
		i.content_scale_factor = popup_size


func toggle_menu(gate: LogicGate) -> void:
	set_item_checked(1, gate.show_configurator)
	
	var buildzone: BuildZone = get_tree().get_nodes_in_group("build zone")[0]
	buildzone.menus.block_menu.hide()

	if not visible:
		editing_gate = gate
		popup(Rect2i(get_tree().root.get_mouse_position(), Vector2i(int(200 * scale), 0)))
		set_popup_size(scale)
		set_disabled(gate)
	else:
		hide()



func set_disabled(gate: LogicGate) -> void:
	set_item_disabled(1, not gate.has_configurator)
	set_item_disabled(2, not gate.has_configurator)
	set_item_disabled(3, not gate.has_configurator)
	
	set_item_disabled(6, not gate.color_able)
	set_item_disabled(7, not gate.can_rotate)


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
			
		9: # move
			if Global.is_mobile:
				await get_tree().process_frame
				await get_tree().process_frame
			
			editing_gate.pick_up()
			buildzone.highlight.hide()
			buildzone.current_gate = editing_gate
			
		11: # delete
			editing_gate.delete()
			
			buildzone.highlight.hide()
			buildzone.over_lapping_gate = null
