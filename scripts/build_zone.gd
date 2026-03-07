class_name BuildZone
extends Node2D

const LOGIC_GATE = preload("uid://1ujpgs4h8pjl")
const CONNECTION_LINE = preload("uid://dh1d5j1srfr60")

var current_gate: LogicGate
var over_lapping_gate: LogicGate

var over_lapping_connection: LineConnection
var line_start: LineConnection

var show_preview: bool = false

@onready var highlight: NinePatchRect = $Highlight
@onready var connection_highlight: Panel = $"connection highlight"

@onready var block_menu: BlockMenu = $"menus/block menu"
@onready var block_edit_menu: BlockEditMenu = $"menus/block edit menu"

@onready var preview_arrow: Line2D = $"preview arrow"

@onready var menus: Menus = $menus

@onready var logic_gate_group: Node2D = $"logic gate group"
@onready var connection_line_group: Node2D = $"connection line group"

@onready var save_manager: SaveManager = $"save manager"
@onready var image_export_manager: ImageExportManager = $"image export manager"

func _ready() -> void:
	highlight.hide()
	connection_highlight.hide()
	Global.preview_changed.connect(_on_preview_changed)


func _on_preview_changed(perview: bool) -> void:
	if perview:
		highlight.hide()
		connection_highlight.hide()
		
		menus.close_all()
		
		if current_gate:
			current_gate.delete()
			current_gate = null
		
		if line_start:
			line_start = null
			preview_arrow.hide()


func new_gate(data: LogicGateData) -> void:
	current_gate = LOGIC_GATE.instantiate()
	current_gate.logic_gate_data = data
	current_gate.name = "1"
	logic_gate_group.add_child(current_gate, true)
	highlight.hide()
	connection_highlight.hide()


func _process(_delta: float) -> void:
	if Global.is_preview or Global.is_mobile:
		return
	
	if line_start and Input.is_action_just_pressed("delete"):
		line_start = null
		preview_arrow.hide()
		return
	
	if Input.is_action_just_pressed("new gate") and current_gate == null and not line_start and not Global.is_editing_text:
		highlight.hide()
		block_menu.toggle_menu()
		return
	
	if (over_lapping_gate or current_gate) and not line_start:
		gate_edit()
	elif over_lapping_connection:
		connection_edit()


func gate_edit() -> void:
	connection_highlight.hide()
	
	if current_gate == null and over_lapping_gate:
		
		if Input.is_action_just_pressed("delete"):
			block_edit_menu.toggle_menu(over_lapping_gate)
			return
		
		if Input.is_action_just_pressed("move") and not Global.is_editing_text:
			over_lapping_gate.pick_up()
			highlight.hide()
			current_gate = over_lapping_gate
			menus.close_all()
		
		if Input.is_action_just_pressed("delete gate"):
			over_lapping_gate.delete()
			highlight.hide()
			over_lapping_gate = null
			menus.close_all()
		
		if Input.is_action_just_pressed("toggle configurator") and over_lapping_gate.has_configurator:
			over_lapping_gate.show_configurator = !over_lapping_gate.show_configurator
			menus.close_all()
		
		if (Input.is_action_just_pressed("rotate left") or Input.is_action_just_pressed("rotate right")) and over_lapping_gate.can_rotate:
			var rot: int = over_lapping_gate.rot + roundi(Input.get_axis("rotate left", "rotate right"))
			rot = wrapi(rot, 0, 4)
			over_lapping_gate.rotate_gate(rot)
			show_highlight()
		
	if not current_gate:
		return
	
	if Input.is_action_just_pressed("delete"):
		current_gate.delete()
		current_gate = null
	
	if Input.is_action_just_pressed("place") and not current_gate.is_overlaping():
		current_gate.place()
		over_lapping_gate = current_gate
		show_highlight()
		current_gate = null


func show_highlight() -> void:
	if line_start or Global.is_preview:
		return
	
	highlight.position = over_lapping_gate.position - over_lapping_gate.texture.get_size() * 0.5 + over_lapping_gate.offset
	highlight.rotation = over_lapping_gate.rotation
	highlight.size = over_lapping_gate.texture.get_size()
	highlight.pivot_offset = highlight.size * 0.5
	highlight.show()


func connection_edit() -> void:
	if not line_start and not is_valid_start(over_lapping_connection) and over_lapping_connection.connected_lines.is_empty():
		return
	if line_start and (not is_valid_end(over_lapping_connection) or line_start.owner == over_lapping_connection.owner):
		return
	
	connection_highlight.global_position = over_lapping_connection.global_position - Vector2(19.2, 19.2)
	connection_highlight.show()
	
	if Input.is_action_just_pressed("place"):
		place_line(over_lapping_connection)
		return
	
	if Input.is_action_just_pressed("delete"):
		var size: int = over_lapping_connection.connected_lines.size()
		if size > 0:
			over_lapping_connection.connected_lines[size - 1].delete()


func place_line(conncetion: LineConnection) -> void:
	if line_start == null:
		if not is_valid_start(conncetion):
			return
		
		line_start = conncetion
		show_preview_arrow(conncetion.start_point.global_position, conncetion.global_rotation, conncetion.owner.gate_color)
	
	if line_start.owner != conncetion.owner:
		if not is_valid_end(conncetion):
			return
		
		var line: ConnectionLine = CONNECTION_LINE.instantiate()
		connection_line_group.add_child(line, true)
		line.create_line(line_start, conncetion)
		line_start = null
		preview_arrow.hide()


func is_valid_start(conncetion: LineConnection) -> bool:
	return (conncetion.connection_mode == LineConnection.CONNECTION_MODE.input_and_output or 
	conncetion.connection_mode == LineConnection.CONNECTION_MODE.only_output)


func is_valid_end(conncetion: LineConnection) -> bool:
	return (conncetion.connection_mode == LineConnection.CONNECTION_MODE.input_and_output or 
	conncetion.connection_mode == LineConnection.CONNECTION_MODE.only_input)


func clear() -> void:
	if current_gate:
		current_gate.delete()
		current_gate = null
	
	if over_lapping_gate:
		over_lapping_gate = null
		
	highlight.hide()
	
	if over_lapping_connection:
		over_lapping_connection = null
		
	connection_highlight.hide()
	
	preview_arrow.hide()
	
	menus.close_all()
	
	for i: Node in logic_gate_group.get_children():
		if i is LogicGate:
			i.delete()


func show_preview_arrow(pos: Vector2, rot: float, c: Color) -> void:
	preview_arrow.global_position = pos
	preview_arrow.rotation = rot
	preview_arrow.modulate = c
	preview_arrow.show()


func _on_logic_gate_mouse_entered(gate: LogicGate) -> void:
	over_lapping_gate = gate
	if current_gate:
		return
	show_highlight()


func _on_logic_gate_mouse_exited(gate: LogicGate) -> void:
	if over_lapping_gate == gate:
		over_lapping_gate = null
		highlight.hide()


func _on_line_connection_mouse_entered(connection: LineConnection) -> void:
	if Global.is_mobile:
		return
	if not line_start and not is_valid_start(connection) and connection.connected_lines.is_empty():
		return
	if line_start and (not is_valid_end(connection) or line_start.owner == connection.owner):
		return
	over_lapping_connection = connection
	connection_highlight.show()


func _on_line_connection_mouse_exited(connection: LineConnection) -> void:
	if Global.is_mobile:
		return
	
	if over_lapping_connection == connection:
		over_lapping_connection = null
		connection_highlight.hide()
