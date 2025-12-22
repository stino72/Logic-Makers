class_name MobileManager
extends Node

@export var mobile_ui_size = 2.5
@export var hold_time = 0.5

var hold_start_pos: Vector2

@onready var popup: Notifcation = $"../popup"
@onready var ui: UI = $"../ui"

@onready var hold_timer: Timer = $"hold timer"

@onready var camera_2d: Camera2D = $"../Camera2D"
@onready var build_zone: BuildZone = $".."

@onready var block_edit_menu: BlockEditMenu = $"../menus/block edit menu"
@onready var block_menu: BlockMenu = $"../menus/block menu"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	await get_tree().process_frame
	if OS.has_feature("web_android") or OS.has_feature("web_ios"):
		popup.set_message_size(mobile_ui_size)
		ui.set_ui_size(mobile_ui_size)
		
		block_menu.scale = mobile_ui_size
		block_edit_menu.scale = mobile_ui_size
		
		Global.is_mobile = true
	
	Global.mobile_set.emit(Global.is_mobile)

func get_pressed_element() -> Node:
	var mouse_pos = owner.get_global_mouse_position()
	
	var hover: Control = get_viewport().gui_get_hovered_control()
	if hover:
		if not hover.is_in_group("mobile pressed ignore"):
			return hover
	
	var focus_owner: Control = get_viewport().gui_get_focus_owner()
	if focus_owner:
		focus_owner.release_focus()
	
	var space_state: PhysicsDirectSpaceState2D = get_tree().root.get_world_2d().direct_space_state
	var par: PhysicsPointQueryParameters2D = PhysicsPointQueryParameters2D.new()
	par.position = mouse_pos
	par.collide_with_areas = true
	var result: Array[Dictionary] = space_state.intersect_point(par, 3)
	
	if not result:
		return null
	
	for hit in result: 
		if hit.collider.owner is LogicGate:
			return hit.collider.owner
	
	for hit in result:
		if hit.collider.owner is LineConnection: 
			if hit.collider.owner.disabled:
				continue
			return hit.collider.owner
	
	return null


func _process(_delta: float) -> void:
	if not Global.is_mobile == true or Global.is_preview:
		return
	
	if Input.is_action_just_pressed("mobile press"):
		hold_timer.start()
		hold_start_pos = owner.get_global_mouse_position()
	if Input.is_action_just_released("mobile press"):
		if build_zone.current_gate and not build_zone.current_gate.is_overlaping():
			build_zone.current_gate.place()
			build_zone.over_lapping_gate = build_zone.current_gate
			build_zone.show_highlight()
			build_zone.current_gate = null
			return
		
		if hold_timer.time_left:
			pressed()
		
		hold_timer.stop()


func pressed() -> void:
	var pressed_item: Node = get_pressed_element()
	if pressed_item is LineConnection:
		build_zone.place_line(pressed_item)


func held_down() -> void:
	var pressed_item: Node = get_pressed_element()
	if build_zone.line_start:
		build_zone.line_start = null
		build_zone.preview_arrow.hide()
	elif pressed_item == null:
		new_gate()
	elif pressed_item is LineConnection:
		delete_connection(pressed_item)
	elif pressed_item is LogicGate:
		build_zone.block_edit_menu.toggle_menu(pressed_item)


func new_gate() -> void:
	if build_zone.current_gate == null and not build_zone.line_start and not Global.is_editing_text:
		build_zone.highlight.hide()
		build_zone.block_menu.toggle_menu()


func delete_connection(connection: LineConnection) -> void:
	var size: int = connection.connected_lines.size()
	if size > 0:
		connection.connected_lines[size - 1].delete()


func _on_hold_timer_timeout() -> void:
	if build_zone.current_gate:
		return
	
	if hold_start_pos.distance_to(owner.get_global_mouse_position()) > 0.1:
		return
	
	held_down()
