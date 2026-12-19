class_name BlockEditMenu
extends PopupMenu

enum EditMenuItems {
	TITLE,
	CONFIGURATOR,
	RESET_VALUES,
	RESET_POSITIONS,
	SEP_1,
	TYPE,
	COLOR,
	ROTATION,
	SEP_2,
	MOVE,
	SEP_3,
	DELETE,
}

var editing_gate: LogicGate

var scale: float = 1

func _ready() -> void:
	add_submenu_node_item("Change Type", $"block menu", EditMenuItems.TYPE)
	add_submenu_node_item("Change Color", $"Color menu", EditMenuItems.COLOR)
	add_submenu_node_item("Set Rotation", $"Rotation menu", EditMenuItems.ROTATION)
	add_separator("", EditMenuItems.SEP_2)
	add_item("Move", EditMenuItems.MOVE)
	add_separator("", EditMenuItems.SEP_3)
	add_item("Delete", EditMenuItems.DELETE)

	Global.mobile_set.connect(_on_mobile_set)


func _on_mobile_set(mobile: bool) -> void:
	if mobile == true:
		return

	@warning_ignore("int_as_enum_without_match", "int_as_enum_without_cast")
	set_item_accelerator(EditMenuItems.CONFIGURATOR, KEY_MASK_CTRL | KEY_E)
	@warning_ignore("int_as_enum_without_match", "int_as_enum_without_cast")
	set_item_accelerator(EditMenuItems.MOVE, KEY_MASK_CTRL | KEY_X)
	set_item_accelerator(EditMenuItems.DELETE, KEY_DELETE)


func set_popup_size(popup_size: float) -> void:
	content_scale_factor = popup_size
	for i: Node in get_children():
		i.content_scale_factor = popup_size


func toggle_menu(gate: LogicGate) -> void:
	set_item_checked(EditMenuItems.CONFIGURATOR, gate.show_configurator)

	Global.buildzone.menus.block_menu.hide()

	if not visible:
		editing_gate = gate
		popup(Rect2i(get_tree().root.get_mouse_position(), Vector2i(int(200 * scale), 0)))
		set_popup_size(scale)
		set_disabled(gate)
	else:
		hide()


func set_disabled(gate: LogicGate) -> void:
	set_item_disabled(EditMenuItems.CONFIGURATOR, not gate.has_configurator)
	set_item_disabled(EditMenuItems.RESET_VALUES, not gate.has_configurator)
	set_item_disabled(EditMenuItems.RESET_POSITIONS, not gate.has_configurator)

	set_item_disabled(EditMenuItems.COLOR, not gate.color_able)
	set_item_disabled(EditMenuItems.ROTATION, not gate.can_rotate)


func _on_index_pressed(index: int) -> void:
	match index:
		EditMenuItems.CONFIGURATOR:
			editing_gate.show_configurator = !editing_gate.show_configurator

		EditMenuItems.RESET_VALUES:
			editing_gate.set_logic_gate_data(editing_gate.logic_gate_data)

		EditMenuItems.RESET_POSITIONS:
			editing_gate.configurator.position = Vector2.ZERO
			editing_gate.configurator.update_line()

		EditMenuItems.MOVE:
			if Global.is_mobile:
				await get_tree().process_frame
				await get_tree().process_frame

			editing_gate.pick_up()
			Global.buildzone.highlight.hide()
			Global.buildzone.current_gate = editing_gate

		EditMenuItems.DELETE:
			editing_gate.delete()

			Global.buildzone.highlight.hide()
			Global.buildzone.over_lapping_gate = null
